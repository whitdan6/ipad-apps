#import "LichessClient.h"
#import <Security/Security.h>

static NSString * const kTokenKey            = @"kc_lichess_token";
static NSString * const kUsernameKey         = @"kc_lichess_username";
static NSString * const kAllowInternetKey    = @"kc_allow_internet";
static NSString * const kAllowFriendsKey     = @"kc_allow_friends";

@interface LichessClient () <NSURLSessionDataDelegate, NSURLSessionDelegate>
@property (nonatomic, strong) NSURLSession *restSession;
@property (nonatomic, strong) NSURLSession *streamSession;
@property (nonatomic, strong) NSURLSessionDataTask *eventStreamTask;
@property (nonatomic, strong) NSMutableData *eventBuffer;
@property (nonatomic, copy) void (^eventHandler)(NSDictionary *event);

@property (nonatomic, strong) NSURLSessionDataTask *gameStreamTask;
@property (nonatomic, strong) NSMutableData *gameBuffer;
@property (nonatomic, copy) void (^gameEventHandler)(NSDictionary *event);
@property (nonatomic, copy) void (^gameErrorHandler)(NSError *error);

@property (nonatomic, strong) NSArray *pinnedAnchors;
@end

@implementation LichessClient

+ (instancetype)sharedClient {
    static LichessClient *client = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        client = [[LichessClient alloc] init];
    });
    return client;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        _apiToken = [ud stringForKey:kTokenKey] ?: @"";
        _signedInUsername = [ud stringForKey:kUsernameKey] ?: @"";
        if ([ud objectForKey:kAllowInternetKey] == nil) [ud setBool:YES forKey:kAllowInternetKey];
        if ([ud objectForKey:kAllowFriendsKey] == nil) [ud setBool:YES forKey:kAllowFriendsKey];
        _allowInternetPlay = [ud boolForKey:kAllowInternetKey];
        _allowFriendChallenges = [ud boolForKey:kAllowFriendsKey];

        [self loadISRGAnchor];

        NSURLSessionConfiguration *restCfg = [NSURLSessionConfiguration defaultSessionConfiguration];
        restCfg.timeoutIntervalForRequest = 20.0;
        _restSession = [NSURLSession sessionWithConfiguration:restCfg delegate:self delegateQueue:[NSOperationQueue mainQueue]];

        NSURLSessionConfiguration *streamCfg = [NSURLSessionConfiguration defaultSessionConfiguration];
        streamCfg.timeoutIntervalForRequest = 3600.0;
        streamCfg.timeoutIntervalForResource = 3600.0;
        _streamSession = [NSURLSession sessionWithConfiguration:streamCfg delegate:self delegateQueue:[NSOperationQueue mainQueue]];
    }
    return self;
}

- (void)loadISRGAnchor {
    NSString *path = [[NSBundle mainBundle] pathForResource:@"isrgrootx1" ofType:@"der"];
    if (path) {
        NSData *der = [NSData dataWithContentsOfFile:path];
        if (der) {
            SecCertificateRef cert = SecCertificateCreateWithData(NULL, (__bridge CFDataRef)der);
            if (cert) {
                self.pinnedAnchors = @[(__bridge_transfer id)cert];
            }
        }
    }
}

- (BOOL)isSignedIn {
    return (self.apiToken.length > 0 && self.signedInUsername.length > 0);
}

- (void)saveSettings {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setObject:(self.apiToken ?: @"") forKey:kTokenKey];
    [ud setObject:(self.signedInUsername ?: @"") forKey:kUsernameKey];
    [ud setBool:self.allowInternetPlay forKey:kAllowInternetKey];
    [ud setBool:self.allowFriendChallenges forKey:kAllowFriendsKey];
    [ud synchronize];
}

#pragma mark - TLS Trust (ISRG Root X1 for iOS 9.3.5)

- (void)URLSession:(NSURLSession *)session
didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge
 completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential *))completionHandler {
    if ([challenge.protectionSpace.authenticationMethod isEqualToString:NSURLAuthenticationMethodServerTrust] &&
        [challenge.protectionSpace.host hasSuffix:@"lichess.org"]) {
        SecTrustRef trust = challenge.protectionSpace.serverTrust;
        if (trust && self.pinnedAnchors.count > 0) {
            SecTrustSetAnchorCertificates(trust, (__bridge CFArrayRef)self.pinnedAnchors);
            SecTrustSetAnchorCertificatesOnly(trust, false);
            SecTrustResultType result = kSecTrustResultInvalid;
            OSStatus status = SecTrustEvaluate(trust, &result);
            if (status == errSecSuccess && (result == kSecTrustResultUnspecified || result == kSecTrustResultProceed)) {
                completionHandler(NSURLSessionAuthChallengeUseCredential, [NSURLCredential credentialForTrust:trust]);
                return;
            }
        }
    }
    completionHandler(NSURLSessionAuthChallengePerformDefaultHandling, nil);
}

#pragma mark - HTTP Helpers

- (NSMutableURLRequest *)requestWithPath:(NSString *)path method:(NSString *)method {
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"https://lichess.org%@", path]];
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:url];
    req.HTTPMethod = method;
    if (self.apiToken.length > 0) {
        [req setValue:[NSString stringWithFormat:@"Bearer %@", self.apiToken] forHTTPHeaderField:@"Authorization"];
    }
    [req setValue:@"KidChess-iPad/1.0" forHTTPHeaderField:@"User-Agent"];
    return req;
}

- (void)jsonRequest:(NSMutableURLRequest *)req completion:(void (^)(id json, NSError *error))completion {
    NSURLSessionDataTask *task = [self.restSession dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (error) {
            if (completion) completion(nil, error);
            return;
        }
        NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
        id obj = data.length > 0 ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
        if (http.statusCode >= 400) {
            NSString *msg = @"Lichess request failed";
            if ([obj isKindOfClass:[NSDictionary class]] && obj[@"error"]) {
                msg = [NSString stringWithFormat:@"%@", obj[@"error"]];
            } else if (data.length > 0) {
                msg = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] ?: msg;
            }
            NSError *err = [NSError errorWithDomain:@"LichessClient" code:http.statusCode userInfo:@{NSLocalizedDescriptionKey: msg}];
            if (completion) completion(nil, err);
            return;
        }
        if (completion) completion(obj, nil);
    }];
    [task resume];
}

- (NSData *)formBody:(NSDictionary *)params {
    NSMutableArray *parts = [NSMutableArray array];
    for (NSString *k in params) {
        NSString *v = [NSString stringWithFormat:@"%@", params[k]];
        NSString *ek = [k stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
        NSString *ev = [v stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
        [parts addObject:[NSString stringWithFormat:@"%@=%@", ek, ev]];
    }
    return [[parts componentsJoinedByString:@"&"] dataUsingEncoding:NSUTF8StringEncoding];
}

#pragma mark - Account

- (void)fetchAccountWithCompletion:(void (^)(NSDictionary *, NSError *))completion {
    NSMutableURLRequest *req = [self requestWithPath:@"/api/account" method:@"GET"];
    [self jsonRequest:req completion:^(id json, NSError *error) {
        if ([json isKindOfClass:[NSDictionary class]]) {
            if (completion) completion(json, nil);
        } else {
            if (completion) completion(nil, error);
        }
    }];
}

#pragma mark - Puzzles

- (void)fetchDailyPuzzleWithCompletion:(void (^)(NSDictionary *, NSError *))completion {
    NSMutableURLRequest *req = [self requestWithPath:@"/api/puzzle/daily" method:@"GET"];
    [self jsonRequest:req completion:^(id json, NSError *error) {
        if (completion) completion([json isKindOfClass:[NSDictionary class]] ? json : nil, error);
    }];
}

- (void)fetchNextPuzzleWithDifficulty:(NSString *)difficulty angle:(NSString *)angle completion:(void (^)(NSDictionary *, NSError *))completion {
    NSMutableArray *q = [NSMutableArray array];
    if (difficulty.length > 0) [q addObject:[NSString stringWithFormat:@"difficulty=%@", difficulty]];
    if (angle.length > 0 && ![angle isEqualToString:@"all"]) [q addObject:[NSString stringWithFormat:@"angle=%@", angle]];
    NSString *path = q.count > 0 ? [NSString stringWithFormat:@"/api/puzzle/next?%@", [q componentsJoinedByString:@"&"]] : @"/api/puzzle/next";
    NSMutableURLRequest *req = [self requestWithPath:path method:@"GET"];
    [self jsonRequest:req completion:^(id json, NSError *error) {
        if (completion) completion([json isKindOfClass:[NSDictionary class]] ? json : nil, error);
    }];
}

- (void)submitPuzzleResult:(NSString *)puzzleId win:(BOOL)win completion:(void (^)(NSError *))completion {
    if (![self isSignedIn] || puzzleId.length == 0) {
        if (completion) completion(nil);
        return;
    }
    NSString *path = [NSString stringWithFormat:@"/api/puzzle/%@/round", puzzleId];
    NSMutableURLRequest *req = [self requestWithPath:path method:@"POST"];
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    req.HTTPBody = [NSJSONSerialization dataWithJSONObject:@{@"win": @(win)} options:0 error:nil];
    [self jsonRequest:req completion:^(id json, NSError *error) {
        if (completion) completion(error);
    }];
}

#pragma mark - Challenges & Seek

- (void)challengeAIWithLevel:(NSInteger)level
                  clockLimit:(NSInteger)clockLimitSec
              clockIncrement:(NSInteger)incSec
                       color:(NSString *)color
                  completion:(void (^)(NSDictionary *, NSError *))completion {
    NSMutableURLRequest *req = [self requestWithPath:@"/api/challenge/ai" method:@"POST"];
    [req setValue:@"application/x-www-form-urlencoded" forHTTPHeaderField:@"Content-Type"];
    NSMutableDictionary *params = [@{@"level": @(level), @"color": color ?: @"random"} mutableCopy];
    if (clockLimitSec > 0) {
        params[@"clock.limit"] = @(clockLimitSec);
        params[@"clock.increment"] = @(incSec);
    }
    req.HTTPBody = [self formBody:params];
    [self jsonRequest:req completion:^(id json, NSError *error) {
        if (completion) completion([json isKindOfClass:[NSDictionary class]] ? json : nil, error);
    }];
}

- (void)challengeUsername:(NSString *)username
               clockLimit:(NSInteger)clockLimitSec
           clockIncrement:(NSInteger)incSec
                    rated:(BOOL)rated
                    color:(NSString *)color
               completion:(void (^)(NSDictionary *, NSError *))completion {
    NSString *clean = [username stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSString *path = [NSString stringWithFormat:@"/api/challenge/%@", [clean stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLPathAllowedCharacterSet]]];
    NSMutableURLRequest *req = [self requestWithPath:path method:@"POST"];
    [req setValue:@"application/x-www-form-urlencoded" forHTTPHeaderField:@"Content-Type"];
    NSMutableDictionary *params = [@{
        @"rated": rated ? @"true" : @"false",
        @"color": color ?: @"random"
    } mutableCopy];
    if (clockLimitSec > 0) {
        params[@"clock.limit"] = @(clockLimitSec);
        params[@"clock.increment"] = @(incSec);
    }
    req.HTTPBody = [self formBody:params];
    [self jsonRequest:req completion:^(id json, NSError *error) {
        if (completion) completion([json isKindOfClass:[NSDictionary class]] ? json : nil, error);
    }];
}

- (void)acceptChallenge:(NSString *)challengeId completion:(void (^)(NSError *))completion {
    NSString *path = [NSString stringWithFormat:@"/api/challenge/%@/accept", challengeId];
    [self jsonRequest:[self requestWithPath:path method:@"POST"] completion:^(id json, NSError *error) {
        if (completion) completion(error);
    }];
}

- (void)declineChallenge:(NSString *)challengeId completion:(void (^)(NSError *))completion {
    NSString *path = [NSString stringWithFormat:@"/api/challenge/%@/decline", challengeId];
    [self jsonRequest:[self requestWithPath:path method:@"POST"] completion:^(id json, NSError *error) {
        if (completion) completion(error);
    }];
}

- (NSURLSessionDataTask *)seekOnlineGameMinutes:(NSInteger)minutes
                                      increment:(NSInteger)increment
                                          rated:(BOOL)rated
                                     completion:(void (^)(NSError *))completion {
    NSMutableURLRequest *req = [self requestWithPath:@"/api/board/seek" method:@"POST"];
    [req setValue:@"application/x-www-form-urlencoded" forHTTPHeaderField:@"Content-Type"];
    req.timeoutInterval = 120.0;
    req.HTTPBody = [self formBody:@{
        @"time": @(minutes),
        @"increment": @(increment),
        @"rated": rated ? @"true" : @"false",
        @"color": @"random"
    }];
    NSURLSessionDataTask *task = [self.restSession dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (error) {
            if (error.code != NSURLErrorCancelled && completion) completion(error);
            return;
        }
        NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
        if (http.statusCode >= 400) {
            NSString *msg = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] ?: @"Seek failed";
            if (completion) completion([NSError errorWithDomain:@"LichessClient" code:http.statusCode userInfo:@{NSLocalizedDescriptionKey: msg}]);
            return;
        }
        if (completion) completion(nil);
    }];
    [task resume];
    return task;
}

#pragma mark - NDJSON Streams

- (void)startEventStreamWithEventHandler:(void (^)(NSDictionary *))handler {
    [self stopEventStream];
    if (![self isSignedIn]) return;
    self.eventHandler = handler;
    self.eventBuffer = [NSMutableData data];
    NSMutableURLRequest *req = [self requestWithPath:@"/api/stream/event" method:@"GET"];
    self.eventStreamTask = [self.streamSession dataTaskWithRequest:req];
    [self.eventStreamTask resume];
}

- (void)stopEventStream {
    [self.eventStreamTask cancel];
    self.eventStreamTask = nil;
    self.eventHandler = nil;
    self.eventBuffer = nil;
}

- (void)startGameStream:(NSString *)gameId eventHandler:(void (^)(NSDictionary *))handler errorHandler:(void (^)(NSError *))errHandler {
    [self stopGameStream];
    self.gameEventHandler = handler;
    self.gameErrorHandler = errHandler;
    self.gameBuffer = [NSMutableData data];
    NSString *path = [NSString stringWithFormat:@"/api/board/game/stream/%@", gameId];
    NSMutableURLRequest *req = [self requestWithPath:path method:@"GET"];
    self.gameStreamTask = [self.streamSession dataTaskWithRequest:req];
    [self.gameStreamTask resume];
}

- (void)stopGameStream {
    [self.gameStreamTask cancel];
    self.gameStreamTask = nil;
    self.gameEventHandler = nil;
    self.gameErrorHandler = nil;
    self.gameBuffer = nil;
}

- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)dataTask didReceiveData:(NSData *)data {
    NSMutableData *buf = nil;
    void (^handler)(NSDictionary *) = nil;
    if (dataTask == self.eventStreamTask) {
        buf = self.eventBuffer;
        handler = self.eventHandler;
    } else if (dataTask == self.gameStreamTask) {
        buf = self.gameBuffer;
        handler = self.gameEventHandler;
    } else {
        return;
    }

    [buf appendData:data];
    while (YES) {
        NSRange nl = [buf rangeOfData:[@"\n" dataUsingEncoding:NSUTF8StringEncoding] options:0 range:NSMakeRange(0, buf.length)];
        if (nl.location == NSNotFound) break;
        NSData *lineData = [buf subdataWithRange:NSMakeRange(0, nl.location)];
        [buf replaceBytesInRange:NSMakeRange(0, nl.location + 1) withBytes:NULL length:0];
        if (lineData.length == 0) continue;
        id obj = [NSJSONSerialization JSONObjectWithData:lineData options:0 error:nil];
        if ([obj isKindOfClass:[NSDictionary class]]) {
            // Strictly ignore any chatLine events for kid safety!
            NSString *type = obj[@"type"];
            if ([type isEqualToString:@"chatLine"]) continue;
            if (handler) handler(obj);
        }
    }
}

- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error {
    if (task == self.gameStreamTask && error && error.code != NSURLErrorCancelled) {
        if (self.gameErrorHandler) self.gameErrorHandler(error);
    }
}

#pragma mark - Moves & Actions

- (void)sendMove:(NSString *)uci forGame:(NSString *)gameId completion:(void (^)(NSError *))completion {
    NSString *path = [NSString stringWithFormat:@"/api/board/game/%@/move/%@", gameId, uci];
    [self jsonRequest:[self requestWithPath:path method:@"POST"] completion:^(id json, NSError *error) {
        if (completion) completion(error);
    }];
}

- (void)resignGame:(NSString *)gameId completion:(void (^)(NSError *))completion {
    NSString *path = [NSString stringWithFormat:@"/api/board/game/%@/resign", gameId];
    [self jsonRequest:[self requestWithPath:path method:@"POST"] completion:^(id json, NSError *error) {
        if (completion) completion(error);
    }];
}

- (void)abortGame:(NSString *)gameId completion:(void (^)(NSError *))completion {
    NSString *path = [NSString stringWithFormat:@"/api/board/game/%@/abort", gameId];
    [self jsonRequest:[self requestWithPath:path method:@"POST"] completion:^(id json, NSError *error) {
        if (completion) completion(error);
    }];
}

@end
