#import <Foundation/Foundation.h>

// Unlock window: page stays open for this long after tracing its letter.
static const NSTimeInterval kKCUnlockWindowSeconds = 3600.0; // 1 hour

@interface KCProgress : NSObject
+ (instancetype)shared;
@property (nonatomic, assign) NSInteger stars;
@property (nonatomic, assign) NSInteger unlockedLetter; // highest letter index ever reached (0..25)
@property (nonatomic, assign) NSInteger unlockedMaze;   // 0..N-1
@property (nonatomic, copy) NSString *theme; // @"dino" or @"fairy"
- (void)save;
- (void)load;
- (void)addStar;

/** Mark letter as freshly traced now (opens its unique sheet for 1 hour). */
- (void)markLetterTraced:(NSInteger)letterIndex;

/** YES if that letter's coloring sheet is currently unlocked (within 1h of last trace). */
- (BOOL)isLetterSheetUnlocked:(NSInteger)letterIndex;

/** Seconds remaining until re-lock; 0 if locked. */
- (NSTimeInterval)secondsRemainingForLetter:(NSInteger)letterIndex;

/** Absolute unlock timestamp (0 if never). */
- (NSTimeInterval)unlockTimestampForLetter:(NSInteger)letterIndex;
@end
