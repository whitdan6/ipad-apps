#import <Foundation/Foundation.h>

@interface KCPageInfo : NSObject
@property (nonatomic, copy) NSString *pageId;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *creatureName; // spoken name
@property (nonatomic, copy) NSString *assetName;    // PNG basename, no extension
@property (nonatomic, copy) NSString *letter;       // @"A".."Z"
@property (nonatomic, assign) NSInteger letterIndex; // 0..25
@property (nonatomic, assign) BOOL reward;
@end

@interface KCPageCatalog : NSObject
+ (NSArray<KCPageInfo *> *)dinoPages;   // 26 unique A–Z
+ (NSArray<KCPageInfo *> *)fairyPages;  // 26 unique A–Z
+ (NSArray<KCPageInfo *> *)rewardPagesForTheme:(NSString *)theme;
+ (KCPageInfo *)pageForTheme:(NSString *)theme letterIndex:(NSInteger)idx;
+ (NSString *)creatureNameForTheme:(NSString *)theme letterIndex:(NSInteger)idx;
+ (NSInteger)sheetCount;
@end
