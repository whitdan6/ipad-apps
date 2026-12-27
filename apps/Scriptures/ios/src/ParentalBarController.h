#import <UIKit/UIKit.h>

@interface ParentalBarController : UIViewController
- (instancetype)initWithContentViewController:(UIViewController *)content
                                  lockMessage:(NSString *)lockMessage
                                settingsClass:(Class)settingsClass;
@end
