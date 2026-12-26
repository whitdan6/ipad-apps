#import "CBHomeViewController.h"
#import "CBData.h"
#import "CBPhotos.h"
#import "CBHostViewController.h"
#import "CBPlayerViewController.h"

@interface CBHomeViewController () <UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIPopoverControllerDelegate>
@property (nonatomic, assign) CBDeckType selectedDeck;
@property (nonatomic, strong) NSMutableArray<UIButton *> *themeButtons;
@property (nonatomic, strong) UIImageView *preview1;
@property (nonatomic, strong) UIImageView *preview2;
@property (nonatomic, strong) UIImageView *preview3;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UILabel *photoLabel;
@property (nonatomic, strong) UIButton *addPhotoBtn;
@property (nonatomic, strong) UIButton *takePhotoBtn;
@property (nonatomic, strong) UIButton *clearPhotoBtn;
@property (nonatomic, strong) UIView *card;
@property (nonatomic, strong) UIPopoverController *photoPopover;
@end

@implementation CBHomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Bingo";
    self.view.backgroundColor = [UIColor colorWithRed:0.96 green:0.95 blue:0.93 alpha:1.0];
    self.selectedDeck = CBDeckChristmas;
    self.themeButtons = [NSMutableArray array];

    CGFloat W = self.view.bounds.size.width > 1 ? self.view.bounds.size.width : 768.0;
    CGFloat H = self.view.bounds.size.height > 1 ? self.view.bounds.size.height : 960.0;

    self.card = [[UIView alloc] initWithFrame:CGRectMake(28, 16, W - 56, H - 32)];
    self.card.backgroundColor = [UIColor whiteColor];
    self.card.layer.cornerRadius = 20.0;
    self.card.layer.borderWidth = 4.0;
    self.card.layer.borderColor = [UIColor colorWithRed:0.16 green:0.36 blue:0.70 alpha:1.0].CGColor;
    [self.view addSubview:self.card];

    CGFloat CW = self.card.bounds.size.width;

    UILabel *titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(20, 18, CW - 40, 48)];
    titleLbl.text = @"BINGO";
    titleLbl.font = [UIFont boldSystemFontOfSize:42.0];
    titleLbl.textAlignment = NSTextAlignmentCenter;
    titleLbl.textColor = [UIColor colorWithRed:0.16 green:0.36 blue:0.70 alpha:1.0];
    [self.card addSubview:titleLbl];

    self.subtitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(24, 66, CW - 48, 28)];
    self.subtitleLabel.textAlignment = NSTextAlignmentCenter;
    self.subtitleLabel.font = [UIFont systemFontOfSize:18.0];
    self.subtitleLabel.textColor = [UIColor colorWithWhite:0.25 alpha:1.0];
    [self.card addSubview:self.subtitleLabel];

    CGFloat iconSize = 112.0;
    CGFloat gap = 18.0;
    CGFloat startX = (CW - (iconSize * 3 + gap * 2)) / 2.0;
    self.preview1 = [[UIImageView alloc] initWithFrame:CGRectMake(startX, 104, iconSize, iconSize)];
    self.preview2 = [[UIImageView alloc] initWithFrame:CGRectMake(startX + iconSize + gap, 104, iconSize, iconSize)];
    self.preview3 = [[UIImageView alloc] initWithFrame:CGRectMake(startX + (iconSize + gap) * 2, 104, iconSize, iconSize)];
    for (UIImageView *iv in @[self.preview1, self.preview2, self.preview3]) {
        iv.contentMode = UIViewContentModeScaleAspectFit;
        iv.layer.cornerRadius = 12.0;
        iv.layer.borderWidth = 2.0;
        iv.layer.borderColor = [UIColor colorWithWhite:0.80 alpha:1.0].CGColor;
        iv.backgroundColor = [UIColor whiteColor];
        iv.clipsToBounds = YES;
        [self.card addSubview:iv];
    }

    UILabel *deckLbl = [[UILabel alloc] initWithFrame:CGRectMake(24, 228, CW - 48, 24)];
    deckLbl.text = @"CHOOSE A THEME";
    deckLbl.font = [UIFont boldSystemFontOfSize:15.0];
    deckLbl.textAlignment = NSTextAlignmentCenter;
    deckLbl.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
    [self.card addSubview:deckLbl];

    NSArray *names = @[@"Christmas", @"Birthday", @"Halloween", @"Party"];
    CGFloat btnW = (CW - 72) / 2.0;
    for (NSInteger i = 0; i < 4; i++) {
        NSInteger row = i / 2;
        NSInteger col = i % 2;
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.frame = CGRectMake(28 + col * (btnW + 16), 258 + row * 52, btnW, 44);
        b.layer.cornerRadius = 10.0;
        b.tag = i;
        [b setTitle:names[i] forState:UIControlStateNormal];
        [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        b.titleLabel.font = [UIFont boldSystemFontOfSize:18.0];
        [b addTarget:self action:@selector(themeTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self.card addSubview:b];
        [self.themeButtons addObject:b];
    }

    self.photoLabel = [[UILabel alloc] initWithFrame:CGRectMake(28, 368, CW - 56, 22)];
    self.photoLabel.font = [UIFont systemFontOfSize:14.0];
    self.photoLabel.textAlignment = NSTextAlignmentCenter;
    self.photoLabel.textColor = [UIColor colorWithWhite:0.30 alpha:1.0];
    [self.card addSubview:self.photoLabel];

    self.addPhotoBtn = [self photoButton:@"Add Photo" frame:CGRectMake(28, 394, (CW - 72) / 3.0, 40) color:[UIColor colorWithRed:0.86 green:0.28 blue:0.55 alpha:1.0]];
    [self.addPhotoBtn addTarget:self action:@selector(addPhotoFromLibrary:) forControlEvents:UIControlEventTouchUpInside];
    [self.card addSubview:self.addPhotoBtn];

    self.takePhotoBtn = [self photoButton:@"Take Photo" frame:CGRectMake(36 + (CW - 72) / 3.0, 394, (CW - 72) / 3.0, 40) color:[UIColor colorWithRed:0.86 green:0.28 blue:0.55 alpha:1.0]];
    [self.takePhotoBtn addTarget:self action:@selector(takePhoto:) forControlEvents:UIControlEventTouchUpInside];
    [self.card addSubview:self.takePhotoBtn];

    self.clearPhotoBtn = [self photoButton:@"Clear Photos" frame:CGRectMake(44 + 2 * (CW - 72) / 3.0, 394, (CW - 72) / 3.0, 40) color:[UIColor colorWithWhite:0.35 alpha:1.0]];
    [self.clearPhotoBtn addTarget:self action:@selector(clearPhotos) forControlEvents:UIControlEventTouchUpInside];
    [self.card addSubview:self.clearPhotoBtn];

    UIButton *hostBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    hostBtn.frame = CGRectMake(56, 454, CW - 112, 78);
    hostBtn.backgroundColor = [UIColor colorWithRed:0.16 green:0.36 blue:0.70 alpha:1.0];
    hostBtn.layer.cornerRadius = 16.0;
    hostBtn.titleLabel.numberOfLines = 2;
    hostBtn.titleLabel.textAlignment = NSTextAlignmentCenter;
    [hostBtn setTitle:@"HOST GAME (CALLER)\nDraws cards + opens Wi-Fi page for phones/PCs" forState:UIControlStateNormal];
    [hostBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    hostBtn.titleLabel.font = [UIFont boldSystemFontOfSize:20.0];
    [hostBtn addTarget:self action:@selector(openHost) forControlEvents:UIControlEventTouchUpInside];
    [self.card addSubview:hostBtn];

    UIButton *joinBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    joinBtn.frame = CGRectMake(56, 546, CW - 112, 78);
    joinBtn.backgroundColor = [UIColor colorWithRed:0.12 green:0.50 blue:0.32 alpha:1.0];
    joinBtn.layer.cornerRadius = 16.0;
    joinBtn.titleLabel.numberOfLines = 2;
    joinBtn.titleLabel.textAlignment = NSTextAlignmentCenter;
    [joinBtn setTitle:@"JOIN GAME (PLAYER)\n10 unique cards + shuffle + colorful stamps" forState:UIControlStateNormal];
    [joinBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    joinBtn.titleLabel.font = [UIFont boldSystemFontOfSize:20.0];
    [joinBtn addTarget:self action:@selector(openPlayer) forControlEvents:UIControlEventTouchUpInside];
    [self.card addSubview:joinBtn];

    UILabel *noteLbl = [[UILabel alloc] initWithFrame:CGRectMake(28, 640, CW - 56, 88)];
    noteLbl.numberOfLines = 4;
    noteLbl.textAlignment = NSTextAlignmentCenter;
    noteLbl.font = [UIFont systemFontOfSize:15.0];
    noteLbl.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
    noteLbl.text = @"Every card has a dinosaur and a unicorn.\nChristmas cards always include Baby Jesus.\nBirthday photos stay on this iPad and are never uploaded.\niPads join over Wi-Fi. Phones and computers use the Host address.";
    [self.card addSubview:noteLbl];

    [self refreshPreview];
}

- (UIButton *)photoButton:(NSString *)title frame:(CGRect)frame color:(UIColor *)color {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    b.frame = frame;
    b.backgroundColor = color;
    b.layer.cornerRadius = 8.0;
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:14.0];
    return b;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [CBPhotos clearSessionPhotos];
    [self refreshPreview];
}

- (void)themeTapped:(UIButton *)sender {
    self.selectedDeck = (CBDeckType)sender.tag;
    [self refreshPreview];
}

- (void)refreshPreview {
    for (UIButton *b in self.themeButtons) {
        BOOL sel = (b.tag == (NSInteger)self.selectedDeck);
        b.backgroundColor = sel ? [CBData accentColorForDeck:self.selectedDeck] : [UIColor colorWithWhite:0.55 alpha:1.0];
    }
    self.card.layer.borderColor = [CBData accentColorForDeck:self.selectedDeck].CGColor;

    BOOL birthday = (self.selectedDeck == CBDeckBirthday);
    self.photoLabel.hidden = !birthday;
    self.addPhotoBtn.hidden = !birthday;
    self.takePhotoBtn.hidden = !birthday;
    self.clearPhotoBtn.hidden = !birthday;

    NSInteger photoCount = [CBPhotos localPhotoSlugs].count;
    self.photoLabel.text = [NSString stringWithFormat:@"Kid photos on this iPad: %ld of %ld. Used only for Birthday cards.",
                            (long)photoCount, (long)[CBPhotos maxPhotoCount]];

    if (self.selectedDeck == CBDeckBirthday) {
        self.subtitleLabel.text = @"Cake, balloons, photos, dinosaurs & unicorns";
        NSArray *photos = [CBPhotos localPhotoSlugs];
        self.preview1.image = photos.count ? [CBData imageForSlug:photos[0]] : [CBData imageForSlug:@"bday_cake"];
        self.preview2.image = [CBData imageForSlug:@"dino_trex"];
        self.preview3.image = [CBData imageForSlug:@"unicorn"];
    } else if (self.selectedDeck == CBDeckHalloween) {
        self.subtitleLabel.text = @"Pumpkins, ghosts, dinosaurs & unicorns";
        self.preview1.image = [CBData imageForSlug:@"hall_jack"];
        self.preview2.image = [CBData imageForSlug:@"dino_stego"];
        self.preview3.image = [CBData imageForSlug:@"unicorn_moon"];
    } else if (self.selectedDeck == CBDeckParty) {
        self.subtitleLabel.text = @"Pizza, disco, dinosaurs & unicorns";
        self.preview1.image = [CBData imageForSlug:@"party_disco"];
        self.preview2.image = [CBData imageForSlug:@"dino_trike"];
        self.preview3.image = [CBData imageForSlug:@"unicorn_rainbow"];
    } else {
        self.subtitleLabel.text = @"Baby Jesus, Christmas icons, dinosaurs & unicorns";
        self.preview1.image = [CBData imageForSlug:@"baby_jesus"];
        self.preview2.image = [CBData imageForSlug:@"santa_trex"];
        self.preview3.image = [CBData imageForSlug:@"santa_unicorn"];
    }
}

- (void)openHost {
    [CBPhotos clearSessionPhotos];
    CBHostViewController *vc = [[CBHostViewController alloc] initWithDeck:self.selectedDeck];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)openPlayer {
    [CBPhotos clearSessionPhotos];
    CBPlayerViewController *vc = [[CBPlayerViewController alloc] initWithDeck:self.selectedDeck];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)addPhotoFromLibrary:(UIButton *)sender {
    [self presentPicker:UIImagePickerControllerSourceTypePhotoLibrary fromButton:sender];
}

- (void)takePhoto:(UIButton *)sender {
    if (![UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Camera Unavailable"
                                                                    message:@"This iPad cannot take a photo right now. Use Add Photo to pick one already on the iPad."
                                                             preferredStyle:UIAlertControllerStyleAlert];
        [ac addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:ac animated:YES completion:nil];
        return;
    }
    [self presentPicker:UIImagePickerControllerSourceTypeCamera fromButton:sender];
}

- (void)presentPicker:(UIImagePickerControllerSourceType)source fromButton:(UIButton *)sender {
    if ([CBPhotos localPhotoSlugs].count >= [CBPhotos maxPhotoCount]) {
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Photo Limit"
                                                                    message:@"Birthday Bingo can keep 8 kid photos on this iPad. Clear photos to add different ones."
                                                             preferredStyle:UIAlertControllerStyleAlert];
        [ac addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:ac animated:YES completion:nil];
        return;
    }
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = source;
    picker.delegate = self;
    picker.allowsEditing = YES;
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad && source != UIImagePickerControllerSourceTypeCamera) {
        self.photoPopover = [[UIPopoverController alloc] initWithContentViewController:picker];
        self.photoPopover.delegate = self;
        [self.photoPopover presentPopoverFromRect:sender.bounds inView:sender permittedArrowDirections:UIPopoverArrowDirectionAny animated:YES];
    } else {
        [self presentViewController:picker animated:YES completion:nil];
    }
}

- (void)clearPhotos {
    [CBPhotos clearLocalPhotos];
    [self refreshPreview];
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info {
    UIImage *img = info[UIImagePickerControllerEditedImage];
    if (!img) img = info[UIImagePickerControllerOriginalImage];
    if (img) [CBPhotos saveLocalPhoto:img];
    [self dismissPicker:picker];
    [self refreshPreview];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [self dismissPicker:picker];
}

- (void)dismissPicker:(UIImagePickerController *)picker {
    if (self.photoPopover) {
        [self.photoPopover dismissPopoverAnimated:YES];
        self.photoPopover = nil;
    } else {
        [picker dismissViewControllerAnimated:YES completion:nil];
    }
}

- (void)popoverControllerDidDismissPopover:(UIPopoverController *)popoverController {
    self.photoPopover = nil;
}

@end
