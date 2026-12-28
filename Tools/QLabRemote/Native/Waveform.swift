import AVFoundation
import Foundation

// Decode only the selected clip. Keep one peak per display column.
func render(_ url:URL, _ start:Double, _ end:Double) async throws {
    let asset=AVURLAsset(url:url)
    let tracks=try await asset.loadTracks(withMediaType:.audio)
    guard !tracks.isEmpty else {exit(2)}
    let total=try await asset.load(.duration).seconds
    let duration=min(total,end > start ? end : total)-start
    guard duration.isFinite,duration>0,start>=0 else {exit(1)}
    let columns=Int(max(1,min(51200,duration*8000)))
    var peaks=[Float](repeating:0,count:columns)
    var completed=false
    for track in tracks {
        let reader=try AVAssetReader(asset:asset)
        reader.timeRange=CMTimeRange(start:CMTime(seconds:start,preferredTimescale:60000),
                                     duration:CMTime(seconds:duration,preferredTimescale:60000))
        let output=AVAssetReaderTrackOutput(track:track,outputSettings:[
            AVFormatIDKey:kAudioFormatLinearPCM, AVLinearPCMIsFloatKey:true,
            AVLinearPCMIsBigEndianKey:false, AVLinearPCMBitDepthKey:32, AVLinearPCMIsNonInterleaved:false])
        guard reader.canAdd(output) else {continue}
        reader.add(output)
        guard reader.startReading() else {continue}
        while reader.status == .reading {
            let more:Bool=autoreleasepool {
                guard let sample=output.copyNextSampleBuffer(),
                      let block=CMSampleBufferGetDataBuffer(sample),
                      let format=CMSampleBufferGetFormatDescription(sample),
                      let desc=CMAudioFormatDescriptionGetStreamBasicDescription(format)?.pointee else {return false}
                let channels=Int(desc.mChannelsPerFrame)
                guard desc.mFormatID == kAudioFormatLinearPCM,
                      desc.mFormatFlags & kAudioFormatFlagIsFloat != 0,
                      desc.mBitsPerChannel == 32, desc.mBytesPerFrame == 4 * channels else {exit(1)}
                let bigEndian = desc.mFormatFlags & kAudioFormatFlagIsBigEndian != 0
                let t=CMSampleBufferGetPresentationTimeStamp(sample).seconds-start
                let bytes=CMBlockBufferGetDataLength(block)
                guard channels>0,desc.mSampleRate>0,t.isFinite,
                      CMBlockBufferAssureBlockMemory(block)==0 else {exit(1)}
                var samples=[UInt32](repeating:0,count:bytes/4)
                guard bytes>0,bytes%4==0,samples.withUnsafeMutableBytes({CMBlockBufferCopyDataBytes(block,atOffset:0,dataLength:bytes,destination:$0.baseAddress!)})==0 else {exit(1)}
                for frame in 0..<(samples.count/channels) {
                    let bin=Int((t+Double(frame)/desc.mSampleRate)*Double(columns)/duration)
                    if peaks.indices.contains(bin) {
                        for c in 0..<channels {
                            let bits=samples[frame*channels+c]
                            let value=Float(bitPattern:bigEndian ? UInt32(bigEndian:bits) : UInt32(littleEndian:bits))
                            if value.isFinite {peaks[bin]=max(peaks[bin],abs(value))}
                        }
                    }
                }
                return true
            }
            if !more {break}
        }
        if reader.status == .completed {completed=true}
    }
    guard completed else {exit(1)}
    FileHandle.standardOutput.write(try JSONEncoder().encode(peaks))
}
let args=CommandLine.arguments
guard args.count==4,let start=Double(args[2]),let end=Double(args[3]) else {exit(1)}
do {try await render(URL(fileURLWithPath:args[1]),start,end)} catch {exit(1)}
