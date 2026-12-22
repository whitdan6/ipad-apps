#import <Foundation/Foundation.h>

@interface WGHttpServer : NSObject
@property (nonatomic, readonly) uint16_t port;
- (BOOL)startOnPort:(uint16_t)port;
- (void)stop;
+ (NSString *)localWiFiIPAddress;
@end
