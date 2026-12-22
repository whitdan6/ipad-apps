#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, JNBPlayMode) {
    JNBPlayModeSolo = 0,
    JNBPlayModeLANHost = 1,
    JNBPlayModeLANJoin = 2
};

@interface GameViewController : UIViewController

- (instancetype)initWithMode:(JNBPlayMode)mode
                     mySlot:(int)mySlot
                humanSlots:(int)humanSlots
                  winScore:(int)winScore;

@end
