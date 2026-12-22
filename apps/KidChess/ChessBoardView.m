#import "ChessBoardView.h"
#import "ChessThemeManager.h"

@interface ChessBoardView ()
@property (nonatomic, assign) int selectedSquare;
@property (nonatomic, strong) NSArray<NSNumber *> *legalTargets;
@end

@implementation ChessBoardView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _selectedSquare = -1;
        _hintSquare = -1;
        _interactionEnabledForMoves = YES;
        _allowedSide = 0;
        self.backgroundColor = [UIColor colorWithRed:0.18 green:0.20 blue:0.24 alpha:1.0];
        self.layer.cornerRadius = 10.0;
        self.layer.masksToBounds = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
        [self addGestureRecognizer:tap];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshBoard) name:ChessThemeDidChangeNotification object:nil];
    }
    return self;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)clearSelection {
    self.selectedSquare = -1;
    self.legalTargets = nil;
    [self setNeedsDisplay];
}

- (void)refreshBoard {
    [self setNeedsDisplay];
}

- (void)setEngine:(ChessEngine *)engine {
    _engine = engine;
    [self clearSelection];
}

- (void)setFlipped:(BOOL)flipped {
    _flipped = flipped;
    [self setNeedsDisplay];
}

- (void)setHintSquare:(int)hintSquare {
    _hintSquare = hintSquare;
    [self setNeedsDisplay];
}

- (int)squareAtPoint:(CGPoint)pt {
    CGFloat size = MIN(self.bounds.size.width, self.bounds.size.height);
    CGFloat sqSize = size / 8.0;
    CGFloat ox = (self.bounds.size.width - size) * 0.5;
    CGFloat oy = (self.bounds.size.height - size) * 0.5;
    int col = (int)floor((pt.x - ox) / sqSize);
    int row = (int)floor((pt.y - oy) / sqSize);
    if (col < 0 || col > 7 || row < 0 || row > 7) return -1;
    int boardRow = self.flipped ? (7 - row) : row;
    int boardCol = self.flipped ? (7 - col) : col;
    return boardRow * 8 + boardCol;
}

- (void)handleTap:(UITapGestureRecognizer *)gr {
    CGPoint pt = [gr locationInView:self];
    int sq = [self squareAtPoint:pt];
    if (sq < 0) return;

    if (self.coordinateTapMode) {
        if ([self.delegate respondsToSelector:@selector(chessBoard:didTapSquare:)]) {
            [self.delegate chessBoard:self didTapSquare:sq];
        }
        return;
    }

    if (!self.interactionEnabledForMoves || !self.engine) return;
    if (self.allowedSide != 0 && self.engine.sideToMove != self.allowedSide) return;

    // Check if tapping a legal destination
    if (self.selectedSquare >= 0 && [self.legalTargets containsObject:@(sq)]) {
        int fromSq = self.selectedSquare;
        int piece = [self.engine pieceAtSquare:fromSq];
        int toRow = sq / 8;
        BOOL isPromo = (abs(piece) == PiecePawn) && ((piece > 0 && toRow == 0) || (piece < 0 && toRow == 7));
        self.selectedSquare = -1;
        self.legalTargets = nil;
        self.hintSquare = -1;
        [self setNeedsDisplay];

        if (isPromo) {
            [self promptPromotionFrom:fromSq to:sq];
        } else {
            if ([self.delegate respondsToSelector:@selector(chessBoard:didRequestMoveFrom:to:promotion:)]) {
                [self.delegate chessBoard:self didRequestMoveFrom:fromSq to:sq promotion:PieceNone];
            }
        }
        return;
    }

    // Otherwise select own piece
    int p = [self.engine pieceAtSquare:sq];
    if (p != 0 && ((p > 0 ? ChessColorWhite : ChessColorBlack) == self.engine.sideToMove)) {
        if (self.selectedSquare == sq) {
            [self clearSelection];
        } else {
            self.selectedSquare = sq;
            self.legalTargets = [self.engine legalDestinationsFromSquare:sq];
            [self setNeedsDisplay];
        }
    } else {
        [self clearSelection];
    }
}

- (void)promptPromotionFrom:(int)fromSq to:(int)toSq {
    UIViewController *vc = [self nearestViewController];
    if (!vc) {
        if ([self.delegate respondsToSelector:@selector(chessBoard:didRequestMoveFrom:to:promotion:)]) {
            [self.delegate chessBoard:self didRequestMoveFrom:fromSq to:toSq promotion:PieceQueen];
        }
        return;
    }
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Promote Pawn"
                                                               message:@"Choose a piece:"
                                                        preferredStyle:UIAlertControllerStyleAlert];
    __weak typeof(self) weakSelf = self;
    void (^pick)(NSString *, ChessPieceType) = ^(NSString *title, ChessPieceType t) {
        [ac addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            if ([weakSelf.delegate respondsToSelector:@selector(chessBoard:didRequestMoveFrom:to:promotion:)]) {
                [weakSelf.delegate chessBoard:weakSelf didRequestMoveFrom:fromSq to:toSq promotion:t];
            }
        }]];
    };
    pick(@"♕ Queen", PieceQueen);
    pick(@"♖ Rook", PieceRook);
    pick(@"♗ Bishop", PieceBishop);
    pick(@"♘ Knight", PieceKnight);
    [vc presentViewController:ac animated:YES completion:nil];
}

- (UIViewController *)nearestViewController {
    UIResponder *r = self;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) return (UIViewController *)r;
        r = [r nextResponder];
    }
    return nil;
}

- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGFloat size = MIN(self.bounds.size.width, self.bounds.size.height);
    CGFloat sqSize = size / 8.0;
    CGFloat ox = (self.bounds.size.width - size) * 0.5;
    CGFloat oy = (self.bounds.size.height - size) * 0.5;

    ChessThemeManager *tm = [ChessThemeManager sharedManager];
    UIColor *lightSq = [tm lightSquareColor];
    UIColor *darkSq  = [tm darkSquareColor];
    UIColor *lastHighlight = [UIColor colorWithRed:0.95 green:0.88 blue:0.32 alpha:0.45];
    UIColor *selHighlight  = [UIColor colorWithRed:0.20 green:0.65 blue:0.32 alpha:0.55];
    UIColor *hintColor     = [UIColor colorWithRed:0.18 green:0.55 blue:0.95 alpha:0.55];

    int checkKingSq = -1;
    if (self.engine && [self.engine isInCheck:self.engine.sideToMove]) {
        checkKingSq = [self.engine kingSquareForColor:self.engine.sideToMove];
    }

    for (int visRow = 0; visRow < 8; visRow++) {
        for (int visCol = 0; visCol < 8; visCol++) {
            int boardRow = self.flipped ? (7 - visRow) : visRow;
            int boardCol = self.flipped ? (7 - visCol) : visCol;
            int sq = boardRow * 8 + boardCol;
            CGRect sqRect = CGRectMake(ox + visCol * sqSize, oy + visRow * sqSize, sqSize, sqSize);

            BOOL isLight = ((boardRow + boardCol) % 2 == 0);
            [(isLight ? lightSq : darkSq) setFill];
            CGContextFillRect(ctx, sqRect);

            if (self.engine && (sq == self.engine.lastMoveFrom || sq == self.engine.lastMoveTo)) {
                [lastHighlight setFill];
                CGContextFillRect(ctx, sqRect);
            }
            if (sq == self.selectedSquare) {
                [selHighlight setFill];
                CGContextFillRect(ctx, sqRect);
            }
            if (sq == self.hintSquare) {
                [hintColor setFill];
                CGContextFillRect(ctx, sqRect);
            }
            if (sq == checkKingSq) {
                [[UIColor colorWithRed:0.92 green:0.18 blue:0.18 alpha:0.60] setFill];
                CGContextFillEllipseInRect(ctx, CGRectInset(sqRect, 3, 3));
            }

            // Rank & file labels
            if (visCol == 0) {
                NSString *rankStr = [NSString stringWithFormat:@"%d", 8 - boardRow];
                UIColor *lblColor = isLight ? darkSq : lightSq;
                [rankStr drawAtPoint:CGPointMake(sqRect.origin.x + 3, sqRect.origin.y + 2)
                      withAttributes:@{NSFontAttributeName: [UIFont boldSystemFontOfSize:11],
                                       NSForegroundColorAttributeName: lblColor}];
            }
            if (visRow == 7) {
                NSString *fileStr = [NSString stringWithFormat:@"%c", 'a' + boardCol];
                UIColor *lblColor = isLight ? darkSq : lightSq;
                [fileStr drawAtPoint:CGPointMake(sqRect.origin.x + sqSize - 11, sqRect.origin.y + sqSize - 15)
                      withAttributes:@{NSFontAttributeName: [UIFont boldSystemFontOfSize:11],
                                       NSForegroundColorAttributeName: lblColor}];
            }

            // Piece
            if (self.engine) {
                int p = [self.engine pieceAtSquare:sq];
                if (p != 0) {
                    [self drawPiece:p inRect:sqRect];
                }
            }

            // Legal target indicator
            if ([self.legalTargets containsObject:@(sq)]) {
                int targetP = [self.engine pieceAtSquare:sq];
                [[UIColor colorWithRed:0.12 green:0.55 blue:0.25 alpha:0.65] setFill];
                if (targetP == 0) {
                    CGFloat r = sqSize * 0.16;
                    CGRect dot = CGRectMake(CGRectGetMidX(sqRect) - r, CGRectGetMidY(sqRect) - r, r * 2, r * 2);
                    CGContextFillEllipseInRect(ctx, dot);
                } else {
                    CGContextSetLineWidth(ctx, 4.0);
                    [[UIColor colorWithRed:0.12 green:0.55 blue:0.25 alpha:0.75] setStroke];
                    CGContextStrokeEllipseInRect(ctx, CGRectInset(sqRect, 4, 4));
                }
            }
        }
    }
}

- (void)drawPiece:(int)piece inRect:(CGRect)sqRect {
    [[ChessThemeManager sharedManager] drawPiece:piece inRect:sqRect];
}

@end
