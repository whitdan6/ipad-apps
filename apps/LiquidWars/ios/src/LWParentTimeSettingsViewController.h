#import <UIKit/UIKit.h>

@interface LWParentTimeSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@end
