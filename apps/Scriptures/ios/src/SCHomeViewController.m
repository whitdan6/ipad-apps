#import "SCHomeViewController.h"
#import "SCListViewController.h"
#import "SCReaderViewController.h"
#import "SCGolfSetupViewController.h"
#import "SCLibrary.h"

@implementation SCHomeViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Scriptures";
    self.tableView.rowHeight = 58;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 5;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return @"Continue";
    if (section == 1) return @"Practice";
    if (section == 2) return @"Scriptures";
    if (section == 3) return @"Study Helps";
    return @"Music";
}

- (NSString *)kindForSection:(NSInteger)section {
    if (section == 2) return @"scripture";
    if (section == 3) return @"helps";
    return @"music";
}

- (NSArray *)volumesOfKind:(NSString *)kind {
    NSMutableArray *items = [NSMutableArray array];
    for (NSDictionary *volume in [[SCLibrary sharedLibrary] volumes]) {
        if ([volume[@"kind"] isEqualToString:kind]) [items addObject:volume];
    }
    return items;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) return 2;
    if (section == 1) return 1;
    return [self volumesOfKind:[self kindForSection:section]].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"home"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"home"];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    cell.textLabel.font = [UIFont systemFontOfSize:22];
    cell.detailTextLabel.text = nil;
    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            NSDictionary *place = [[SCLibrary sharedLibrary] lastPlace];
            cell.textLabel.text = @"Continue Reading";
            cell.detailTextLabel.text = place[@"title"] ?: @"Nothing opened yet";
        } else {
            cell.textLabel.text = @"Saved Places";
            cell.detailTextLabel.text = [NSString stringWithFormat:@"%lu saved", (unsigned long)[[SCLibrary sharedLibrary] bookmarks].count];
        }
        return cell;
    }
    if (indexPath.section == 1) {
        cell.textLabel.text = @"Scripture Golf";
        cell.detailTextLabel.text = @"Guess the book and chapter";
        return cell;
    }
    NSArray *volumes = [self volumesOfKind:[self kindForSection:indexPath.section]];
    NSDictionary *volume = volumes[indexPath.row];
    cell.textLabel.text = volume[@"title"];
    if ([volume[@"kind"] isEqualToString:@"music"]) {
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%lu songs", (unsigned long)[volume[@"songs"] count]];
    } else if ([volume[@"kind"] isEqualToString:@"helps"]) {
        NSUInteger entries = 0;
        for (NSDictionary *book in volume[@"books"]) entries += [book[@"chapters"] count];
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%lu entries", (unsigned long)entries];
    } else {
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%lu books", (unsigned long)[volume[@"books"] count]];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            NSDictionary *place = [[SCLibrary sharedLibrary] lastPlace];
            if (place[@"file"]) {
                SCReaderViewController *reader = [[SCReaderViewController alloc] initWithPlace:place];
                [self.navigationController pushViewController:reader animated:YES];
            }
        } else {
            SCListViewController *list = [[SCListViewController alloc] initWithBookmarks:YES];
            [self.navigationController pushViewController:list animated:YES];
        }
        return;
    }
    if (indexPath.section == 1) {
        SCGolfSetupViewController *golf = [[SCGolfSetupViewController alloc] init];
        [self.navigationController pushViewController:golf animated:YES];
        return;
    }
    NSArray *volumes = [self volumesOfKind:[self kindForSection:indexPath.section]];
    SCListViewController *list = [[SCListViewController alloc] initWithVolume:volumes[indexPath.row]];
    [self.navigationController pushViewController:list animated:YES];
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

@end
