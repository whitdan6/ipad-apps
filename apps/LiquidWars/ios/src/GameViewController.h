#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, LWPlayMode) {
    LWPlayModeSolo = 0,
    LWPlayModeLANHost = 1,
    LWPlayModeLANJoin = 2
};

@interface GameViewController : UIViewController

- (instancetype)initSoloWithTeam:(int)team
                             map:(int)map
                            seed:(int)seed
                           dots:(int)dots
                      timeLimit:(int)timeLimit;

- (instancetype)initLANWithMode:(LWPlayMode)mode
                          team:(int)team
                           map:(int)map
                          seed:(int)seed
                          dots:(int)dots
                     timeLimit:(int)timeLimit
                       owners:(NSArray<NSString *> *)owners;

@end
