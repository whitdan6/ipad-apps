#import <UIKit/UIKit.h>

@interface SCGolfPlayViewController : UIViewController
- (instancetype)initWithPlayers:(NSInteger)players
                          holes:(NSInteger)holes
                          scope:(NSString *)scope
                          hints:(BOOL)hints;
@end
