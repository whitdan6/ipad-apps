#import <Foundation/Foundation.h>
#import "SHPhysics.h"

@interface SHRemotePeer : NSObject
@property(nonatomic, copy) NSString *peerId;
@property(nonatomic, copy) NSString *name;
@property(nonatomic, copy) NSString *mountain;
@property(nonatomic, assign) SHRide ride;
@property(nonatomic, assign) SHCostume costume;
@property(nonatomic, assign) int outfit;

/* Target packet values */
@property(nonatomic, assign) double targetX, targetY, targetD;
@property(nonatomic, assign) double targetYaw, targetPitch, targetRoll;
@property(nonatomic, assign) double vx, vy, vd;
@property(nonatomic, assign) BOOL air, tuck, tumble, onLift;
@property(nonatomic, assign) double trickSpin, trickFlip;

/* Smoothed render values */
@property(nonatomic, assign) double renderX, renderY, renderD;
@property(nonatomic, assign) double renderYaw, renderPitch, renderRoll;
@property(nonatomic, assign) NSTimeInterval lastSeenMonotonic;
@end

/* Exact PlayerPacket JSON builders/parsers matching VisualPlanning multiplayerProtocol.ts */
NSDictionary *SHBuildPlayerPacketDict(const SHPlayerState *p, NSString *peerId, NSString *playerName,
                                      int64_t tsMs);
BOOL SHUpdatePeerFromPacketDict(SHRemotePeer *peer, NSDictionary *dict, NSTimeInterval nowMono);

typedef NS_ENUM(NSInteger, SHMultiplayerStatus) {
    SHMultiplayerStatusOffline = 0,
    SHMultiplayerStatusConnecting = 1,
    SHMultiplayerStatusConnectedWS = 2,
    SHMultiplayerStatusConnectedHTTP = 3,
    SHMultiplayerStatusAuthError = 4
};

@interface SHMultiplayer : NSObject

@property(nonatomic, copy) NSString *playerName;
@property(nonatomic, assign) BOOL enabled;
@property(nonatomic, readonly) SHMultiplayerStatus status;
@property(nonatomic, readonly, copy) NSString *statusText;
@property(nonatomic, readonly) BOOL hasSavedPassword;
@property(nonatomic, readonly) BOOL autoSignInDisabled;

// The Cup's last word, asked for just before a rider disconnects.
@property(nonatomic, copy) NSDictionary * (^farewell)(void);

+ (instancetype)sharedClient;

- (void)saveName;
- (void)connectWithPassword:(NSString *)password
                 playerName:(NSString *)name
                 completion:(void (^)(BOOL ok, NSString *message))completion;
- (void)autoConnectIfPossible;
- (void)disconnect;
- (void)disconnectForSolo;
- (void)signOut;
- (void)loadGhost:(NSDictionary *)entry completion:(void (^)(NSDictionary *))completion;
- (void)saveGhost:(NSDictionary *)ghost;
// The message of SHModels: {packet, cup, hello, hold}.
- (void)publish:(NSDictionary *)message;
// Also hands over, once, each room reply since the last call.
- (NSDictionary *)roomSnapshot;
- (void)leaderboard:(NSDictionary *)entry completion:(void (^)(NSArray *scores))completion;

@end
