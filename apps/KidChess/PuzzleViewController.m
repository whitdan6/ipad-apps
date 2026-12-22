#import "PuzzleViewController.h"
#import "ChessEngine.h"
#import "ChessBoardView.h"
#import "LichessClient.h"

@interface PuzzleViewController () <ChessBoardViewDelegate>
@property (nonatomic, strong) ChessBoardView *boardView;
@property (nonatomic, strong) ChessEngine *engine;

@property (nonatomic, strong) UISegmentedControl *themeSeg;
@property (nonatomic, strong) UISegmentedControl *diffSeg;
@property (nonatomic, strong) UILabel *infoLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *streakLabel;

@property (nonatomic, copy) NSString *puzzleId;
@property (nonatomic, copy) NSString *initialFEN;
@property (nonatomic, strong) NSArray<NSString *> *solution;
@property (nonatomic, assign) NSInteger solutionIndex;
@property (nonatomic, assign) NSInteger streak;
@property (nonatomic, assign) BOOL failedThisPuzzle;
@property (nonatomic, assign) BOOL solvedThisPuzzle;
@end

@implementation PuzzleViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.95 green:0.96 blue:0.98 alpha:1.0];
    self.engine = [[ChessEngine alloc] init];

    CGFloat x = 44;
    CGFloat w = 680;

    self.themeSeg = [[UISegmentedControl alloc] initWithItems:@[@"All", @"Mate in 1", @"Fork", @"Pin", @"Skewer"]];
    self.themeSeg.frame = CGRectMake(x, 16, 440, 34);
    self.themeSeg.selectedSegmentIndex = 0;
    [self.view addSubview:self.themeSeg];

    self.diffSeg = [[UISegmentedControl alloc] initWithItems:@[@"Easiest", @"Easier", @"Normal"]];
    self.diffSeg.frame = CGRectMake(x + 452, 16, 228, 34);
    self.diffSeg.selectedSegmentIndex = 0;
    [self.view addSubview:self.diffSeg];

    self.infoLabel = [[UILabel alloc] initWithFrame:CGRectMake(114, 60, 360, 28)];
    self.infoLabel.font = [UIFont boldSystemFontOfSize:18];
    self.infoLabel.textColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.24 alpha:1.0];
    self.infoLabel.text = @"Loading Daily Puzzle...";
    [self.view addSubview:self.infoLabel];

    self.streakLabel = [[UILabel alloc] initWithFrame:CGRectMake(484, 60, 170, 28)];
    self.streakLabel.font = [UIFont boldSystemFontOfSize:18];
    self.streakLabel.textAlignment = NSTextAlignmentRight;
    self.streakLabel.textColor = [UIColor colorWithRed:0.88 green:0.48 blue:0.08 alpha:1.0];
    self.streakLabel.text = @"Streak: 0";
    [self.view addSubview:self.streakLabel];

    self.boardView = [[ChessBoardView alloc] initWithFrame:CGRectMake(114, 94, 540, 540)];
    self.boardView.delegate = self;
    self.boardView.engine = self.engine;
    [self.view addSubview:self.boardView];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(114, 642, 540, 32)];
    self.statusLabel.font = [UIFont boldSystemFontOfSize:19];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.textColor = [UIColor colorWithRed:0.15 green:0.42 blue:0.75 alpha:1.0];
    [self.view addSubview:self.statusLabel];

    UIButton *dailyBtn = [self btn:@"Daily Puzzle" color:[UIColor colorWithRed:0.20 green:0.48 blue:0.82 alpha:1.0] frame:CGRectMake(114, 686, 128, 46)];
    [dailyBtn addTarget:self action:@selector(loadDailyPuzzle) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:dailyBtn];

    UIButton *hintBtn = [self btn:@"Hint" color:[UIColor colorWithRed:0.88 green:0.55 blue:0.12 alpha:1.0] frame:CGRectMake(252, 686, 120, 46)];
    [hintBtn addTarget:self action:@selector(hintTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:hintBtn];

    UIButton *retryBtn = [self btn:@"Retry" color:[UIColor colorWithRed:0.40 green:0.44 blue:0.52 alpha:1.0] frame:CGRectMake(382, 686, 120, 46)];
    [retryBtn addTarget:self action:@selector(retryTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:retryBtn];

    UIButton *nextBtn = [self btn:@"Next Puzzle" color:[UIColor colorWithRed:0.18 green:0.60 blue:0.36 alpha:1.0] frame:CGRectMake(512, 686, 142, 46)];
    [nextBtn addTarget:self action:@selector(loadNextPuzzle) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:nextBtn];

    [self loadDailyPuzzle];
}

- (UIButton *)btn:(NSString *)title color:(UIColor *)c frame:(CGRect)f {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = f;
    b.backgroundColor = c;
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    b.layer.cornerRadius = 10;
    return b;
}

- (void)loadDailyPuzzle {
    self.infoLabel.text = @"Loading Daily Puzzle...";
    self.statusLabel.text = @"";
    [[LichessClient sharedClient] fetchDailyPuzzleWithCompletion:^(NSDictionary *puzzleData, NSError *error) {
        if (error || !puzzleData[@"puzzle"]) {
            self.infoLabel.text = @"Offline — Check Wi-Fi";
            self.statusLabel.text = error.localizedDescription ?: @"Could not load puzzle.";
            return;
        }
        [self applyPuzzleData:puzzleData isDaily:YES];
    }];
}

- (void)loadNextPuzzle {
    NSArray *angles = @[@"all", @"mateIn1", @"fork", @"pin", @"skewer"];
    NSArray *diffs  = @[@"easiest", @"easier", @"normal"];
    NSString *angle = angles[self.themeSeg.selectedSegmentIndex];
    NSString *diff  = diffs[self.diffSeg.selectedSegmentIndex];

    self.infoLabel.text = @"Loading Puzzle...";
    self.statusLabel.text = @"";
    [[LichessClient sharedClient] fetchNextPuzzleWithDifficulty:diff angle:angle completion:^(NSDictionary *puzzleData, NSError *error) {
        if (error || !puzzleData[@"puzzle"]) {
            self.infoLabel.text = @"Could not load puzzle";
            self.statusLabel.text = error.localizedDescription ?: @"Try again";
            return;
        }
        [self applyPuzzleData:puzzleData isDaily:NO];
    }];
}

- (void)applyPuzzleData:(NSDictionary *)data isDaily:(BOOL)isDaily {
    NSDictionary *p = data[@"puzzle"];
    self.puzzleId = p[@"id"];
    self.initialFEN = p[@"fen"];
    self.solution = p[@"solution"] ?: @[];
    self.solutionIndex = 0;
    self.failedThisPuzzle = NO;
    self.solvedThisPuzzle = NO;

    NSInteger rating = [p[@"rating"] integerValue];
    self.infoLabel.text = [NSString stringWithFormat:@"%@ • Rating %ld", (isDaily ? @"Daily Puzzle" : @"Chess Puzzle"), (long)rating];

    [self setupBoardFromFEN];
}

- (void)setupBoardFromFEN {
    if (!self.initialFEN) return;
    [self.engine loadFEN:self.initialFEN];
    self.solutionIndex = 0;
    self.solvedThisPuzzle = NO;
    self.boardView.engine = self.engine;
    self.boardView.flipped = (self.engine.sideToMove == ChessColorBlack);
    self.boardView.allowedSide = self.engine.sideToMove;
    self.boardView.interactionEnabledForMoves = YES;
    self.boardView.hintSquare = -1;
    [self.boardView refreshBoard];

    self.statusLabel.textColor = [UIColor colorWithRed:0.15 green:0.42 blue:0.75 alpha:1.0];
    self.statusLabel.text = (self.engine.sideToMove == ChessColorWhite) ? @"Find the best move for White!" : @"Find the best move for Black!";
}

- (void)retryTapped {
    [self setupBoardFromFEN];
}

- (void)hintTapped {
    if (self.solvedThisPuzzle || self.solutionIndex >= (NSInteger)self.solution.count) return;
    NSString *expected = self.solution[self.solutionIndex];
    if (expected.length >= 2) {
        self.boardView.hintSquare = [ChessEngine squareFromAlgebraic:[expected substringToIndex:2]];
    }
}

- (void)chessBoard:(ChessBoardView *)board didRequestMoveFrom:(int)fromSq to:(int)toSq promotion:(ChessPieceType)promo {
    if (self.solvedThisPuzzle || self.solutionIndex >= (NSInteger)self.solution.count) return;

    NSString *f = [ChessEngine algebraicFromSquare:fromSq];
    NSString *t = [ChessEngine algebraicFromSquare:toSq];
    NSString *p = @"";
    if (promo == PieceQueen) p = @"q";
    else if (promo == PieceRook) p = @"r";
    else if (promo == PieceBishop) p = @"b";
    else if (promo == PieceKnight) p = @"n";
    NSString *played = [NSString stringWithFormat:@"%@%@%@", f, t, p];

    NSString *expected = self.solution[self.solutionIndex];
    // Allow mate-in-1 alternatives if it's immediate checkmate
    ChessEngine *testSim = [self.engine copy];
    [testSim makeMoveFrom:fromSq to:toSq promotion:promo];
    ChessGameResult simRes = [testSim gameResult];
    BOOL isImmediateMate = (simRes == ChessGameResultCheckmateWhiteWins || simRes == ChessGameResultCheckmateBlackWins);

    if ([played isEqualToString:expected] || isImmediateMate) {
        [self.engine makeMoveFrom:fromSq to:toSq promotion:promo];
        self.solutionIndex++;
        [self.boardView refreshBoard];

        if (isImmediateMate || self.solutionIndex >= (NSInteger)self.solution.count) {
            self.solvedThisPuzzle = YES;
            self.boardView.interactionEnabledForMoves = NO;
            self.statusLabel.textColor = [UIColor colorWithRed:0.12 green:0.58 blue:0.30 alpha:1.0];
            self.statusLabel.text = @"Puzzle Solved! Awesome job!";
            if (!self.failedThisPuzzle) {
                self.streak++;
                self.streakLabel.text = [NSString stringWithFormat:@"Streak: %ld", (long)self.streak];
            }
            [[LichessClient sharedClient] submitPuzzleResult:self.puzzleId win:!self.failedThisPuzzle completion:nil];
            return;
        }

        // Play opponent reply
        self.boardView.interactionEnabledForMoves = NO;
        self.statusLabel.textColor = [UIColor colorWithRed:0.12 green:0.58 blue:0.30 alpha:1.0];
        self.statusLabel.text = @"Good move! Keep going...";

        NSString *reply = self.solution[self.solutionIndex];
        self.solutionIndex++;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.45 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.engine makeUCIMove:reply];
            [self.boardView refreshBoard];
            self.boardView.interactionEnabledForMoves = YES;
            self.statusLabel.textColor = [UIColor colorWithRed:0.15 green:0.42 blue:0.75 alpha:1.0];
            self.statusLabel.text = @"Your turn — find the next move!";
        });
    } else {
        self.failedThisPuzzle = YES;
        self.streak = 0;
        self.streakLabel.text = @"Streak: 0";
        self.statusLabel.textColor = [UIColor colorWithRed:0.80 green:0.22 blue:0.22 alpha:1.0];
        self.statusLabel.text = @"Not quite! Try another move or tap Hint.";
    }
}

@end
