#import <Foundation/Foundation.h>

@interface CBMDNSResponder : NSObject

@property (nonatomic, readonly) BOOL isRunning;
@property (nonatomic, readonly, copy) NSString *hostname;

/// Advertises "<hostname>.local" (e.g. "bingo") pointing to ipAddress over mDNS (224.0.0.251:5353).
- (instancetype)initWithHostname:(NSString *)hostname ipAddress:(NSString *)ipAddress;
- (BOOL)start;
- (void)stop;

@end
