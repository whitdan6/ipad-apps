#import "LPServerSettingsViewController.h"
#import "LPServerSettings.h"

@interface LPServerSettingsViewController () <UITextFieldDelegate>
@property (nonatomic, strong) UILabel *headingLabel;
@property (nonatomic, strong) UITextField *addressField;
@property (nonatomic, strong) UILabel *helpLabel;
@property (nonatomic, strong) UIButton *saveButton;
@end

@implementation LPServerSettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Plex Server";
    self.view.backgroundColor = [UIColor colorWithWhite:0.06 alpha:1.0];

    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemSave
                                                       target:self
                                                       action:@selector(save)];

    self.headingLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.headingLabel.text = @"Server address";
    self.headingLabel.textColor = [UIColor whiteColor];
    self.headingLabel.font = [UIFont boldSystemFontOfSize:20.0];
    [self.view addSubview:self.headingLabel];

    self.addressField = [[UITextField alloc] initWithFrame:CGRectZero];
    self.addressField.borderStyle = UITextBorderStyleRoundedRect;
    self.addressField.backgroundColor = [UIColor whiteColor];
    self.addressField.textColor = [UIColor blackColor];
    self.addressField.font = [UIFont systemFontOfSize:20.0];
    self.addressField.text = [LPServerSettings address];
    self.addressField.placeholder = @"192.0.2.10:32400";
    self.addressField.keyboardType = UIKeyboardTypeURL;
    self.addressField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.addressField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.addressField.spellCheckingType = UITextSpellCheckingTypeNo;
    self.addressField.clearButtonMode = UITextFieldViewModeWhileEditing;
    self.addressField.returnKeyType = UIReturnKeyDone;
    self.addressField.delegate = self;
    [self.view addSubview:self.addressField];

    self.helpLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.helpLabel.textColor = [UIColor colorWithWhite:0.7 alpha:1.0];
    self.helpLabel.font = [UIFont systemFontOfSize:15.0];
    self.helpLabel.numberOfLines = 3;
    self.helpLabel.text = @"Enter the IP address or hostname of your Plex server. Port 32400 is used if you leave the port out.";
    [self.view addSubview:self.helpLabel];

    self.saveButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.saveButton setTitle:@"Save and Connect" forState:UIControlStateNormal];
    [self.saveButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    self.saveButton.titleLabel.font = [UIFont boldSystemFontOfSize:18.0];
    self.saveButton.backgroundColor = [UIColor colorWithRed:0.0 green:0.75 blue:1.0 alpha:1.0];
    self.saveButton.layer.cornerRadius = 8.0;
    [self.saveButton addTarget:self action:@selector(save) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.saveButton];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self.addressField becomeFirstResponder];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat viewWidth = self.view.bounds.size.width;
    CGFloat width = MIN(560.0, viewWidth - 48.0);
    CGFloat left = floor((viewWidth - width) / 2.0);
    CGFloat top = self.topLayoutGuide.length + 32.0;

    self.headingLabel.frame = CGRectMake(left, top, width, 28.0);
    self.addressField.frame = CGRectMake(left, top + 38.0, width, 48.0);
    self.helpLabel.frame = CGRectMake(left, top + 94.0, width, 60.0);
    self.saveButton.frame = CGRectMake(left, top + 166.0, width, 50.0);
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self save];
    return NO;
}

- (void)save {
    NSString *message = nil;
    NSString *saved = [LPServerSettings saveAddress:self.addressField.text message:&message];
    if (saved.length == 0) {
        self.helpLabel.textColor = [UIColor colorWithRed:1.0 green:0.45 blue:0.4 alpha:1.0];
        self.helpLabel.text = message ?: @"That server address is not valid.";
        return;
    }

    [self.addressField resignFirstResponder];
    void (^onSave)(NSString *) = self.onSave;
    self.onSave = nil;
    [self.navigationController popViewControllerAnimated:YES];
    if (onSave) onSave(saved);
}

@end
