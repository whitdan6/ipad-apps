#import "SHMultiplayer.h"
#import "SHWebSocket.h"
#import <Security/Security.h>
#import <QuartzCore/QuartzCore.h>

static NSString *const kBaseURL = @"https://christmascanvas.spleckt.com";
static NSString *const kPrefNameKey = @"sh_mp_player_name";
static NSString *const kPrefPassKey = @"sh_mp_site_password";
static NSString *const kPrefOptOutKey = @"sh_mp_auto_signin_disabled";
static NSString *const kKeychainService = @"com.whiting.starlighthill.mp";
static NSString *const kKeychainAccount = @"site_password";

@implementation SHRemotePeer
@end

static double sh_clamp_d(double v, double lo, double hi) { return v < lo ? lo : (v > hi ? hi : v); }

static double sh_round3(double v) { return round(v * 1000.0) / 1000.0; }

NSDictionary *SHBuildPlayerPacketDict(const SHPlayerState *p, NSString *peerId, NSString *playerName,
                                      int64_t tsMs) {
    const SHRideSpec *rs = sh_ride_spec(p->ride);
    const SHCostumeSpec *cs = sh_costume_spec(p->costume);
    NSString *safeName = (playerName.length > 0) ? playerName : @"iPad Rider";
    if (safeName.length > 32)
        safeName = [safeName substringToIndex:32];

    NSDictionary *transit;
    if (p->onLift) {
        double liftU = sh_clamp_d(p->liftProgress * (SH_LIFT_BASE_D - SH_LIFT_TOP_D), 0.0,
                                  SH_LIFT_BASE_D - SH_LIFT_TOP_D);
        transit = @{
            @"kind" : @"lift",
            @"chairIndex" : @(p->liftChairIndex % 24),
            @"liftU" : @(sh_round3(liftU)),
            @"progress" : @(sh_round3(sh_clamp_d(p->liftProgress, 0.0, 1.0))),
            @"seated" : @(1)
        };
    } else {
        transit = @{@"kind" : @"none"};
    }

    NSMutableDictionary *pkt = [@{
        @"id" : peerId ?: @"ipad-rider",
        @"name" : safeName,
        @"mountain" : @"resort",
        @"ride" : [NSString stringWithUTF8String:rs->id],
        @"outfit" : @(p->outfit >= 0 && p->outfit < SH_OUTFIT_COUNT ? p->outfit : 0),
        @"costume" : [NSString stringWithUTF8String:cs->id],
        @"x" : @(sh_round3(sh_clamp_d(p->x, -315.0, 315.0))),
        @"y" : @(sh_round3(sh_clamp_d(p->y, -1190.0, 490.0))),
        @"d" : @(sh_round3(sh_clamp_d(p->d, -25.0, 2690.0))),
        @"vx" : @(sh_round3(sh_clamp_d(p->vx, -155.0, 155.0))),
        @"vy" : @(sh_round3(sh_clamp_d(p->vy, -195.0, 195.0))),
        @"vd" : @(sh_round3(sh_clamp_d(-p->vz, -195.0, 195.0))),
        @"yaw" : @(sh_round3(sh_clamp_d(p->yaw, -95.0, 95.0))),
        @"pitch" : @(sh_round3(sh_clamp_d(p->pitch, -95.0, 95.0))),
        @"roll" : @(sh_round3(sh_clamp_d(p->roll, -95.0, 95.0))),
        @"speed" : @(sh_round3(sh_clamp_d(p->speed, 0.0, 118.0))),
        @"steer" : @(sh_round3(sh_clamp_d(p->steer, -1.0, 1.0))),
        @"air" : p->air ? @YES : @NO,
        @"tuck" : p->tuck ? @YES : @NO,
        @"tumble" : p->tumble ? @YES : @NO,
        @"trickSpin" : @(sh_round3(sh_clamp_d(p->trickSpin, -95.0, 95.0))),
        @"trickFlip" : @(sh_round3(sh_clamp_d(p->trickFlip, -95.0, 95.0))),
        @"transit" : transit,
        @"ts" : @(tsMs)
    } mutableCopy];

    if (p->activeTrickName != NULL) {
        pkt[@"trickName"] = [NSString stringWithUTF8String:p->activeTrickName];
    }
    return pkt;
}

BOOL SHUpdatePeerFromPacketDict(SHRemotePeer *peer, NSDictionary *dict, NSTimeInterval nowMono) {
    if (![dict isKindOfClass:[NSDictionary class]])
        return NO;
    NSString *pid = [dict[@"id"] isKindOfClass:[NSString class]] ? dict[@"id"] : nil;
    if (pid.length == 0)
        return NO;
    if ([dict[@"viewer"] boolValue])
        return NO;
    if (dict[@"lodge"] != nil)
        return NO; /* Hidden from hill while in lodge or menu */

    BOOL firstUpdate = (peer.lastSeenMonotonic <= 0.0);
    peer.peerId = pid;
    peer.name = [dict[@"name"] isKindOfClass:[NSString class]] ? dict[@"name"] : @"Rider";
    peer.mountain = [dict[@"mountain"] isKindOfClass:[NSString class]] ? dict[@"mountain"] : @"resort";

    NSString *rideStr = [dict[@"ride"] isKindOfClass:[NSString class]] ? dict[@"ride"] : @"toboggan";
    peer.ride = sh_ride_from_id(rideStr.UTF8String);
    NSString *costumeStr = [dict[@"costume"] isKindOfClass:[NSString class]] ? dict[@"costume"] : @"classic";
    peer.costume = sh_costume_from_id(costumeStr.UTF8String);
    peer.outfit = [dict[@"outfit"] intValue];

    peer.targetX = [dict[@"x"] doubleValue];
    peer.targetY = [dict[@"y"] doubleValue];
    peer.targetD = [dict[@"d"] doubleValue];
    peer.vx = [dict[@"vx"] doubleValue];
    peer.vy = [dict[@"vy"] doubleValue];
    peer.vd = [dict[@"vd"] doubleValue];
    peer.targetYaw = [dict[@"yaw"] doubleValue];
    peer.targetPitch = [dict[@"pitch"] doubleValue];
    peer.targetRoll = [dict[@"roll"] doubleValue];
    peer.air = [dict[@"air"] boolValue];
    peer.tuck = [dict[@"tuck"] boolValue];
    peer.tumble = [dict[@"tumble"] boolValue];
    peer.trickSpin = [dict[@"trickSpin"] doubleValue];
    peer.trickFlip = [dict[@"trickFlip"] doubleValue];
    NSDictionary *tr = [dict[@"transit"] isKindOfClass:[NSDictionary class]] ? dict[@"transit"] : nil;
    peer.onLift = [tr[@"kind"] isEqualToString:@"lift"];

    if (firstUpdate) {
        peer.renderX = peer.targetX;
        peer.renderY = peer.targetY;
        peer.renderD = peer.targetD;
        peer.renderYaw = peer.targetYaw;
        peer.renderPitch = peer.targetPitch;
        peer.renderRoll = peer.targetRoll;
    }
    peer.lastSeenMonotonic = nowMono;
    return YES;
}

// The Cup and Hollow Summit protocol, beside the first race's.
static NSArray *raceVersions(void) { return @[ @2 ]; }

@interface SHMultiplayer () <NSURLSessionDelegate, SHWebSocketDelegate>
@property(nonatomic, strong) NSArray *pinnedAnchors;
@property(nonatomic, strong) NSURLSession *session;
@property(nonatomic, strong) SHWebSocket *ws;
@property(nonatomic, copy) NSString *selfId;
@property(nonatomic, assign) SHMultiplayerStatus status;
@property(nonatomic, assign) NSTimeInterval lastSendTime;
@property(nonatomic, assign) NSTimeInterval lastHttpSyncTime;
@property(nonatomic, assign) NSTimeInterval lastPingTime;
@property(nonatomic, assign) NSTimeInterval wsRetryAfter;
@property(nonatomic, assign) NSTimeInterval wsBackoff;
@property(nonatomic, assign) BOOL httpSyncInFlight;
@property(nonatomic, assign) BOOL ticketInFlight;
@property(nonatomic, strong) NSMutableDictionary *packets;
@property(nonatomic, strong) NSMutableDictionary *seen;
@property(nonatomic, strong) NSMutableArray *replies;
@property(nonatomic, assign) BOOL helloDue;
@property(nonatomic, assign) NSTimeInterval heldSince;
@property(nonatomic, strong) NSNumber *clockOffset;
@property(nonatomic, assign) BOOL viewing, syncFailed;
@property(nonatomic, assign) NSUInteger generation;
@end

@implementation SHMultiplayer

+ (instancetype)sharedClient {
    static SHMultiplayer *shared = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[SHMultiplayer alloc] init];
    });
    return shared;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        _playerName = [ud stringForKey:kPrefNameKey] ?: @"iPad Rider";
        [ud removeObjectForKey:kPrefPassKey];
        _packets = [NSMutableDictionary dictionary];
        _seen = [NSMutableDictionary dictionary];
        _replies = [NSMutableArray array];
        _enabled = NO;
        _selfId = [self generatePeerId];
        _wsBackoff = 1.5;

        [self loadPinnedAnchors];

        NSURLSessionConfiguration *cfg = [NSURLSessionConfiguration ephemeralSessionConfiguration];
        cfg.timeoutIntervalForRequest = 12.0;
        cfg.HTTPCookieAcceptPolicy = NSHTTPCookieAcceptPolicyAlways;
        cfg.HTTPShouldSetCookies = YES;
        _session = [NSURLSession sessionWithConfiguration:cfg
                                                 delegate:self
                                            delegateQueue:[NSOperationQueue mainQueue]];
    }
    return self;
}

- (NSString *)generatePeerId {
    return [NSString stringWithFormat:@"ipad_%08x%04x", arc4random(), arc4random() & 0xFFFF];
}

- (void)loadPinnedAnchors {
    NSArray *names = @[ @"isrgrootx1", @"isrgrootx2", @"gtsr1", @"gtsr4" ];
    NSMutableArray *certs = [NSMutableArray array];
    for (NSString *name in names) {
        NSString *path = [[NSBundle mainBundle] pathForResource:name ofType:@"der"];
        if (!path)
            continue;
        NSData *der = [NSData dataWithContentsOfFile:path];
        if (!der)
            continue;
        SecCertificateRef cert = SecCertificateCreateWithData(NULL, (__bridge CFDataRef)der);
        if (cert) {
            [certs addObject:(__bridge_transfer id)cert];
        }
    }
    self.pinnedAnchors = certs;
}

- (void)saveName {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setObject:(self.playerName ?: @"iPad Rider") forKey:kPrefNameKey];
    [ud synchronize];
}

#pragma mark - Keychain Credential Storage

- (NSString *)savedPassword {
    NSDictionary *query = @{
        (__bridge id)kSecClass : (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService : kKeychainService,
        (__bridge id)kSecAttrAccount : kKeychainAccount,
        (__bridge id)kSecReturnData : @YES,
        (__bridge id)kSecMatchLimit : (__bridge id)kSecMatchLimitOne
    };
    CFTypeRef result = NULL;
    OSStatus status = SecItemCopyMatching((__bridge CFDictionaryRef)query, &result);
    if (status != errSecSuccess || !result)
        return nil;
    NSData *data = (__bridge_transfer NSData *)result;
    NSString *pw = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    return pw.length > 0 ? pw : nil;
}

- (void)savePasswordToKeychain:(NSString *)password {
    if (password.length == 0)
        return;
    NSData *data = [password dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *query = @{
        (__bridge id)kSecClass : (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService : kKeychainService,
        (__bridge id)kSecAttrAccount : kKeychainAccount
    };
    NSDictionary *attrs = @{
        (__bridge id)kSecValueData : data,
        (__bridge id)kSecAttrAccessible : (__bridge id)kSecAttrAccessibleAfterFirstUnlock
    };
    OSStatus status = SecItemUpdate((__bridge CFDictionaryRef)query, (__bridge CFDictionaryRef)attrs);
    if (status == errSecItemNotFound) {
        NSMutableDictionary *add = [query mutableCopy];
        [add addEntriesFromDictionary:attrs];
        SecItemAdd((__bridge CFDictionaryRef)add, NULL);
    }
}

- (void)clearSavedPassword {
    NSDictionary *query = @{
        (__bridge id)kSecClass : (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService : kKeychainService,
        (__bridge id)kSecAttrAccount : kKeychainAccount
    };
    SecItemDelete((__bridge CFDictionaryRef)query);
}

- (BOOL)hasSavedPassword {
    return [self savedPassword].length > 0;
}

- (BOOL)autoSignInDisabled {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kPrefOptOutKey];
}

- (void)setAutoSignInDisabled:(BOOL)disabled {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setBool:disabled forKey:kPrefOptOutKey];
    [ud synchronize];
}

- (void)autoConnectIfPossible {
    if (self.enabled || self.autoSignInDisabled)
        return;
    NSString *pw = [self savedPassword];
    if (pw.length == 0)
        return;
    [self connectWithPassword:pw playerName:self.playerName completion:nil];
}

- (NSString *)statusText {
    NSUInteger count = self.packets.count;
    switch (self.status) {
    case SHMultiplayerStatusOffline:
        return @"Solo · Offline";
    case SHMultiplayerStatusConnecting:
        return @"Connecting...";
    case SHMultiplayerStatusConnectedWS:
        return count > 0 ? [NSString stringWithFormat:@"Live · %lu+%@", (unsigned long)count, @" You"]
                         : @"Live · Room Open";
    case SHMultiplayerStatusConnectedHTTP:
        if (self.syncFailed)
            return @"Solo · Reconnecting";
        return count > 0 ? [NSString stringWithFormat:@"Sync · %lu+%@", (unsigned long)count, @" You"]
                         : @"Sync · Room Open";
    case SHMultiplayerStatusAuthError:
        return @"Sign In Needed";
    }
}

#pragma mark - TLS Trust (iOS 9.3.5 Bundled Roots)

- (void)URLSession:(NSURLSession *)session
    didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge
      completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential *))completionHandler {
    NSString *host = challenge.protectionSpace.host ?: @"";
    if ([challenge.protectionSpace.authenticationMethod
            isEqualToString:NSURLAuthenticationMethodServerTrust] &&
        ([host hasSuffix:@"spleckt.com"] || [host hasSuffix:@"workers.dev"] ||
         [host hasSuffix:@"ts.net"])) {
        SecTrustRef trust = challenge.protectionSpace.serverTrust;
        if (trust && self.pinnedAnchors.count > 0) {
            SecTrustSetAnchorCertificates(trust, (__bridge CFArrayRef)self.pinnedAnchors);
            SecTrustSetAnchorCertificatesOnly(trust, false);
#if TARGET_OS_IPHONE
            SecTrustResultType result = kSecTrustResultInvalid;
            OSStatus status = SecTrustEvaluate(trust, &result);
            if (status == errSecSuccess &&
                (result == kSecTrustResultUnspecified || result == kSecTrustResultProceed)) {
#else
            if (SecTrustEvaluateWithError(trust, NULL)) {
#endif
                completionHandler(NSURLSessionAuthChallengeUseCredential,
                                  [NSURLCredential credentialForTrust:trust]);
                return;
            }
        }
    }
    completionHandler(NSURLSessionAuthChallengePerformDefaultHandling, nil);
}

#pragma mark - Auth & WebSocket Ticket

- (void)connectWithPassword:(NSString *)password
                 playerName:(NSString *)name
                 completion:(void (^)(BOOL ok, NSString *message))completion {
    [self disconnect];
    NSUInteger generation = self.generation;
    if (name.length > 0)
        self.playerName = name;
    self.enabled = YES;
    [self saveName];

    [self.ws close];
    self.ws = nil;
    self.status = SHMultiplayerStatusConnecting;

    NSString *effectivePass = (password.length > 0) ? password : ([self savedPassword] ?: @"");
    NSURL *loginURL = [NSURL URLWithString:[kBaseURL stringByAppendingString:@"/api/auth/login"]];
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:loginURL];
    req.HTTPMethod = @"POST";
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    NSDictionary *body = @{@"password" : effectivePass};
    req.HTTPBody = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];

    __weak typeof(self) weakSelf = self;
    [[self.session dataTaskWithRequest:req
                     completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                         __strong typeof(weakSelf) self = weakSelf;
                         if (!self || !self.enabled || self.generation != generation)
                             return;
                         NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
                         if (error || http.statusCode != 200) {
                             self.status = SHMultiplayerStatusAuthError;
                             NSString *msg =
                                 error ? error.localizedDescription : @"Incorrect family password";
                             if (completion)
                                 completion(NO, msg);
                             return;
                         }
                         if (effectivePass.length > 0)
                             [self savePasswordToKeychain:effectivePass];
                         [self setAutoSignInDisabled:NO];
                         [self requestWsTicketWithCompletion:completion];
                     }] resume];
}

- (void)requestWsTicketWithCompletion:(void (^)(BOOL ok, NSString *message))completion {
    if (self.ticketInFlight)
        return;
    BOOL viewer = self.viewing;
    self.ticketInFlight = YES;
    NSUInteger generation = self.generation;

    NSString *urlStr = [NSString stringWithFormat:@"%@/api/sled/multiplayer?ticket=1&id=%@%@", kBaseURL,
                                                  self.selfId, self.viewing ? @"&viewer=1" : @""];
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:urlStr]];
    req.HTTPMethod = @"GET";

    __weak typeof(self) weakSelf = self;
    [[self.session
        dataTaskWithRequest:req
          completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
              __strong typeof(weakSelf) self = weakSelf;
              if (!self || !self.enabled || self.generation != generation)
                  return;
              self.ticketInFlight = NO;
              if (viewer != self.viewing) {
                  self.wsRetryAfter = 0;
                  return;
              }
              NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
              if (error || http.statusCode != 200 || data.length == 0) {
                  if (http.statusCode == 401 || http.statusCode == 403) {
                      self.status = SHMultiplayerStatusAuthError;
                      if (completion)
                          completion(NO, @"Session expired — sign in again");
                  } else {
                      /* Fall back to HTTP sync */
                      self.status = SHMultiplayerStatusConnectedHTTP;
                      if (completion)
                          completion(YES, @"Connected via HTTP sync");
                  }
                  return;
              }
              NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
              if (![json isKindOfClass:NSDictionary.class])
                  json = nil;
              NSString *wsUrl = [json[@"wsUrl"] isKindOfClass:[NSString class]] ? json[@"wsUrl"] : nil;
              NSString *ticket = [json[@"ticket"] isKindOfClass:[NSString class]] ? json[@"ticket"] : nil;
              if (wsUrl.length > 0 && ticket.length > 0) {
                  self.status = SHMultiplayerStatusConnectedHTTP;
                  [self openWebSocketWithBaseURL:wsUrl ticket:ticket];
                  if (completion)
                      completion(YES, @"Connecting to live Cloudflare room...");
              } else {
                  self.status = SHMultiplayerStatusConnectedHTTP;
                  if (completion)
                      completion(YES, @"Connected via HTTP sync");
              }
          }] resume];
}

- (void)openWebSocketWithBaseURL:(NSString *)wsUrl ticket:(NSString *)ticket {
    [self.ws close];
    NSString *sep = [wsUrl containsString:@"?"] ? @"&" : @"?";
    NSCharacterSet *allowed = [NSCharacterSet URLQueryAllowedCharacterSet];
    NSString *enc = [ticket stringByAddingPercentEncodingWithAllowedCharacters:allowed];
    NSURL *full = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@ticket=%@", wsUrl, sep, enc]];
    if (![full.scheme.lowercaseString isEqualToString:@"wss"]) {
        self.status = SHMultiplayerStatusConnectedHTTP;
        return;
    }

    self.ws = [[SHWebSocket alloc] initWithURL:full pinnedAnchors:self.pinnedAnchors];
    self.ws.delegate = self;
    [self.ws connect];
}

// The room hears a Cup rider's farewell, so their seat closes at once.
- (void)sayGoodbye {
    NSDictionary *cup = self.farewell ? self.farewell() : nil;
    NSMutableDictionary *leave = [@{@"type" : @"leave"} mutableCopy];
    if (cup)
        leave[@"cup"] = cup;
    if (self.ws.isOpen) {
        [self sendMessage:leave];
        return;
    }
    if (self.status != SHMultiplayerStatusConnectedHTTP)
        return;
    [leave removeObjectForKey:@"type"];
    leave[@"action"] = @"leave";
    leave[@"id"] = self.selfId;
    leave[@"raceVersions"] = raceVersions();
    NSMutableURLRequest *req = [NSMutableURLRequest
        requestWithURL:[NSURL URLWithString:[kBaseURL stringByAppendingString:@"/api/sled/multiplayer"]]];
    req.HTTPMethod = @"POST";
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    req.HTTPBody = [NSJSONSerialization dataWithJSONObject:leave options:0 error:nil];
    [[self.session dataTaskWithRequest:req] resume];
}
- (void)disconnect {
    if (self.enabled) {
        [self sayGoodbye];
        // The room remembers a rider who left, so the next visit is a new one.
        self.selfId = [self generatePeerId];
    }
    self.enabled = NO;
    self.generation++;
    self.ticketInFlight = self.httpSyncInFlight = self.syncFailed = NO;
    [self.packets removeAllObjects];
    [self.seen removeAllObjects];
    [self.replies removeAllObjects];
    self.helloDue = NO;
    self.heldSince = 0;
    self.clockOffset = nil;
    [self saveName];
    [self.ws close];
    self.ws = nil;
    self.status = SHMultiplayerStatusOffline;
}

- (void)disconnectForSolo {
    [self setAutoSignInDisabled:YES];
    [self disconnect];
}

- (void)signOut {
    [self clearSavedPassword];
    [self setAutoSignInDisabled:YES];
    [self disconnect];
}

#pragma mark - Periodic State Push & HTTP Fallback

- (void)sendMessage:(NSDictionary *)message {
    NSData *json = [NSJSONSerialization dataWithJSONObject:message options:0 error:nil];
    if (json)
        [self.ws sendText:[[NSString alloc] initWithData:json encoding:NSUTF8StringEncoding]];
}
- (void)publish:(NSDictionary *)message {
    NSDictionary *localState = message[@"packet"], *cup = message[@"cup"];
    if (!localState || !self.enabled || self.status == SHMultiplayerStatusAuthError ||
        self.status == SHMultiplayerStatusOffline || self.status == SHMultiplayerStatusConnecting)
        return;
    BOOL viewing = [localState[@"viewer"] boolValue];
    if (viewing != self.viewing) {
        self.viewing = viewing;
        [self.ws close];
        self.ws = nil;
        self.wsRetryAfter = 0;
    }
    NSTimeInterval now = CACurrentMediaTime();
    int64_t tsMs = (int64_t)([[NSDate date] timeIntervalSince1970] * 1000.0);

    NSMutableDictionary *pkt = [localState mutableCopy];
    pkt[@"id"] = self.selfId;
    pkt[@"ts"] = @(tsMs);
    // A room without the Cup protocol never sees one of its packets. Ask a new
    // connection from time to time, since the room may have been updated.
    BOOL hold = [message[@"hold"] boolValue];
    if (!hold)
        self.heldSince = 0;
    else if (!self.heldSince)
        self.heldSince = now;
    else if (self.ws.isOpen && now - self.heldSince > 10) {
        self.heldSince = 0;
        [self.ws close];
        self.ws = nil;
        self.status = SHMultiplayerStatusConnectedHTTP;
        self.wsRetryAfter = now;
        return;
    }
    if (self.ws.isOpen) {
        if (self.helloDue || [message[@"hello"] boolValue]) {
            self.helloDue = NO;
            [self sendMessage:@{@"type" : @"hello", @"raceVersions" : raceVersions()}];
        }
        if (!hold && now - self.lastSendTime >= 0.055) { /* ~16.7 Hz smooth updates */
            self.lastSendTime = now;
            NSMutableDictionary *state = [@{@"type" : @"state", @"packet" : pkt} mutableCopy];
            if (cup)
                state[@"cup"] = cup;
            [self sendMessage:state];
        }
        if (now - self.lastPingTime >= 5.0) {
            self.lastPingTime = now;
            NSString *ping = [NSString stringWithFormat:@"{\"type\":\"ping\",\"clientTime\":%lld}", tsMs];
            [self.ws sendText:ping];
        }
    } else {
        /* Try reconnecting WebSocket after backoff */
        if (!self.ws && !self.ticketInFlight && now >= self.wsRetryAfter) {
            self.wsRetryAfter = now + self.wsBackoff;
            self.wsBackoff = MIN(15.0, self.wsBackoff * 1.8);
            [self requestWsTicketWithCompletion:nil];
        }
        /* Automatic HTTP /api/sled/multiplayer sync fallback (~4 Hz) */
        if (!hold && !self.httpSyncInFlight && now - self.lastHttpSyncTime >= 0.25) {
            [self sendHttpPacket:pkt cup:cup];
        }
    }
}

- (void)sendHttpPacket:(NSDictionary *)pkt cup:(NSDictionary *)cup {
    self.httpSyncInFlight = YES;
    self.lastHttpSyncTime = CACurrentMediaTime();

    NSUInteger generation = self.generation;
    NSMutableDictionary *body = [@{
        @"action" : @"sync",
        @"packet" : pkt,
        @"signals" : @[],
        @"raceVersions" : raceVersions()
    } mutableCopy];
    if (cup)
        body[@"cup"] = cup;

    NSURL *url = [NSURL URLWithString:[kBaseURL stringByAppendingString:@"/api/sled/multiplayer"]];
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:url];
    req.HTTPMethod = @"POST";
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    req.HTTPBody = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];

    __weak typeof(self) weakSelf = self;
    [[self.session
        dataTaskWithRequest:req
          completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
              __strong typeof(weakSelf) self = weakSelf;
              if (!self || !self.enabled || self.generation != generation)
                  return;
              self.httpSyncInFlight = NO;
              NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
              if (self.ws.isOpen)
                  return;
              if (http.statusCode == 401 || http.statusCode == 403) {
                  self.status = SHMultiplayerStatusAuthError;
                  return;
              }
              if (error || http.statusCode != 200 || data.length == 0) {
                  self.syncFailed = YES;
                  return;
              }
              self.syncFailed = NO;

              if (!self.ws.isOpen)
                  self.status = SHMultiplayerStatusConnectedHTTP;
              NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
              if (![json isKindOfClass:NSDictionary.class] || self.ws.isOpen)
                  return;
              if (![json[@"selfId"] isEqual:self.selfId])
                  return;
              [self observeReply:json];
              [self queueReply:json];
              [self ingestPeers:json];
          }] resume];
}

- (void)ingestPeerPacket:(NSDictionary *)packet nowMono:(NSTimeInterval)nowMono {
    if (![packet isKindOfClass:[NSDictionary class]])
        return;
    NSString *pid = [packet[@"id"] isKindOfClass:[NSString class]] ? packet[@"id"] : nil;
    if (pid.length == 0 || [pid isEqualToString:self.selfId])
        return;
    // Keep the complete wire payload. RiderBuffer validates it before use,
    // including nested race, transit, rope and lodge fields.
    if (![packet[@"ts"] isKindOfClass:NSNumber.class])
        return;
    if (self.packets[pid] && [self.packets[pid][@"ts"] doubleValue] >= [packet[@"ts"] doubleValue])
        return;
    self.packets[pid] = packet;
    self.seen[pid] = @(nowMono);
}
- (void)ingestPeers:(NSDictionary *)msg {
    NSArray *peers = [msg[@"peers"] isKindOfClass:[NSArray class]] ? msg[@"peers"] : nil;
    NSTimeInterval nowMono = CACurrentMediaTime();
    for (NSDictionary *snap in peers) {
        if (![snap isKindOfClass:NSDictionary.class])
            continue;
        double age = 0;
        if ([snap[@"seen"] isKindOfClass:NSNumber.class] &&
            [msg[@"serverTime"] isKindOfClass:NSNumber.class])
            age = MAX(0, ([msg[@"serverTime"] doubleValue] - [snap[@"seen"] doubleValue]) / 1000.);
        if (age < 12)
            [self ingestPeerPacket:snap[@"packet"] nowMono:nowMono - age];
    }
}
// The engine's own CupSession reads what the room says about a race, in order.
- (void)queueReply:(NSDictionary *)msg {
    NSMutableDictionary *reply = [msg mutableCopy];
    [reply removeObjectsForKeys:@[ @"peers", @"signals" ]];
    // The queue fills only while the app is paused. The room sends the whole
    // race again when a reply is missing.
    if (self.replies.count >= 64) {
        [self.replies removeObjectAtIndex:0];
        self.helloDue = YES;
    }
    [self.replies addObject:reply];
}
- (void)observeReply:(NSDictionary *)msg {
    NSNumber *server = msg[@"serverTime"];
    if ([server isKindOfClass:NSNumber.class]) {
        double now = NSDate.date.timeIntervalSince1970 * 1000;
        double offset = server.doubleValue - now;
        if ([msg[@"clientTime"] isKindOfClass:NSNumber.class])
            offset += (now - [msg[@"clientTime"] doubleValue]) * .5;
        if (!self.clockOffset || msg[@"clientTime"] || !self.ws.isOpen)
            self.clockOffset = @(offset);
    }
}
- (NSDictionary *)roomSnapshot {
    NSTimeInterval now = CACurrentMediaTime();
    for (NSString *key in self.seen.allKeys)
        if (now - [self.seen[key] doubleValue] > 12) {
            [self.seen removeObjectForKey:key];
            [self.packets removeObjectForKey:key];
        }
    BOOL live = self.status == SHMultiplayerStatusConnectedWS ||
                (self.status == SHMultiplayerStatusConnectedHTTP && !self.syncFailed);
    NSArray *replies = [self.replies copy];
    [self.replies removeAllObjects];
    return @{
        @"id" : self.selfId,
        @"live" : @(live),
        @"peers" : self.packets.allValues,
        @"replies" : replies,
        @"offset" : self.clockOffset ?: @0
    };
}
// Score and ghost requests share the authenticated, in-memory session.
- (void)request:(NSString *)endpoint body:(NSDictionary *)entry completion:(void (^)(id))completion {
    if (!self.enabled || self.status == SHMultiplayerStatusAuthError) {
        completion(nil);
        return;
    }
    NSUInteger generation = self.generation;
    NSURL *url = [NSURL URLWithString:[kBaseURL stringByAppendingString:endpoint]];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    request.cachePolicy = NSURLRequestReloadIgnoringLocalCacheData;
    if (entry) {
        request.HTTPMethod = @"POST";
        [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
        request.HTTPBody = [NSJSONSerialization dataWithJSONObject:entry options:0 error:nil];
    }
    [[self.session dataTaskWithRequest:request
                     completionHandler:^(NSData *data, NSURLResponse *reply, NSError *err) {
                         if (self.generation != generation)
                             return;
                         id json = data.length && !err && [(NSHTTPURLResponse *)reply statusCode] == 200
                                       ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil]
                                       : nil;
                         completion(json);
                     }] resume];
}
- (void)leaderboard:(NSDictionary *)entry completion:(void (^)(NSArray *))completion {
    [self request:@"/api/sled/leaderboard"
              body:entry
        completion:^(id json) {
            completion([json isKindOfClass:NSArray.class] ? json : nil);
        }];
}
- (void)loadGhost:(NSDictionary *)entry completion:(void (^)(NSDictionary *))completion {
    NSString *endpoint =
        [NSString stringWithFormat:@"/api/sled/ghost?ride=%@&start=%@", entry[@"ride"], entry[@"run"]];
    [self request:endpoint
              body:nil
        completion:^(id json) {
            if ([json isKindOfClass:NSDictionary.class] && [json[@"ride"] isEqual:entry[@"ride"]] &&
                [json[@"name"] isKindOfClass:NSString.class] && [json[@"path"] isKindOfClass:NSArray.class])
                completion(json);
        }];
}
- (void)saveGhost:(NSDictionary *)ghost {
    [self request:@"/api/sled/ghost"
              body:ghost
        completion:^(id json){
        }];
}

#pragma mark - SHWebSocketDelegate

- (void)webSocketDidOpen:(SHWebSocket *)ws {
    if (ws != self.ws)
        return;
    self.status = SHMultiplayerStatusConnectedWS;
    self.wsBackoff = 1.5;
    self.lastSendTime = 0;
    self.helloDue = YES;
}

- (void)webSocket:(SHWebSocket *)ws didReceiveText:(NSString *)text {
    if (ws != self.ws)
        return;
    NSData *data = [text dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *msg = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    if (![msg isKindOfClass:[NSDictionary class]])
        return;

    [self observeReply:msg];
    NSString *type = msg[@"type"];
    if (![type isKindOfClass:NSString.class])
        return;
    if ([type isEqualToString:@"welcome"] || [type isEqualToString:@"race"]) {
        [self queueReply:msg];
        [self ingestPeers:msg];
    } else if ([type isEqualToString:@"peer"]) {
        NSDictionary *p = [msg[@"packet"] isKindOfClass:[NSDictionary class]] ? msg[@"packet"] : nil;
        [self ingestPeerPacket:p nowMono:CACurrentMediaTime()];
    } else if ([type isEqualToString:@"leave"]) {
        NSString *pid = [msg[@"id"] isKindOfClass:[NSString class]] ? msg[@"id"] : nil;
        if (pid) {
            [self.packets removeObjectForKey:pid];
            [self.seen removeObjectForKey:pid];
        }
    }
}

- (void)webSocket:(SHWebSocket *)ws didCloseWithCode:(NSInteger)code reason:(NSString *)reason {
    if (ws != self.ws)
        return;
    self.ws = nil;
    if (self.enabled) {
        self.status = SHMultiplayerStatusConnectedHTTP;
        self.wsRetryAfter = CACurrentMediaTime() + self.wsBackoff;
    }
}

- (void)webSocket:(SHWebSocket *)ws didFailWithError:(NSError *)error {
    if (ws != self.ws)
        return;
    self.ws = nil;
    if (self.enabled) {
        self.status = SHMultiplayerStatusConnectedHTTP;
        self.wsRetryAfter = CACurrentMediaTime() + self.wsBackoff;
    }
}

@end
