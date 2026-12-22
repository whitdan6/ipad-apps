#import "ParentSettingsViewController.h"
#import "LichessClient.h"
#import "TimeLimitManager.h"
#import <CoreImage/CoreImage.h>

@interface ParentSettingsViewController ()
@property (nonatomic, strong) UITextField *tokenField;
@property (nonatomic, strong) UILabel *accountStatusLabel;
@property (nonatomic, strong) UISwitch *internetSwitch;
@property (nonatomic, strong) UISwitch *friendsSwitch;
@property (nonatomic, strong) UISegmentedControl *limitSeg;
@property (nonatomic, strong) UILabel *usageLabel;
@end

@implementation ParentSettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.95 green:0.96 blue:0.98 alpha:1.0];

    // Header
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 60)];
    header.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    header.backgroundColor = [UIColor colorWithRed:0.16 green:0.32 blue:0.55 alpha:1.0];
    [self.view addSubview:header];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 14, 400, 32)];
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

    CGFloat w = MIN(660, self.view.bounds.size.width - 48);
    CGFloat x = (self.view.bounds.size.width - w) * 0.5;
    CGFloat y = 84;

    // Section 1: Lichess Account Token
    UIView *card1 = [self cardWithFrame:CGRectMake(x, y, w, 224)];
    [self.view addSubview:card1];

    UILabel *s1 = [self sectionLabel:@"Lichess Account (Parent-Entered API Token)" frame:CGRectMake(20, 14, w - 40, 26)];
    [card1 addSubview:s1];

    CGFloat leftW = w - 180;
    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectMake(20, 44, leftW, 44)];
    hint.text = @"Scan the QR code with your phone to open Lichess with the right permissions, then paste the token below:";
    hint.font = [UIFont systemFontOfSize:13];
    hint.textColor = [UIColor darkGrayColor];
    hint.numberOfLines = 3;
    [card1 addSubview:hint];

    self.tokenField = [[UITextField alloc] initWithFrame:CGRectMake(20, 96, leftW, 40)];
    self.tokenField.borderStyle = UITextBorderStyleRoundedRect;
    self.tokenField.placeholder = @"Paste Lichess API token (lip_...)";
    self.tokenField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.tokenField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.tokenField.secureTextEntry = YES;
    self.tokenField.text = [LichessClient sharedClient].apiToken;
    [card1 addSubview:self.tokenField];

    UIButton *verifyBtn = [self pillButton:@"Verify & Sign In" color:[UIColor colorWithRed:0.15 green:0.55 blue:0.32 alpha:1.0] frame:CGRectMake(20, 148, 160, 40)];
    [verifyBtn addTarget:self action:@selector(verifyTokenTapped) forControlEvents:UIControlEventTouchUpInside];
    [card1 addSubview:verifyBtn];

    UIButton *signOutBtn = [self pillButton:@"Sign Out" color:[UIColor colorWithRed:0.75 green:0.25 blue:0.25 alpha:1.0] frame:CGRectMake(190, 148, 110, 40)];
    [signOutBtn addTarget:self action:@selector(signOutTapped) forControlEvents:UIControlEventTouchUpInside];
    [card1 addSubview:signOutBtn];

    self.accountStatusLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 192, leftW, 24)];
    self.accountStatusLabel.font = [UIFont boldSystemFontOfSize:14];
    [card1 addSubview:self.accountStatusLabel];
    [self refreshAccountLabel];

    // QR Code on right side of card1
    NSString *tokenURL = @"https://lichess.org/account/oauth/token/create?scopes[]=challenge:read&scopes[]=challenge:write&scopes[]=puzzle:read&scopes[]=puzzle:write&scopes[]=board:play&description=KidChess";
    UIImageView *qrView = [[UIImageView alloc] initWithFrame:CGRectMake(w - 146, 46, 126, 126)];
    qrView.image = [self qrImageForString:tokenURL size:252];
    qrView.layer.magnificationFilter = kCAFilterNearest;
    qrView.layer.borderColor = [UIColor colorWithWhite:0.85 alpha:1.0].CGColor;
    qrView.layer.borderWidth = 1.0;
    qrView.layer.cornerRadius = 6;
    qrView.layer.masksToBounds = YES;
    [card1 addSubview:qrView];

    UILabel *qrCap = [[UILabel alloc] initWithFrame:CGRectMake(w - 150, 176, 134, 34)];
    qrCap.text = @"Scan on phone\nto get API token";
    qrCap.font = [UIFont systemFontOfSize:11];
    qrCap.textColor = [UIColor darkGrayColor];
    qrCap.textAlignment = NSTextAlignmentCenter;
    qrCap.numberOfLines = 2;
    [card1 addSubview:qrCap];

    y += 240;

    // Section 2: Kid Safety Controls
    UIView *card2 = [self cardWithFrame:CGRectMake(x, y, w, 130)];
    [self.view addSubview:card2];

    [card2 addSubview:[self sectionLabel:@"Kid Safety (Chat is Always Disabled)" frame:CGRectMake(20, 14, w - 40, 26)]];

    UILabel *l1 = [[UILabel alloc] initWithFrame:CGRectMake(20, 50, w - 100, 28)];
    l1.text = @"Allow Playing People on the Internet (Rapid/Classical)";
    l1.font = [UIFont systemFontOfSize:16];
    [card2 addSubview:l1];

    self.internetSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(w - 72, 48, 51, 31)];
    self.internetSwitch.on = [LichessClient sharedClient].allowInternetPlay;
    [self.internetSwitch addTarget:self action:@selector(switchesChanged) forControlEvents:UIControlEventValueChanged];
    [card2 addSubview:self.internetSwitch];

    UILabel *l2 = [[UILabel alloc] initWithFrame:CGRectMake(20, 88, w - 100, 28)];
    l2.text = @"Allow Friend Challenges";
    l2.font = [UIFont systemFontOfSize:16];
    [card2 addSubview:l2];

    self.friendsSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(w - 72, 86, 51, 31)];
    self.friendsSwitch.on = [LichessClient sharedClient].allowFriendChallenges;
    [self.friendsSwitch addTarget:self action:@selector(switchesChanged) forControlEvents:UIControlEventValueChanged];
    [card2 addSubview:self.friendsSwitch];

    y += 148;

    // Section 3: Daily Time Limit
    UIView *card3 = [self cardWithFrame:CGRectMake(x, y, w, 210)];
    [self.view addSubview:card3];

    [card3 addSubview:[self sectionLabel:@"Daily Time Limit" frame:CGRectMake(20, 14, w - 40, 26)]];

    self.limitSeg = [[UISegmentedControl alloc] initWithItems:@[@"30 min", @"45 min", @"60 min", @"90 min", @"Unlimited"]];
    self.limitSeg.frame = CGRectMake(20, 48, w - 40, 36);
    NSInteger curLim = [TimeLimitManager sharedManager].dailyLimitMinutes;
    NSInteger selIdx = 2;
    if (curLim == 30) selIdx = 0;
    else if (curLim == 45) selIdx = 1;
    else if (curLim == 60) selIdx = 2;
    else if (curLim == 90) selIdx = 3;
    else if (curLim <= 0) selIdx = 4;
    self.limitSeg.selectedSegmentIndex = selIdx;
    [self.limitSeg addTarget:self action:@selector(limitChanged) forControlEvents:UIControlEventValueChanged];
    [card3 addSubview:self.limitSeg];

    self.usageLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 94, w - 40, 24)];
    self.usageLabel.font = [UIFont systemFontOfSize:15];
    self.usageLabel.textColor = [UIColor darkGrayColor];
    [card3 addSubview:self.usageLabel];
    [self refreshUsageLabel];

    UIButton *bonusBtn = [self pillButton:@"+15 Min Today" color:[UIColor colorWithRed:0.20 green:0.48 blue:0.80 alpha:1.0] frame:CGRectMake(20, 136, 150, 40)];
    [bonusBtn addTarget:self action:@selector(bonusTapped) forControlEvents:UIControlEventTouchUpInside];
    [card3 addSubview:bonusBtn];

    UIButton *resetBtn = [self pillButton:@"Reset Today" color:[UIColor colorWithRed:0.85 green:0.52 blue:0.12 alpha:1.0] frame:CGRectMake(184, 136, 140, 40)];
    [resetBtn addTarget:self action:@selector(resetTapped) forControlEvents:UIControlEventTouchUpInside];
    [card3 addSubview:resetBtn];

    UIButton *pinBtn = [self pillButton:@"Change PIN" color:[UIColor colorWithRed:0.35 green:0.38 blue:0.45 alpha:1.0] frame:CGRectMake(338, 136, 140, 40)];
    [pinBtn addTarget:self action:@selector(changePINTapped) forControlEvents:UIControlEventTouchUpInside];
    [card3 addSubview:pinBtn];
}

- (UIView *)cardWithFrame:(CGRect)f {
    UIView *v = [[UIView alloc] initWithFrame:f];
    v.backgroundColor = [UIColor whiteColor];
    v.layer.cornerRadius = 12;
    v.layer.borderColor = [UIColor colorWithWhite:0.85 alpha:1.0].CGColor;
    v.layer.borderWidth = 1.0;
    return v;
}

- (UILabel *)sectionLabel:(NSString *)text frame:(CGRect)f {
    UILabel *l = [[UILabel alloc] initWithFrame:f];
    l.text = text;
    l.font = [UIFont boldSystemFontOfSize:17];
    l.textColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.24 alpha:1.0];
    return l;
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

- (void)refreshAccountLabel {
    LichessClient *lc = [LichessClient sharedClient];
    if ([lc isSignedIn]) {
        self.accountStatusLabel.text = [NSString stringWithFormat:@"Signed in as @%@", lc.signedInUsername];
        self.accountStatusLabel.textColor = [UIColor colorWithRed:0.12 green:0.55 blue:0.28 alpha:1.0];
    } else {
        self.accountStatusLabel.text = @"Guest Mode (not signed in)";
        self.accountStatusLabel.textColor = [UIColor darkGrayColor];
    }
}

- (void)refreshUsageLabel {
    TimeLimitManager *tm = [TimeLimitManager sharedManager];
    NSInteger usedMin = tm.usedSecondsToday / 60;
    self.usageLabel.text = [NSString stringWithFormat:@"Used today: %ld min  •  Remaining: %@", (long)usedMin, [tm formattedRemainingTime]];
}

- (void)verifyTokenTapped {
    [self.view endEditing:YES];
    NSString *tok = [self.tokenField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (tok.length == 0) {
        self.accountStatusLabel.text = @"Please paste a token first.";
        self.accountStatusLabel.textColor = [UIColor redColor];
        return;
    }
    self.accountStatusLabel.text = @"Checking token...";
    self.accountStatusLabel.textColor = [UIColor darkGrayColor];

    LichessClient *lc = [LichessClient sharedClient];
    lc.apiToken = tok;
    [lc fetchAccountWithCompletion:^(NSDictionary *account, NSError *error) {
        if (error || !account[@"username"]) {
            lc.signedInUsername = @"";
            self.accountStatusLabel.text = error.localizedDescription ?: @"Invalid token";
            self.accountStatusLabel.textColor = [UIColor redColor];
        } else {
            lc.signedInUsername = account[@"username"];
            [lc saveSettings];
            [self refreshAccountLabel];
            if (self.onSettingsChanged) self.onSettingsChanged();
        }
    }];
}

- (void)signOutTapped {
    LichessClient *lc = [LichessClient sharedClient];
    lc.apiToken = @"";
    lc.signedInUsername = @"";
    [lc saveSettings];
    [lc stopEventStream];
    self.tokenField.text = @"";
    [self refreshAccountLabel];
    if (self.onSettingsChanged) self.onSettingsChanged();
}

- (void)switchesChanged {
    LichessClient *lc = [LichessClient sharedClient];
    lc.allowInternetPlay = self.internetSwitch.on;
    lc.allowFriendChallenges = self.friendsSwitch.on;
    [lc saveSettings];
    if (self.onSettingsChanged) self.onSettingsChanged();
}

- (void)limitChanged {
    NSInteger vals[5] = {30, 45, 60, 90, 0};
    [TimeLimitManager sharedManager].dailyLimitMinutes = vals[self.limitSeg.selectedSegmentIndex];
    [self refreshUsageLabel];
}

- (void)bonusTapped {
    [[TimeLimitManager sharedManager] grantBonusMinutes:15];
    [self refreshUsageLabel];
}

- (void)resetTapped {
    [[TimeLimitManager sharedManager] resetTodayUsage];
    [self refreshUsageLabel];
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

- (UIImage *)qrImageForString:(NSString *)str size:(CGFloat)size {
    NSData *data = [str dataUsingEncoding:NSUTF8StringEncoding];
    CIFilter *filter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
    [filter setValue:data forKey:@"inputMessage"];
    [filter setValue:@"M" forKey:@"inputCorrectionLevel"];
    CIImage *ciImg = filter.outputImage;
    if (!ciImg) return nil;
    CGFloat scale = size / ciImg.extent.size.width;
    CIImage *scaled = [ciImg imageByApplyingTransform:CGAffineTransformMakeScale(scale, scale)];
    CIContext *ctx = [CIContext contextWithOptions:nil];
    CGImageRef cgImg = [ctx createCGImage:scaled fromRect:scaled.extent];
    UIImage *img = [UIImage imageWithCGImage:cgImg];
    CGImageRelease(cgImg);
    return img;
}

- (void)closeTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
