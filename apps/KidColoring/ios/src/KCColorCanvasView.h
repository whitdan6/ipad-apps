#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, KCColorTool) {
    KCColorToolFill = 0,
    KCColorToolBrush = 1
};

@interface KCColorCanvasView : UIView
@property (nonatomic, strong) UIColor *paintColor;
@property (nonatomic, assign) KCColorTool tool;
@property (nonatomic, assign) CGFloat brushRadius;
- (void)loadLineArtNamed:(NSString *)assetName;
- (void)undo;
- (void)clearColoring;
- (BOOL)canUndo;
@end
