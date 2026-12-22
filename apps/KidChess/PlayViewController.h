#import <UIKit/UIKit.h>

@interface PlayViewController : UIViewController
- (void)refreshAvailability;
- (void)startOnlineGameWithId:(NSString *)gameId;
@end
