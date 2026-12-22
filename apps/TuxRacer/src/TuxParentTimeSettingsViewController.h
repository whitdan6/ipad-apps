#import <UIKit/UIKit.h>

@interface TuxParentTimeSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@property (nonatomic, copy) void (^onDismissed)(void);
@end
