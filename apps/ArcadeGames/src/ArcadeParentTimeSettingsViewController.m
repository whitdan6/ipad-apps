#import "ArcadeParentTimeSettingsViewController.h"
#import "TimeLimitManager.h"
#import "ParentTimeLimitPanel.h"

@interface ArcadeParentTimeSettingsViewController ()
@property (nonatomic, strong) ParentTimeLimitPanel *panel;
@end

@implementation ArcadeParentTimeSettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.95 green:0.96 blue:0.98 alpha:1.0];

    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 60)];
    header.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    header.backgroundColor = [UIColor colorWithRed:0.05 green:0.07 blue:0.12 alpha:1.0];
    [self.view addSubview:header];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 14, 300, 32)];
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

    CGFloat w = MIN(600, self.view.bounds.size.width - 40);
    CGFloat x = (self.view.bounds.size.width - w) * 0.5;
    self.panel = [[ParentTimeLimitPanel alloc] initWithFrame:CGRectMake(x, 88, w, 292)
                                                      title:@"Arcade Games — Daily Time Limits"
                                                       host:self];
    self.panel.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
    __weak typeof(self) weakSelf = self;
    self.panel.onChanged = ^{
        if (weakSelf.onSettingsChanged) weakSelf.onSettingsChanged();
    };
    [self.view addSubview:self.panel];
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (void)closeTapped {
    [self.panel applyFields];
    [self.view endEditing:YES];
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
