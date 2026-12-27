#import <UIKit/UIKit.h>

@interface SCParentTimeSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@end
