#import <Foundation/Foundation.h>
#import <MultipeerConnectivity/MultipeerConnectivity.h>

@protocol JNBMultiplayerDelegate <NSObject>
@optional
- (void)jnbDidFindPeer:(MCPeerID *)peerID gameId:(NSString *)gameId;
- (void)jnbDidLosePeer:(MCPeerID *)peerID;
- (void)jnbPeerConnected:(NSString *)peerName peerCount:(NSUInteger)count asHost:(BOOL)isHost;
- (void)jnbPeerDisconnected:(NSString *)peerName peerCount:(NSUInteger)count;
- (void)jnbDidDisconnect;
- (void)jnbDiscoveryFailed:(NSString *)message;
- (void)jnbDidReceiveMessage:(NSString *)message fromPeer:(NSString *)peerName;
@end

@interface JNBMultiplayerManager : NSObject

@property (nonatomic, weak) id<JNBMultiplayerDelegate> delegate;
@property (nonatomic, readonly) BOOL isConnected;
@property (nonatomic, readonly) BOOL isHost;
@property (nonatomic, readonly) NSString *hostingGameId;
@property (nonatomic, readonly) NSString *myDisplayName;
@property (nonatomic, readonly) NSArray<MCPeerID *> *connectedPeers;

+ (instancetype)sharedManager;

- (void)startHostingWithGameId:(NSString *)gameId;
- (void)startBrowsing;
- (void)invitePeer:(MCPeerID *)peerID;
- (void)stopDiscovery;
- (void)disconnect;

- (void)sendToAll:(NSString *)message;
- (void)sendToHost:(NSString *)message;

@end
