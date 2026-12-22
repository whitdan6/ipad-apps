#import "RootViewController.h"
#import "ELM327Client.h"

static NSString * const kHostKey = @"voltob_host";
static NSString * const kPortKey = @"voltob_port";
static NSString * const kUseMphKey = @"voltob_use_mph";
static NSString * const kDefaultHost = @"192.168.0.10";
static const NSInteger kDefaultPort = 35000;

@interface RootViewController () <ELM327ClientDelegate>
@property (nonatomic, strong) ELM327Client *client;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *brandLabel;
@property (nonatomic, strong) UILabel *speedValue;
@property (nonatomic, strong) UILabel *speedUnit;
@property (nonatomic, strong) UILabel *rpmValue;
@property (nonatomic, strong) UILabel *coolantValue;
@property (nonatomic, strong) UILabel *socValue;
@property (nonatomic, strong) UILabel *fuelValue;
@property (nonatomic, strong) UILabel *voltValue;
@property (nonatomic, strong) UILabel *modeValue;
@property (nonatomic, strong) UIButton *connectBtn;
@property (nonatomic, strong) UIButton *demoBtn;
@property (nonatomic, strong) NSTimer *demoTimer;
@property (nonatomic, assign) BOOL demoMode;
@property (nonatomic, assign) BOOL useMph;
@end

@implementation RootViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"VoltOBD";
    self.view.backgroundColor = [UIColor colorWithRed:0.05 green:0.08 blue:0.09 alpha:1.0];
    self.useMph = YES;
    if ([[NSUserDefaults standardUserDefaults] objectForKey:kUseMphKey] != nil) {
        self.useMph = [[NSUserDefaults standardUserDefaults] boolForKey:kUseMphKey];
    }

    self.client = [[ELM327Client alloc] init];
    self.client.delegate = self;
    self.client.host = [self savedHost];
    self.client.port = [self savedPort];

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithTitle:@"Adapter"
                style:UIBarButtonItemStylePlain
               target:self
               action:@selector(promptAdapter)];

    [self buildUI];
    [self applyEmptyMetrics];
    [self updateConnectButton];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [UIApplication sharedApplication].idleTimerDisabled = YES;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self stopDemo];
}

- (void)dealloc {
    [self stopDemo];
    [self.client disconnect];
}

- (NSString *)savedHost {
    NSString *h = [[NSUserDefaults standardUserDefaults] stringForKey:kHostKey];
    return (h.length > 0) ? h : kDefaultHost;
}

- (NSInteger)savedPort {
    NSInteger p = [[NSUserDefaults standardUserDefaults] integerForKey:kPortKey];
    return (p > 0) ? p : kDefaultPort;
}

#pragma mark - UI

- (UIColor *)accentGreen {
    return [UIColor colorWithRed:0.35 green:0.82 blue:0.48 alpha:1.0];
}

- (UIColor *)mutedText {
    return [UIColor colorWithWhite:0.55 alpha:1.0];
}

- (UIColor *)cardBG {
    return [UIColor colorWithRed:0.10 green:0.14 blue:0.15 alpha:1.0];
}

- (UILabel *)makeCaption:(NSString *)text {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectZero];
    l.text = text;
    l.font = [UIFont systemFontOfSize:13.0];
    l.textColor = [self mutedText];
    l.textAlignment = NSTextAlignmentCenter;
    return l;
}

- (UILabel *)makeBigValue {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectZero];
    l.font = [UIFont boldSystemFontOfSize:56.0];
    l.textColor = [UIColor whiteColor];
    l.textAlignment = NSTextAlignmentCenter;
    l.adjustsFontSizeToFitWidth = YES;
    l.minimumScaleFactor = 0.5;
    return l;
}

- (UILabel *)makeMidValue {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectZero];
    l.font = [UIFont boldSystemFontOfSize:28.0];
    l.textColor = [UIColor whiteColor];
    l.textAlignment = NSTextAlignmentCenter;
    l.adjustsFontSizeToFitWidth = YES;
    l.minimumScaleFactor = 0.5;
    return l;
}

- (UIView *)makeTile {
    UIView *v = [[UIView alloc] initWithFrame:CGRectZero];
    v.backgroundColor = [self cardBG];
    v.layer.cornerRadius = 10.0;
    v.layer.borderWidth = 1.0;
    v.layer.borderColor = [UIColor colorWithRed:0.16 green:0.22 blue:0.24 alpha:1.0].CGColor;
    [self.view addSubview:v];
    return v;
}

- (void)buildUI {
    CGFloat w = self.view.bounds.size.width;
    CGFloat pad = 16.0;
    CGFloat y = 12.0;

    self.brandLabel = [[UILabel alloc] initWithFrame:CGRectMake(pad, y, w - pad * 2, 28)];
    self.brandLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.brandLabel.text = @"CHEVY VOLT";
    self.brandLabel.font = [UIFont boldSystemFontOfSize:22.0];
    self.brandLabel.textColor = [self accentGreen];
    self.brandLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.brandLabel];
    y += 32;

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(pad, y, w - pad * 2, 22)];
    self.statusLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.statusLabel.font = [UIFont systemFontOfSize:13.0];
    self.statusLabel.textColor = [self mutedText];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.text = @"Join Wi‑Fi ELM327, then Connect";
    self.statusLabel.adjustsFontSizeToFitWidth = YES;
    self.statusLabel.minimumScaleFactor = 0.7;
    [self.view addSubview:self.statusLabel];
    y += 30;

    // Hero speed
    UIView *speedTile = [self makeTile];
    speedTile.frame = CGRectMake(pad, y, w - pad * 2, 150);
    speedTile.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.speedValue = [self makeBigValue];
    self.speedValue.frame = CGRectMake(10, 28, speedTile.bounds.size.width - 20, 70);
    self.speedValue.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.speedValue.text = @"—";
    [speedTile addSubview:self.speedValue];
    self.speedUnit = [self makeCaption:@"MPH"];
    self.speedUnit.frame = CGRectMake(10, 105, speedTile.bounds.size.width - 20, 20);
    self.speedUnit.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.speedUnit.textColor = [self accentGreen];
    self.speedUnit.font = [UIFont boldSystemFontOfSize:14.0];
    [speedTile addSubview:self.speedUnit];
    UILabel *speedCap = [self makeCaption:@"SPEED"];
    speedCap.frame = CGRectMake(10, 8, speedTile.bounds.size.width - 20, 18);
    speedCap.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [speedTile addSubview:speedCap];
    y += 162;

    // Row: RPM | Coolant
    CGFloat half = floor((w - pad * 3) / 2.0);
    UIView *rpmTile = [self makeTile];
    rpmTile.frame = CGRectMake(pad, y, half, 100);
    rpmTile.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleRightMargin;
    UILabel *rpmCap = [self makeCaption:@"RPM"];
    rpmCap.frame = CGRectMake(6, 8, half - 12, 16);
    rpmCap.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [rpmTile addSubview:rpmCap];
    self.rpmValue = [self makeMidValue];
    self.rpmValue.frame = CGRectMake(6, 32, half - 12, 50);
    self.rpmValue.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.rpmValue.text = @"—";
    [rpmTile addSubview:self.rpmValue];

    UIView *coolTile = [self makeTile];
    coolTile.frame = CGRectMake(pad * 2 + half, y, half, 100);
    coolTile.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleLeftMargin;
    UILabel *coolCap = [self makeCaption:@"COOLANT"];
    coolCap.frame = CGRectMake(6, 8, half - 12, 16);
    coolCap.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [coolTile addSubview:coolCap];
    self.coolantValue = [self makeMidValue];
    self.coolantValue.frame = CGRectMake(6, 32, half - 12, 50);
    self.coolantValue.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.coolantValue.text = @"—";
    [coolTile addSubview:self.coolantValue];
    y += 112;

    // Row: SOC | Fuel
    UIView *socTile = [self makeTile];
    socTile.frame = CGRectMake(pad, y, half, 100);
    socTile.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleRightMargin;
    UILabel *socCap = [self makeCaption:@"HV / SOC"];
    socCap.frame = CGRectMake(6, 8, half - 12, 16);
    socCap.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [socTile addSubview:socCap];
    self.socValue = [self makeMidValue];
    self.socValue.frame = CGRectMake(6, 32, half - 12, 50);
    self.socValue.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.socValue.text = @"—";
    [socTile addSubview:self.socValue];

    UIView *fuelTile = [self makeTile];
    fuelTile.frame = CGRectMake(pad * 2 + half, y, half, 100);
    fuelTile.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleLeftMargin;
    UILabel *fuelCap = [self makeCaption:@"FUEL"];
    fuelCap.frame = CGRectMake(6, 8, half - 12, 16);
    fuelCap.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [fuelTile addSubview:fuelCap];
    self.fuelValue = [self makeMidValue];
    self.fuelValue.frame = CGRectMake(6, 32, half - 12, 50);
    self.fuelValue.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.fuelValue.text = @"—";
    [fuelTile addSubview:self.fuelValue];
    y += 112;

    // Row: Module V | Drive hint
    UIView *vTile = [self makeTile];
    vTile.frame = CGRectMake(pad, y, half, 88);
    vTile.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleRightMargin;
    UILabel *vCap = [self makeCaption:@"HV PACK V / A"];
    vCap.frame = CGRectMake(6, 8, half - 12, 16);
    vCap.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [vTile addSubview:vCap];
    self.voltValue = [self makeMidValue];
    self.voltValue.font = [UIFont boldSystemFontOfSize:20.0];
    self.voltValue.frame = CGRectMake(6, 30, half - 12, 42);
    self.voltValue.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.voltValue.numberOfLines = 2;
    self.voltValue.text = @"—";
    [vTile addSubview:self.voltValue];

    UIView *modeTile = [self makeTile];
    modeTile.frame = CGRectMake(pad * 2 + half, y, half, 88);
    modeTile.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleLeftMargin;
    UILabel *modeCap = [self makeCaption:@"MODE / EV RANGE"];
    modeCap.frame = CGRectMake(6, 8, half - 12, 16);
    modeCap.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [modeTile addSubview:modeCap];
    self.modeValue = [[UILabel alloc] initWithFrame:CGRectMake(8, 30, half - 16, 42)];
    self.modeValue.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.modeValue.font = [UIFont systemFontOfSize:14.0];
    self.modeValue.textColor = [UIColor whiteColor];
    self.modeValue.textAlignment = NSTextAlignmentCenter;
    self.modeValue.numberOfLines = 2;
    self.modeValue.adjustsFontSizeToFitWidth = YES;
    self.modeValue.minimumScaleFactor = 0.7;
    self.modeValue.text = @"—";
    [modeTile addSubview:self.modeValue];
    y += 104;

    // Buttons
    CGFloat btnW = floor((w - pad * 3) / 2.0);
    self.connectBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.connectBtn.frame = CGRectMake(pad, y, btnW, 48);
    self.connectBtn.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleRightMargin;
    [self.connectBtn setTitle:@"Connect" forState:UIControlStateNormal];
    [self.connectBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.connectBtn.titleLabel.font = [UIFont boldSystemFontOfSize:17.0];
    self.connectBtn.backgroundColor = [UIColor colorWithRed:0.12 green:0.45 blue:0.28 alpha:1.0];
    self.connectBtn.layer.cornerRadius = 10.0;
    [self.connectBtn addTarget:self action:@selector(toggleConnect) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.connectBtn];

    self.demoBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.demoBtn.frame = CGRectMake(pad * 2 + btnW, y, btnW, 48);
    self.demoBtn.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleLeftMargin;
    [self.demoBtn setTitle:@"Demo UI" forState:UIControlStateNormal];
    [self.demoBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.demoBtn.titleLabel.font = [UIFont boldSystemFontOfSize:17.0];
    self.demoBtn.backgroundColor = [UIColor colorWithRed:0.18 green:0.28 blue:0.35 alpha:1.0];
    self.demoBtn.layer.cornerRadius = 10.0;
    [self.demoBtn addTarget:self action:@selector(toggleDemo) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.demoBtn];
}

- (void)applyEmptyMetrics {
    self.speedValue.text = @"—";
    self.speedUnit.text = self.useMph ? @"MPH" : @"KM/H";
    self.rpmValue.text = @"—";
    self.coolantValue.text = @"—";
    self.socValue.text = @"n/a";
    self.fuelValue.text = @"—";
    self.voltValue.text = @"—";
    self.modeValue.text = @"Waiting for data";
}

- (void)applyMetrics:(NSDictionary *)m {
    if (self.useMph && m[@"speed_mph"]) {
        self.speedValue.text = [NSString stringWithFormat:@"%.0f", [m[@"speed_mph"] doubleValue]];
        self.speedUnit.text = @"MPH";
    } else if (m[@"speed_kph"]) {
        self.speedValue.text = [NSString stringWithFormat:@"%.0f", [m[@"speed_kph"] doubleValue]];
        self.speedUnit.text = @"KM/H";
    }

    if (m[@"rpm"]) {
        self.rpmValue.text = [NSString stringWithFormat:@"%.0f", [m[@"rpm"] doubleValue]];
    }
    if (m[@"coolant_f"]) {
        self.coolantValue.text = [NSString stringWithFormat:@"%ld°F", (long)[m[@"coolant_f"] integerValue]];
    } else if (m[@"coolant_c"]) {
        self.coolantValue.text = [NSString stringWithFormat:@"%ld°C", (long)[m[@"coolant_c"] integerValue]];
    }
    if (m[@"soc_pct"]) {
        self.socValue.text = [NSString stringWithFormat:@"%.0f%%", [m[@"soc_pct"] doubleValue]];
    } else {
        self.socValue.text = @"n/a";
    }
    if (m[@"fuel_pct"]) {
        self.fuelValue.text = [NSString stringWithFormat:@"%.0f%%", [m[@"fuel_pct"] doubleValue]];
    }
    // Prefer HV pack; fall back to 12V module voltage
    if (m[@"hv_pack_v"] || m[@"hv_pack_a"]) {
        NSMutableString *hv = [NSMutableString string];
        if (m[@"hv_pack_v"]) [hv appendFormat:@"%.0f V", [m[@"hv_pack_v"] doubleValue]];
        if (m[@"hv_pack_a"]) {
            if (hv.length) [hv appendString:@"\n"];
            [hv appendFormat:@"%.1f A", [m[@"hv_pack_a"] doubleValue]];
        }
        self.voltValue.text = hv;
    } else if (m[@"module_v"]) {
        self.voltValue.text = [NSString stringWithFormat:@"12V %.1f", [m[@"module_v"] doubleValue]];
    }
    if (m[@"hv_temp_f"] && m[@"coolant_f"] == nil) {
        self.coolantValue.text = [NSString stringWithFormat:@"HV %ld°F", (long)[m[@"hv_temp_f"] integerValue]];
    } else if (m[@"hv_temp_f"] && m[@"coolant_f"]) {
        // Keep coolant primary; HV temp is in docs for next UI pass
    }
    NSMutableString *modeLine = [NSMutableString string];
    if (m[@"hev_mode"]) {
        [modeLine appendString:[m[@"hev_mode"] description]];
    } else if (m[@"drive_hint"]) {
        [modeLine appendString:[m[@"drive_hint"] description]];
    }
    if (m[@"ev_range_mi"]) {
        if (modeLine.length) [modeLine appendString:@"\n"];
        [modeLine appendFormat:@"EV %.0f mi", [m[@"ev_range_mi"] doubleValue]];
    }
    if (modeLine.length) self.modeValue.text = modeLine;
}

- (void)updateConnectButton {
    if (self.client.isConnected) {
        [self.connectBtn setTitle:@"Disconnect" forState:UIControlStateNormal];
        self.connectBtn.backgroundColor = [UIColor colorWithRed:0.55 green:0.18 blue:0.16 alpha:1.0];
    } else {
        [self.connectBtn setTitle:@"Connect" forState:UIControlStateNormal];
        self.connectBtn.backgroundColor = [UIColor colorWithRed:0.12 green:0.45 blue:0.28 alpha:1.0];
    }
}

#pragma mark - Actions

- (void)toggleConnect {
    [self stopDemo];
    if (self.client.isConnected) {
        [self.client disconnect];
        [self applyEmptyMetrics];
        [self updateConnectButton];
        return;
    }
    self.client.host = [self savedHost];
    self.client.port = [self savedPort];
    [self.client connect];
    [self updateConnectButton];
}

- (void)toggleDemo {
    if (self.demoMode) {
        [self stopDemo];
        [self applyEmptyMetrics];
        self.statusLabel.text = @"Demo stopped";
        return;
    }
    if (self.client.isConnected) {
        [self.client disconnect];
        [self updateConnectButton];
    }
    self.demoMode = YES;
    [self.demoBtn setTitle:@"Stop Demo" forState:UIControlStateNormal];
    self.statusLabel.text = @"Demo mode (no adapter)";
    [self demoTick];
    self.demoTimer = [NSTimer scheduledTimerWithTimeInterval:0.8
                                                      target:self
                                                    selector:@selector(demoTick)
                                                    userInfo:nil
                                                     repeats:YES];
}

- (void)stopDemo {
    self.demoMode = NO;
    [self.demoTimer invalidate];
    self.demoTimer = nil;
    [self.demoBtn setTitle:@"Demo UI" forState:UIControlStateNormal];
}

- (void)demoTick {
    double t = [[NSDate date] timeIntervalSince1970];
    NSMutableDictionary *m = [NSMutableDictionary dictionary];
    m[@"speed_mph"] = @(35.0 + 20.0 * sin(t * 0.4));
    m[@"speed_kph"] = @([m[@"speed_mph"] doubleValue] / 0.621371);
    m[@"rpm"] = @(800.0 + 400.0 * fabs(sin(t * 0.7)));
    m[@"coolant_f"] = @(180);
    m[@"coolant_c"] = @(82);
    m[@"soc_pct"] = @(62.0 + 5.0 * sin(t * 0.2));
    m[@"soc_display_pct"] = m[@"soc_pct"];
    m[@"soc_source"] = @"demo 22 8334";
    m[@"fuel_pct"] = @(48);
    m[@"module_v"] = @(14.2);
    m[@"hv_pack_v"] = @(348.0 + 4.0 * sin(t * 0.3));
    m[@"hv_pack_a"] = @(-18.0 + 10.0 * sin(t * 0.5));
    m[@"hv_temp_f"] = @(78);
    m[@"ev_range_mi"] = @(22.0 + 3.0 * sin(t * 0.15));
    m[@"hev_mode"] = ([m[@"rpm"] doubleValue] < 100) ? @"Charge depleting (EV)" : @"Charge sustaining";
    m[@"drive_hint"] = m[@"hev_mode"];
    [self applyMetrics:m];
}

- (void)promptAdapter {
    NSString *msg = [NSString stringWithFormat:
                     @"Wi‑Fi ELM327 only (iOS 9 path).\n\n1) Join the adapter Wi‑Fi AP\n2) Default %@:%ld\n\nEnter host:port",
                     [self savedHost], (long)[self savedPort]];
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Adapter"
                                                                message:msg
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.text = [NSString stringWithFormat:@"%@:%ld", [self savedHost], (long)[self savedPort]];
        tf.keyboardType = UIKeyboardTypeNumbersAndPunctuation;
        tf.autocorrectionType = UITextAutocorrectionTypeNo;
        tf.clearButtonMode = UITextFieldViewModeWhileEditing;
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        NSString *raw = ac.textFields.firstObject.text ?: @"";
        raw = [raw stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        NSArray *parts = [raw componentsSeparatedByString:@":"];
        NSString *host = parts.firstObject;
        NSInteger port = kDefaultPort;
        if (parts.count >= 2) {
            port = [parts[1] integerValue];
        }
        if (host.length == 0) host = kDefaultHost;
        if (port <= 0) port = kDefaultPort;
        [[NSUserDefaults standardUserDefaults] setObject:host forKey:kHostKey];
        [[NSUserDefaults standardUserDefaults] setInteger:port forKey:kPortKey];
        self.client.host = host;
        self.client.port = port;
        self.statusLabel.text = [NSString stringWithFormat:@"Saved %@:%ld", host, (long)port];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:(self.useMph ? @"Use km/h" : @"Use mph")
                                           style:UIAlertActionStyleDefault
                                         handler:^(UIAlertAction *a) {
        self.useMph = !self.useMph;
        [[NSUserDefaults standardUserDefaults] setBool:self.useMph forKey:kUseMphKey];
        self.speedUnit.text = self.useMph ? @"MPH" : @"KM/H";
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

#pragma mark - ELM327ClientDelegate

- (void)elmClient:(ELM327Client *)client didChangeStatus:(NSString *)status connected:(BOOL)connected {
    self.statusLabel.text = status;
    [self updateConnectButton];
    if (!connected && !self.demoMode) {
        // keep last values visible briefly; empty only on explicit disconnect handled elsewhere
    }
}

- (void)elmClient:(ELM327Client *)client didUpdateMetrics:(NSDictionary *)metrics {
    [self applyMetrics:metrics];
}

- (void)elmClient:(ELM327Client *)client didFailWithError:(NSString *)message {
    self.statusLabel.text = message;
    [self updateConnectButton];
}

@end
