#import <Foundation/Foundation.h>

@interface KCMDNSResponder : NSObject

@property (nonatomic, readonly) BOOL isRunning;
@property (nonatomic, readonly, copy) NSString *hostname;

/// Advertises "<hostname>.local" (e.g. "kidchess") pointing to ipAddress over mDNS.
- (instancetype)initWithHostname:(NSString *)hostname ipAddress:(NSString *)ipAddress;
- (BOOL)start;
- (void)stop;

@end
