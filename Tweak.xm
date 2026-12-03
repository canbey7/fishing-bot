#import <UIKit/UIKit.h>

@interface BotManager : NSObject
@property (nonatomic, strong) UIWindow *overlayWindow;
@property (nonatomic, strong) UIWindow *panelWindow;
@property (nonatomic, strong) UIButton *gearButton;
@property (nonatomic, strong) UILabel *val1Label;
@property (nonatomic, strong) UILabel *val2Label;
+ (instancetype)shared;
- (void)setupUI;
- (void)showPanel;
@end

@implementation BotManager
+ (instancetype)shared {
    static BotManager *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ sharedInstance = [[BotManager alloc] init]; });
    return sharedInstance;
}
- (UIWindowScene *)activeScene {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
            return (UIWindowScene *)scene;
        }
    }
    return nil;
}
- (void)setupUI {
    if (self.overlayWindow) return;
    UIWindowScene *scene = [self activeScene]; if (!scene) return;
    
    self.overlayWindow = [[UIWindow alloc] initWithWindowScene:scene];
    self.overlayWindow.frame = CGRectMake(20, 100, 50, 50);
    self.overlayWindow.backgroundColor = [UIColor clearColor];
    self.overlayWindow.windowLevel = UIWindowLevelAlert + 1;
    self.overlayWindow.hidden = NO;
    
    UIViewController *vc = [[UIViewController alloc] init];
    vc.view.backgroundColor = [UIColor clearColor];
    self.overlayWindow.rootViewController = vc;
    
    self.gearButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.gearButton.frame = CGRectMake(0, 0, 50, 50);
    self.gearButton.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.6];
    self.gearButton.layer.cornerRadius = 25;
    [self.gearButton setTitle:@"⚙️" forState:UIControlStateNormal];
    self.gearButton.titleLabel.font = [UIFont systemFontOfSize:24];
    [self.gearButton addTarget:self action:@selector(showPanel) forControlEvents:UIControlEventTouchUpInside];
    [vc.view addSubview:self.gearButton];
    
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(panGear:)];
    [self.gearButton addGestureRecognizer:pan];
}
- (void)panGear:(UIPanGestureRecognizer *)gesture {
    CGPoint translation = [gesture translationInView:gesture.view.superview];
    gesture.view.superview.center = CGPointMake(gesture.view.superview.center.x + translation.x, gesture.view.superview.center.y + translation.y);
    [gesture setTranslation:CGPointZero inView:gesture.view.superview];
    if (gesture.state == UIGestureRecognizerStateEnded) {
        self.overlayWindow.frame = gesture.view.superview.frame;
    }
}
- (void)showPanel {
    if (self.panelWindow && !self.panelWindow.hidden) return;
    UIWindowScene *scene = [self activeScene]; if (!scene) return;
    
    self.panelWindow = [[UIWindow alloc] initWithWindowScene:scene];
    self.panelWindow.frame = CGRectMake(40, 150, 300, 240);
    self.panelWindow.backgroundColor = [UIColor colorWithWhite:0.1 alpha:0.95];
    self.panelWindow.windowLevel = UIWindowLevelAlert + 2;
    self.panelWindow.layer.cornerRadius = 12;
    self.panelWindow.layer.masksToBounds = YES;
    self.panelWindow.hidden = NO;
    
    UIViewController *vc = [[UIViewController alloc] init];
    vc.view.backgroundColor = [UIColor clearColor];
    self.panelWindow.rootViewController = vc;
    
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 15, 300, 25)];
    title.text = @"⚙️ Bot Ayarları";
    title.textColor = [UIColor whiteColor];
    title.textAlignment = NSTextAlignmentCenter;
    title.font = [UIFont boldSystemFontOfSize:18];
    [vc.view addSubview:title];
    
    UILabel *lbl1 = [[UILabel alloc] initWithFrame:CGRectMake(20, 60, 180, 20)];
    lbl1.text = @"Yakalama Penceresi (sn):";
    lbl1.textColor = [UIColor lightGrayColor];
    lbl1.font = [UIFont systemFontOfSize:13];
    [vc.view addSubview:lbl1];
    
    UIStepper *step1 = [[UIStepper alloc] initWithFrame:CGRectMake(200, 60, 80, 30)];
    step1.minimumValue = 1.0; step1.maximumValue = 20.0; step1.stepValue = 0.5;
    step1.value = [[NSUserDefaults standardUserDefaults] objectForKey:@"catch_window"] ? [[NSUserDefaults standardUserDefaults] doubleForKey:@"catch_window"] : 6.0;
    [step1 addTarget:self action:@selector(step1Changed:) forControlEvents:UIControlEventValueChanged];
    [vc.view addSubview:step1];
    
    self.val1Label = [[UILabel alloc] initWithFrame:CGRectMake(20, 85, 180, 20)];
    self.val1Label.text = [NSString stringWithFormat:@"%.1f", step1.value];
    self.val1Label.textColor = [UIColor greenColor];
    self.val1Label.font = [UIFont boldSystemFontOfSize:14];
    [vc.view addSubview:self.val1Label];
    
    UILabel *lbl2 = [[UILabel alloc] initWithFrame:CGRectMake(20, 130, 180, 20)];
    lbl2.text = @"Simge Timeout (sn):";
    lbl2.textColor = [UIColor lightGrayColor];
    lbl2.font = [UIFont systemFontOfSize:13];
    [vc.view addSubview:lbl2];
    
    UIStepper *step2 = [[UIStepper alloc] initWithFrame:CGRectMake(200, 130, 80, 30)];
    step2.minimumValue = 10.0; step2.maximumValue = 120.0; step2.stepValue = 5.0;
    step2.value = [[NSUserDefaults standardUserDefaults] objectForKey:@"no_icon_timeout"] ? [[NSUserDefaults standardUserDefaults] doubleForKey:@"no_icon_timeout"] : 40.0;
    [step2 addTarget:self action:@selector(step2Changed:) forControlEvents:UIControlEventValueChanged];
    [vc.view addSubview:step2];
    
    self.val2Label = [[UILabel alloc] initWithFrame:CGRectMake(20, 155, 180, 20)];
    self.val2Label.text = [NSString stringWithFormat:@"%.0f", step2.value];
    self.val2Label.textColor = [UIColor greenColor];
    self.val2Label.font = [UIFont boldSystemFontOfSize:14];
    [vc.view addSubview:self.val2Label];
    
    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    closeBtn.frame = CGRectMake(100, 195, 100, 30);
    [closeBtn setTitle:@"Kapat" forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor redColor] forState:UIControlStateNormal];
    closeBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.1];
    closeBtn.layer.cornerRadius = 8;
    [closeBtn addTarget:self action:@selector(closePanel) forControlEvents:UIControlEventTouchUpInside];
    [vc.view addSubview:closeBtn];
}
- (void)step1Changed:(UIStepper *)sender {
    self.val1Label.text = [NSString stringWithFormat:@"%.1f", sender.value];
    [[NSUserDefaults standardUserDefaults] setDouble:sender.value forKey:@"catch_window"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}
- (void)step2Changed:(UIStepper *)sender {
    self.val2Label.text = [NSString stringWithFormat:@"%.0f", sender.value];
    [[NSUserDefaults standardUserDefaults] setDouble:sender.value forKey:@"no_icon_timeout"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}
- (void)closePanel { self.panelWindow.hidden = YES; }
@end

__attribute__((constructor))
static void BotCoreInit(void) {
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification * _Nonnull note) {
        [[BotManager shared] setupUI];
    }];
}
