#import <UIKit/UIKit.h>

@interface SCListViewController : UITableViewController
- (instancetype)initWithVolume:(NSDictionary *)volume;
- (instancetype)initWithBook:(NSDictionary *)book volumeId:(NSString *)volumeId;
- (instancetype)initWithBookmarks:(BOOL)bookmarks;
@end
