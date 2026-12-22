#import <UIKit/UIKit.h>

@interface KCParentTimeSettingsViewController : UIViewController
@property (nonatomic, copy) void (^onSettingsChanged)(void);
@end
