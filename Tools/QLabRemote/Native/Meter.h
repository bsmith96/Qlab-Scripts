#import <Foundation/Foundation.h>
NS_ASSUME_NONNULL_BEGIN
NSArray<NSString *> *MeterDevices(void);
NSString *MeterStart(NSInteger index, NSString *patch);
void MeterStop(void);
NSString *MeterKey(NSInteger index);
BOOL MeterRunning(void);
NS_ASSUME_NONNULL_END
