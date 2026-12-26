#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, CBStampStyle) {
    CBStampNone = 0,
    CBStampRedStar = 1,
    CBStampGreenCircle = 2,
    CBStampGoldStar = 3,
    CBStampBlueHeart = 4,
    CBStampPurpleCircle = 5,
    CBStampEraser = 6,
};

@interface CBStampView : UIView
@property (nonatomic, assign) CBStampStyle stampStyle;
+ (UIColor *)colorForStyle:(CBStampStyle)style;
+ (NSString *)nameForStyle:(CBStampStyle)style;
@end
