#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

static NSString *const kAOVLoginURL = @"https://api.tung.bet/aov/login_aov.php";
static NSString *const kAOVSavedKey = @"aov_standalone_saved_key";

@class AOVLoginGateController;
static BOOL gAOVLoginShown = NO;
static BOOL gAOVAuthenticated = NO;
static AOVLoginGateController *gAOVGateController = nil;
static NSTimer *gAOVKeepFrontTimer = nil;

@interface AOVLoginGateController : UIViewController <UITextFieldDelegate>
@property (nonatomic, strong) UIWindow *gateWindow;
@property (nonatomic, strong) UITextField *keyField;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *loginButton;
@property (nonatomic, strong) UIActivityIndicatorView *spinner;
@end

@implementation AOVLoginGateController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.86];

    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = [UIColor colorWithRed:0.10 green:0.11 blue:0.15 alpha:0.98];
    card.layer.cornerRadius = 16.0;
    card.layer.borderWidth = 1.0;
    card.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.14].CGColor;
    [self.view addSubview:card];

    UILabel *title = [[UILabel alloc] init];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"AOV LOGIN";
    title.textColor = [UIColor whiteColor];
    title.font = [UIFont boldSystemFontOfSize:20.0];
    title.textAlignment = NSTextAlignmentCenter;
    [card addSubview:title];

    UILabel *sub = [[UILabel alloc] init];
    sub.translatesAutoresizingMaskIntoConstraints = NO;
    sub.text = @"Nhập key kích hoạt để tiếp tục";
    sub.textColor = [UIColor colorWithWhite:0.72 alpha:1.0];
    sub.font = [UIFont systemFontOfSize:13.0];
    sub.textAlignment = NSTextAlignmentCenter;
    [card addSubview:sub];

    self.keyField = [[UITextField alloc] init];
    self.keyField.translatesAutoresizingMaskIntoConstraints = NO;
    self.keyField.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.08];
    self.keyField.textColor = [UIColor whiteColor];
    self.keyField.font = [UIFont monospacedSystemFontOfSize:14.0 weight:UIFontWeightMedium];
    self.keyField.layer.cornerRadius = 10.0;
    self.keyField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.keyField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.keyField.returnKeyType = UIReturnKeyGo;
    self.keyField.delegate = self;
    self.keyField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 42)];
    self.keyField.leftViewMode = UITextFieldViewModeAlways;
    self.keyField.attributedPlaceholder = [[NSAttributedString alloc]
        initWithString:@"Nhập key..."
            attributes:@{NSForegroundColorAttributeName: [UIColor colorWithWhite:0.55 alpha:1.0]}];

    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:kAOVSavedKey];
    if (saved.length > 0) {
        self.keyField.text = saved;
    }
    [card addSubview:self.keyField];

    UIButton *pasteBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    pasteBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [pasteBtn setTitle:@"Dán Key" forState:UIControlStateNormal];
    [pasteBtn setTitleColor:[UIColor colorWithRed:0.45 green:0.75 blue:1.0 alpha:1.0] forState:UIControlStateNormal];
    pasteBtn.titleLabel.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightSemibold];
    [pasteBtn addTarget:self action:@selector(onPasteTapped) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:pasteBtn];

    self.loginButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.loginButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.loginButton setTitle:@"Đăng nhập" forState:UIControlStateNormal];
    [self.loginButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.loginButton.titleLabel.font = [UIFont boldSystemFontOfSize:15.0];
    self.loginButton.backgroundColor = [UIColor colorWithRed:0.16 green:0.52 blue:0.96 alpha:1.0];
    self.loginButton.layer.cornerRadius = 10.0;
    [self.loginButton addTarget:self action:@selector(onLoginTapped) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:self.loginButton];

    self.spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
    self.spinner.translatesAutoresizingMaskIntoConstraints = NO;
    self.spinner.color = [UIColor whiteColor];
    self.spinner.hidesWhenStopped = YES;
    [card addSubview:self.spinner];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusLabel.text = @"";
    self.statusLabel.textColor = [UIColor colorWithRed:1.0 green:0.45 blue:0.45 alpha:1.0];
    self.statusLabel.font = [UIFont systemFontOfSize:12.5];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.numberOfLines = 2;
    [card addSubview:self.statusLabel];

    [NSLayoutConstraint activateConstraints:@[
        [card.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [card.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [card.widthAnchor constraintEqualToConstant:320.0],

        [title.topAnchor constraintEqualToAnchor:card.topAnchor constant:20.0],
        [title.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16.0],
        [title.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16.0],

        [sub.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:4.0],
        [sub.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16.0],
        [sub.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16.0],

        [self.keyField.topAnchor constraintEqualToAnchor:sub.bottomAnchor constant:16.0],
        [self.keyField.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16.0],
        [self.keyField.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16.0],
        [self.keyField.heightAnchor constraintEqualToConstant:42.0],

        [pasteBtn.topAnchor constraintEqualToAnchor:self.keyField.bottomAnchor constant:6.0],
        [pasteBtn.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16.0],

        [self.loginButton.topAnchor constraintEqualToAnchor:pasteBtn.bottomAnchor constant:8.0],
        [self.loginButton.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16.0],
        [self.loginButton.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16.0],
        [self.loginButton.heightAnchor constraintEqualToConstant:44.0],

        [self.spinner.centerXAnchor constraintEqualToAnchor:self.loginButton.centerXAnchor],
        [self.spinner.centerYAnchor constraintEqualToAnchor:self.loginButton.centerYAnchor],

        [self.statusLabel.topAnchor constraintEqualToAnchor:self.loginButton.bottomAnchor constant:10.0],
        [self.statusLabel.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16.0],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16.0],
        [self.statusLabel.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18.0],
    ]];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    [self onLoginTapped];
    return YES;
}

- (void)onPasteTapped {
    NSString *clip = [UIPasteboard generalPasteboard].string;
    if (clip.length > 0) {
        self.keyField.text = [clip stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    }
}

- (void)setLoading:(BOOL)loading {
    self.loginButton.enabled = !loading;
    self.keyField.enabled = !loading;
    [self.loginButton setTitle:(loading ? @"" : @"Đăng nhập") forState:UIControlStateNormal];
    if (loading) {
        [self.spinner startAnimating];
    } else {
        [self.spinner stopAnimating];
    }
}

- (void)onLoginTapped {
    [self.keyField resignFirstResponder];
    NSString *key = [self.keyField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (key.length == 0) {
        self.statusLabel.text = @"Vui lòng nhập key.";
        return;
    }

    [self setLoading:YES];
    self.statusLabel.text = @"";

    NSString *idfv = [[[UIDevice currentDevice] identifierForVendor] UUIDString] ?: @"ios-device";
    NSDictionary *body = @{@"key": key, @"deviceid": idfv};
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];

    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:kAOVLoginURL]];
    req.HTTPMethod = @"POST";
    req.timeoutInterval = 15.0;
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    req.HTTPBody = jsonData;

    __weak typeof(self) weakSelf = self;
    [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) self = weakSelf;
            if (!self) return;
            [self setLoading:NO];

            if (err || !data) {
                self.statusLabel.text = @"Lỗi kết nối máy chủ.";
                return;
            }

            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            if (![json isKindOfClass:[NSDictionary class]]) {
                self.statusLabel.text = @"Phản hồi máy chủ không hợp lệ.";
                return;
            }

            NSString *status = [json[@"status"] isKindOfClass:[NSString class]] ? json[@"status"] : @"";
            if ([status isEqualToString:@"success"]) {
                gAOVAuthenticated = YES;
                [gAOVKeepFrontTimer invalidate];
                gAOVKeepFrontTimer = nil;

                [[NSUserDefaults standardUserDefaults] setObject:key forKey:kAOVSavedKey];
                [[NSUserDefaults standardUserDefaults] synchronize];

                [UIView animateWithDuration:0.2 animations:^{
                    self.gateWindow.alpha = 0.0;
                } completion:^(BOOL finished) {
                    self.gateWindow.hidden = YES;
                    self.gateWindow.rootViewController = nil;
                    self.gateWindow = nil;
                    gAOVGateController = nil;
                }];
            } else {
                NSString *msg = [json[@"message"] isKindOfClass:[NSString class]] ? json[@"message"] : @"Key không hợp lệ";
                self.statusLabel.text = msg;
            }
        });
    }] resume];
}

@end

static void aov_present_login_gate(void) {
    if (gAOVLoginShown || gAOVAuthenticated) return;
    gAOVLoginShown = YES;

    // Show full-screen blocking login overlay 5 seconds after app becomes active
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (gAOVAuthenticated) return;

        UIWindow *win = nil;
        if (@available(iOS 13.0, *)) {
            for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
                if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
                    win = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
                    break;
                }
            }
        }
        if (!win) {
            win = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
        }
        win.windowLevel = UIWindowLevelAlert + 1000.0;
        win.userInteractionEnabled = YES;
        win.hidden = NO;

        AOVLoginGateController *vc = [[AOVLoginGateController alloc] init];
        vc.gateWindow = win;
        win.rootViewController = vc;
        [win makeKeyAndVisible];
        gAOVGateController = vc;

        // Keep login window locked on top of game until authenticated
        gAOVKeepFrontTimer = [NSTimer scheduledTimerWithTimeInterval:0.5 repeats:YES block:^(NSTimer * _Nonnull timer) {
            if (gAOVAuthenticated || !gAOVGateController || !gAOVGateController.gateWindow) {
                [timer invalidate];
                gAOVKeepFrontTimer = nil;
                return;
            }
            UIWindow *w = gAOVGateController.gateWindow;
            w.hidden = NO;
            w.alpha = 1.0;
            w.windowLevel = UIWindowLevelAlert + 1000.0;
            if (!w.isKeyWindow) {
                [w makeKeyAndVisible];
            }
        }];
    });
}

__attribute__((constructor))
static void aov_login_gate_init(void) {
    [[NSNotificationCenter defaultCenter]
        addObserverForName:UIApplicationDidBecomeActiveNotification
                    object:nil
                     queue:[NSOperationQueue mainQueue]
                usingBlock:^(NSNotification *note) {
                    aov_present_login_gate();
                }];
}
