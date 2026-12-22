#import "MenuViewController.h"
#import "GameViewController.h"
#import "LobbyViewController.h"

static NSString *const kTeamNames[] = { @"Green", @"Blue", @"Red", @"Cyan", @"Yellow", @"Magenta" };
static const int kTeamSizes[] = { 100, 200, 400, 800, 1000, 1500, 2000 };
static const int kTimeouts[] = { 30, 60, 120, 180, 300, 600 };
static NSString *const kTimeoutLabels[] = { @"30 Seconds", @"1 Minute", @"2 Minutes", @"3 Minutes", @"5 Minutes", @"10 Minutes" };
static NSString *const kMapNames[] = {
    @"Random", @"Pine", @"White Ovals", @"Pine 2", @"Backing Pine", @"Empty", @"Arch Linux",
    @"Red Line Bits", @"Oval", @"Inverted Oval", @"Liquid Wars", @"Symmetry", @"Small Maze",
    @"Green Silhouettes", @"Red Triangles", @"Liquid Wars Soup", @"Green Rectangles", @"Green",
    @"Eye", @"Dots", @"Big Dots", @"Diamonds", @"Purple Curves", @"Sharp Squiggle", @"Dividers",
    @"Back and Forth", @"Jagged Boxes", @"Wavy", @"Nests", @"Red", @"Gaps", @"Medium Maze",
    @"Big Maze", @"Medium Maze 2", @"Medium Maze 3", @"Team Colours", @"Stars", @"Skull",
    @"ABC", @"Eyes", @"Mandelbrot", @"Crossword", @"Safari", @"Smilies", @"Stained Glass",
    @"Circles", @"Shapes"
};

@interface MenuViewController () <UIPickerViewDataSource, UIPickerViewDelegate>
@property (nonatomic, strong) UIPickerView *picker;
@property (nonatomic, assign) NSInteger teamIndex;
@property (nonatomic, assign) NSInteger mapIndex;
@property (nonatomic, assign) NSInteger timeoutIndex;
@property (nonatomic, assign) NSInteger sizeIndex;
@end

@implementation MenuViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.07 green:0.12 blue:0.18 alpha:1];
    self.teamIndex = 0;
    self.mapIndex = 0;
    self.timeoutIndex = 2;
    self.sizeIndex = 2;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectZero];
    title.text = @"Liquid Wars";
    title.textColor = [UIColor colorWithRed:0.35 green:0.95 blue:0.75 alpha:1];
    title.font = [UIFont boldSystemFontOfSize:42];
    title.textAlignment = NSTextAlignmentCenter;
    title.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:title];

    UILabel *sub = [[UILabel alloc] initWithFrame:CGRectZero];
    sub.text = @"Touch to guide your army. Surround enemies to convert them.";
    sub.textColor = [UIColor colorWithWhite:0.85 alpha:1];
    sub.font = [UIFont systemFontOfSize:16];
    sub.numberOfLines = 2;
    sub.textAlignment = NSTextAlignmentCenter;
    sub.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:sub];

    self.picker = [[UIPickerView alloc] initWithFrame:CGRectZero];
    self.picker.dataSource = self;
    self.picker.delegate = self;
    self.picker.backgroundColor = [UIColor colorWithWhite:0.14 alpha:1];
    self.picker.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.picker];
    [self.picker selectRow:self.timeoutIndex inComponent:2 animated:NO];
    [self.picker selectRow:self.sizeIndex inComponent:3 animated:NO];

    UIButton *solo = [self makeButton:@"Solo vs AI" action:@selector(startSolo) color:[UIColor colorWithRed:0.12 green:0.55 blue:0.40 alpha:1]];
    UIButton *host = [self makeButton:@"Host LAN" action:@selector(startHost) color:[UIColor colorWithRed:0.15 green:0.40 blue:0.70 alpha:1]];
    UIButton *join = [self makeButton:@"Join LAN" action:@selector(startJoin) color:[UIColor colorWithRed:0.55 green:0.35 blue:0.15 alpha:1]];

    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectZero];
    hint.text = @"LAN uses Multipeer (same Wi‑Fi/hotspot) · empty teams = AI · no ads";
    hint.textColor = [UIColor colorWithWhite:0.82 alpha:1];
    hint.font = [UIFont systemFontOfSize:13];
    hint.textAlignment = NSTextAlignmentCenter;
    hint.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:hint];

    UIStackView *row = nil;
    if ([UIStackView class]) {
        row = [[UIStackView alloc] initWithArrangedSubviews:@[solo, host, join]];
        row.axis = UILayoutConstraintAxisHorizontal;
        row.distribution = UIStackViewDistributionFillEqually;
        row.spacing = 12;
        row.translatesAutoresizingMaskIntoConstraints = NO;
        [self.view addSubview:row];
    } else {
        /* iOS 9 has UIStackView (iOS 9.0+) — always available here. */
        row = [[UIStackView alloc] initWithArrangedSubviews:@[solo, host, join]];
        row.axis = UILayoutConstraintAxisHorizontal;
        row.distribution = UIStackViewDistributionFillEqually;
        row.spacing = 12;
        row.translatesAutoresizingMaskIntoConstraints = NO;
        [self.view addSubview:row];
    }

    NSDictionary *views = @{ @"title": title, @"sub": sub, @"picker": self.picker, @"row": row, @"hint": hint };
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-24-[title]-24-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-40-[sub]-40-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-16-[picker]-16-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-40-[row]-40-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-24-[hint]-24-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-40-[title]-10-[sub]-12-[picker(200)]-18-[row(52)]-14-[hint]" options:0 metrics:nil views:views]];
}

- (UIButton *)makeButton:(NSString *)title action:(SEL)action color:(UIColor *)color {
    /* Custom avoids UIButtonTypeSystem blue tint fighting white titles on dark UI. */
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    [b setTitle:title forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [b setTitleColor:[UIColor colorWithWhite:0.9 alpha:1] forState:UIControlStateHighlighted];
    b.backgroundColor = color;
    b.layer.cornerRadius = 10;
    b.clipsToBounds = YES;
    [b addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (NSString *)pickerTitleForRow:(NSInteger)row component:(NSInteger)component {
    if (component == 0) return kTeamNames[row];
    if (component == 1) return kMapNames[row];
    if (component == 2) return kTimeoutLabels[row];
    return [NSString stringWithFormat:@"%d", kTeamSizes[row]];
}

- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView { return 4; }

- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    if (component == 0) return 6;
    if (component == 1) return 47;
    if (component == 2) return 6;
    return 7;
}

/* viewForRow forces light labels — titleForRow uses system dark text (invisible on dark bg). */
- (UIView *)pickerView:(UIPickerView *)pickerView viewForRow:(NSInteger)row forComponent:(NSInteger)component reusingView:(UIView *)view {
    UILabel *label = (UILabel *)view;
    if (![label isKindOfClass:[UILabel class]]) {
        label = [[UILabel alloc] initWithFrame:CGRectZero];
        label.textAlignment = NSTextAlignmentCenter;
        label.adjustsFontSizeToFitWidth = YES;
        label.minimumScaleFactor = 0.6;
    }
    label.font = [UIFont systemFontOfSize:(component == 1 ? 15 : 17)];
    label.textColor = [UIColor whiteColor];
    label.backgroundColor = [UIColor clearColor];
    label.text = [self pickerTitleForRow:row component:component];
    return label;
}

- (CGFloat)pickerView:(UIPickerView *)pickerView rowHeightForComponent:(NSInteger)component {
    return 36;
}

- (CGFloat)pickerView:(UIPickerView *)pickerView widthForComponent:(NSInteger)component {
    CGFloat w = pickerView.bounds.size.width;
    if (w < 10) w = 700;
    if (component == 0) return w * 0.18;
    if (component == 1) return w * 0.42;
    if (component == 2) return w * 0.22;
    return w * 0.18;
}

- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component {
    if (component == 0) self.teamIndex = row;
    else if (component == 1) self.mapIndex = row;
    else if (component == 2) self.timeoutIndex = row;
    else self.sizeIndex = row;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscape;
}

- (BOOL)shouldAutorotate { return YES; }

- (void)startSolo {
    int map = (self.mapIndex == 0) ? -1 : (int)(self.mapIndex - 1);
    int seed = (int)llabs((long long)[[NSDate date] timeIntervalSince1970] * 1000);
    GameViewController *game = [[GameViewController alloc] initSoloWithTeam:(int)self.teamIndex
                                                                        map:map
                                                                       seed:seed
                                                                       dots:kTeamSizes[self.sizeIndex]
                                                                  timeLimit:kTimeouts[self.timeoutIndex]];
    [self.navigationController pushViewController:game animated:YES];
}

- (void)startHost {
    LobbyViewController *lobby = [[LobbyViewController alloc] initAsHost:YES
                                                               teamIndex:self.teamIndex
                                                                mapIndex:self.mapIndex
                                                           timeoutIndex:self.timeoutIndex
                                                               sizeIndex:self.sizeIndex];
    [self.navigationController pushViewController:lobby animated:YES];
}

- (void)startJoin {
    LobbyViewController *lobby = [[LobbyViewController alloc] initAsHost:NO
                                                               teamIndex:self.teamIndex
                                                                mapIndex:self.mapIndex
                                                           timeoutIndex:self.timeoutIndex
                                                               sizeIndex:self.sizeIndex];
    [self.navigationController pushViewController:lobby animated:YES];
}

@end
