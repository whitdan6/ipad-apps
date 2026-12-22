#import <Foundation/Foundation.h>
#import <MultipeerConnectivity/MultipeerConnectivity.h>

@protocol LocalMultiplayerDelegate <NSObject>
@optional
- (void)localMultiplayerDidFindPeer:(MCPeerID *)peerID gameId:(NSString *)gameId;
- (void)localMultiplayerDidLosePeer:(MCPeerID *)peerID;
- (void)localMultiplayerDidConnectToPeer:(NSString *)peerName asHost:(BOOL)isHost;
- (void)localMultiplayerDidReceiveSyncGameId:(NSString *)gameId fen:(NSString *)fen hostIsWhite:(BOOL)hostIsWhite;
- (void)localMultiplayerDidReceiveMove:(NSString *)uci;
- (void)localMultiplayerPeerDidResign;
- (void)localMultiplayerDidDisconnect;
- (void)localMultiplayerDiscoveryFailed:(NSString *)message;
@end

@interface LocalMultiplayerManager : NSObject

@property (nonatomic, weak) id<LocalMultiplayerDelegate> delegate;
@property (nonatomic, readonly) BOOL isConnected;
@property (nonatomic, readonly) BOOL isHost;
@property (nonatomic, readonly) NSString *connectedPeerName;
@property (nonatomic, readonly) NSString *hostingGameId;

+ (instancetype)sharedManager;

- (void)startHostingWithGameId:(NSString *)gameId;
- (void)startBrowsing;
- (void)restartBrowsing;
- (void)invitePeer:(MCPeerID *)peerID;
- (void)stopDiscovery;
- (void)disconnect;

- (void)sendSyncGameId:(NSString *)gameId fen:(NSString *)fen hostIsWhite:(BOOL)hostIsWhite;
- (void)sendMoveUCI:(NSString *)uci;
- (void)sendResign;

@end
