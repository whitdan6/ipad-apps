#import <UIKit/UIKit.h>

@interface WPParentTimeSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@end
