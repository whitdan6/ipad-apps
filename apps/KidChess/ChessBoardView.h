#import <UIKit/UIKit.h>
#import "ChessEngine.h"

@class ChessBoardView;

@protocol ChessBoardViewDelegate <NSObject>
@optional
- (void)chessBoard:(ChessBoardView *)board didRequestMoveFrom:(int)fromSq to:(int)toSq promotion:(ChessPieceType)promo;
- (void)chessBoard:(ChessBoardView *)board didTapSquare:(int)sq;
@end

@interface ChessBoardView : UIView

@property (nonatomic, strong) ChessEngine *engine;
@property (nonatomic, weak) id<ChessBoardViewDelegate> delegate;
@property (nonatomic, assign) BOOL flipped; // YES = Black at bottom
@property (nonatomic, assign) BOOL interactionEnabledForMoves;
@property (nonatomic, assign) BOOL coordinateTapMode; // For coordinate trainer
@property (nonatomic, assign) ChessColor allowedSide; // 0 = both sides, 1 = White only, -1 = Black only
@property (nonatomic, assign) int hintSquare; // -1 if none

- (void)clearSelection;
- (void)refreshBoard;

@end
