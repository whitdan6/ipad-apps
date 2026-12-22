#import "LearnViewController.h"
#import "ChessEngine.h"
#import "ChessBoardView.h"

@interface LearnViewController () <ChessBoardViewDelegate>
@property (nonatomic, strong) UISegmentedControl *categorySeg;
@property (nonatomic, strong) UISegmentedControl *lessonSeg;
@property (nonatomic, strong) ChessBoardView *boardView;
@property (nonatomic, strong) ChessEngine *engine;

@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *promptLabel;
@property (nonatomic, strong) UILabel *feedbackLabel;
@property (nonatomic, strong) UIButton *hintBtn;
@property (nonatomic, strong) UIButton *retryBtn;
@property (nonatomic, strong) UIButton *nextBtn;

@property (nonatomic, strong) NSArray<NSDictionary *> *currentLessons;
@property (nonatomic, assign) NSInteger currentLessonIdx;
@property (nonatomic, assign) NSInteger moveStep;

// Coordinate trainer
@property (nonatomic, assign) int targetSquare;
@property (nonatomic, assign) NSInteger coordScore;
@property (nonatomic, assign) NSInteger coordTotal;
@end

@implementation LearnViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.95 green:0.96 blue:0.98 alpha:1.0];
    self.engine = [[ChessEngine alloc] init];

    self.categorySeg = [[UISegmentedControl alloc] initWithItems:@[@"Basics", @"Tactics", @"Openings", @"Endgames", @"Coords"]];
    self.categorySeg.frame = CGRectMake(44, 12, 680, 36);
    self.categorySeg.selectedSegmentIndex = 1; // Default to Tactics so it's immediately engaging!
    [self.categorySeg addTarget:self action:@selector(categoryChanged) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.categorySeg];

    self.lessonSeg = [[UISegmentedControl alloc] initWithItems:@[@"1", @"2", @"3", @"4"]];
    self.lessonSeg.frame = CGRectMake(44, 56, 680, 32);
    [self.lessonSeg addTarget:self action:@selector(lessonChanged) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.lessonSeg];

    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(64, 96, 640, 26)];
    self.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    self.titleLabel.textColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.24 alpha:1.0];
    [self.view addSubview:self.titleLabel];

    self.promptLabel = [[UILabel alloc] initWithFrame:CGRectMake(44, 124, 680, 38)];
    self.promptLabel.font = [UIFont systemFontOfSize:14];
    self.promptLabel.textAlignment = NSTextAlignmentCenter;
    self.promptLabel.textColor = [UIColor darkGrayColor];
    self.promptLabel.numberOfLines = 2;
    [self.view addSubview:self.promptLabel];

    self.boardView = [[ChessBoardView alloc] initWithFrame:CGRectMake(124, 168, 510, 510)];
    self.boardView.delegate = self;
    self.boardView.engine = self.engine;
    [self.view addSubview:self.boardView];

    self.feedbackLabel = [[UILabel alloc] initWithFrame:CGRectMake(44, 686, 360, 42)];
    self.feedbackLabel.font = [UIFont boldSystemFontOfSize:16];
    self.feedbackLabel.numberOfLines = 2;
    self.feedbackLabel.textColor = [UIColor colorWithRed:0.12 green:0.55 blue:0.30 alpha:1.0];
    [self.view addSubview:self.feedbackLabel];

    self.hintBtn = [self btn:@"Hint" color:[UIColor colorWithRed:0.88 green:0.55 blue:0.12 alpha:1.0] frame:CGRectMake(414, 686, 94, 42)];
    [self.hintBtn addTarget:self action:@selector(hintTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.hintBtn];

    self.retryBtn = [self btn:@"Retry" color:[UIColor colorWithRed:0.40 green:0.44 blue:0.52 alpha:1.0] frame:CGRectMake(516, 686, 94, 42)];
    [self.retryBtn addTarget:self action:@selector(retryTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.retryBtn];

    self.nextBtn = [self btn:@"Next" color:[UIColor colorWithRed:0.20 green:0.48 blue:0.82 alpha:1.0] frame:CGRectMake(618, 686, 106, 42)];
    [self.nextBtn addTarget:self action:@selector(nextTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.nextBtn];

    [self categoryChanged];
}

- (UIButton *)btn:(NSString *)title color:(UIColor *)c frame:(CGRect)f {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = f;
    b.backgroundColor = c;
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    b.layer.cornerRadius = 10;
    return b;
}

- (NSArray<NSDictionary *> *)lessonsForCategory:(NSInteger)cat {
    if (cat == 0) {
        // Basics
        return @[
            @{@"short": @"En Passant",
              @"title": @"En Passant (Special Pawn Capture)",
              @"prompt": @"Black just pushed their pawn 2 squares to d5! Capture it 'in passing' by moving your e5 pawn to d6.",
              @"fen": @"4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1",
              @"moves": @[@"e5d6"]},
            @{@"short": @"Knight",
              @"title": @"Knight L-Jump",
              @"prompt": @"Knights jump over pieces in an L-shape (2 + 1). Jump to capture the unprotected black rook!",
              @"fen": @"4k3/2r5/8/8/3N4/8/8/4K3 w - - 0 1",
              @"moves": @[@"d4c6"]},
            @{@"short": @"Bishop",
              @"title": @"Long-Range Bishop",
              @"prompt": @"Bishops control long diagonals. Capture the black knight from across the board!",
              @"fen": @"4k3/6n1/8/8/8/2B5/8/4K3 w - - 0 1",
              @"moves": @[@"c3g7"]},
            @{@"short": @"Castling",
              @"title": @"Castling to Safety",
              @"prompt": @"Move your King 2 squares toward the Rook (e1 to g1) to castle and tuck your King away safely!",
              @"fen": @"4k3/8/8/8/8/8/8/4K2R w K - 0 1",
              @"moves": @[@"e1g1"]},
            @{@"short": @"Escape Check",
              @"title": @"Getting Out of Check",
              @"prompt": @"Your King is in check! You can block, capture the attacker, or move. Capture the checking Rook with your Bishop!",
              @"fen": @"4k3/8/8/8/8/3r4/2B5/3K4 w - - 0 1",
              @"moves": @[@"c2d3"]}
        ];
    } else if (cat == 1) {
        // Tactics
        return @[
            @{@"short": @"Fork",
              @"title": @"Royal Knight Fork",
              @"prompt": @"A Fork attacks two pieces at once! Jump your Knight to c7 to fork the black King AND Queen!",
              @"fen": @"4k3/8/4q3/1N6/8/8/8/6K1 w - - 0 1",
              @"moves": @[@"b5c7", @"e8d8", @"c7e6"]},
            @{@"short": @"Pin",
              @"title": @"The Absolute Pin",
              @"prompt": @"Pin the black Queen to her King! Move your Bishop to b5 (protected by your pawn!) so the Queen is trapped.",
              @"fen": @"4k3/3q4/8/8/P7/8/4B3/6K1 w - - 0 1",
              @"moves": @[@"e2b5", @"e8d8", @"b5d7"]},
            @{@"short": @"Skewer",
              @"title": @"The Skewer",
              @"prompt": @"Attack the King first so he must move, then win the Queen behind him! Check with your Rook on a8.",
              @"fen": @"4k2q/8/8/8/8/8/8/R5K1 w - - 0 1",
              @"moves": @[@"a1a8", @"e8f7", @"a8h8"]},
            @{@"short": @"Back Rank",
              @"title": @"Back-Rank Checkmate",
              @"prompt": @"Black's King is trapped behind its own pawns! Slide your Rook to the back rank for checkmate.",
              @"fen": @"6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1",
              @"moves": @[@"d1d8"]},
            @{@"short": @"Discovery",
              @"title": @"Discovered Attack",
              @"prompt": @"Move your Bishop to c6+ with check—this uncovers your Rook's attack on Black's Queen!",
              @"fen": @"3qk3/8/8/1P1B4/8/8/3R4/6K1 w - - 0 1",
              @"moves": @[@"d5c6", @"e8f7", @"d2d8"]},
            @{@"short": @"Smothered",
              @"title": @"Smothered Mate Pattern",
              @"prompt": @"Sacrifice your Queen on g8+ to force Black's Rook to box in the King, then deliver Smothered Mate with your Knight!",
              @"fen": @"5r1k/6pp/7N/8/8/1Q6/8/6K1 w - - 0 1",
              @"moves": @[@"b3g8", @"f8g8", @"h6f7"]}
        ];
    } else if (cat == 2) {
        // Openings
        return @[
            @{@"short": @"Center",
              @"title": @"Control the Center",
              @"prompt": @"Step 1: Push your King's Pawn (e2-e4) to claim the center, then develop your Knight to f3!",
              @"fen": @"rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
              @"moves": @[@"e2e4", @"e7e5", @"g1f3"]},
            @{@"short": @"Italian",
              @"title": @"The Italian Game",
              @"prompt": @"Develop your Bishop to c4! It eyes Black's weak f7 square—right next to the King.",
              @"fen": @"r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3",
              @"moves": @[@"f1c4", @"f8c5", @"c2c3"]},
            @{@"short": @"Stop Mate",
              @"title": @"Stop Scholar's Mate!",
              @"prompt": @"White is threatening Qxf7#! Defend f7 AND attack the Queen by pushing your pawn to g6!",
              @"fen": @"r1bqkbnr/pppp1ppp/2n5/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR b KQkq - 3 3",
              @"moves": @[@"g7g6", @"h5f3", @"g8f6"]},
            @{@"short": @"Fried Liver",
              @"title": @"Fried Liver Attack",
              @"prompt": @"White's Knight and Bishop team up on f7! Jump Ng5 to attack f7 twice.",
              @"fen": @"r1bqkb1r/pppp1ppp/2n2n2/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4",
              @"moves": @[@"f3g5", @"d7d5", @"e4d5"]}
        ];
    } else {
        // Endgames
        return @[
            @{@"short": @"Queen Mate",
              @"title": @"Queen Checkmate",
              @"prompt": @"Your King helps trap Black's King on the edge. Deliver checkmate with your Queen!",
              @"fen": @"4k3/8/4K3/8/8/8/3Q4/8 w - - 0 1",
              @"moves": @[@"d2d7"]},
            @{@"short": @"Ladder Mate",
              @"title": @"Two-Rook Ladder Mate",
              @"prompt": @"One Rook cuts off the 7th rank; slide the other Rook to the 8th rank for checkmate!",
              @"fen": @"3k4/R7/8/8/8/8/1R6/4K3 w - - 0 1",
              @"moves": @[@"b2b8"]},
            @{@"short": @"Opposition",
              @"title": @"King Opposition",
              @"prompt": @"In King & Pawn endgames, step directly in front of the enemy King (e4) to take the Opposition and win!",
              @"fen": @"8/8/4k3/8/4P3/3K4/8/8 w - - 0 1",
              @"moves": @[@"d3d4", @"e6d6", @"e4e5"]},
            @{@"short": @"Pawn Race",
              @"title": @"Promote Your Passed Pawn!",
              @"prompt": @"Push your passed pawn and promote it to a Queen to win the endgame!",
              @"fen": @"8/4P3/8/8/8/5k2/8/4K3 w - - 0 1",
              @"moves": @[@"e7e8q"]}
        ];
    }
}

- (void)categoryChanged {
    NSInteger cat = self.categorySeg.selectedSegmentIndex;
    BOOL isCoords = (cat == 4);
    self.lessonSeg.hidden = isCoords;
    self.hintBtn.hidden = isCoords;
    self.retryBtn.hidden = isCoords;

    if (isCoords) {
        [self startCoordinateTrainer];
        return;
    }

    self.currentLessons = [self lessonsForCategory:cat];
    [self.lessonSeg removeAllSegments];
    for (NSUInteger i = 0; i < self.currentLessons.count; i++) {
        [self.lessonSeg insertSegmentWithTitle:self.currentLessons[i][@"short"] atIndex:i animated:NO];
    }
    self.lessonSeg.selectedSegmentIndex = 0;
    [self loadLesson:0];
}

- (void)lessonChanged {
    [self loadLesson:self.lessonSeg.selectedSegmentIndex];
}

- (void)loadLesson:(NSInteger)idx {
    if (idx < 0 || idx >= (NSInteger)self.currentLessons.count) return;
    self.currentLessonIdx = idx;
    self.moveStep = 0;
    NSDictionary *lesson = self.currentLessons[idx];

    self.boardView.coordinateTapMode = NO;
    [self.engine loadFEN:lesson[@"fen"]];
    self.boardView.engine = self.engine;
    self.boardView.flipped = (self.engine.sideToMove == ChessColorBlack);
    self.boardView.allowedSide = self.engine.sideToMove;
    self.boardView.interactionEnabledForMoves = YES;
    self.boardView.hintSquare = -1;
    [self.boardView refreshBoard];

    self.titleLabel.text = lesson[@"title"];
    self.promptLabel.text = lesson[@"prompt"];
    self.feedbackLabel.textColor = [UIColor colorWithRed:0.15 green:0.42 blue:0.75 alpha:1.0];
    self.feedbackLabel.text = @"Find the best move on the board!";
    [self.nextBtn setTitle:@"Next" forState:UIControlStateNormal];
}

- (void)startCoordinateTrainer {
    self.boardView.coordinateTapMode = YES;
    [self.engine loadFEN:@"8/8/8/8/8/8/8/8 w - - 0 1"];
    self.boardView.engine = self.engine;
    self.boardView.flipped = NO;
    self.boardView.hintSquare = -1;
    [self.boardView refreshBoard];

    self.coordScore = 0;
    self.coordTotal = 0;
    self.titleLabel.text = @"Board Coordinate Trainer";
    self.feedbackLabel.text = @"Score: 0 / 0";
    self.feedbackLabel.textColor = [UIColor colorWithRed:0.15 green:0.42 blue:0.75 alpha:1.0];
    [self.nextBtn setTitle:@"Restart" forState:UIControlStateNormal];
    [self pickNextCoordinate];
}

- (void)pickNextCoordinate {
    self.targetSquare = arc4random_uniform(64);
    NSString *alg = [ChessEngine algebraicFromSquare:self.targetSquare];
    self.promptLabel.text = [NSString stringWithFormat:@"Tap square  %@ !", alg];
}

- (void)chessBoard:(ChessBoardView *)board didTapSquare:(int)sq {
    self.coordTotal++;
    if (sq == self.targetSquare) {
        self.coordScore++;
        self.feedbackLabel.textColor = [UIColor colorWithRed:0.12 green:0.58 blue:0.30 alpha:1.0];
        self.feedbackLabel.text = [NSString stringWithFormat:@"Yes! %@!  Score: %ld / %ld", [ChessEngine algebraicFromSquare:sq], (long)self.coordScore, (long)self.coordTotal];
        self.boardView.hintSquare = sq;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            self.boardView.hintSquare = -1;
            [self pickNextCoordinate];
        });
    } else {
        self.feedbackLabel.textColor = [UIColor colorWithRed:0.80 green:0.22 blue:0.22 alpha:1.0];
        self.feedbackLabel.text = [NSString stringWithFormat:@"That was %@. Try again! (%ld/%ld)", [ChessEngine algebraicFromSquare:sq], (long)self.coordScore, (long)self.coordTotal];
    }
}

- (void)chessBoard:(ChessBoardView *)board didRequestMoveFrom:(int)fromSq to:(int)toSq promotion:(ChessPieceType)promo {
    NSDictionary *lesson = self.currentLessons[self.currentLessonIdx];
    NSArray<NSString *> *moves = lesson[@"moves"];
    if (self.moveStep >= (NSInteger)moves.count) return;

    NSString *f = [ChessEngine algebraicFromSquare:fromSq];
    NSString *t = [ChessEngine algebraicFromSquare:toSq];
    NSString *p = @"";
    if (promo == PieceQueen) p = @"q";
    else if (promo == PieceRook) p = @"r";
    else if (promo == PieceBishop) p = @"b";
    else if (promo == PieceKnight) p = @"n";
    NSString *played = [NSString stringWithFormat:@"%@%@%@", f, t, p];

    NSString *expected = moves[self.moveStep];
    ChessEngine *sim = [self.engine copy];
    [sim makeMoveFrom:fromSq to:toSq promotion:promo];
    ChessGameResult simRes = [sim gameResult];
    BOOL isMate = (simRes == ChessGameResultCheckmateWhiteWins || simRes == ChessGameResultCheckmateBlackWins);

    if ([played isEqualToString:expected] || isMate) {
        [self.engine makeMoveFrom:fromSq to:toSq promotion:promo];
        self.moveStep++;
        [self.boardView refreshBoard];

        if (isMate || self.moveStep >= (NSInteger)moves.count) {
            self.boardView.interactionEnabledForMoves = NO;
            self.feedbackLabel.textColor = [UIColor colorWithRed:0.12 green:0.58 blue:0.30 alpha:1.0];
            self.feedbackLabel.text = @"Lesson Complete! Great job!";
            return;
        }

        // Play opponent's scripted reply
        NSString *reply = moves[self.moveStep];
        self.moveStep++;
        self.boardView.interactionEnabledForMoves = NO;
        self.feedbackLabel.textColor = [UIColor colorWithRed:0.12 green:0.58 blue:0.30 alpha:1.0];
        self.feedbackLabel.text = @"Nice move! Keep going...";
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.45 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.engine makeUCIMove:reply];
            [self.boardView refreshBoard];
            if (self.moveStep >= (NSInteger)moves.count) {
                self.feedbackLabel.text = @"Lesson Complete! Great job!";
            } else {
                self.boardView.interactionEnabledForMoves = YES;
                self.feedbackLabel.textColor = [UIColor colorWithRed:0.15 green:0.42 blue:0.75 alpha:1.0];
                self.feedbackLabel.text = @"Your turn — finish the tactic!";
            }
        });
    } else {
        self.feedbackLabel.textColor = [UIColor colorWithRed:0.80 green:0.22 blue:0.22 alpha:1.0];
        self.feedbackLabel.text = @"Not the best move! Try again or tap Hint.";
    }
}

- (void)hintTapped {
    if (self.categorySeg.selectedSegmentIndex == 4) return;
    NSDictionary *lesson = self.currentLessons[self.currentLessonIdx];
    NSArray<NSString *> *moves = lesson[@"moves"];
    if (self.moveStep < (NSInteger)moves.count) {
        NSString *m = moves[self.moveStep];
        if (m.length >= 2) {
            self.boardView.hintSquare = [ChessEngine squareFromAlgebraic:[m substringToIndex:2]];
        }
    }
}

- (void)retryTapped {
    if (self.categorySeg.selectedSegmentIndex == 4) {
        [self startCoordinateTrainer];
    } else {
        [self loadLesson:self.currentLessonIdx];
    }
}

- (void)nextTapped {
    if (self.categorySeg.selectedSegmentIndex == 4) {
        [self startCoordinateTrainer];
    } else {
        NSInteger next = (self.currentLessonIdx + 1) % self.currentLessons.count;
        self.lessonSeg.selectedSegmentIndex = next;
        [self loadLesson:next];
    }
}

@end
