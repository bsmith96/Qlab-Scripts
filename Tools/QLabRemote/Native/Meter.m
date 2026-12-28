#import "Meter.h"
#import <AppKit/AppKit.h>
#import <CoreAudio/CoreAudio.h>
#import <CoreAudio/AudioHardwareTapping.h>
#import <CoreAudio/CATapDescription.h>
#include <stdatomic.h>
#include <sys/socket.h>
#include <sys/un.h>

static NSArray *streams;
static AudioObjectID tap, aggregate;
static AudioDeviceIOProcID proc;
static NSTimer *timer;
static int fd=-1;
static unsigned channels;
static _Atomic(float) peaks[256];
static atomic_bool fresh;

// Only scan samples and accumulate peaks on the audio thread.
static OSStatus measure(AudioDeviceID device,const AudioTimeStamp *now,
 const AudioBufferList *in,const AudioTimeStamp *when,AudioBufferList *out,
 const AudioTimeStamp *future,void *context) {
    unsigned base=0;
    for(unsigned b=0;b<in->mNumberBuffers;b++){
        AudioBuffer buf=in->mBuffers[b];
        unsigned n=buf.mNumberChannels;
        if(!buf.mData || !n || base+n>channels || buf.mDataByteSize<n*sizeof(float))return noErr;
        const float *samples=buf.mData;
        for(unsigned c=0;c<n;c++){
            float peak=0;
            for(size_t i=c;i<buf.mDataByteSize/sizeof(float);i+=n){
                float v=fabsf(samples[i]);
                if(isfinite(v)&&v>peak)peak=v;
            }
            float prev=atomic_load(&peaks[base+c]);
            while(prev<peak&&!atomic_compare_exchange_weak(&peaks[base+c],&prev,peak)){}
        }
        base+=n;
    }
    if(base==channels)atomic_store(&fresh,true);
    return noErr;
}
static BOOL getProp(AudioObjectID obj,UInt32 key,void *value,UInt32 size){
    AudioObjectPropertyAddress a={key,kAudioObjectPropertyScopeGlobal,0};
    return !AudioObjectGetPropertyData(obj,&a,0,NULL,&size,value);
}
static NSData *objects(AudioObjectID obj,UInt32 key,UInt32 scope){
    AudioObjectPropertyAddress a={key,scope,0};
    UInt32 size=0;
    if(AudioObjectGetPropertyDataSize(obj,&a,0,NULL,&size)||!size)return nil;
    NSMutableData *data=[NSMutableData dataWithLength:size];
    if(AudioObjectGetPropertyData(obj,&a,0,NULL,&size,data.mutableBytes))return nil;
    data.length=size;
    return data;
}
NSArray *MeterDevices(void){
    NSMutableArray *items=[NSMutableArray array],*labels=[NSMutableArray array];
    NSData *devices=objects(kAudioObjectSystemObject,kAudioHardwarePropertyDevices,kAudioObjectPropertyScopeGlobal);
    for(unsigned d=0;d<devices.length/sizeof(AudioObjectID);d++){
        AudioObjectID dev=((const AudioObjectID *)devices.bytes)[d];
        NSData *list=objects(dev,kAudioDevicePropertyStreams,kAudioObjectPropertyScopeOutput);
        if(!list.length)continue;
        CFStringRef u=NULL,n=NULL;
        if(!getProp(dev,kAudioDevicePropertyDeviceUID,&u,sizeof u))continue;
        NSString *uid=CFBridgingRelease(u);
        if(!getProp(dev,kAudioObjectPropertyName,&n,sizeof n))continue;
        NSString *name=CFBridgingRelease(n);
        for(unsigned i=0;i<list.length/sizeof(AudioObjectID);i++){
            AudioObjectID stream=((const AudioObjectID *)list.bytes)[i];
            UInt32 first=0;
            AudioStreamBasicDescription fmt={0};
            if(!getProp(stream,kAudioStreamPropertyStartingChannel,&first,sizeof first)||!first||
               !getProp(stream,kAudioStreamPropertyVirtualFormat,&fmt,sizeof fmt))continue;
            [items addObject:@[uid,@(i),@(first),@(fmt.mChannelsPerFrame)]];
            [labels addObject:[NSString stringWithFormat:@"%@ · OUT %u–%u",name,first,first+fmt.mChannelsPerFrame-1]];
        }
    }
    streams=items;
    return labels;
}
void MeterStop(void){
    [timer invalidate];timer=nil;
    if(proc){AudioDeviceStop(aggregate,proc);AudioDeviceDestroyIOProcID(aggregate,proc);proc=NULL;}
    if(aggregate){AudioHardwareDestroyAggregateDevice(aggregate);aggregate=0;}
    if(@available(macOS 14.2,*)){if(tap){AudioHardwareDestroyProcessTap(tap);tap=0;}}
    if(fd>=0){close(fd);fd=-1;}
}
static NSString *failure(NSString *reason,OSStatus code){
    MeterStop();
    return [NSString stringWithFormat:@"%@ (%d). Check the output and system audio permission.",reason,code];
}
NSString *MeterStart(NSInteger index,NSString *patch){
    MeterStop();
    if(@available(macOS 14.2,*)){
        if(index<0||index>=streams.count||!patch.length)return @"Select an output and enter a patch.";
        NSArray *item=streams[index];
        NSRunningApplication *app=nil;
        for(NSRunningApplication *a in NSWorkspace.sharedWorkspace.runningApplications)
            if([a.bundleIdentifier.lowercaseString isEqual:@"com.figure53.qlab.5"]){app=a;break;}
        if(!app)return @"Open QLab 5.";
        pid_t pid=app.processIdentifier;
        AudioObjectID process=0;
        UInt32 size=sizeof process;
        AudioObjectPropertyAddress a={kAudioHardwarePropertyTranslatePIDToProcessObject,kAudioObjectPropertyScopeGlobal,0};
        OSStatus err=AudioObjectGetPropertyData(kAudioObjectSystemObject,&a,sizeof pid,&pid,&size,&process);
        if(err||!process)return failure(@"Play audio in QLab and try again",err);
        CATapDescription *desc=[[CATapDescription alloc] initWithProcesses:@[@(process)] andDeviceUID:item[0] withStream:[item[1] integerValue]];
        desc.privateTap=YES;
        desc.muteBehavior=CATapUnmuted;
        desc.name=@"QLab Remote Peaks";
        err=AudioHardwareCreateProcessTap(desc,&tap);
        if(err)return failure(@"Cannot start metering",err);
        AudioStreamBasicDescription fmt={0};
        if(!getProp(tap,kAudioTapPropertyFormat,&fmt,sizeof fmt)||fmt.mFormatID!=kAudioFormatLinearPCM||
           !(fmt.mFormatFlags&kAudioFormatFlagIsFloat)||fmt.mBitsPerChannel!=32||
           !fmt.mChannelsPerFrame||fmt.mChannelsPerFrame>256||fmt.mChannelsPerFrame!=[item[3] unsignedIntValue])
            return failure(@"Incompatible format or channels",-1);
        channels=fmt.mChannelsPerFrame;
        for(unsigned j=0;j<channels;j++)atomic_store(&peaks[j],0);
        atomic_store(&fresh,false);
        NSDictionary *config=@{@kAudioAggregateDeviceNameKey:desc.name,
            @kAudioAggregateDeviceUIDKey:NSUUID.UUID.UUIDString,@kAudioAggregateDeviceIsPrivateKey:@YES,
            @kAudioAggregateDeviceTapAutoStartKey:@YES,
            @kAudioAggregateDeviceTapListKey:@[@{@kAudioSubTapUIDKey:desc.UUID.UUIDString}]};
        if((err=AudioHardwareCreateAggregateDevice((__bridge CFDictionaryRef)config,&aggregate))||
           (err=AudioDeviceCreateIOProcID(aggregate,measure,NULL,&proc))||
           (err=AudioDeviceStart(aggregate,proc)))return failure(@"Audio stream failed",err);
        NSString *path=[NSHomeDirectory() stringByAppendingPathComponent:@"Library/Application Support/QLab Remote/peaks.sock"];
        fd=socket(AF_UNIX,SOCK_DGRAM,0);
        if(fd<0||strlen(path.fileSystemRepresentation)>=sizeof(((struct sockaddr_un *)0)->sun_path))
            return failure(@"Local channel unavailable",-1);
        timer=[NSTimer scheduledTimerWithTimeInterval:0.05 repeats:YES block:^(NSTimer *t){
            if(app.terminated){MeterStop();return;}
            if(!atomic_exchange(&fresh,false))return;
            NSMutableArray *values=[NSMutableArray array];
            for(unsigned j=0;j<channels;j++)[values addObject:@(atomic_exchange(&peaks[j],0))];
            NSDictionary *packet=@{@"time":@(NSDate.date.timeIntervalSince1970),@"patch":patch,@"first":item[2],@"values":values};
            NSData *data=[NSJSONSerialization dataWithJSONObject:packet options:0 error:nil];
            struct sockaddr_un addr={.sun_family=AF_UNIX};
            strlcpy(addr.sun_path,path.fileSystemRepresentation,sizeof addr.sun_path);
            sendto(fd,data.bytes,data.length,MSG_DONTWAIT,(struct sockaddr *)&addr,sizeof addr);
        }];
        return @"";
    }
    return @"Requires macOS 14.2 or later.";
}

NSString *MeterKey(NSInteger index){
    NSArray *item=streams[index];
    return [item componentsJoinedByString:@"|"];
}
BOOL MeterRunning(void){return timer.isValid;}
