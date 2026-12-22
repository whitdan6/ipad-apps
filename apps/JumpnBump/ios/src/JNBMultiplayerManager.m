#import "JNBMultiplayerManager.h"
#import <UIKit/UIKit.h>

static NSString * const kJNBServiceType = @"jumpnbump-lan";
static const NSUInteger kJNBMaxPeers = 3; /* + host = 4 bunnies */

@interface JNBMultiplayerManager () <MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate>
@property (nonatomic, strong) MCPeerID *myPeerID;
@property (nonatomic, strong) MCSession *session;
@property (nonatomic, strong) MCNearbyServiceAdvertiser *advertiser;
@property (nonatomic, strong) MCNearbyServiceBrowser *browser;
@property (nonatomic, assign, readwrite) BOOL isHost;
@property (nonatomic, copy, readwrite) NSString *hostingGameId;
@property (nonatomic, strong) NSTimer *discoveryRetryTimer;
@property (nonatomic, assign) BOOL wantsAdvertising;
@property (nonatomic, assign) BOOL wantsBrowsing;
@end

@implementation JNBMultiplayerManager

+ (instancetype)sharedManager {
    static JNBMultiplayerManager *mgr = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        mgr = [[JNBMultiplayerManager alloc] init];
    });
    return mgr;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSString *name = [UIDevice currentDevice].name ?: @"iPad";
        if (name.length > 40) name = [name substringToIndex:40];
        _myPeerID = [[MCPeerID alloc] initWithDisplayName:name];
    }
    return self;
}

- (NSString *)myDisplayName {
    return self.myPeerID.displayName;
}

- (NSArray<MCPeerID *> *)connectedPeers {
    return self.session.connectedPeers ?: @[];
}

- (BOOL)isConnected {
    return self.session.connectedPeers.count > 0;
}

- (void)cancelDiscoveryRetry {
    [self.discoveryRetryTimer invalidate];
    self.discoveryRetryTimer = nil;
}

- (void)scheduleDiscoveryRetry {
    [self cancelDiscoveryRetry];
    self.discoveryRetryTimer = [NSTimer scheduledTimerWithTimeInterval:4.0
                                                                target:self
                                                              selector:@selector(discoveryRetryTick)
                                                              userInfo:nil
                                                               repeats:NO];
}

- (void)discoveryRetryTick {
    self.discoveryRetryTimer = nil;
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
    self.session = [[MCSession alloc] initWithPeer:self.myPeerID
                                  securityIdentity:nil
                              encryptionPreference:MCEncryptionNone];
    self.session.delegate = self;
}

- (void)startAdvertisingInternal {
    [self.advertiser stopAdvertisingPeer];
    self.advertiser.delegate = nil;
    self.advertiser = nil;

    NSDictionary *info = self.hostingGameId.length > 0 ? @{@"gid": self.hostingGameId} : nil;
    self.advertiser = [[MCNearbyServiceAdvertiser alloc] initWithPeer:self.myPeerID
                                                        discoveryInfo:info
                                                          serviceType:kJNBServiceType];
    self.advertiser.delegate = self;
    [self.advertiser startAdvertisingPeer];
}

- (void)startBrowsingInternal {
    [self.browser stopBrowsingForPeers];
    self.browser.delegate = nil;
    self.browser = nil;

    self.browser = [[MCNearbyServiceBrowser alloc] initWithPeer:self.myPeerID serviceType:kJNBServiceType];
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

- (void)invitePeer:(MCPeerID *)peerID {
    if (!self.session || !self.browser || !peerID) return;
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
    self.hostingGameId = nil;
}

- (void)sendData:(NSData *)data toPeers:(NSArray<MCPeerID *> *)peers {
    if (!self.session || peers.count == 0 || data.length == 0) return;
    [self.session sendData:data toPeers:peers withMode:MCSessionSendDataUnreliable error:nil];
}

- (void)sendToAll:(NSString *)message {
    NSData *data = [message dataUsingEncoding:NSUTF8StringEncoding];
    [self sendData:data toPeers:self.session.connectedPeers];
}

- (void)sendToHost:(NSString *)message {
    if (self.isHost) return;
    NSData *data = [message dataUsingEncoding:NSUTF8StringEncoding];
    [self sendData:data toPeers:self.session.connectedPeers];
}

- (void)notifyDiscoveryFailed:(NSString *)message {
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([self.delegate respondsToSelector:@selector(jnbDiscoveryFailed:)]) {
            [self.delegate jnbDiscoveryFailed:message];
        }
    });
}

#pragma mark - Advertiser

- (void)advertiser:(MCNearbyServiceAdvertiser *)advertiser
didReceiveInvitationFromPeer:(MCPeerID *)peerID
       withContext:(NSData *)context
 invitationHandler:(void (^)(BOOL, MCSession *))invitationHandler {
    BOOL accept = (self.session.connectedPeers.count < kJNBMaxPeers);
    invitationHandler(accept, accept ? self.session : nil);
}

- (void)advertiser:(MCNearbyServiceAdvertiser *)advertiser didNotStartAdvertisingPeer:(NSError *)error {
    [self notifyDiscoveryFailed:@"Could not start hosting — retrying Wi‑Fi discovery…"];
    self.wantsAdvertising = YES;
    [self scheduleDiscoveryRetry];
}

#pragma mark - Browser

- (void)browser:(MCNearbyServiceBrowser *)browser foundPeer:(MCPeerID *)peerID withDiscoveryInfo:(NSDictionary<NSString *,NSString *> *)info {
    NSString *gid = info[@"gid"] ?: @"";
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([self.delegate respondsToSelector:@selector(jnbDidFindPeer:gameId:)]) {
            [self.delegate jnbDidFindPeer:peerID gameId:gid];
        }
    });
}

- (void)browser:(MCNearbyServiceBrowser *)browser lostPeer:(MCPeerID *)peerID {
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([self.delegate respondsToSelector:@selector(jnbDidLosePeer:)]) {
            [self.delegate jnbDidLosePeer:peerID];
        }
    });
}

- (void)browser:(MCNearbyServiceBrowser *)browser didNotStartBrowsingForPeers:(NSError *)error {
    [self notifyDiscoveryFailed:@"Could not search for games — retrying Wi‑Fi discovery…"];
    self.wantsBrowsing = YES;
    [self scheduleDiscoveryRetry];
}

#pragma mark - Session

- (void)session:(MCSession *)session peer:(MCPeerID *)peerID didChangeState:(MCSessionState)state {
    dispatch_async(dispatch_get_main_queue(), ^{
        NSUInteger count = session.connectedPeers.count;
        if (state == MCSessionStateConnected) {
            if (!self.isHost) {
                [self stopDiscovery];
            }
            if ([self.delegate respondsToSelector:@selector(jnbPeerConnected:peerCount:asHost:)]) {
                [self.delegate jnbPeerConnected:peerID.displayName peerCount:count asHost:self.isHost];
            }
        } else if (state == MCSessionStateNotConnected) {
            if ([self.delegate respondsToSelector:@selector(jnbPeerDisconnected:peerCount:)]) {
                [self.delegate jnbPeerDisconnected:peerID.displayName peerCount:count];
            }
            if (count == 0) {
                if ([self.delegate respondsToSelector:@selector(jnbDidDisconnect)]) {
                    [self.delegate jnbDidDisconnect];
                }
            }
        }
    });
}

- (void)session:(MCSession *)session didReceiveData:(NSData *)data fromPeer:(MCPeerID *)peerID {
    NSString *msg = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    if (msg.length == 0) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([self.delegate respondsToSelector:@selector(jnbDidReceiveMessage:fromPeer:)]) {
            [self.delegate jnbDidReceiveMessage:msg fromPeer:peerID.displayName];
        }
    });
}

- (void)session:(MCSession *)session didReceiveStream:(NSInputStream *)stream withName:(NSString *)streamName fromPeer:(MCPeerID *)peerID {}
- (void)session:(MCSession *)session didStartReceivingResourceWithName:(NSString *)resourceName fromPeer:(MCPeerID *)peerID withProgress:(NSProgress *)progress {}
- (void)session:(MCSession *)session didFinishReceivingResourceWithName:(NSString *)resourceName fromPeer:(MCPeerID *)peerID atURL:(NSURL *)localURL withError:(NSError *)error {}

@end
