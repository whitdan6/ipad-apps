#import <UIKit/UIKit.h>

@interface WGParentTimeSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@end
