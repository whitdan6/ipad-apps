#import <UIKit/UIKit.h>
#import "ChessEngine.h"

extern NSString * const ChessThemeDidChangeNotification;

typedef NS_ENUM(NSInteger, ChessPieceStyle) {
    ChessPieceStyleClassic = 0,
    ChessPieceStyleHarryPotter,
    ChessPieceStyleSpace,
    ChessPieceStyleKingdom
};

typedef NS_ENUM(NSInteger, ChessBoardStyle) {
    ChessBoardStyleWood = 0,
    ChessBoardStyleHogwarts,
    ChessBoardStyleTournamentGreen,
    ChessBoardStyleOceanBlue,
    ChessBoardStyleMidnight,
    ChessBoardStyleCoral
};

@interface ChessThemeManager : NSObject

@property (nonatomic, assign) ChessPieceStyle currentPieceStyle;
@property (nonatomic, assign) ChessBoardStyle currentBoardStyle;

+ (instancetype)sharedManager;

- (NSString *)nameForPieceStyle:(ChessPieceStyle)style;
- (NSString *)nameForBoardStyle:(ChessBoardStyle)style;

- (UIColor *)lightSquareColor;
- (UIColor *)darkSquareColor;

- (void)drawPiece:(int)piece inRect:(CGRect)rect;

@end
