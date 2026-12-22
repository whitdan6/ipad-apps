#import <Foundation/Foundation.h>

@class ELM327Client;

@protocol ELM327ClientDelegate <NSObject>
- (void)elmClient:(ELM327Client *)client didChangeStatus:(NSString *)status connected:(BOOL)connected;
- (void)elmClient:(ELM327Client *)client didUpdateMetrics:(NSDictionary *)metrics;
- (void)elmClient:(ELM327Client *)client didFailWithError:(NSString *)message;
@end

/// Wi-Fi ELM327 (TCP) client for jailbroken iOS 9.3.5.
/// Default adapter AP address: 192.168.0.10:35000
@interface ELM327Client : NSObject

@property (nonatomic, weak) id<ELM327ClientDelegate> delegate;
@property (nonatomic, readonly, getter=isConnected) BOOL connected;
@property (nonatomic, copy) NSString *host;
@property (nonatomic, assign) NSInteger port;

- (void)connect;
- (void)disconnect;
- (void)startPolling;
- (void)stopPolling;

@end
