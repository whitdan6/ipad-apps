#import <UIKit/UIKit.h>
#import "ChessEngine.h"

@interface CapturedPiecesView : UIView

@property (nonatomic, strong) ChessEngine *engine;
@property (nonatomic, assign) BOOL flipped; // YES = Black at bottom

- (void)refreshCaptured;

@end
