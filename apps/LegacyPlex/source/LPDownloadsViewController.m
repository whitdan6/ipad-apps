#import "LPDownloadsViewController.h"
#import "LPDownloadManager.h"

@implementation LPDownloadsViewController

- (void)viewDidLoad { [super viewDidLoad]; self.title = @"Downloads"; self.tableView.backgroundColor = [UIColor colorWithWhite:0.06 alpha:1.0]; self.tableView.separatorColor = [UIColor colorWithWhite:0.20 alpha:1.0]; self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(reload)]; }
- (void)viewWillAppear:(BOOL)animated { [super viewWillAppear:animated]; [self.tableView reloadData]; }
- (void)reload { [self.tableView reloadData]; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return [LPDownloadManager sharedManager].downloads.count; }
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath { static NSString *reuse = @"Download"; UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:reuse]; if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:reuse]; NSDictionary *item = [LPDownloadManager sharedManager].downloads[indexPath.row]; cell.backgroundColor = [UIColor colorWithWhite:0.09 alpha:1.0]; cell.textLabel.textColor = [UIColor whiteColor]; cell.detailTextLabel.textColor = [UIColor colorWithWhite:0.60 alpha:1.0]; cell.textLabel.text = item[@"title"] ?: @"Plex item"; NSString *state = item[@"state"] ?: @"unknown"; cell.detailTextLabel.text = [state isEqualToString:@"complete"] ? @"Available offline" : ([state isEqualToString:@"downloading"] ? [NSString stringWithFormat:@"Downloading %.0f%%", [item[@"progress"] doubleValue] * 100.0] : (item[@"error"] ?: @"Download failed")); return cell; }
- (NSString *)tableView:(UITableView *)tableView titleForDeleteConfirmationButtonForRowAtIndexPath:(NSIndexPath *)indexPath { return @"Remove"; }
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)style forRowAtIndexPath:(NSIndexPath *)indexPath { if (style == UITableViewCellEditingStyleDelete) { NSDictionary *item = [LPDownloadManager sharedManager].downloads[indexPath.row]; [[LPDownloadManager sharedManager] removeDownload:item]; [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic]; } }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section { return [LPDownloadManager sharedManager].downloads.count ? @"Stored on this iPad" : @"No downloads yet"; }
@end
