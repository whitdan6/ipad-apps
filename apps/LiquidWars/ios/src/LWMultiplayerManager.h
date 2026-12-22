#import <Foundation/Foundation.h>
#import <MultipeerConnectivity/MultipeerConnectivity.h>

@protocol LWMultiplayerDelegate <NSObject>
@optional
- (void)lwDidFindPeer:(MCPeerID *)peerID gameId:(NSString *)gameId;
- (void)lwDidLosePeer:(MCPeerID *)peerID;
- (void)lwPeerConnected:(NSString *)peerName peerCount:(NSUInteger)count asHost:(BOOL)isHost;
- (void)lwPeerDisconnected:(NSString *)peerName peerCount:(NSUInteger)count;
- (void)lwDidDisconnect;
- (void)lwDiscoveryFailed:(NSString *)message;
- (void)lwDidReceiveMessage:(NSString *)message fromPeer:(NSString *)peerName;
@end

@interface LWMultiplayerManager : NSObject

@property (nonatomic, weak) id<LWMultiplayerDelegate> delegate;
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
- (void)sendToPeerNamed:(NSString *)name message:(NSString *)message;

@end
