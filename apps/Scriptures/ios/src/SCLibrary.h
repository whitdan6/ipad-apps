#import <Foundation/Foundation.h>

@interface SCLibrary : NSObject
+ (instancetype)sharedLibrary;
- (NSArray *)volumes;
- (NSString *)contentRoot;
- (NSString *)pathForFile:(NSString *)relative;
- (NSDictionary *)volumeWithId:(NSString *)volumeId;
- (NSDictionary *)placeForFile:(NSString *)relative;
- (void)rememberPlace:(NSDictionary *)place;
- (NSDictionary *)lastPlace;
- (void)toggleBookmark:(NSDictionary *)place;
- (BOOL)isBookmarked:(NSDictionary *)place;
- (NSArray *)bookmarks;
@end
