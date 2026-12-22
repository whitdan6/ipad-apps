#import "CapturedPiecesView.h"
#import "ChessThemeManager.h"

@implementation CapturedPiecesView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor whiteColor];
        self.layer.cornerRadius = 12;
        self.layer.borderColor = [UIColor colorWithWhite:0.86 alpha:1.0].CGColor;
        self.layer.borderWidth = 1.0;
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshCaptured) name:ChessThemeDidChangeNotification object:nil];
    }
    return self;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)refreshCaptured {
    [self setNeedsDisplay];
}

- (NSArray<NSNumber *> *)capturedPiecesForSide:(ChessColor)capturedColor materialOut:(int *)outMat {
    // Standard starting counts: P=8, N=2, B=2, R=2, Q=1
    int startCounts[7] = {0, 8, 2, 2, 2, 1, 1};
    int curCounts[7] = {0};
    int vals[7] = {0, 1, 3, 3, 5, 9, 0};

    for (int sq = 0; sq < 64; sq++) {
        int p = [self.engine pieceAtSquare:sq];
        if (p != 0 && ((p > 0 ? ChessColorWhite : ChessColorBlack) == capturedColor)) {
            int t = abs(p);
            if (t >= 1 && t <= 6) curCounts[t]++;
        }
    }

    NSMutableArray *list = [NSMutableArray array];
    int totalVal = 0;
    int order[5] = {PieceQueen, PieceRook, PieceBishop, PieceKnight, PiecePawn};
    for (int i = 0; i < 5; i++) {
        int t = order[i];
        int missing = MAX(0, startCounts[t] - curCounts[t]);
        for (int k = 0; k < missing; k++) {
            [list addObject:@(capturedColor * t)];
            totalVal += vals[t];
        }
    }
    if (outMat) *outMat = totalVal;
    return list;
}

- (void)drawRect:(CGRect)rect {
    if (!self.engine) return;

    int whiteLostVal = 0, blackLostVal = 0;
    NSArray<NSNumber *> *whiteLost = [self capturedPiecesForSide:ChessColorWhite materialOut:&whiteLostVal]; // captured by Black
    NSArray<NSNumber *> *blackLost = [self capturedPiecesForSide:ChessColorBlack materialOut:&blackLostVal]; // captured by White

    int blackAdv = whiteLostVal - blackLostVal;
    int whiteAdv = blackLostVal - whiteLostVal;

    // Top half belongs to the player at the top of the board
    ChessColor topPlayer = self.flipped ? ChessColorWhite : ChessColorBlack;
    NSArray<NSNumber *> *topCaptured = (topPlayer == ChessColorBlack) ? whiteLost : blackLost;
    int topAdv = (topPlayer == ChessColorBlack) ? blackAdv : whiteAdv;

    NSArray<NSNumber *> *botCaptured = (topPlayer == ChessColorBlack) ? blackLost : whiteLost;
    int botAdv = (topPlayer == ChessColorBlack) ? whiteAdv : blackAdv;

    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;
    CGFloat halfH = h * 0.5;

    [self drawSectionInRect:CGRectMake(8, 8, w - 16, halfH - 14)
                      title:(topPlayer == ChessColorBlack ? @"Black Captured" : @"White Captured")
                     pieces:topCaptured
                  advantage:topAdv];

    // Divider
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSetStrokeColorWithColor(ctx, [UIColor colorWithWhite:0.88 alpha:1.0].CGColor);
    CGContextSetLineWidth(ctx, 1.0);
    CGContextMoveToPoint(ctx, 10, halfH);
    CGContextAddLineToPoint(ctx, w - 10, halfH);
    CGContextStrokePath(ctx);

    [self drawSectionInRect:CGRectMake(8, halfH + 8, w - 16, halfH - 14)
                      title:(topPlayer == ChessColorBlack ? @"White Captured" : @"Black Captured")
                     pieces:botCaptured
                  advantage:botAdv];
}

- (void)drawSectionInRect:(CGRect)r title:(NSString *)title pieces:(NSArray<NSNumber *> *)pieces advantage:(int)adv {
    NSString *header = (adv > 0) ? [NSString stringWithFormat:@"%@ (+%d)", title, adv] : title;
    [header drawInRect:CGRectMake(r.origin.x, r.origin.y, r.size.width, 20)
        withAttributes:@{NSFontAttributeName: [UIFont boldSystemFontOfSize:12],
                         NSForegroundColorAttributeName: [UIColor darkGrayColor]}];

    if (pieces.count == 0) {
        [@"None yet" drawInRect:CGRectMake(r.origin.x, r.origin.y + 26, r.size.width, 20)
                 withAttributes:@{NSFontAttributeName: [UIFont systemFontOfSize:12],
                                  NSForegroundColorAttributeName: [UIColor lightGrayColor]}];
        return;
    }

    ChessThemeManager *tm = [ChessThemeManager sharedManager];
    CGFloat iconSize = 28.0;
    int cols = MAX(1, (int)floor(r.size.width / iconSize));
    CGFloat startY = r.origin.y + 24;

    for (NSUInteger i = 0; i < pieces.count; i++) {
        int col = (int)(i % cols);
        int row = (int)(i / cols);
        CGRect pRect = CGRectMake(r.origin.x + col * iconSize, startY + row * iconSize, iconSize, iconSize);
        if (CGRectGetMaxY(pRect) > CGRectGetMaxY(r)) break;
        [tm drawPiece:[pieces[i] intValue] inRect:pRect];
    }
}

@end
