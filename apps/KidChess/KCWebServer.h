#import <Foundation/Foundation.h>

@protocol KCWebServerDelegate <NSObject>
- (NSDictionary *)webServerCurrentStateForClient:(NSString *)clientId;
- (NSDictionary *)webServerJoinName:(NSString *)playerName clientId:(NSString *)clientId;
- (NSDictionary *)webServerLegalFrom:(NSString *)fromSq clientId:(NSString *)clientId;
- (NSDictionary *)webServerMoveUCI:(NSString *)uci clientId:(NSString *)clientId;
- (NSDictionary *)webServerResignClientId:(NSString *)clientId;
@end

@interface KCWebServer : NSObject

@property (nonatomic, weak) id<KCWebServerDelegate> delegate;
@property (nonatomic, readonly) uint16_t port;
@property (nonatomic, readonly) BOOL isRunning;

- (instancetype)initWithPort:(uint16_t)port;
- (BOOL)start;
- (void)stop;

/// Best local Wi-Fi or Hotspot IPv4 address (en0, bridge*, etc.), or nil.
+ (NSString *)localIPAddress;

@end
