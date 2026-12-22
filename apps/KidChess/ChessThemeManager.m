#import "ChessThemeManager.h"

NSString * const ChessThemeDidChangeNotification = @"ChessThemeDidChangeNotification";
static NSString * const kPieceStyleKey = @"kc_piece_style";
static NSString * const kBoardStyleKey = @"kc_board_style";

@implementation ChessThemeManager

+ (instancetype)sharedManager {
    static ChessThemeManager *mgr = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        mgr = [[ChessThemeManager alloc] init];
    });
    return mgr;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        _currentPieceStyle = (ChessPieceStyle)[ud integerForKey:kPieceStyleKey];
        _currentBoardStyle = (ChessBoardStyle)[ud integerForKey:kBoardStyleKey];
    }
    return self;
}

- (void)setCurrentPieceStyle:(ChessPieceStyle)currentPieceStyle {
    _currentPieceStyle = currentPieceStyle;
    [[NSUserDefaults standardUserDefaults] setInteger:currentPieceStyle forKey:kPieceStyleKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:ChessThemeDidChangeNotification object:self];
}

- (void)setCurrentBoardStyle:(ChessBoardStyle)currentBoardStyle {
    _currentBoardStyle = currentBoardStyle;
    [[NSUserDefaults standardUserDefaults] setInteger:currentBoardStyle forKey:kBoardStyleKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:ChessThemeDidChangeNotification object:self];
}

- (NSString *)nameForPieceStyle:(ChessPieceStyle)style {
    switch (style) {
        case ChessPieceStyleClassic:     return @"Classic Staunton";
        case ChessPieceStyleHarryPotter: return @"Wizard's Chess (Harry Potter)";
        case ChessPieceStyleSpace:       return @"Space Explorer";
        case ChessPieceStyleKingdom:     return @"Block Kingdom";
    }
    return @"Classic Staunton";
}

- (NSString *)nameForBoardStyle:(ChessBoardStyle)style {
    switch (style) {
        case ChessBoardStyleWood:            return @"Classic Oak & Walnut";
        case ChessBoardStyleHogwarts:        return @"Hogwarts Stone & Gold";
        case ChessBoardStyleTournamentGreen: return @"Tournament Emerald";
        case ChessBoardStyleOceanBlue:       return @"Ocean Blue";
        case ChessBoardStyleMidnight:        return @"Midnight Slate";
        case ChessBoardStyleCoral:           return @"Coral Sunset";
    }
    return @"Classic Oak & Walnut";
}

- (UIColor *)lightSquareColor {
    switch (self.currentBoardStyle) {
        case ChessBoardStyleHogwarts:        return [UIColor colorWithRed:0.89 green:0.82 blue:0.65 alpha:1.0];
        case ChessBoardStyleTournamentGreen: return [UIColor colorWithRed:0.93 green:0.93 blue:0.82 alpha:1.0];
        case ChessBoardStyleOceanBlue:       return [UIColor colorWithRed:0.84 green:0.90 blue:0.96 alpha:1.0];
        case ChessBoardStyleMidnight:        return [UIColor colorWithRed:0.78 green:0.81 blue:0.86 alpha:1.0];
        case ChessBoardStyleCoral:           return [UIColor colorWithRed:0.98 green:0.90 blue:0.86 alpha:1.0];
        case ChessBoardStyleWood:
        default:                             return [UIColor colorWithRed:0.94 green:0.85 blue:0.71 alpha:1.0];
    }
}

- (UIColor *)darkSquareColor {
    switch (self.currentBoardStyle) {
        case ChessBoardStyleHogwarts:        return [UIColor colorWithRed:0.31 green:0.27 blue:0.38 alpha:1.0];
        case ChessBoardStyleTournamentGreen: return [UIColor colorWithRed:0.46 green:0.59 blue:0.34 alpha:1.0];
        case ChessBoardStyleOceanBlue:       return [UIColor colorWithRed:0.24 green:0.42 blue:0.66 alpha:1.0];
        case ChessBoardStyleMidnight:        return [UIColor colorWithRed:0.24 green:0.27 blue:0.34 alpha:1.0];
        case ChessBoardStyleCoral:           return [UIColor colorWithRed:0.82 green:0.38 blue:0.42 alpha:1.0];
        case ChessBoardStyleWood:
        default:                             return [UIColor colorWithRed:0.71 green:0.53 blue:0.39 alpha:1.0];
    }
}

- (void)drawPiece:(int)piece inRect:(CGRect)rect {
    if (piece == 0) return;
    switch (self.currentPieceStyle) {
        case ChessPieceStyleHarryPotter:
            [self drawWizardPiece:piece inRect:rect];
            [self drawPieceBadge:piece inRect:rect];
            break;
        case ChessPieceStyleSpace:
            [self drawSpacePiece:piece inRect:rect];
            [self drawPieceBadge:piece inRect:rect];
            break;
        case ChessPieceStyleKingdom:
            [self drawKingdomPiece:piece inRect:rect];
            [self drawPieceBadge:piece inRect:rect];
            break;
        case ChessPieceStyleClassic:
        default:
            [self drawClassicPiece:piece inRect:rect];
            break;
    }
}

- (void)drawPieceBadge:(int)piece inRect:(CGRect)rect {
    // Only show crisp letter badge on board squares (>= 36pt) so custom icons stay 100% unmistakable
    if (rect.size.width < 36.0) return;
    int type = abs(piece);
    BOOL isWhite = (piece > 0);
    NSString *ltr = @"";
    switch (type) {
        case PieceKing:   ltr = @"K"; break;
        case PieceQueen:  ltr = @"Q"; break;
        case PieceRook:   ltr = @"R"; break;
        case PieceBishop: ltr = @"B"; break;
        case PieceKnight: ltr = @"N"; break;
        case PiecePawn:   ltr = @"P"; break;
        default: return;
    }
    CGFloat sz = MAX(14.0, rect.size.width * 0.25);
    CGRect badge = CGRectMake(rect.origin.x + rect.size.width - sz - 3, rect.origin.y + 3, sz, sz);
    UIColor *bg = isWhite ? [UIColor colorWithWhite:0.98 alpha:0.92] : [UIColor colorWithWhite:0.12 alpha:0.90];
    UIColor *fg = isWhite ? [UIColor colorWithWhite:0.12 alpha:1.0] : [UIColor colorWithWhite:0.98 alpha:1.0];

    UIBezierPath *pill = [UIBezierPath bezierPathWithOvalInRect:badge];
    [bg setFill];
    [pill fill];
    [fg setStroke];
    pill.lineWidth = 1.0;
    [pill stroke];

    NSMutableParagraphStyle *ps = [[NSMutableParagraphStyle alloc] init];
    ps.alignment = NSTextAlignmentCenter;
    NSDictionary *attrs = @{
        NSFontAttributeName: [UIFont boldSystemFontOfSize:sz * 0.68],
        NSForegroundColorAttributeName: fg,
        NSParagraphStyleAttributeName: ps
    };
    CGSize ts = [ltr sizeWithAttributes:attrs];
    [ltr drawInRect:CGRectMake(badge.origin.x, badge.origin.y + (sz - ts.height) * 0.5, sz, ts.height) withAttributes:attrs];
}

#pragma mark - Classic Staunton

- (void)drawClassicPiece:(int)piece inRect:(CGRect)rect {
    BOOL isWhite = (piece > 0);
    int type = abs(piece);
    NSString *glyph = @"";
    switch (type) {
        case PieceKing:   glyph = @"♚"; break;
        case PieceQueen:  glyph = @"♛"; break;
        case PieceRook:   glyph = @"♜"; break;
        case PieceBishop: glyph = @"♝"; break;
        case PieceKnight: glyph = @"♞"; break;
        case PiecePawn:   glyph = @"♟"; break;
        default: break;
    }
    CGFloat fontSize = rect.size.height * 0.74;
    UIFont *font = [UIFont systemFontOfSize:fontSize];
    NSMutableParagraphStyle *ps = [[NSMutableParagraphStyle alloc] init];
    ps.alignment = NSTextAlignmentCenter;

    NSDictionary *attrs = @{
        NSFontAttributeName: font,
        NSParagraphStyleAttributeName: ps,
        NSForegroundColorAttributeName: isWhite ? [UIColor colorWithWhite:0.99 alpha:1.0] : [UIColor colorWithWhite:0.12 alpha:1.0],
        NSStrokeColorAttributeName: isWhite ? [UIColor colorWithWhite:0.15 alpha:1.0] : [UIColor colorWithWhite:0.92 alpha:0.65],
        NSStrokeWidthAttributeName: isWhite ? @(-3.5) : @(-1.5)
    };
    CGSize textSize = [glyph sizeWithAttributes:attrs];
    CGRect drawRect = CGRectMake(rect.origin.x,
                                 rect.origin.y + (rect.size.height - textSize.height) * 0.5 - 1,
                                 rect.size.width,
                                 textSize.height);
    [glyph drawInRect:drawRect withAttributes:attrs];
}

#pragma mark - Wizard's Chess (Harry Potter)

- (void)drawWizardPiece:(int)piece inRect:(CGRect)rect {
    BOOL isWhite = (piece > 0); // Gryffindor Gold/Crimson vs Slytherin Dark Silver/Emerald
    int type = abs(piece);
    UIColor *fill   = isWhite ? [UIColor colorWithRed:0.97 green:0.78 blue:0.22 alpha:1.0] : [UIColor colorWithRed:0.16 green:0.22 blue:0.24 alpha:1.0];
    UIColor *accent = isWhite ? [UIColor colorWithRed:0.68 green:0.10 blue:0.12 alpha:1.0] : [UIColor colorWithRed:0.14 green:0.66 blue:0.38 alpha:1.0];
    UIColor *stroke = isWhite ? [UIColor colorWithRed:0.25 green:0.08 blue:0.05 alpha:1.0] : [UIColor colorWithRed:0.78 green:0.86 blue:0.82 alpha:1.0];

    CGRect r = CGRectInset(rect, rect.size.width * 0.12, rect.size.height * 0.12);
    CGFloat x = r.origin.x, y = r.origin.y, w = r.size.width, h = r.size.height;
    CGFloat lw = MAX(1.5, w * 0.045);

    if (type == PieceKing) {
        // Sorting Hat
        UIBezierPath *hat = [UIBezierPath bezierPath];
        [hat moveToPoint:CGPointMake(x + w * 0.10, y + h * 0.85)];
        [hat addQuadCurveToPoint:CGPointMake(x + w * 0.90, y + h * 0.85) controlPoint:CGPointMake(x + w * 0.50, y + h * 0.72)];
        [hat addLineToPoint:CGPointMake(x + w * 0.72, y + h * 0.72)];
        [hat addQuadCurveToPoint:CGPointMake(x + w * 0.68, y + h * 0.10) controlPoint:CGPointMake(x + w * 0.62, y + h * 0.35)];
        [hat addQuadCurveToPoint:CGPointMake(x + w * 0.28, y + h * 0.72) controlPoint:CGPointMake(x + w * 0.34, y + h * 0.32)];
        [hat closePath];
        [fill setFill]; [hat fill];
        [stroke setStroke]; hat.lineWidth = lw; [hat stroke];

        UIBezierPath *band = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(x + w * 0.27, y + h * 0.63, w * 0.46, h * 0.10) cornerRadius:2];
        [accent setFill]; [band fill];
    } else if (type == PieceQueen) {
        // Enchanted Crown
        UIBezierPath *crown = [UIBezierPath bezierPath];
        [crown moveToPoint:CGPointMake(x + w * 0.16, y + h * 0.84)];
        [crown addLineToPoint:CGPointMake(x + w * 0.12, y + h * 0.36)];
        [crown addLineToPoint:CGPointMake(x + w * 0.34, y + h * 0.54)];
        [crown addLineToPoint:CGPointMake(x + w * 0.50, y + h * 0.20)];
        [crown addLineToPoint:CGPointMake(x + w * 0.66, y + h * 0.54)];
        [crown addLineToPoint:CGPointMake(x + w * 0.88, y + h * 0.36)];
        [crown addLineToPoint:CGPointMake(x + w * 0.84, y + h * 0.84)];
        [crown closePath];
        [fill setFill]; [crown fill];
        [stroke setStroke]; crown.lineWidth = lw; [crown stroke];

        UIBezierPath *gem = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.42, y + h * 0.58, w * 0.16, h * 0.16)];
        [accent setFill]; [gem fill];
    } else if (type == PieceRook) {
        // Hogwarts Castle Turret
        UIBezierPath *spire = [UIBezierPath bezierPath];
        [spire moveToPoint:CGPointMake(x + w * 0.50, y + h * 0.06)];
        [spire addLineToPoint:CGPointMake(x + w * 0.78, y + h * 0.36)];
        [spire addLineToPoint:CGPointMake(x + w * 0.22, y + h * 0.36)];
        [spire closePath];
        [accent setFill]; [spire fill];
        [stroke setStroke]; spire.lineWidth = lw; [spire stroke];

        UIBezierPath *tower = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(x + w * 0.26, y + h * 0.36, w * 0.48, h * 0.50) cornerRadius:2];
        [fill setFill]; [tower fill];
        [stroke setStroke]; tower.lineWidth = lw; [tower stroke];

        UIBezierPath *door = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(x + w * 0.42, y + h * 0.58, w * 0.16, h * 0.28) cornerRadius:4];
        [accent setFill]; [door fill];
    } else if (type == PieceBishop) {
        // Hedwig / Wizard Owl
        UIBezierPath *owl = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.22, y + h * 0.20, w * 0.56, h * 0.68)];
        [fill setFill]; [owl fill];
        [stroke setStroke]; owl.lineWidth = lw; [owl stroke];

        UIBezierPath *earL = [UIBezierPath bezierPath];
        [earL moveToPoint:CGPointMake(x + w * 0.26, y + h * 0.28)];
        [earL addLineToPoint:CGPointMake(x + w * 0.20, y + h * 0.10)];
        [earL addLineToPoint:CGPointMake(x + w * 0.38, y + h * 0.22)];
        [earL closePath];
        [accent setFill]; [earL fill];

        UIBezierPath *earR = [UIBezierPath bezierPath];
        [earR moveToPoint:CGPointMake(x + w * 0.74, y + h * 0.28)];
        [earR addLineToPoint:CGPointMake(x + w * 0.80, y + h * 0.10)];
        [earR addLineToPoint:CGPointMake(x + w * 0.62, y + h * 0.22)];
        [earR closePath];
        [accent setFill]; [earR fill];

        [[UIColor whiteColor] setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.32, y + h * 0.34, w * 0.14, h * 0.14)] fill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.54, y + h * 0.34, w * 0.14, h * 0.14)] fill];
        [stroke setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.36, y + h * 0.38, w * 0.06, h * 0.06)] fill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.58, y + h * 0.38, w * 0.06, h * 0.06)] fill];
    } else if (type == PieceKnight) {
        // Winged Wizard Knight
        UIBezierPath *horse = [UIBezierPath bezierPath];
        [horse moveToPoint:CGPointMake(x + w * 0.22, y + h * 0.86)];
        [horse addLineToPoint:CGPointMake(x + w * 0.78, y + h * 0.86)];
        [horse addQuadCurveToPoint:CGPointMake(x + w * 0.68, y + h * 0.24) controlPoint:CGPointMake(x + w * 0.84, y + h * 0.45)];
        [horse addLineToPoint:CGPointMake(x + w * 0.56, y + h * 0.10)];
        [horse addLineToPoint:CGPointMake(x + w * 0.44, y + h * 0.22)];
        [horse addLineToPoint:CGPointMake(x + w * 0.18, y + h * 0.38)];
        [horse addLineToPoint:CGPointMake(x + w * 0.24, y + h * 0.52)];
        [horse addLineToPoint:CGPointMake(x + w * 0.44, y + h * 0.48)];
        [horse addQuadCurveToPoint:CGPointMake(x + w * 0.22, y + h * 0.86) controlPoint:CGPointMake(x + w * 0.32, y + h * 0.66)];
        [horse closePath];
        [fill setFill]; [horse fill];
        [stroke setStroke]; horse.lineWidth = lw; [horse stroke];

        UIBezierPath *scarf = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(x + w * 0.34, y + h * 0.60, w * 0.36, h * 0.10) cornerRadius:2];
        [accent setFill]; [scarf fill];
    } else {
        // Golden Snitch (Winged Orb)
        UIBezierPath *wingL = [UIBezierPath bezierPath];
        [wingL moveToPoint:CGPointMake(x + w * 0.32, y + h * 0.50)];
        [wingL addQuadCurveToPoint:CGPointMake(x + w * 0.04, y + h * 0.26) controlPoint:CGPointMake(x + w * 0.10, y + h * 0.30)];
        [wingL addQuadCurveToPoint:CGPointMake(x + w * 0.30, y + h * 0.62) controlPoint:CGPointMake(x + w * 0.12, y + h * 0.56)];
        [wingL closePath];
        [accent setFill]; [wingL fill];
        [stroke setStroke]; wingL.lineWidth = lw * 0.8; [wingL stroke];

        UIBezierPath *wingR = [UIBezierPath bezierPath];
        [wingR moveToPoint:CGPointMake(x + w * 0.68, y + h * 0.50)];
        [wingR addQuadCurveToPoint:CGPointMake(x + w * 0.96, y + h * 0.26) controlPoint:CGPointMake(x + w * 0.90, y + h * 0.30)];
        [wingR addQuadCurveToPoint:CGPointMake(x + w * 0.70, y + h * 0.62) controlPoint:CGPointMake(x + w * 0.88, y + h * 0.56)];
        [wingR closePath];
        [accent setFill]; [wingR fill];
        [stroke setStroke]; wingR.lineWidth = lw * 0.8; [wingR stroke];

        UIBezierPath *orb = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.28, y + h * 0.34, w * 0.44, h * 0.44)];
        [fill setFill]; [orb fill];
        [stroke setStroke]; orb.lineWidth = lw; [orb stroke];
    }
}

#pragma mark - Space Theme

- (void)drawSpacePiece:(int)piece inRect:(CGRect)rect {
    BOOL isWhite = (piece > 0);
    int type = abs(piece);
    UIColor *fill   = isWhite ? [UIColor colorWithRed:0.96 green:0.98 blue:1.00 alpha:1.0] : [UIColor colorWithRed:0.20 green:0.18 blue:0.36 alpha:1.0];
    UIColor *accent = isWhite ? [UIColor colorWithRed:0.18 green:0.62 blue:0.95 alpha:1.0] : [UIColor colorWithRed:0.92 green:0.38 blue:0.68 alpha:1.0];
    UIColor *stroke = isWhite ? [UIColor colorWithRed:0.12 green:0.22 blue:0.42 alpha:1.0] : [UIColor colorWithRed:0.84 green:0.88 blue:0.98 alpha:1.0];

    CGRect r = CGRectInset(rect, rect.size.width * 0.14, rect.size.height * 0.14);
    CGFloat x = r.origin.x, y = r.origin.y, w = r.size.width, h = r.size.height;
    CGFloat lw = MAX(1.5, w * 0.045);

    if (type == PieceKing) {
        UIBezierPath *helm = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(x + w * 0.16, y + h * 0.16, w * 0.68, h * 0.72) cornerRadius:w * 0.25];
        [fill setFill]; [helm fill];
        [stroke setStroke]; helm.lineWidth = lw; [helm stroke];
        UIBezierPath *visor = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(x + w * 0.26, y + h * 0.30, w * 0.48, h * 0.32) cornerRadius:w * 0.12];
        [accent setFill]; [visor fill];
    } else if (type == PieceQueen) {
        UIBezierPath *planet = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.22, y + h * 0.22, w * 0.56, h * 0.56)];
        [fill setFill]; [planet fill];
        [stroke setStroke]; planet.lineWidth = lw; [planet stroke];
        UIBezierPath *ring = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.04, y + h * 0.40, w * 0.92, h * 0.22)];
        [accent setStroke]; ring.lineWidth = lw * 1.4; [ring stroke];
    } else if (type == PieceRook) {
        UIBezierPath *dome = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.28, y + h * 0.24, w * 0.44, h * 0.36)];
        [accent setFill]; [dome fill];
        [stroke setStroke]; dome.lineWidth = lw; [dome stroke];
        UIBezierPath *disc = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.08, y + h * 0.44, w * 0.84, h * 0.30)];
        [fill setFill]; [disc fill];
        [stroke setStroke]; disc.lineWidth = lw; [disc stroke];
    } else if (type == PieceBishop) {
        UIBezierPath *star = [UIBezierPath bezierPath];
        [star moveToPoint:CGPointMake(x + w * 0.50, y + h * 0.08)];
        [star addLineToPoint:CGPointMake(x + w * 0.64, y + h * 0.38)];
        [star addLineToPoint:CGPointMake(x + w * 0.94, y + h * 0.50)];
        [star addLineToPoint:CGPointMake(x + w * 0.64, y + h * 0.62)];
        [star addLineToPoint:CGPointMake(x + w * 0.50, y + h * 0.92)];
        [star addLineToPoint:CGPointMake(x + w * 0.36, y + h * 0.62)];
        [star addLineToPoint:CGPointMake(x + w * 0.06, y + h * 0.50)];
        [star addLineToPoint:CGPointMake(x + w * 0.36, y + h * 0.38)];
        [star closePath];
        [fill setFill]; [star fill];
        [stroke setStroke]; star.lineWidth = lw; [star stroke];
    } else if (type == PieceKnight) {
        UIBezierPath *ship = [UIBezierPath bezierPath];
        [ship moveToPoint:CGPointMake(x + w * 0.50, y + h * 0.08)];
        [ship addLineToPoint:CGPointMake(x + w * 0.88, y + h * 0.84)];
        [ship addLineToPoint:CGPointMake(x + w * 0.50, y + h * 0.68)];
        [ship addLineToPoint:CGPointMake(x + w * 0.12, y + h * 0.84)];
        [ship closePath];
        [fill setFill]; [ship fill];
        [stroke setStroke]; ship.lineWidth = lw; [ship stroke];
    } else {
        UIBezierPath *rkt = [UIBezierPath bezierPath];
        [rkt moveToPoint:CGPointMake(x + w * 0.50, y + h * 0.12)];
        [rkt addQuadCurveToPoint:CGPointMake(x + w * 0.68, y + h * 0.72) controlPoint:CGPointMake(x + w * 0.72, y + h * 0.35)];
        [rkt addLineToPoint:CGPointMake(x + w * 0.32, y + h * 0.72)];
        [rkt addQuadCurveToPoint:CGPointMake(x + w * 0.50, y + h * 0.12) controlPoint:CGPointMake(x + w * 0.28, y + h * 0.35)];
        [rkt closePath];
        [fill setFill]; [rkt fill];
        [stroke setStroke]; rkt.lineWidth = lw; [rkt stroke];
        UIBezierPath *win = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(x + w * 0.41, y + h * 0.36, w * 0.18, h * 0.18)];
        [accent setFill]; [win fill];
    }
}

#pragma mark - Block Kingdom Theme

- (void)drawKingdomPiece:(int)piece inRect:(CGRect)rect {
    BOOL isWhite = (piece > 0);
    int type = abs(piece);
    UIColor *fill   = isWhite ? [UIColor colorWithRed:0.35 green:0.86 blue:0.92 alpha:1.0] : [UIColor colorWithRed:0.24 green:0.18 blue:0.30 alpha:1.0];
    UIColor *accent = isWhite ? [UIColor colorWithRed:0.98 green:0.84 blue:0.24 alpha:1.0] : [UIColor colorWithRed:0.68 green:0.32 blue:0.92 alpha:1.0];
    UIColor *stroke = isWhite ? [UIColor colorWithRed:0.10 green:0.34 blue:0.42 alpha:1.0] : [UIColor colorWithRed:0.88 green:0.80 blue:0.98 alpha:1.0];

    CGRect r = CGRectInset(rect, rect.size.width * 0.15, rect.size.height * 0.15);
    CGFloat x = r.origin.x, y = r.origin.y, w = r.size.width, h = r.size.height;
    CGFloat lw = MAX(1.5, w * 0.045);

    if (type == PieceKing) {
        UIBezierPath *box = [UIBezierPath bezierPathWithRect:CGRectMake(x + w * 0.18, y + h * 0.28, w * 0.64, h * 0.58)];
        [fill setFill]; [box fill]; [stroke setStroke]; box.lineWidth = lw; [box stroke];
        UIBezierPath *cr = [UIBezierPath bezierPathWithRect:CGRectMake(x + w * 0.24, y + h * 0.10, w * 0.52, h * 0.18)];
        [accent setFill]; [cr fill]; [stroke setStroke]; cr.lineWidth = lw; [cr stroke];
    } else if (type == PieceQueen) {
        UIBezierPath *gem = [UIBezierPath bezierPath];
        [gem moveToPoint:CGPointMake(x + w * 0.50, y + h * 0.10)];
        [gem addLineToPoint:CGPointMake(x + w * 0.88, y + h * 0.45)];
        [gem addLineToPoint:CGPointMake(x + w * 0.72, y + h * 0.86)];
        [gem addLineToPoint:CGPointMake(x + w * 0.28, y + h * 0.86)];
        [gem addLineToPoint:CGPointMake(x + w * 0.12, y + h * 0.45)];
        [gem closePath];
        [fill setFill]; [gem fill]; [stroke setStroke]; gem.lineWidth = lw; [gem stroke];
    } else if (type == PieceRook) {
        UIBezierPath *fort = [UIBezierPath bezierPathWithRect:CGRectMake(x + w * 0.20, y + h * 0.24, w * 0.60, h * 0.62)];
        [fill setFill]; [fort fill]; [stroke setStroke]; fort.lineWidth = lw; [fort stroke];
        UIBezierPath *b1 = [UIBezierPath bezierPathWithRect:CGRectMake(x + w * 0.20, y + h * 0.12, w * 0.16, h * 0.12)];
        UIBezierPath *b2 = [UIBezierPath bezierPathWithRect:CGRectMake(x + w * 0.64, y + h * 0.12, w * 0.16, h * 0.12)];
        [accent setFill]; [b1 fill]; [b2 fill];
    } else if (type == PieceBishop) {
        UIBezierPath *dia = [UIBezierPath bezierPath];
        [dia moveToPoint:CGPointMake(x + w * 0.50, y + h * 0.10)];
        [dia addLineToPoint:CGPointMake(x + w * 0.80, y + h * 0.50)];
        [dia addLineToPoint:CGPointMake(x + w * 0.50, y + h * 0.88)];
        [dia addLineToPoint:CGPointMake(x + w * 0.20, y + h * 0.50)];
        [dia closePath];
        [fill setFill]; [dia fill]; [stroke setStroke]; dia.lineWidth = lw; [dia stroke];
    } else if (type == PieceKnight) {
        UIBezierPath *k = [UIBezierPath bezierPath];
        [k moveToPoint:CGPointMake(x + w * 0.24, y + h * 0.86)];
        [k addLineToPoint:CGPointMake(x + w * 0.76, y + h * 0.86)];
        [k addLineToPoint:CGPointMake(x + w * 0.76, y + h * 0.18)];
        [k addLineToPoint:CGPointMake(x + w * 0.20, y + h * 0.18)];
        [k addLineToPoint:CGPointMake(x + w * 0.20, y + h * 0.44)];
        [k addLineToPoint:CGPointMake(x + w * 0.44, y + h * 0.44)];
        [k addLineToPoint:CGPointMake(x + w * 0.44, y + h * 0.60)];
        [k addLineToPoint:CGPointMake(x + w * 0.24, y + h * 0.60)];
        [k closePath];
        [fill setFill]; [k fill]; [stroke setStroke]; k.lineWidth = lw; [k stroke];
    } else {
        UIBezierPath *sq = [UIBezierPath bezierPathWithRect:CGRectMake(x + w * 0.28, y + h * 0.34, w * 0.44, h * 0.48)];
        [fill setFill]; [sq fill]; [stroke setStroke]; sq.lineWidth = lw; [sq stroke];
    }
}

@end
