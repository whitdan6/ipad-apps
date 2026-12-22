#import <UIKit/UIKit.h>

@interface ParentSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@end
