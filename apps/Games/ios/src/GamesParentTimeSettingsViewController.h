#import <UIKit/UIKit.h>

@interface GamesParentTimeSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@end
