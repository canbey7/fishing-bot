#import <UIKit/UIKit.h>

@interface BotManager : NSObject
@property (nonatomic, strong) UIWindow *overlayWindow;
@property (nonatomic, strong) UIWindow *panelWindow;
@property (nonatomic, strong) UIWindow *calibrationWindow;
@property (nonatomic, strong) UIButton *gearButton;
@property (nonatomic, strong) UILabel *val1Label;
@property (nonatomic, strong) UILabel *val2Label;
@property (nonatomic, assign) NSInteger calibrationStep;
+ (instancetype)shared;
- (void)setupUI;
- (void)showPanel;
- (void)startCalibration;
@end

@implementation BotManager
+ (instancetype)shared {
    static BotManager *s = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ s = [[BotManager alloc] init]; });
    return s;
}
- (UIWindowScene *)activeScene {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) return (UIWindowScene *)scene;
    }
    return nil;
}
- (UIWindow *)gameWindow {
    for (UIWindow *w in UIApplication.sharedApplication.windows) {
        if (w == self.overlayWindow || w == self.panelWindow || w == self.calibrationWindow) continue;
        if (w.windowLevel == UIWindowLevelNormal) return w;
    }
    return nil;
}
- (UIImage *)captureROI:(CGRect)roi {
    UIWindow *w = [self gameWindow];
    if (!w) return nil;
    UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat defaultFormat];
    fmt.scale = [UIScreen mainScreen].scale;
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:roi.size format:fmt];
    return [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        [w drawViewHierarchyInRect:roi afterScreenUpdates:YES];
    }];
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
- (void)panGear:(UIPanGestureRecognizer *)g {
    CGPoint t = [g translationInView:g.view.superview];
    g.view.superview.center = CGPointMake(g.view.superview.center.x + t.x, g.view.superview.center.y + t.y);
    [g setTranslation:CGPointZero inView:g.view.superview];
    if (g.state == UIGestureRecognizerStateEnded) self.overlayWindow.frame = g.view.superview.frame;
}
- (void)showPanel {
    if (self.panelWindow && !self.panelWindow.hidden) return;
    UIWindowScene *scene = [self activeScene]; if (!scene) return;
    
    if (!self.panelWindow) {
        self.panelWindow = [[UIWindow alloc] initWithWindowScene:scene];
        self.panelWindow.frame = CGRectMake(40, 150, 300, 320);
        self.panelWindow.backgroundColor = [UIColor colorWithWhite:0.1 alpha:0.95];
        self.panelWindow.windowLevel = UIWindowLevelAlert + 2;
        self.panelWindow.layer.cornerRadius = 12;
        self.panelWindow.layer.masksToBounds = YES;
        
        UIViewController *vc = [[UIViewController alloc] init];
        vc.view.backgroundColor = [UIColor clearColor];
        self.panelWindow.rootViewController = vc;
        
        UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 15, 300, 25)];
        title.text = @"⚙️ Bot Ayarları"; title.textColor = [UIColor whiteColor];
        title.textAlignment = NSTextAlignmentCenter; title.font = [UIFont boldSystemFontOfSize:18];
        [vc.view addSubview:title];
        
        UILabel *lbl1 = [[UILabel alloc] initWithFrame:CGRectMake(20, 60, 180, 20)];
        lbl1.text = @"Yakalama Penceresi (sn):"; lbl1.textColor = [UIColor lightGrayColor]; lbl1.font = [UIFont systemFontOfSize:13];
        [vc.view addSubview:lbl1];
        
        UIStepper *step1 = [[UIStepper alloc] initWithFrame:CGRectMake(200, 60, 80, 30)];
        step1.minimumValue = 1.0; step1.maximumValue = 20.0; step1.stepValue = 0.5;
        step1.value = [[NSUserDefaults standardUserDefaults] objectForKey:@"catch_window"] ? [[NSUserDefaults standardUserDefaults] doubleForKey:@"catch_window"] : 6.0;
        [step1 addTarget:self action:@selector(step1Changed:) forControlEvents:UIControlEventValueChanged];
        [vc.view addSubview:step1];
        
        self.val1Label = [[UILabel alloc] initWithFrame:CGRectMake(20, 85, 180, 20)];
        self.val1Label.text = [NSString stringWithFormat:@"%.1f", step1.value]; self.val1Label.textColor = [UIColor greenColor]; self.val1Label.font = [UIFont boldSystemFontOfSize:14];
        [vc.view addSubview:self.val1Label];
        
        UILabel *lbl2 = [[UILabel alloc] initWithFrame:CGRectMake(20, 130, 180, 20)];
        lbl2.text = @"Simge Timeout (sn):"; lbl2.textColor = [UIColor lightGrayColor]; lbl2.font = [UIFont systemFontOfSize:13];
        [vc.view addSubview:lbl2];
        
        UIStepper *step2 = [[UIStepper alloc] initWithFrame:CGRectMake(200, 130, 80, 30)];
        step2.minimumValue = 10.0; step2.maximumValue = 120.0; step2.stepValue = 5.0;
        step2.value = [[NSUserDefaults standardUserDefaults] objectForKey:@"no_icon_timeout"] ? [[NSUserDefaults standardUserDefaults] doubleForKey:@"no_icon_timeout"] : 40.0;
        [step2 addTarget:self action:@selector(step2Changed:) forControlEvents:UIControlEventValueChanged];
        [vc.view addSubview:step2];
        
        self.val2Label = [[UILabel alloc] initWithFrame:CGRectMake(20, 155, 180, 20)];
        self.val2Label.text = [NSString stringWithFormat:@"%.0f", step2.value]; self.val2Label.textColor = [UIColor greenColor]; self.val2Label.font = [UIFont boldSystemFontOfSize:14];
        [vc.view addSubview:self.val2Label];
        
        BOOL calibrated = [[NSUserDefaults standardUserDefaults] objectForKey:@"empty_ref_path"] != nil &&
                          [[NSUserDefaults standardUserDefaults] objectForKey:@"bait_x"] != nil &&
                          [[NSUserDefaults standardUserDefaults] objectForKey:@"olta_x"] != nil;
        UILabel *statusLbl = [[UILabel alloc] initWithFrame:CGRectMake(20, 180, 260, 15)];
        statusLbl.text = calibrated ? @"✓ Kalibrasyon tamam" : @"⚠ Kalibrasyon gerekli";
        statusLbl.textColor = calibrated ? [UIColor greenColor] : [UIColor yellowColor];
        statusLbl.font = [UIFont systemFontOfSize:12]; statusLbl.textAlignment = NSTextAlignmentCenter;
        [vc.view addSubview:statusLbl];
        
        UIButton *calibBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        calibBtn.frame = CGRectMake(20, 205, 260, 40);
        [calibBtn setTitle:@"Kalibrasyon Başlat" forState:UIControlStateNormal];
        [calibBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        calibBtn.backgroundColor = [UIColor colorWithRed:0 green:0.4 blue:0.8 alpha:1.0];
        calibBtn.layer.cornerRadius = 8; calibBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
        [calibBtn addTarget:self action:@selector(startCalibration) forControlEvents:UIControlEventTouchUpInside];
        [vc.view addSubview:calibBtn];
        
        UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        closeBtn.frame = CGRectMake(100, 265, 100, 30);
        [closeBtn setTitle:@"Kapat" forState:UIControlStateNormal];
        [closeBtn setTitleColor:[UIColor redColor] forState:UIControlStateNormal];
        closeBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.1]; closeBtn.layer.cornerRadius = 8;
        [closeBtn addTarget:self action:@selector(closePanel) forControlEvents:UIControlEventTouchUpInside];
        [vc.view addSubview:closeBtn];
    }
    self.panelWindow.hidden = NO;
}
- (void)step1Changed:(UIStepper *)s { self.val1Label.text = [NSString stringWithFormat:@"%.1f", s.value]; [[NSUserDefaults standardUserDefaults] setDouble:s.value forKey:@"catch_window"]; [[NSUserDefaults standardUserDefaults] synchronize]; }
- (void)step2Changed:(UIStepper *)s { self.val2Label.text = [NSString stringWithFormat:@"%.0f", s.value]; [[NSUserDefaults standardUserDefaults] setDouble:s.value forKey:@"no_icon_timeout"]; [[NSUserDefaults standardUserDefaults] synchronize]; }
- (void)closePanel { self.panelWindow.hidden = YES; }

- (void)startCalibration {
    self.panelWindow.hidden = YES;
    self.calibrationStep = 0;
    [self showCalibrationStep];
}
- (void)showCalibrationStep {
    UIWindowScene *scene = [self activeScene]; if (!scene) return;
    if (!self.calibrationWindow) {
        self.calibrationWindow = [[UIWindow alloc] initWithWindowScene:scene];
        self.calibrationWindow.frame = [UIScreen mainScreen].bounds;
        self.calibrationWindow.backgroundColor = [UIColor colorWithWhite:0 alpha:0.4];
        self.calibrationWindow.windowLevel = UIWindowLevelAlert + 3;
        UIViewController *vc = [[UIViewController alloc] init];
        vc.view.backgroundColor = [UIColor clearColor];
        self.calibrationWindow.rootViewController = vc;
    }
    self.calibrationWindow.hidden = NO;
    UIView *root = self.calibrationWindow.rootViewController.view;
    [[root.subviews copy] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    if (self.calibrationStep == 0) {
        UILabel *instr = [[UILabel alloc] initWithFrame:CGRectMake(20, 60, root.bounds.size.width - 40, 80)];
        instr.text = @"1/3: Simgenin çıktığı alana\n50x50 kutuyu sürükleyin\n(Simge YOKKEN yapın)";
        instr.textColor = [UIColor whiteColor]; instr.textAlignment = NSTextAlignmentCenter; instr.numberOfLines = 0; instr.font = [UIFont boldSystemFontOfSize:15];
        [root addSubview:instr];
        
        CGFloat x = (root.bounds.size.width - 50) / 2; CGFloat y = (root.bounds.size.height - 50) / 2;
        UIView *box = [[UIView alloc] initWithFrame:CGRectMake(x, y, 50, 50)];
        box.backgroundColor = [UIColor colorWithRed:1 green:0 blue:0 alpha:0.3];
        box.layer.borderColor = [UIColor redColor].CGColor; box.layer.borderWidth = 2;
        [root addSubview:box];
        
        UIView *dot = [[UIView alloc] initWithFrame:CGRectMake(23, 23, 4, 4)];
        dot.backgroundColor = [UIColor yellowColor];
        [box addSubview:dot];
        
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(panROIBox:)];
        [box addGestureRecognizer:pan];
        
        UIButton *next = [UIButton buttonWithType:UIButtonTypeSystem];
        next.frame = CGRectMake((root.bounds.size.width - 200) / 2, root.bounds.size.height - 150, 200, 50);
        [next setTitle:@"Konumlandır →" forState:UIControlStateNormal];
        [next setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        next.backgroundColor = [UIColor colorWithRed:0 green:0.5 blue:0 alpha:0.8];
        next.layer.cornerRadius = 10; next.titleLabel.font = [UIFont boldSystemFontOfSize:18];
        [next addTarget:self action:@selector(confirmROI) forControlEvents:UIControlEventTouchUpInside];
        [root addSubview:next];
    } else if (self.calibrationStep == 1) {
        UILabel *instr = [[UILabel alloc] initWithFrame:CGRectMake(20, 60, root.bounds.size.width - 40, 80)];
        instr.text = @"2/3: Yem butonuna dokunun"; instr.textColor = [UIColor whiteColor]; instr.textAlignment = NSTextAlignmentCenter; instr.font = [UIFont boldSystemFontOfSize:15];
        [root addSubview:instr];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapForBait:)];
        [root addGestureRecognizer:tap];
    } else if (self.calibrationStep == 2) {
        UILabel *instr = [[UILabel alloc] initWithFrame:CGRectMake(20, 60, root.bounds.size.width - 40, 80)];
        instr.text = @"3/3: Olta butonuna dokunun"; instr.textColor = [UIColor whiteColor]; instr.textAlignment = NSTextAlignmentCenter; instr.font = [UIFont boldSystemFontOfSize:15];
        [root addSubview:instr];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapForOlta:)];
        [root addGestureRecognizer:tap];
    }
}
- (void)panROIBox:(UIPanGestureRecognizer *)g {
    CGPoint t = [g translationInView:g.view.superview];
    g.view.center = CGPointMake(g.view.center.x + t.x, g.view.center.y + t.y);
    [g setTranslation:CGPointZero inView:g.view.superview];
}
- (void)confirmROI {
    UIView *root = self.calibrationWindow.rootViewController.view;
    UIView *box = nil;
    for (UIView *v in root.subviews) { if (v.layer.borderColor == [UIColor redColor].CGColor) { box = v; break; } }
    if (!box) return;
    
    CGRect boxFrame = box.frame;
    self.calibrationWindow.hidden = YES;
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIImage *emptyRef = [self captureROI:boxFrame];
        if (emptyRef) {
            NSString *docs = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
            NSString *path = [docs stringByAppendingPathComponent:@"empty_ref.png"];
            [UIImagePNGRepresentation(emptyRef) writeToFile:path atomically:YES];
            [[NSUserDefaults standardUserDefaults] setObject:path forKey:@"empty_ref_path"];
            [[NSUserDefaults standardUserDefaults] setDouble:boxFrame.origin.x forKey:@"roi_x"];
            [[NSUserDefaults standardUserDefaults] setDouble:boxFrame.origin.y forKey:@"roi_y"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
        self.calibrationStep = 1;
        [self showCalibrationStep];
    });
}
- (void)tapForBait:(UITapGestureRecognizer *)g {
    CGPoint p = [g locationInView:g.view];
    [[NSUserDefaults standardUserDefaults] setDouble:p.x forKey:@"bait_x"];
    [[NSUserDefaults standardUserDefaults] setDouble:p.y forKey:@"bait_y"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    for (UIGestureRecognizer *gr in [g.view.gestureRecognizers copy]) [g.view removeGestureRecognizer:gr];
    self.calibrationStep = 2;
    [self showCalibrationStep];
}
- (void)tapForOlta:(UITapGestureRecognizer *)g {
    CGPoint p = [g locationInView:g.view];
    [[NSUserDefaults standardUserDefaults] setDouble:p.x forKey:@"olta_x"];
    [[NSUserDefaults standardUserDefaults] setDouble:p.y forKey:@"olta_y"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    self.calibrationWindow.hidden = YES;
    self.calibrationStep = 0;
    self.panelWindow = nil; // Yeniden oluştur (durum güncellensin)
    [self showPanel];
}
@end

__attribute__((constructor))
static void BotCoreInit(void) {
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification * _Nonnull note) {
        [[BotManager shared] setupUI];
    }];
}
