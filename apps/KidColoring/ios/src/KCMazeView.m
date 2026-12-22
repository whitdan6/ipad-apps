#import "KCMazeView.h"

@interface KCMazeView ()
@property (nonatomic, assign) NSInteger playerCol;
@property (nonatomic, assign) NSInteger playerRow;
@property (nonatomic, strong) NSMutableArray *trail; // NSValue CGPoints of cell centers visited
@property (nonatomic, assign) BOOL tracking;
@property (nonatomic, assign) BOOL finished;
@end

@implementation KCMazeView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor colorWithRed:0.91 green:0.96 blue:0.86 alpha:1];
        self.trail = [NSMutableArray array];
        self.multipleTouchEnabled = NO;
        self.userInteractionEnabled = YES;
    }
    return self;
}

- (void)setMaze:(KCMazeModel *)maze {
    _maze = maze;
    [self resetPlayer];
}

- (void)resetPlayer {
    self.finished = NO;
    self.playerCol = self.maze.startCol;
    self.playerRow = self.maze.startRow;
    [self.trail removeAllObjects];
    [self.trail addObject:[NSValue valueWithCGPoint:[self centerForCol:self.playerCol row:self.playerRow]]];
    [self setNeedsDisplay];
}

- (CGFloat)cellW {
    return self.bounds.size.width / (CGFloat)MAX(1, self.maze.cols);
}
- (CGFloat)cellH {
    return self.bounds.size.height / (CGFloat)MAX(1, self.maze.rows);
}

- (CGPoint)centerForCol:(NSInteger)c row:(NSInteger)r {
    return CGPointMake((c + 0.5f) * [self cellW], (r + 0.5f) * [self cellH]);
}

- (void)cellForPoint:(CGPoint)p col:(NSInteger *)cOut row:(NSInteger *)rOut {
    NSInteger c = (NSInteger)floorf(p.x / [self cellW]);
    NSInteger r = (NSInteger)floorf(p.y / [self cellH]);
    if (c < 0) c = 0;
    if (r < 0) r = 0;
    if (c >= self.maze.cols) c = self.maze.cols - 1;
    if (r >= self.maze.rows) r = self.maze.rows - 1;
    *cOut = c; *rOut = r;
}

- (BOOL)advanceTowardCol:(NSInteger)tc row:(NSInteger)tr {
    // Walk cell-by-cell along orthogonal path; stop at first wall.
    // Prefer axis with larger delta first, then alternate — but never enter a wall.
    while (self.playerCol != tc || self.playerRow != tr) {
        NSInteger dc = tc - self.playerCol;
        NSInteger dr = tr - self.playerRow;
        NSInteger nc = self.playerCol;
        NSInteger nr = self.playerRow;
        if (labs(dc) >= labs(dr) && dc != 0) {
            nc = self.playerCol + (dc > 0 ? 1 : -1);
        } else if (dr != 0) {
            nr = self.playerRow + (dr > 0 ? 1 : -1);
        } else {
            nc = self.playerCol + (dc > 0 ? 1 : -1);
        }
        if (![self.maze canMoveFromCol:self.playerCol row:self.playerRow toCol:nc row:nr]) {
            // Try the other axis if primary blocked
            NSInteger altC = self.playerCol;
            NSInteger altR = self.playerRow;
            if (nc != self.playerCol && dr != 0) {
                altR = self.playerRow + (dr > 0 ? 1 : -1);
                if ([self.maze canMoveFromCol:self.playerCol row:self.playerRow toCol:altC row:altR]) {
                    nc = altC; nr = altR;
                } else {
                    return NO; // wall block
                }
            } else if (nr != self.playerRow && dc != 0) {
                altC = self.playerCol + (dc > 0 ? 1 : -1);
                if ([self.maze canMoveFromCol:self.playerCol row:self.playerRow toCol:altC row:altR]) {
                    nc = altC; nr = altR;
                } else {
                    return NO;
                }
            } else {
                return NO;
            }
        }
        self.playerCol = nc;
        self.playerRow = nr;
        [self.trail addObject:[NSValue valueWithCGPoint:[self centerForCol:nc row:nr]]];
        if (self.playerCol == self.maze.endCol && self.playerRow == self.maze.endRow) {
            self.finished = YES;
            [self setNeedsDisplay];
            [self.delegate mazeViewDidReachEnd:self];
            return YES;
        }
    }
    return YES;
}

- (void)drawRect:(CGRect)rect {
    if (!self.maze) return;
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGFloat cw = [self cellW], ch = [self cellH];

    // Walls
    for (NSInteger r = 0; r < self.maze.rows; r++) {
        for (NSInteger c = 0; c < self.maze.cols; c++) {
            CGRect cell = CGRectMake(c * cw, r * ch, cw + 0.5f, ch + 0.5f);
            if ([self.maze isCorridorAtCol:c row:r]) {
                CGContextSetRGBFillColor(ctx, 0.98, 0.99, 0.94, 1);
                CGContextFillRect(ctx, cell);
            } else {
                CGContextSetRGBFillColor(ctx, 0.18, 0.42, 0.31, 1);
                CGContextFillRect(ctx, cell);
            }
        }
    }

    // Start / end markers
    CGPoint s = [self centerForCol:self.maze.startCol row:self.maze.startRow];
    CGPoint e = [self centerForCol:self.maze.endCol row:self.maze.endRow];
    CGFloat rad = MIN(cw, ch) * 0.28f;
    CGContextSetRGBFillColor(ctx, 0.16, 0.62, 0.56, 1);
    CGContextFillEllipseInRect(ctx, CGRectMake(s.x - rad, s.y - rad, rad * 2, rad * 2));
    CGContextSetRGBFillColor(ctx, 0.90, 0.22, 0.27, 1);
    CGContextFillEllipseInRect(ctx, CGRectMake(e.x - rad, e.y - rad, rad * 2, rad * 2));

    // Trail
    if (self.trail.count > 1) {
        CGContextSetRGBStrokeColor(ctx, 0.11, 0.21, 0.34, 1);
        CGContextSetLineWidth(ctx, MIN(cw, ch) * 0.28f);
        CGContextSetLineCap(ctx, kCGLineCapRound);
        CGContextSetLineJoin(ctx, kCGLineJoinRound);
        CGContextBeginPath(ctx);
        CGPoint p0 = [self.trail[0] CGPointValue];
        CGContextMoveToPoint(ctx, p0.x, p0.y);
        for (NSUInteger i = 1; i < self.trail.count; i++) {
            CGPoint p = [self.trail[i] CGPointValue];
            CGContextAddLineToPoint(ctx, p.x, p.y);
        }
        CGContextStrokePath(ctx);
    }

    // Player
    CGPoint pl = [self centerForCol:self.playerCol row:self.playerRow];
    CGFloat pr = MIN(cw, ch) * 0.32f;
    CGContextSetRGBFillColor(ctx, 1.0, 0.75, 0.15, 1);
    CGContextFillEllipseInRect(ctx, CGRectMake(pl.x - pr, pl.y - pr, pr * 2, pr * 2));
    CGContextSetRGBStrokeColor(ctx, 0.2, 0.15, 0.05, 1);
    CGContextSetLineWidth(ctx, 2);
    CGContextStrokeEllipseInRect(ctx, CGRectMake(pl.x - pr, pl.y - pr, pr * 2, pr * 2));
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    if (self.finished) return;
    UITouch *t = [touches anyObject];
    CGPoint p = [t locationInView:self];
    NSInteger c, r;
    [self cellForPoint:p col:&c row:&r];
    // Must start near player (or start cell)
    if (labs(c - self.playerCol) <= 1 && labs(r - self.playerRow) <= 1 &&
        [self.maze isCorridorAtCol:c row:r]) {
        self.tracking = YES;
        if (c != self.playerCol || r != self.playerRow) {
            if (![self advanceTowardCol:c row:r]) {
                [self.delegate mazeViewDidHitWall:self];
            }
            [self setNeedsDisplay];
        }
    } else {
        self.tracking = NO;
    }
}

- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event {
    if (!self.tracking || self.finished) return;
    UITouch *t = [touches anyObject];
    CGPoint p = [t locationInView:self];
    NSInteger c, r;
    [self cellForPoint:p col:&c row:&r];
    if (c == self.playerCol && r == self.playerRow) return;
    if (![self.maze isCorridorAtCol:c row:r]) {
        // HARD BLOCK: finger on wall — do not move player through it
        [self.delegate mazeViewDidHitWall:self];
        [self setNeedsDisplay];
        return;
    }
    if (![self advanceTowardCol:c row:r]) {
        [self.delegate mazeViewDidHitWall:self];
    }
    [self setNeedsDisplay];
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event { self.tracking = NO; }
- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event { self.tracking = NO; }

@end
