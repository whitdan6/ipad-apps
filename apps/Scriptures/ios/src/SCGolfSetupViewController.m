#import "SCGolfSetupViewController.h"
#import "SCGolfPlayViewController.h"

@interface SCGolfSetupViewController ()
@property (nonatomic, assign) NSInteger players;
@property (nonatomic, assign) NSInteger holes;
@property (nonatomic, copy) NSString *scope;
@property (nonatomic, assign) BOOL hints;
@property (nonatomic, strong) NSArray *scopes;
@end

@implementation SCGolfSetupViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Scripture Golf";
    self.players = 1;
    self.holes = 9;
    self.scope = @"all";
    self.hints = YES;
    self.scopes = @[
        @[@"all", @"All scriptures"],
        @[@"ot", @"Old Testament"],
        @[@"nt", @"New Testament"],
        @[@"bofm", @"Book of Mormon"],
        @[@"dc", @"Doctrine and Covenants"],
        @[@"pgp", @"Pearl of Great Price"]
    ];
    self.tableView.rowHeight = 52;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 5;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return @"Players";
    if (section == 1) return @"Holes";
    if (section == 2) return @"Scriptures";
    if (section == 3) return @"Chapter hints";
    return nil;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (section == 4) return @"A verse appears without its reference. Guess the book, then the chapter. Every guess is a stroke. Lowest score wins.";
    return nil;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) return 4;
    if (section == 1) return 2;
    if (section == 2) return self.scopes.count;
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"setup"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"setup"];
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.textLabel.font = [UIFont systemFontOfSize:20];
    cell.textLabel.textColor = [UIColor blackColor];
    if (indexPath.section == 0) {
        NSInteger count = indexPath.row + 1;
        cell.textLabel.text = count == 1 ? @"1 player" : [NSString stringWithFormat:@"%ld players", (long)count];
        cell.accessoryType = self.players == count ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    } else if (indexPath.section == 1) {
        NSInteger holes = indexPath.row == 0 ? 9 : 18;
        cell.textLabel.text = [NSString stringWithFormat:@"%ld holes", (long)holes];
        cell.accessoryType = self.holes == holes ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    } else if (indexPath.section == 2) {
        NSArray *scope = self.scopes[indexPath.row];
        cell.textLabel.text = scope[1];
        cell.accessoryType = [self.scope isEqualToString:scope[0]] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    } else if (indexPath.section == 3) {
        cell.textLabel.text = @"Say higher or lower";
        cell.accessoryType = self.hints ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    } else {
        cell.textLabel.text = @"Start round";
        cell.textLabel.textColor = [UIColor colorWithRed:0.16 green:0.36 blue:0.70 alpha:1.0];
        cell.textLabel.font = [UIFont boldSystemFontOfSize:22];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 0) self.players = indexPath.row + 1;
    else if (indexPath.section == 1) self.holes = indexPath.row == 0 ? 9 : 18;
    else if (indexPath.section == 2) self.scope = self.scopes[indexPath.row][0];
    else if (indexPath.section == 3) self.hints = !self.hints;
    else {
        SCGolfPlayViewController *play = [[SCGolfPlayViewController alloc] initWithPlayers:self.players
                                                                                   holes:self.holes
                                                                                   scope:self.scope
                                                                                   hints:self.hints];
        [self.navigationController pushViewController:play animated:YES];
        return;
    }
    [self.tableView reloadData];
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

@end
