#import "MenuViewController.h"
#import "LobbyViewController.h"
#import "GameViewController.h"
#import "MapSelectViewController.h"
#import "JNBAssets.h"
#import <QuartzCore/QuartzCore.h>

@implementation MenuViewController {
    UIImageView *_bg;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscape;
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.08 green:0.10 blue:0.16 alpha:1];

    [[JNBAssets shared] loadFromBundle];

    _bg = [[UIImageView alloc] initWithFrame:self.view.bounds];
    _bg.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _bg.contentMode = UIViewContentModeScaleAspectFill;
    _bg.layer.magnificationFilter = kCAFilterNearest;
    _bg.layer.minificationFilter = kCAFilterNearest;
    _bg.image = [JNBAssets shared].menuBackground;
    _bg.alpha = _bg.image ? 0.55 : 0;
    [self.view addSubview:_bg];

    UIView *dim = [[UIView alloc] initWithFrame:self.view.bounds];
    dim.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    dim.backgroundColor = [UIColor colorWithWhite:0 alpha:0.35];
    [self.view addSubview:dim];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectZero];
    title.text = @"Jump n Bump";
    title.textColor = [UIColor colorWithRed:1.0 green:0.92 blue:0.35 alpha:1];
    title.font = [UIFont boldSystemFontOfSize:44];
    title.textAlignment = NSTextAlignmentCenter;
    title.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:title];

    UILabel *sub = [[UILabel alloc] initWithFrame:CGRectZero];
    sub.text = @"Original sprites & level from jumpnbump.js / classic DAT.\nStomp other bunnies — Host or Join on LAN.";
    sub.textColor = [UIColor colorWithWhite:0.95 alpha:1];
    sub.font = [UIFont systemFontOfSize:17];
    sub.numberOfLines = 2;
    sub.textAlignment = NSTextAlignmentCenter;
    sub.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:sub];

    UIButton *solo = [self makeButton:@"Solo vs AI" action:@selector(startSolo) color:[UIColor colorWithRed:0.18 green:0.55 blue:0.32 alpha:1]];
    UIButton *host = [self makeButton:@"Host LAN" action:@selector(startHost) color:[UIColor colorWithRed:0.18 green:0.40 blue:0.72 alpha:1]];
    UIButton *join = [self makeButton:@"Join LAN" action:@selector(startJoin) color:[UIColor colorWithRed:0.62 green:0.38 blue:0.16 alpha:1]];
    UIButton *mapBtn = [self makeButton:@"Map" action:@selector(chooseMap) color:[UIColor colorWithRed:0.32 green:0.28 blue:0.55 alpha:1]];
    mapBtn.tag = 77;
    mapBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    mapBtn.titleLabel.adjustsFontSizeToFitWidth = YES;
    mapBtn.titleLabel.minimumScaleFactor = 0.7;

    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectZero];
    hint.text = @"LAN uses Multipeer (same Wi‑Fi / hotspot) · up to 4 players · empty slots = AI";
    hint.textColor = [UIColor colorWithWhite:0.85 alpha:1];
    hint.font = [UIFont systemFontOfSize:13];
    hint.textAlignment = NSTextAlignmentCenter;
    hint.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:hint];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[solo, host, join, mapBtn]];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.distribution = UIStackViewDistributionFillEqually;
    row.spacing = 14;
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:row];

    NSDictionary *views = @{ @"title": title, @"sub": sub, @"row": row, @"hint": hint };
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-40-[title]-40-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-48-[sub]-48-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-56-[row]-56-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-40-[hint]-40-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-80-[title]-16-[sub]-40-[row(56)]-20-[hint]" options:0 metrics:nil views:views]];
}

- (UIButton *)makeButton:(NSString *)title action:(SEL)action color:(UIColor *)color {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    [b setTitle:title forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [b setTitleColor:[UIColor colorWithWhite:1 alpha:0.7] forState:UIControlStateHighlighted];
    b.backgroundColor = color;
    b.layer.cornerRadius = 12;
    [b addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    UIButton *mapBtn = (UIButton *)[self.view viewWithTag:77];
    NSString *title = [NSString stringWithFormat:@"Map: %@", [JNBAssets titleForMapId:[JNBAssets selectedMapId]]];
    [mapBtn setTitle:title forState:UIControlStateNormal];
}

- (void)chooseMap {
    MapSelectViewController *m = [[MapSelectViewController alloc] init];
    [self.navigationController pushViewController:m animated:YES];
}

- (void)startSolo {
    [[JNBAssets shared] loadMapId:[JNBAssets selectedMapId]];
    GameViewController *g = [[GameViewController alloc] initWithMode:JNBPlayModeSolo
                                                             mySlot:0
                                                        humanSlots:1
                                                         winScore:10];
    [self.navigationController pushViewController:g animated:YES];
}

- (void)startHost {
    LobbyViewController *lobby = [[LobbyViewController alloc] initAsHost:YES];
    [self.navigationController pushViewController:lobby animated:YES];
}

- (void)startJoin {
    LobbyViewController *lobby = [[LobbyViewController alloc] initAsHost:NO];
    [self.navigationController pushViewController:lobby animated:YES];
}

@end
