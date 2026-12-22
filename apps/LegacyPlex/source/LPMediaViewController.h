#import <UIKit/UIKit.h>

@interface LPMediaViewController : UIViewController

- (id)initWithPath:(NSString *)path
             title:(NSString *)title
             token:(NSString *)token;

- (id)initWithPath:(NSString *)path title:(NSString *)title token:(NSString *)token showPlaylists:(BOOL)showPlaylists;

@end
