#import "LPOfflineViewController.h"
#import "LPDownloadManager.h"
#import "LPPlayerViewController.h"

@interface LPOfflineViewController ()
@property (nonatomic, copy) NSString *category;
@property (nonatomic, copy) NSString *token;
@property (nonatomic, strong) NSArray *items;
@end
@implementation LPOfflineViewController
- (id)initWithCategory:(NSString *)category token:(NSString *)token { self = [super initWithStyle:UITableViewStylePlain]; if (self) { self.category = category; self.token = token; self.title = category; } return self; }
- (void)viewWillAppear:(BOOL)animated { [super viewWillAppear:animated]; NSMutableArray *matches = [NSMutableArray array]; for (NSDictionary *item in [LPDownloadManager sharedManager].downloads) { if (![item[@"state"] isEqualToString:@"complete"]) continue; NSString *type = item[@"type"]; BOOL match = ([self.category isEqualToString:@"Movies"] && [type isEqualToString:@"movie"]) || ([self.category isEqualToString:@"TV Shows"] && [type isEqualToString:@"episode"]) || ([self.category isEqualToString:@"Music"] && [type isEqualToString:@"track"]) || ([self.category isEqualToString:@"Audiobooks"] && ![type isEqualToString:@"movie"] && ![type isEqualToString:@"episode"] && ![type isEqualToString:@"track"]); if (match) [matches addObject:item]; } self.items = matches; [self.tableView reloadData]; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.items.count; }
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath { static NSString *reuse = @"Offline"; UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:reuse]; if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:reuse]; NSDictionary *item = self.items[indexPath.row]; cell.backgroundColor = [UIColor colorWithWhite:0.08 alpha:1.0]; cell.textLabel.textColor = [UIColor whiteColor]; cell.detailTextLabel.textColor = [UIColor colorWithWhite:0.6 alpha:1.0]; cell.textLabel.text = item[@"title"]; cell.detailTextLabel.text = item[@"show"] ?: item[@"artist"]; return cell; }
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath { NSDictionary *item = self.items[indexPath.row]; [self.navigationController pushViewController:[[LPPlayerViewController alloc] initWithMediaPath:item[@"mediaPath"] title:item[@"title"] token:self.token] animated:YES]; }
@end
