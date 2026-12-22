#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, ChessColor) {
    ChessColorWhite = 1,
    ChessColorBlack = -1
};

typedef NS_ENUM(NSInteger, ChessPieceType) {
    PieceNone = 0,
    PiecePawn = 1,
    PieceKnight = 2,
    PieceBishop = 3,
    PieceRook = 4,
    PieceQueen = 5,
    PieceKing = 6
};

typedef NS_ENUM(NSInteger, ChessGameResult) {
    ChessGameResultOngoing = 0,
    ChessGameResultCheckmateWhiteWins,
    ChessGameResultCheckmateBlackWins,
    ChessGameResultStalemate,
    ChessGameResultDrawFiftyMove,
    ChessGameResultDrawInsufficientMaterial
};

@interface ChessEngine : NSObject <NSCopying>

@property (nonatomic, assign) ChessColor sideToMove;
@property (nonatomic, assign) int castlingRights; // 1=K, 2=Q, 4=k, 8=q
@property (nonatomic, assign) int enPassantSquare; // -1 if none, else 0..63 (row 0 = rank 8)
@property (nonatomic, assign) int halfmoveClock;
@property (nonatomic, assign) int fullmoveNumber;
@property (nonatomic, assign) int lastMoveFrom;
@property (nonatomic, assign) int lastMoveTo;

- (instancetype)init;
- (void)resetToStartingPosition;
- (BOOL)loadFEN:(NSString *)fen;
- (NSString *)exportFEN;

// Piece access: positive = White, negative = Black, 0 = empty
- (int)pieceAtSquare:(int)sq;
- (void)setPiece:(int)piece atSquare:(int)sq;

+ (int)squareFromAlgebraic:(NSString *)alg;
+ (NSString *)algebraicFromSquare:(int)sq;

- (NSArray<NSNumber *> *)legalDestinationsFromSquare:(int)sq;
- (NSArray<NSString *> *)allLegalUCIMoves;
- (BOOL)isMoveLegalFrom:(int)fromSq to:(int)toSq promotion:(ChessPieceType)promo;
- (BOOL)makeMoveFrom:(int)fromSq to:(int)toSq promotion:(ChessPieceType)promo;
- (BOOL)makeUCIMove:(NSString *)uci;

- (BOOL)isInCheck:(ChessColor)color;
- (int)kingSquareForColor:(ChessColor)color;
- (ChessGameResult)gameResult;

// Offline AI (Alpha-Beta with piece-square tables)
- (NSString *)bestMoveWithDepth:(int)depth;

@end
