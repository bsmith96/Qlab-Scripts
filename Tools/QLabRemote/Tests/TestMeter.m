// Compile this translation unit alone. No devices or taps are opened.
#import "../Native/Meter.m"
#include <assert.h>
int main(void){
    channels=2;
    float samples[]={-.25f,.1f,.5f,-.75f};
    AudioBufferList stereo={1,{{2,sizeof samples,samples}}};
    measure(0,NULL,&stereo,NULL,NULL,NULL,NULL);
    assert(atomic_exchange(&fresh,false));
    assert(atomic_exchange(&peaks[0],0)==.5f && atomic_exchange(&peaks[1],0)==.75f);
    struct {UInt32 n;AudioBuffer b[2];} planar={2,{{1,8,samples},{1,8,samples+2}}};
    measure(0,NULL,(AudioBufferList *)&planar,NULL,NULL,NULL,NULL);
    assert(atomic_load(&peaks[0])==.25f && atomic_load(&peaks[1])==.75f);
    puts("Core Audio buffers OK");
}
