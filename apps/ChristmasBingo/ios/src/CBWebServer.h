#import <Foundation/Foundation.h>

@protocol CBWebServerDelegate <NSObject>
- (NSDictionary *)webServerCurrentState;
- (NSDictionary *)webServerAssignPlayer:(NSString *)playerName clientId:(NSString *)clientId;
- (void)webServerPlayerCalledBingo:(NSString *)playerName cardNumber:(NSInteger)cardNumber;
@end

@interface CBWebServer : NSObject

@property (nonatomic, weak) id<CBWebServerDelegate> delegate;
@property (nonatomic, readonly) uint16_t port;
@property (nonatomic, readonly) BOOL isRunning;

- (instancetype)initWithPort:(uint16_t)port;
- (BOOL)start;
- (void)stop;

/// Best local Wi-Fi or Hotspot IPv4 address (en0, bridge100, pdp_ip*, etc.), or nil.
+ (NSString *)localIPAddress;

@end
