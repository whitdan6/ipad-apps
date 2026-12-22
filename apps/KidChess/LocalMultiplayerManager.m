#import "LocalMultiplayerManager.h"
#import <UIKit/UIKit.h>

static NSString * const kServiceType = @"kidchess-lan";

@interface LocalMultiplayerManager () <MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate>
@property (nonatomic, strong) MCPeerID *myPeerID;
@property (nonatomic, strong) MCSession *session;
@property (nonatomic, strong) MCNearbyServiceAdvertiser *advertiser;
@property (nonatomic, strong) MCNearbyServiceBrowser *browser;
@property (nonatomic, assign, readwrite) BOOL isHost;
@property (nonatomic, copy, readwrite) NSString *connectedPeerName;
@property (nonatomic, copy, readwrite) NSString *hostingGameId;
@property (nonatomic, strong) NSTimer *discoveryRetryTimer;
@property (nonatomic, assign) BOOL wantsAdvertising;
@property (nonatomic, assign) BOOL wantsBrowsing;
@end

@implementation LocalMultiplayerManager

+ (instancetype)sharedManager {
    static LocalMultiplayerManager *mgr = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        mgr = [[LocalMultiplayerManager alloc] init];
    });
    return mgr;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSString *name = [UIDevice currentDevice].name ?: @"iPad";
        _myPeerID = [[MCPeerID alloc] initWithDisplayName:name];
    }
    return self;
}

- (void)cancelDiscoveryRetry {
    [self.discoveryRetryTimer invalidate];
    self.discoveryRetryTimer = nil;
}

- (void)scheduleDiscoveryRetry {
    [self cancelDiscoveryRetry];
    // Multipeer/Bonjour on iOS 9 often needs a quiet restart after Wi-Fi hiccups.
    self.discoveryRetryTimer = [NSTimer scheduledTimerWithTimeInterval:4.0
                                                                target:self
                                                              selector:@selector(discoveryRetryTick)
                                                              userInfo:nil
                                                               repeats:NO];
}

- (void)discoveryRetryTick {
    self.discoveryRetryTimer = nil;
    if (self.isConnected) return;
    if (self.wantsAdvertising && self.hostingGameId) {
        [self startAdvertisingInternal];
    }
    if (self.wantsBrowsing) {
        [self startBrowsingInternal];
    }
}

- (void)resetSession {
    [self stopDiscovery];
    if (self.session) {
        self.session.delegate = nil;
        [self.session disconnect];
    }
    self.session = [[MCSession alloc] initWithPeer:self.myPeerID securityIdentity:nil encryptionPreference:MCEncryptionNone];
    self.session.delegate = self;
    self.connectedPeerName = nil;
}

- (BOOL)isConnected {
    return (self.session.connectedPeers.count > 0);
}

- (void)startAdvertisingInternal {
    [self.advertiser stopAdvertisingPeer];
    self.advertiser.delegate = nil;
    self.advertiser = nil;

    NSDictionary *info = self.hostingGameId.length > 0 ? @{@"gid": self.hostingGameId} : nil;
    self.advertiser = [[MCNearbyServiceAdvertiser alloc] initWithPeer:self.myPeerID discoveryInfo:info serviceType:kServiceType];
    self.advertiser.delegate = self;
    [self.advertiser startAdvertisingPeer];
}

- (void)startBrowsingInternal {
    [self.browser stopBrowsingForPeers];
    self.browser.delegate = nil;
    self.browser = nil;

    self.browser = [[MCNearbyServiceBrowser alloc] initWithPeer:self.myPeerID serviceType:kServiceType];
    self.browser.delegate = self;
    [self.browser startBrowsingForPeers];
}

- (void)startHostingWithGameId:(NSString *)gameId {
    [self cancelDiscoveryRetry];
    [self resetSession];
    self.isHost = YES;
    self.wantsAdvertising = YES;
    self.wantsBrowsing = NO;
    self.hostingGameId = gameId ?: @"";
    [self startAdvertisingInternal];
}

- (void)startBrowsing {
    [self cancelDiscoveryRetry];
    [self resetSession];
    self.isHost = NO;
    self.wantsAdvertising = NO;
    self.wantsBrowsing = YES;
    self.hostingGameId = nil;
    [self startBrowsingInternal];
}

- (void)restartBrowsing {
    if (!self.wantsBrowsing && !self.isHost) {
        [self startBrowsing];
        return;
    }
    [self cancelDiscoveryRetry];
    self.wantsBrowsing = YES;
    [self startBrowsingInternal];
}

- (void)invitePeer:(MCPeerID *)peerID {
    if (!self.session || !self.browser) return;
    [self.browser invitePeer:peerID toSession:self.session withContext:nil timeout:30.0];
}

- (void)stopDiscovery {
    [self cancelDiscoveryRetry];
    self.wantsAdvertising = NO;
    self.wantsBrowsing = NO;

    [self.advertiser stopAdvertisingPeer];
    self.advertiser.delegate = nil;
    self.advertiser = nil;

    [self.browser stopBrowsingForPeers];
    self.browser.delegate = nil;
    self.browser = nil;
}

- (void)disconnect {
    [self stopDiscovery];
    if (self.session) {
        [self.session disconnect];
        self.session.delegate = nil;
        self.session = nil;
    }
    self.connectedPeerName = nil;
    self.hostingGameId = nil;
}

- (void)sendString:(NSString *)str {
    if (!self.isConnected) return;
    NSData *data = [str dataUsingEncoding:NSUTF8StringEncoding];
    [self.session sendData:data toPeers:self.session.connectedPeers withMode:MCSessionSendDataReliable error:nil];
}

- (void)sendSyncGameId:(NSString *)gameId fen:(NSString *)fen hostIsWhite:(BOOL)hostIsWhite {
    NSString *msg = [NSString stringWithFormat:@"SYNC|%@|%@|%d", gameId ?: @"", fen ?: @"", hostIsWhite ? 1 : 0];
    [self sendString:msg];
}

- (void)sendMoveUCI:(NSString *)uci {
    [self sendString:[NSString stringWithFormat:@"MOVE:%@", uci]];
}

- (void)sendResign {
    [self sendString:@"RESIGN"];
}

- (void)notifyDiscoveryFailed:(NSString *)message {
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([self.delegate respondsToSelector:@selector(localMultiplayerDiscoveryFailed:)]) {
            [self.delegate localMultiplayerDiscoveryFailed:message];
        }
    });
}

#pragma mark - Advertiser & Browser Delegates

- (void)advertiser:(MCNearbyServiceAdvertiser *)advertiser
didReceiveInvitationFromPeer:(MCPeerID *)peerID
       withContext:(NSData *)context
 invitationHandler:(void (^)(BOOL, MCSession *))invitationHandler {
    BOOL accept = (self.session.connectedPeers.count == 0);
    invitationHandler(accept, accept ? self.session : nil);
}

- (void)advertiser:(MCNearbyServiceAdvertiser *)advertiser didNotStartAdvertisingPeer:(NSError *)error {
    [self notifyDiscoveryFailed:@"Could not start hosting - retrying Wi-Fi discovery..."];
    self.wantsAdvertising = YES;
    [self scheduleDiscoveryRetry];
}

- (void)browser:(MCNearbyServiceBrowser *)browser foundPeer:(MCPeerID *)peerID withDiscoveryInfo:(NSDictionary<NSString *,NSString *> *)info {
    NSString *gid = info[@"gid"] ?: @"";
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([self.delegate respondsToSelector:@selector(localMultiplayerDidFindPeer:gameId:)]) {
            [self.delegate localMultiplayerDidFindPeer:peerID gameId:gid];
        }
    });
}

- (void)browser:(MCNearbyServiceBrowser *)browser lostPeer:(MCPeerID *)peerID {
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([self.delegate respondsToSelector:@selector(localMultiplayerDidLosePeer:)]) {
            [self.delegate localMultiplayerDidLosePeer:peerID];
        }
    });
}

- (void)browser:(MCNearbyServiceBrowser *)browser didNotStartBrowsingForPeers:(NSError *)error {
    [self notifyDiscoveryFailed:@"Could not search for games - retrying Wi-Fi discovery..."];
    self.wantsBrowsing = YES;
    [self scheduleDiscoveryRetry];
}

#pragma mark - MCSessionDelegate

- (void)session:(MCSession *)session peer:(MCPeerID *)peerID didChangeState:(MCSessionState)state {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (state == MCSessionStateConnected) {
            self.connectedPeerName = peerID.displayName;
            [self stopDiscovery];
            if ([self.delegate respondsToSelector:@selector(localMultiplayerDidConnectToPeer:asHost:)]) {
                [self.delegate localMultiplayerDidConnectToPeer:peerID.displayName asHost:self.isHost];
            }
        } else if (state == MCSessionStateNotConnected) {
            if (session.connectedPeers.count == 0) {
                self.connectedPeerName = nil;
                if ([self.delegate respondsToSelector:@selector(localMultiplayerDidDisconnect)]) {
                    [self.delegate localMultiplayerDidDisconnect];
                }
            }
        }
    });
}

- (void)session:(MCSession *)session didReceiveData:(NSData *)data fromPeer:(MCPeerID *)peerID {
    NSString *msg = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([msg hasPrefix:@"SYNC|"]) {
            NSArray *parts = [msg componentsSeparatedByString:@"|"];
            if (parts.count >= 4) {
                NSString *gid = parts[1];
                NSString *fen = parts[2];
                BOOL hostWhite = ([parts[3] intValue] == 1);
                if ([self.delegate respondsToSelector:@selector(localMultiplayerDidReceiveSyncGameId:fen:hostIsWhite:)]) {
                    [self.delegate localMultiplayerDidReceiveSyncGameId:gid fen:fen hostIsWhite:hostWhite];
                }
            }
        } else if ([msg hasPrefix:@"MOVE:"]) {
            NSString *uci = [msg substringFromIndex:5];
            if ([self.delegate respondsToSelector:@selector(localMultiplayerDidReceiveMove:)]) {
                [self.delegate localMultiplayerDidReceiveMove:uci];
            }
        } else if ([msg isEqualToString:@"RESIGN"]) {
            if ([self.delegate respondsToSelector:@selector(localMultiplayerPeerDidResign)]) {
                [self.delegate localMultiplayerPeerDidResign];
            }
        }
    });
}

- (void)session:(MCSession *)session didReceiveStream:(NSInputStream *)stream withName:(NSString *)streamName fromPeer:(MCPeerID *)peerID {}
- (void)session:(MCSession *)session didStartReceivingResourceWithName:(NSString *)resourceName fromPeer:(MCPeerID *)peerID withProgress:(NSProgress *)progress {}
- (void)session:(MCSession *)session didFinishReceivingResourceWithName:(NSString *)resourceName fromPeer:(MCPeerID *)peerID atURL:(NSURL *)localURL withError:(NSError *)error {}

@end
