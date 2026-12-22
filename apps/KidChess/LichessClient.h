#import <Foundation/Foundation.h>

@interface LichessClient : NSObject

@property (nonatomic, copy) NSString *apiToken;
@property (nonatomic, copy) NSString *signedInUsername;
@property (nonatomic, assign) BOOL allowInternetPlay;
@property (nonatomic, assign) BOOL allowFriendChallenges;

+ (instancetype)sharedClient;
- (BOOL)isSignedIn;
- (void)saveSettings;

// Account
- (void)fetchAccountWithCompletion:(void (^)(NSDictionary *account, NSError *error))completion;

// Puzzles
- (void)fetchDailyPuzzleWithCompletion:(void (^)(NSDictionary *puzzleData, NSError *error))completion;
- (void)fetchNextPuzzleWithDifficulty:(NSString *)difficulty angle:(NSString *)angle completion:(void (^)(NSDictionary *puzzleData, NSError *error))completion;
- (void)submitPuzzleResult:(NSString *)puzzleId win:(BOOL)win completion:(void (^)(NSError *error))completion;

// Challenges & Games (no chat!)
- (void)challengeAIWithLevel:(NSInteger)level
                  clockLimit:(NSInteger)clockLimitSec
              clockIncrement:(NSInteger)incSec
                       color:(NSString *)color
                  completion:(void (^)(NSDictionary *gameObj, NSError *error))completion;

- (void)challengeUsername:(NSString *)username
               clockLimit:(NSInteger)clockLimitSec
           clockIncrement:(NSInteger)incSec
                    rated:(BOOL)rated
                    color:(NSString *)color
               completion:(void (^)(NSDictionary *challengeObj, NSError *error))completion;

- (void)acceptChallenge:(NSString *)challengeId completion:(void (^)(NSError *error))completion;
- (void)declineChallenge:(NSString *)challengeId completion:(void (^)(NSError *error))completion;

// Internet Seek (Rapid/Classical only per Lichess Board API)
- (NSURLSessionDataTask *)seekOnlineGameMinutes:(NSInteger)minutes
                                      increment:(NSInteger)increment
                                          rated:(BOOL)rated
                                     completion:(void (^)(NSError *error))completion;

// NDJSON Streams
- (void)startEventStreamWithEventHandler:(void (^)(NSDictionary *event))handler;
- (void)stopEventStream;

- (void)startGameStream:(NSString *)gameId eventHandler:(void (^)(NSDictionary *event))handler errorHandler:(void (^)(NSError *error))errHandler;
- (void)stopGameStream;

// Moves & Game Actions
- (void)sendMove:(NSString *)uci forGame:(NSString *)gameId completion:(void (^)(NSError *error))completion;
- (void)resignGame:(NSString *)gameId completion:(void (^)(NSError *error))completion;
- (void)abortGame:(NSString *)gameId completion:(void (^)(NSError *error))completion;

@end
