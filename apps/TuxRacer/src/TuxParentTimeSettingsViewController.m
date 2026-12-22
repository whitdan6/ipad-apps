#import "TuxParentTimeSettingsViewController.h"
#import "TimeLimitManager.h"

@interface TuxParentTimeSettingsViewController ()
@property (nonatomic, strong) UISegmentedControl *limitSeg;
@property (nonatomic, strong) UILabel *usageLabel;
@end

@implementation TuxParentTimeSettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.95 green:0.96 blue:0.98 alpha:1.0];

    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 60)];
    header.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    header.backgroundColor = [UIColor colorWithRed:0.05 green:0.07 blue:0.12 alpha:1.0];
    [self.view addSubview:header];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 14, 300, 32)];
    title.text = @"Parent Settings";
    title.textColor = [UIColor whiteColor];
    title.font = [UIFont boldSystemFontOfSize:22];
    [header addSubview:title];

    UIButton *doneBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    doneBtn.frame = CGRectMake(header.bounds.size.width - 100, 14, 80, 32);
    doneBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [doneBtn setTitle:@"Done" forState:UIControlStateNormal];
    [doneBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    doneBtn.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    [doneBtn addTarget:self action:@selector(closeTapped) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:doneBtn];

    CGFloat w = MIN(600, self.view.bounds.size.width - 40);
    CGFloat x = (self.view.bounds.size.width - w) * 0.5;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(x, 88, w, 240)];
    card.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
    card.backgroundColor = [UIColor whiteColor];
    card.layer.cornerRadius = 12;
    card.layer.borderColor = [UIColor colorWithWhite:0.85 alpha:1.0].CGColor;
    card.layer.borderWidth = 1.0;
    [self.view addSubview:card];

    UILabel *sec = [[UILabel alloc] initWithFrame:CGRectMake(20, 16, w - 40, 26)];
    sec.text = @"Tux Racer — Daily Time Limit";
    sec.font = [UIFont boldSystemFontOfSize:18];
    sec.textColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.24 alpha:1.0];
    [card addSubview:sec];

    self.limitSeg = [[UISegmentedControl alloc] initWithItems:@[@"30 min", @"45 min", @"60 min", @"90 min", @"Unlimited"]];
    self.limitSeg.frame = CGRectMake(20, 52, w - 40, 36);
    NSInteger curLim = [TimeLimitManager sharedManager].dailyLimitMinutes;
    NSInteger selIdx = 2;
    if (curLim == 30) selIdx = 0;
    else if (curLim == 45) selIdx = 1;
    else if (curLim == 60) selIdx = 2;
    else if (curLim == 90) selIdx = 3;
    else if (curLim <= 0) selIdx = 4;
    self.limitSeg.selectedSegmentIndex = selIdx;
    [self.limitSeg addTarget:self action:@selector(limitChanged) forControlEvents:UIControlEventValueChanged];
    [card addSubview:self.limitSeg];

    self.usageLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 100, w - 40, 24)];
    self.usageLabel.font = [UIFont systemFontOfSize:15];
    self.usageLabel.textColor = [UIColor darkGrayColor];
    [card addSubview:self.usageLabel];
    [self refreshUsageLabel];

    CGFloat bw = (w - 64) / 3.0;
    UIButton *bonusBtn = [self pillButton:@"+15 Min Today" color:[UIColor colorWithRed:0.20 green:0.48 blue:0.80 alpha:1.0] frame:CGRectMake(20, 144, bw, 42)];
    [bonusBtn addTarget:self action:@selector(bonusTapped) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:bonusBtn];

    UIButton *resetBtn = [self pillButton:@"Reset Today" color:[UIColor colorWithRed:0.85 green:0.52 blue:0.12 alpha:1.0] frame:CGRectMake(32 + bw, 144, bw, 42)];
    [resetBtn addTarget:self action:@selector(resetTapped) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:resetBtn];

    UIButton *pinBtn = [self pillButton:@"Change PIN" color:[UIColor colorWithRed:0.35 green:0.38 blue:0.45 alpha:1.0] frame:CGRectMake(44 + bw * 2, 144, bw, 42)];
    [pinBtn addTarget:self action:@selector(changePINTapped) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:pinBtn];

    UILabel *note = [[UILabel alloc] initWithFrame:CGRectMake(20, 198, w - 40, 28)];
    note.text = @"If time expires mid-race, the player can finish the current run before locking.";
    note.font = [UIFont systemFontOfSize:13];
    note.textColor = [UIColor grayColor];
    note.textAlignment = NSTextAlignmentCenter;
    [card addSubview:note];
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscape;
}

- (UIButton *)pillButton:(NSString *)title color:(UIColor *)color frame:(CGRect)f {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = f;
    b.backgroundColor = color;
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    b.layer.cornerRadius = 8;
    return b;
}

- (void)refreshUsageLabel {
    TimeLimitManager *tm = [TimeLimitManager sharedManager];
    NSInteger usedMin = tm.usedSecondsToday / 60;
    self.usageLabel.text = [NSString stringWithFormat:@"Used today: %ld min  •  Remaining: %@", (long)usedMin, [tm formattedRemainingTime]];
}

- (void)limitChanged {
    NSInteger vals[5] = {30, 45, 60, 90, 0};
    [TimeLimitManager sharedManager].dailyLimitMinutes = vals[self.limitSeg.selectedSegmentIndex];
    [self refreshUsageLabel];
    if (self.onSettingsChanged) self.onSettingsChanged();
}

- (void)bonusTapped {
    [[TimeLimitManager sharedManager] grantBonusMinutes:15];
    [self refreshUsageLabel];
    if (self.onSettingsChanged) self.onSettingsChanged();
}

- (void)resetTapped {
    [[TimeLimitManager sharedManager] resetTodayUsage];
    [self refreshUsageLabel];
    if (self.onSettingsChanged) self.onSettingsChanged();
}

- (void)changePINTapped {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Change Parent PIN"
                                                               message:@"Enter a new 4-digit PIN:"
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.keyboardType = UIKeyboardTypeNumberPad;
        tf.secureTextEntry = YES;
        tf.placeholder = @"New PIN";
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *p = ac.textFields.firstObject.text;
        if (p.length >= 4) {
            [[TimeLimitManager sharedManager] setParentPIN:p];
        }
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)closeTapped {
    __weak typeof(self) weakSelf = self;
    [self dismissViewControllerAnimated:YES completion:^{
        if (weakSelf.onDismissed) weakSelf.onDismissed();
    }];
}

@end
