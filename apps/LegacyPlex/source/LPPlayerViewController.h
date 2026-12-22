#import <AVKit/AVKit.h>

@interface LPPlayerViewController : AVPlayerViewController

- (id)initWithMediaPath:(NSString *)mediaPath
                  title:(NSString *)title
                  token:(NSString *)token;

- (id)initWithMediaPaths:(NSArray *)mediaPaths
                   title:(NSString *)title
                   token:(NSString *)token;

@end
