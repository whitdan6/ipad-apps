#import <UIKit/UIKit.h>

@interface LPServerSettingsViewController : UIViewController

@property (nonatomic, copy) void (^onSave)(NSString *address);

@end
