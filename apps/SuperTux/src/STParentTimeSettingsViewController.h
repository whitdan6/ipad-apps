#import <UIKit/UIKit.h>

@interface STParentTimeSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@property (nonatomic, copy) void (^onDismissed)(void);
@end
