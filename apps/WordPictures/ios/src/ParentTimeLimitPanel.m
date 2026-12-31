#import "ParentTimeLimitPanel.h"
#import "TimeLimitManager.h"

@interface ParentTimeLimitPanel () <UITextFieldDelegate>
@property (nonatomic, weak) UIViewController *host;
@property (nonatomic, strong) UITextField *sharedField;
@property (nonatomic, strong) UITextField *appField;
@property (nonatomic, strong) UISwitch *timerSwitch;
@property (nonatomic, strong) UILabel *usageLabel;
@end

@implementation ParentTimeLimitPanel

- (instancetype)initWithFrame:(CGRect)frame title:(NSString *)title host:(UIViewController *)host {
    self = [super initWithFrame:frame];
    if (self) {
        self.host = host;
        self.backgroundColor = [UIColor whiteColor];
        self.layer.cornerRadius = 12;
        self.layer.borderColor = [UIColor colorWithWhite:0.85 alpha:1.0].CGColor;
        self.layer.borderWidth = 1.0;

        CGFloat w = frame.size.width;
        UILabel *sec = [[UILabel alloc] initWithFrame:CGRectMake(20, 14, w - 40, 24)];
        sec.text = title.length ? title : @"Daily Time Limits";
        sec.font = [UIFont boldSystemFontOfSize:18];
        sec.textColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.24 alpha:1.0];
        [self addSubview:sec];

        UILabel *sharedLbl = [[UILabel alloc] initWithFrame:CGRectMake(20, 46, w - 160, 28)];
        sharedLbl.text = @"Shared day (minutes)";
        sharedLbl.font = [UIFont systemFontOfSize:15];
        [self addSubview:sharedLbl];

        self.sharedField = [self minuteField:CGRectMake(w - 130, 44, 110, 32)];
        [self addSubview:self.sharedField];

        UILabel *appLbl = [[UILabel alloc] initWithFrame:CGRectMake(20, 86, w - 160, 28)];
        appLbl.text = @"This app cap (minutes)";
        appLbl.font = [UIFont systemFontOfSize:15];
        [self addSubview:appLbl];

        self.appField = [self minuteField:CGRectMake(w - 130, 84, 110, 32)];
        [self addSubview:self.appField];

        UILabel *timerLbl = [[UILabel alloc] initWithFrame:CGRectMake(20, 124, w - 100, 28)];
        timerLbl.text = @"Timer for this app";
        timerLbl.font = [UIFont systemFontOfSize:15];
        [self addSubview:timerLbl];

        self.timerSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(w - 72, 122, 51, 31)];
        [self.timerSwitch addTarget:self action:@selector(timerSwitchChanged) forControlEvents:UIControlEventValueChanged];
        [self addSubview:self.timerSwitch];

        UILabel *hint = [[UILabel alloc] initWithFrame:CGRectMake(20, 158, w - 40, 32)];
        hint.text = @"Off makes this app unlimited and leaves the shared day alone.";
        hint.font = [UIFont systemFontOfSize:12];
        hint.textColor = [UIColor grayColor];
        hint.numberOfLines = 2;
        [self addSubview:hint];

        self.usageLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 192, w - 40, 36)];
        self.usageLabel.font = [UIFont systemFontOfSize:14];
        self.usageLabel.textColor = [UIColor darkGrayColor];
        self.usageLabel.numberOfLines = 2;
        [self addSubview:self.usageLabel];

        CGFloat bw = (w - 64) / 3.0;
        UIButton *bonusBtn = [self pillButton:@"+15 Min Today" color:[UIColor colorWithRed:0.20 green:0.48 blue:0.80 alpha:1.0] frame:CGRectMake(20, 236, bw, 42)];
        [bonusBtn addTarget:self action:@selector(bonusTapped) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:bonusBtn];

        UIButton *resetBtn = [self pillButton:@"Reset Today" color:[UIColor colorWithRed:0.85 green:0.52 blue:0.12 alpha:1.0] frame:CGRectMake(32 + bw, 236, bw, 42)];
        [resetBtn addTarget:self action:@selector(resetTapped) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:resetBtn];

        UIButton *pinBtn = [self pillButton:@"Change PIN" color:[UIColor colorWithRed:0.35 green:0.38 blue:0.45 alpha:1.0] frame:CGRectMake(44 + bw * 2, 236, bw, 42)];
        [pinBtn addTarget:self action:@selector(changePINTapped) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:pinBtn];

        UILabel *note = [[UILabel alloc] initWithFrame:CGRectMake(20, 286, w - 40, 40)];
        note.text = @"This app stops when its cap or the shared day is used up, unless its timer is off.";
        note.font = [UIFont systemFontOfSize:12];
        note.textColor = [UIColor grayColor];
        note.textAlignment = NSTextAlignmentCenter;
        note.numberOfLines = 2;
        [self addSubview:note];

        [self refresh];
    }
    return self;
}

- (UITextField *)minuteField:(CGRect)frame {
    UITextField *tf = [[UITextField alloc] initWithFrame:frame];
    tf.borderStyle = UITextBorderStyleRoundedRect;
    tf.keyboardType = UIKeyboardTypeNumberPad;
    tf.textAlignment = NSTextAlignmentCenter;
    tf.delegate = self;
    tf.placeholder = @"0";
    [tf addTarget:self action:@selector(fieldChanged) forControlEvents:UIControlEventEditingDidEnd];
    return tf;
}

- (UIButton *)pillButton:(NSString *)title color:(UIColor *)color frame:(CGRect)f {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = f;
    b.backgroundColor = color;
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    b.layer.cornerRadius = 8;
    return b;
}

- (NSInteger)parsedMinutes:(NSString *)text {
    NSString *trim = [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (trim.length == 0) return 0;
    NSInteger v = [trim integerValue];
    if (v < 0) v = 0;
    if (v > 1440) v = 1440;
    return v;
}

- (void)refresh {
    TimeLimitManager *tm = [TimeLimitManager sharedManager];
    self.sharedField.text = [NSString stringWithFormat:@"%ld", (long)tm.sharedDailyLimitMinutes];
    self.appField.text = [NSString stringWithFormat:@"%ld", (long)tm.dailyLimitMinutes];
    self.timerSwitch.on = tm.appTimerEnabled;
    NSInteger appUsed = tm.usedSecondsToday / 60;
    self.usageLabel.text = [NSString stringWithFormat:@"This app used today: %ld min\nRemaining: %@", (long)appUsed, [tm formattedRemainingTime]];
}

- (void)applyFields {
    TimeLimitManager *tm = [TimeLimitManager sharedManager];
    tm.sharedDailyLimitMinutes = [self parsedMinutes:self.sharedField.text];
    tm.dailyLimitMinutes = [self parsedMinutes:self.appField.text];
    tm.appTimerEnabled = self.timerSwitch.on;
    [self refresh];
    if (self.onChanged) self.onChanged();
}

- (void)fieldChanged {
    [self applyFields];
}

- (void)timerSwitchChanged {
    [self applyFields];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    [self applyFields];
    return YES;
}

- (void)bonusTapped {
    [self applyFields];
    [[TimeLimitManager sharedManager] grantBonusMinutes:15];
    [self refresh];
    if (self.onChanged) self.onChanged();
}

- (void)resetTapped {
    [self applyFields];
    [[TimeLimitManager sharedManager] resetTodayUsage];
    [self refresh];
    if (self.onChanged) self.onChanged();
}

- (void)changePINTapped {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Change Parent PIN"
                                                               message:@"This PIN is shared by the kids apps. Enter a new 4-digit PIN:"
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.keyboardType = UIKeyboardTypeNumberPad;
        tf.secureTextEntry = YES;
        tf.placeholder = @"New PIN";
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        (void)action;
        NSString *p = ac.textFields.firstObject.text;
        if (p.length >= 4) {
            [[TimeLimitManager sharedManager] setParentPIN:p];
        }
    }]];
    [self.host presentViewController:ac animated:YES completion:nil];
}

@end
