#import <UIKit/UIKit.h>

@interface LobbyViewController : UIViewController
- (instancetype)initAsHost:(BOOL)asHost
                 teamIndex:(NSInteger)team
                  mapIndex:(NSInteger)map
             timeoutIndex:(NSInteger)timeout
                 sizeIndex:(NSInteger)size;
@end
