#import <UIKit/UIKit.h>

@interface JNBParentTimeSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@end
