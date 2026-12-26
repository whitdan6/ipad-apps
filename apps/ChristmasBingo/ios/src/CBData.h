#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, CBDeckType) {
    CBDeckChristmas = 0,
    CBDeckBirthday = 1,
    CBDeckHalloween = 2,
    CBDeckParty = 3,
};

@interface CBData : NSObject

+ (NSInteger)deckCount;
+ (NSArray<NSString *> *)slugsForDeck:(CBDeckType)deck;
+ (NSString *)labelForSlug:(NSString *)slug;
+ (NSString *)titleForDeck:(CBDeckType)deck;
+ (NSString *)shortNameForDeck:(CBDeckType)deck;
+ (NSString *)deckKey:(CBDeckType)deck;
+ (CBDeckType)deckFromKey:(NSString *)key;
+ (CBDeckType)nextDeck:(CBDeckType)deck;
+ (UIColor *)accentColorForDeck:(CBDeckType)deck;

+ (BOOL)slugIsDinosaur:(NSString *)slug;
+ (BOOL)slugIsUnicorn:(NSString *)slug;
+ (BOOL)slugIsKidPhoto:(NSString *)slug;
+ (NSArray<NSString *> *)dinosaurSlugsForDeck:(CBDeckType)deck;
+ (NSArray<NSString *> *)unicornSlugsForDeck:(CBDeckType)deck;
+ (NSArray<NSString *> *)requiredSlugsForDeck:(CBDeckType)deck;

+ (NSInteger)presetCardCount;
+ (NSArray<NSString *> *)presetCard:(NSInteger)index forDeck:(CBDeckType)deck;
+ (NSArray<NSString *> *)shuffledCardForDeck:(CBDeckType)deck;
+ (NSArray<NSString *> *)shuffledDrawPileForDeck:(CBDeckType)deck;
+ (NSArray<NSString *> *)cardByApplyingRules:(NSArray<NSString *> *)picked forDeck:(CBDeckType)deck;

+ (UIImage *)imageForSlug:(NSString *)slug;
+ (NSString *)filePathForSlug:(NSString *)slug;

/// Returns NSArray of 5 NSNumber cell indices (0..24) if there is a winning 5-in-a-row, else nil.
/// Center cell 12 is FREE SPACE and counts as marked for a win. Players may also stamp it.
+ (BOOL)cardHasBingo:(NSArray<NSString *> *)boardSlugs calledSlugs:(NSSet<NSString *> *)calledSlugs;
+ (NSArray<NSNumber *> *)winningLineForStampedSet:(NSSet<NSNumber *> *)stamped;

/// Returns a JSON-safe dictionary of deck metadata (labels + 10 preset cards).
+ (NSDictionary *)deckPayloadForWeb:(CBDeckType)deck;
+ (NSDictionary *)allDeckPayloadsForWeb;

@end
