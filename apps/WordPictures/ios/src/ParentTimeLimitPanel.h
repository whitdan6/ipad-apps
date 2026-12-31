#import <UIKit/UIKit.h>

@interface ParentTimeLimitPanel : UIView
@property (nonatomic, copy) void (^onChanged)(void);
- (instancetype)initWithFrame:(CGRect)frame title:(NSString *)title host:(UIViewController *)host;
- (void)refresh;
- (void)applyFields;
@end
