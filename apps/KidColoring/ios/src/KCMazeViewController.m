#import "KCMazeViewController.h"
#import "KCMazeView.h"
#import "KCMazeModel.h"
#import "KCProgress.h"
#import "TimeLimitManager.h"

@interface KCMazeViewController () <KCMazeViewDelegate>
@property (nonatomic, strong) KCMazeView *mazeView;
@property (nonatomic, strong) UILabel *hint;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, assign) NSInteger mazeIndex;
@property (nonatomic, copy) NSArray *mazes;
@end

@implementation KCMazeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.11 green:0.23 blue:0.37 alpha:1];
    self.mazes = [KCMazeModel allMazes];
    self.mazeIndex = MIN([KCProgress shared].unlockedMaze, (NSInteger)self.mazes.count - 1);

    UIButton *home = [UIButton buttonWithType:UIButtonTypeSystem];
    [home setTitle:@"⌂ Home" forState:UIControlStateNormal];
    [home setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    home.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    home.frame = CGRectMake(12, 16, 100, 40);
    [home addTarget:self action:@selector(goHome) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:home];

    UIButton *reset = [UIButton buttonWithType:UIButtonTypeSystem];
    [reset setTitle:@"Reset" forState:UIControlStateNormal];
    [reset setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    reset.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    reset.frame = CGRectMake(self.view.bounds.size.width - 100, 16, 90, 40);
    reset.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [reset addTarget:self action:@selector(resetMaze) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:reset];

    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(110, 16, self.view.bounds.size.width - 220, 40)];
    self.titleLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.titleLabel.textColor = [UIColor whiteColor];
    self.titleLabel.font = [UIFont boldSystemFontOfSize:22];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.titleLabel];

    self.hint = [[UILabel alloc] initWithFrame:CGRectMake(16, 56, self.view.bounds.size.width - 32, 28)];
    self.hint.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.hint.textColor = [UIColor colorWithWhite:1 alpha:0.9];
    self.hint.font = [UIFont systemFontOfSize:16];
    self.hint.textAlignment = NSTextAlignmentCenter;
    self.hint.text = @"Drag along corridors only — walls block!";
    [self.view addSubview:self.hint];

    CGFloat top = 92;
    CGFloat side = 16;
    CGFloat size = MIN(self.view.bounds.size.width - side * 2, self.view.bounds.size.height - top - 24);
    self.mazeView = [[KCMazeView alloc] initWithFrame:CGRectMake((self.view.bounds.size.width - size) / 2, top, size, size)];
    self.mazeView.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin |
                                     UIViewAutoresizingFlexibleHeight | UIViewAutoresizingFlexibleWidth;
    self.mazeView.delegate = self;
    self.mazeView.layer.cornerRadius = 12;
    self.mazeView.clipsToBounds = YES;
    [self.view addSubview:self.mazeView];

    [self loadCurrentMaze];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = YES;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = NO;
}

- (void)goHome { [self dismissViewControllerAnimated:YES completion:nil]; }

- (void)resetMaze { [self.mazeView resetPlayer]; self.hint.text = @"Drag along corridors only — walls block!"; }

- (void)loadCurrentMaze {
    if (self.mazeIndex < 0 || self.mazeIndex >= (NSInteger)self.mazes.count) self.mazeIndex = 0;
    KCMazeModel *m = self.mazes[self.mazeIndex];
    self.mazeView.maze = m;
    self.titleLabel.text = [NSString stringWithFormat:@"%@ (%ld/%lu)", m.name, (long)(self.mazeIndex + 1), (unsigned long)self.mazes.count];
    self.hint.text = @"Start on green · finish on red · walls block!";
}

- (void)mazeViewDidHitWall:(id)mazeView {
    self.hint.text = @"Wall! Stay in the path corridors.";
}

- (void)mazeViewDidReachEnd:(id)mazeView {
    KCProgress *p = [KCProgress shared];
    [p addStar];
    if (self.mazeIndex == p.unlockedMaze && p.unlockedMaze < (NSInteger)self.mazes.count - 1) {
        p.unlockedMaze += 1;
        [p save];
    }
    // Coloring sheets unlock via letter TRACE only (unique A–Z, 1h window).
    NSString *msg = [NSString stringWithFormat:@"Maze clear! ★  Next maze unlocked. Trace letters to open coloring sheets."];
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"You did it!"
                                                                message:msg
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"Next maze" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        if (self.mazeIndex < (NSInteger)self.mazes.count - 1 && self.mazeIndex < [KCProgress shared].unlockedMaze) {
            self.mazeIndex += 1;
        }
        [self loadCurrentMaze];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Home" style:UIAlertActionStyleCancel handler:^(UIAlertAction *a) {
        [self goHome];
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

@end
