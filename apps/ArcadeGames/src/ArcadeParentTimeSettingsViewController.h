#import <UIKit/UIKit.h>

@interface ArcadeParentTimeSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@end
