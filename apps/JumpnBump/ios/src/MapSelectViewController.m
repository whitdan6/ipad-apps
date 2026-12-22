#import "MapSelectViewController.h"
#import "JNBAssets.h"

@interface MapSelectViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UITableView *table;
@end

@implementation MapSelectViewController

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscape;
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.08 green:0.10 blue:0.16 alpha:1];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectZero];
    title.text = @"Choose Map";
    title.textColor = [UIColor colorWithRed:1.0 green:0.92 blue:0.35 alpha:1];
    title.font = [UIFont boldSystemFontOfSize:32];
    title.textAlignment = NSTextAlignmentCenter;
    title.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:title];

    UILabel *sub = [[UILabel alloc] initWithFrame:CGRectZero];
    sub.text = @"Classic Jump n Bump has one official level.\njumpnbump.js ships extra community maps — pick one below.";
    sub.textColor = [UIColor colorWithWhite:0.92 alpha:1];
    sub.font = [UIFont systemFontOfSize:15];
    sub.numberOfLines = 2;
    sub.textAlignment = NSTextAlignmentCenter;
    sub.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:sub];

    self.table = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.table.dataSource = self;
    self.table.delegate = self;
    self.table.backgroundColor = [UIColor colorWithWhite:0.14 alpha:1];
    self.table.separatorColor = [UIColor colorWithWhite:0.35 alpha:1];
    self.table.translatesAutoresizingMaskIntoConstraints = NO;
    [self.table registerClass:[UITableViewCell class] forCellReuseIdentifier:@"map"];
    [self.view addSubview:self.table];

    UIButton *back = [UIButton buttonWithType:UIButtonTypeCustom];
    [back setTitle:@"Back" forState:UIControlStateNormal];
    [back setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    back.backgroundColor = [UIColor colorWithWhite:0.28 alpha:1];
    back.layer.cornerRadius = 8;
    back.translatesAutoresizingMaskIntoConstraints = NO;
    [back addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:back];

    NSDictionary *views = @{ @"title": title, @"sub": sub, @"table": self.table, @"back": back };
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-24-[title]-24-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-24-[sub]-24-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-24-[table]-24-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-40-[back(120)]" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-28-[title]-8-[sub]-10-[table]-12-[back(44)]-16-|" options:0 metrics:nil views:views]];
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    (void)tableView; (void)section;
    return (NSInteger)[JNBAssets availableMaps].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"map" forIndexPath:indexPath];
    NSDictionary *m = [JNBAssets availableMaps][indexPath.row];
    BOOL sel = [m[@"id"] isEqualToString:[JNBAssets selectedMapId]];
    cell.backgroundColor = sel ? [UIColor colorWithRed:0.18 green:0.40 blue:0.28 alpha:1]
                               : [UIColor colorWithWhite:0.18 alpha:1];
    cell.textLabel.textColor = [UIColor colorWithWhite:0.98 alpha:1];
    cell.textLabel.font = [UIFont boldSystemFontOfSize:18];
    cell.textLabel.text = sel ? [NSString stringWithFormat:@"%@  ✓", m[@"title"]] : m[@"title"];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *m = [JNBAssets availableMaps][indexPath.row];
    [JNBAssets setSelectedMapId:m[@"id"]];
    [[JNBAssets shared] loadMapId:m[@"id"]];
    [tableView reloadData];
}

@end
