#import <UIKit/UIKit.h>

@interface CBParentTimeSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@end
