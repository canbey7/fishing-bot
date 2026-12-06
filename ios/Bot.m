#import <UIKit/UIKit.h>

#pragma clang diagnostic ignored "-Warc-performSelector-leaks"

#define SW 16
#define SH 12

static void botSave(void);

// ---------- Suruklenebilir gorunum ----------

@interface BotBox : UIView
@end

@implementation BotBox {
    CGPoint _start;
    CGPoint _origin;
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *t = touches.anyObject;
    _start = [t locationInView:self.superview];
    _origin = self.center;
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *t = touches.anyObject;
    CGPoint p = [t locationInView:self.superview];
    self.center = CGPointMake(_origin.x + p.x - _start.x, _origin.y + p.y - _start.y);
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    botSave();
}

@end

// ---------- Kutu boyutlandirma tutamagi ----------

@interface BotHandle : UIView
@end

@implementation BotHandle {
    CGPoint _start;
    CGSize _size;
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *t = touches.anyObject;
    _start = [t locationInView:self.superview.superview];
    _size = self.superview.frame.size;
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *t = touches.anyObject;
    CGPoint p = [t locationInView:self.superview.superview];
    CGRect f = self.superview.frame;
    f.size.width = MAX(40, _size.width + p.x - _start.x);
    f.size.height = MAX(40, _size.height + p.y - _start.y);
    self.superview.frame = f;
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    botSave();
}

@end

// ---------- Sahte dokunus ----------

@interface BotTouch : UITouch {
@public
    CGPoint pt;
    UIWindow *win;
    UIView *vw;
    UITouchPhase ph;
    NSTimeInterval ts;
}
@end

@implementation BotTouch

- (UITouchPhase)phase {
    return ph;
}

- (NSUInteger)tapCount {
    return 1;
}

- (NSTimeInterval)timestamp {
    return ts;
}

- (UIWindow *)window {
    return win;
}

- (UIView *)view {
    return vw;
}

- (CGPoint)locationInView:(UIView *)v {
    return [win convertPoint:pt toView:v];
}

- (CGPoint)previousLocationInView:(UIView *)v {
    return [win convertPoint:pt toView:v];
}

- (CGFloat)force {
    return 0;
}

- (CGFloat)maximumPossibleForce {
    return 1;
}

- (CGFloat)majorRadius {
    return 5;
}

- (CGFloat)majorRadiusTolerance {
    return 0;
}

- (UITouchType)type {
    return UITouchTypeDirect;
}

@end

// ---------- Genel degiskenler ----------

static BotBox *gBox;
static BotBox *gM1;
static BotBox *gM2;
static BotBox *gPanel;
static UILabel *gStatusLbl;
static UILabel *gThrLbl;
static UILabel *gMinLbl;
static UILabel *gMaxLbl;
static UIButton *gLockBtn;
static UIButton *gStartBtn;
static UIButton *gTestBtn;
static NSTimer *gTimer;

static BOOL gLocked = NO;
static BOOL gRunning = NO;
static BOOL gTesting = NO;
static BOOL gDetect = NO;
static BOOL gHaveBase = NO;
static int gGen = 0;
static int gCastId = 0;
static int gCasts = 0;
static int gHitFrames = 0;
static int gThr = 12;
static NSInteger gMinMs = 3000;
static NSInteger gMaxMs = 3500;
static NSTimeInterval gBaseAt = 0;
static uint8_t gBase[SW * SH * 4];

static CGRect gBoxInit;
static CGPoint gM1Init;
static CGPoint gM2Init;
static CGPoint gPanelInit;

static UIWindow *botKeyWindow(void) {
    for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
        if ([sc isKindOfClass:[UIWindowScene class]]) {
            for (UIWindow *w in ((UIWindowScene *)sc).windows) {
                if (w.isKeyWindow) {
                    return w;
                }
            }
        }
    }
    return nil;
}

static NSString *botSec(NSInteger ms) {
    return [NSString stringWithFormat:@"%.1f", ms / 1000.0];
}

static NSInteger botRnd(NSInteger a, NSInteger b) {
    if (b <= a) {
        return a;
    }
    return a + (NSInteger)arc4random_uniform((uint32_t)(b - a + 1));
}

static void botSetStatus(NSString *s) {
    gStatusLbl.text = s;
}

static void botUpdateLabels(void) {
    gThrLbl.text = [NSString stringWithFormat:@"Esik %d", gThr];
    gMinLbl.text = botSec(gMinMs);
    gMaxLbl.text = botSec(gMaxMs);
}

// ---------- Kayit ve yukleme ----------

static void botSave(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    if (gBox != nil) {
        [d setObject:NSStringFromCGRect(gBox.frame) forKey:@"bot_box"];
    }
    if (gM1 != nil) {
        [d setObject:NSStringFromCGPoint(gM1.center) forKey:@"bot_m1"];
    }
    if (gM2 != nil) {
        [d setObject:NSStringFromCGPoint(gM2.center) forKey:@"bot_m2"];
    }
    if (gPanel != nil) {
        [d setObject:NSStringFromCGPoint(gPanel.frame.origin) forKey:@"bot_panel"];
    }
    [d setInteger:gThr forKey:@"bot_thr"];
    [d setInteger:gMinMs forKey:@"bot_min"];
    [d setInteger:gMaxMs forKey:@"bot_max"];
}

static void botLoad(void) {
    gBoxInit = CGRectMake(400, 120, 90, 70);
    gM1Init = CGPointMake(200, 300);
    gM2Init = CGPointMake(300, 300);
    gPanelInit = CGPointMake(180, 90);

    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSString *s = [d stringForKey:@"bot_box"];
    if (s != nil) {
        gBoxInit = CGRectFromString(s);
    }
    s = [d stringForKey:@"bot_m1"];
    if (s != nil) {
        gM1Init = CGPointFromString(s);
    }
    s = [d stringForKey:@"bot_m2"];
    if (s != nil) {
        gM2Init = CGPointFromString(s);
    }
    s = [d stringForKey:@"bot_panel"];
    if (s != nil) {
        gPanelInit = CGPointFromString(s);
    }
    if ([d objectForKey:@"bot_thr"] != nil) {
        gThr = (int)[d integerForKey:@"bot_thr"];
    }
    if ([d objectForKey:@"bot_min"] != nil) {
        gMinMs = [d integerForKey:@"bot_min"];
    }
    if ([d objectForKey:@"bot_max"] != nil) {
        gMaxMs = [d integerForKey:@"bot_max"];
    }
    if (gThr < 1) gThr = 1;
    if (gThr > 100) gThr = 100;
    if (gMinMs < 1000) gMinMs = 1000;
    if (gMaxMs > 5500) gMaxMs = 5500;
    if (gMinMs > gMaxMs) gMinMs = gMaxMs;
}

// ---------- Ekran okuma (DH) ----------

static BOOL botGrab(UIWindow *win, CGRect r, uint8_t *buf) {
    if (r.size.width < 2 || r.size.height < 2) {
        return NO;
    }
    CGFloat sx = SW / r.size.width;
    CGFloat sy = SH / r.size.height;

    UIGraphicsBeginImageContextWithOptions(CGSizeMake(SW, SH), YES, 1.0);
    CGContextRef c = UIGraphicsGetCurrentContext();
    CGContextTranslateCTM(c, -r.origin.x * sx, -r.origin.y * sy);
    CGContextScaleCTM(c, sx, sy);
    [win drawViewHierarchyInRect:win.bounds afterScreenUpdates:NO];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    if (img == nil || img.CGImage == NULL) {
        return NO;
    }

    memset(buf, 0, SW * SH * 4);
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef bc = CGBitmapContextCreate(buf, SW, SH, 8, SW * 4, cs,
                                            kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(cs);
    if (bc == NULL) {
        return NO;
    }
    CGContextDrawImage(bc, CGRectMake(0, 0, SW, SH), img.CGImage);
    CGContextRelease(bc);
    return YES;
}

// ---------- Dokunus gonderme ----------

static BotTouch *botMakeTouch(CGPoint p, UIWindow *win, UIView *v, UITouchPhase ph) {
    BotTouch *t = [[BotTouch alloc] performSelector:NSSelectorFromString(@"init")];
    t->pt = p;
    t->win = win;
    t->vw = v;
    t->ph = ph;
    t->ts = NSProcessInfo.processInfo.systemUptime;
    return t;
}

static void botHideForHit(BOOL h) {
    gBox.hidden = h;
    gM1.hidden = h;
    gM2.hidden = h;
    gPanel.hidden = h;
}

static void botTap(CGPoint p) {
    UIWindow *win = botKeyWindow();
    if (win == nil) {
        botSetStatus(@"pencere yok");
        return;
    }
    botHideForHit(YES);
    UIView *target = [win hitTest:p withEvent:nil];
    botHideForHit(NO);
    if (target == nil) {
        botSetStatus(@"hedef bulunamadi");
        return;
    }

    UIEvent *ev = nil;
    id app = UIApplication.sharedApplication;
    SEL sel = NSSelectorFromString(@"_touchesEvent");
    if ([app respondsToSelector:sel]) {
        ev = [app performSelector:sel];
    }

    BotTouch *t = botMakeTouch(p, win, target, UITouchPhaseBegan);
    NSSet *set = [NSSet setWithObject:t];
    [target touchesBegan:set withEvent:ev];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.06 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        t->ph = UITouchPhaseEnded;
        t->ts = NSProcessInfo.processInfo.systemUptime;
        [target touchesEnded:set withEvent:ev];
    });
}

static void botTapView(UIView *v) {
    CGFloat jx = (CGFloat)((int)arc4random_uniform(11) - 5);
    CGFloat jy = (CGFloat)((int)arc4random_uniform(11) - 5);
    botTap(CGPointMake(v.center.x + jx, v.center.y + jy));
}

// ---------- Bot akisi ----------

static void botLater(NSInteger ms, int g, void (^blk)(void)) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)ms * (int64_t)NSEC_PER_MSEC),
                   dispatch_get_main_queue(), ^{
        if (gRunning && g == gGen) {
            blk();
        }
    });
}

static void botCastCycle(void);

static void botPull(void) {
    if (!gRunning) {
        return;
    }
    int g = gGen;
    botTapView(gM2);
    gCasts++;
    botSetStatus([NSString stringWithFormat:@"#%d cekildi", gCasts]);
    botLater(3000 + botRnd(0, 800), g, ^{ botCastCycle(); });
}

static void botThrow(void) {
    if (!gRunning) {
        return;
    }
    int g = gGen;
    botTapView(gM2);
    gHaveBase = NO;
    gHitFrames = 0;
    gBaseAt = NSProcessInfo.processInfo.systemUptime + 1.5;
    gDetect = YES;
    gCastId++;
    int cid = gCastId;
    botSetStatus([NSString stringWithFormat:@"#%d baloncuk bekleniyor", gCasts]);
    botLater(40000, g, ^{
        if (cid == gCastId && gDetect) {
            gDetect = NO;
            botSetStatus(@"Zaman asimi, yem takilip yeniden atiliyor");
            botCastCycle();
        }
    });
}

static void botCastCycle(void) {
    if (!gRunning) {
        return;
    }
    int g = gGen;
    botTapView(gM1);
    botLater(botRnd(800, 1400), g, ^{ botThrow(); });
}

static void botOnBubble(void) {
    gDetect = NO;
    int g = gGen;
    NSInteger wait = botRnd(gMinMs, gMaxMs);
    botSetStatus([NSString stringWithFormat:@"#%d baloncuk! %@ sn sonra cekilecek", gCasts, botSec(wait)]);
    botLater(wait, g, ^{ botPull(); });
}

// ---------- Algilama dongusu ----------

static void botTick(void) {
    UIWindow *win = botKeyWindow();
    if (win == nil || gBox == nil) {
        return;
    }
    UIView *items[4] = { gBox, gM1, gM2, gPanel };
    for (int i = 0; i < 4; i++) {
        UIView *v = items[i];
        if (v != nil && v.superview != win) {
            [win addSubview:v];
        }
    }
    if (!gDetect) {
        return;
    }

    uint8_t cur[SW * SH * 4];
    CGRect r = CGRectInset(gBox.frame, 4, 4);
    if (!botGrab(win, r, cur)) {
        return;
    }
    NSTimeInterval now = NSProcessInfo.processInfo.systemUptime;
    if (!gHaveBase) {
        if (now >= gBaseAt) {
            memcpy(gBase, cur, sizeof(gBase));
            gHaveBase = YES;
            if (gTesting) {
                botSetStatus(@"Referans alindi");
            }
        } else if (gTesting) {
            botSetStatus(@"Referans aliniyor...");
        }
        return;
    }

    long sum = 0;
    for (int i = 0; i < SW * SH; i++) {
        int g1 = (cur[i * 4] + cur[i * 4 + 1] + cur[i * 4 + 2]) / 3;
        int g0 = (gBase[i * 4] + gBase[i * 4 + 1] + gBase[i * 4 + 2]) / 3;
        sum += abs(g1 - g0);
    }
    float diff = (float)sum / (SW * SH);
    BOOL hit = (diff >= gThr);

    if (gTesting) {
        botSetStatus([NSString stringWithFormat:@"Fark %.1f / %d%@", diff, gThr, hit ? @"  ALGILANDI" : @""]);
    }
    if (gRunning) {
        if (hit) {
            gHitFrames++;
            if (gHitFrames >= 2) {
                botOnBubble();
            }
        } else {
            gHitFrames = 0;
        }
    }
}

// ---------- Panel dugmeleri ----------

static void botApplyLock(void) {
    BOOL ui = !gLocked;
    gBox.userInteractionEnabled = ui;
    gM1.userInteractionEnabled = ui;
    gM2.userInteractionEnabled = ui;
    CGFloat a = gLocked ? 0.45 : 1.0;
    gBox.alpha = a;
    gM1.alpha = a;
    gM2.alpha = a;
    [gLockBtn setTitle:(gLocked ? @"Kilidi ac" : @"Kilitle") forState:UIControlStateNormal];
}

static void botStopTest(void) {
    gTesting = NO;
    gDetect = NO;
    [gTestBtn setTitle:@"Test" forState:UIControlStateNormal];
}

static void botStopBot(void) {
    gRunning = NO;
    gDetect = NO;
    gGen++;
    [gStartBtn setTitle:@"Baslat" forState:UIControlStateNormal];
    botSetStatus(@"Durdu");
}

static void botStartBot(void) {
    if (gTesting) {
        botStopTest();
    }
    UIWindow *win = botKeyWindow();
    if (win == nil) {
        return;
    }
    gLocked = YES;
    botApplyLock();
    gGen++;
    gRunning = YES;
    gCasts = 0;
    [gStartBtn setTitle:@"Durdur" forState:UIControlStateNormal];
    botCastCycle();
}

static void botToggleTest(void) {
    if (gRunning) {
        return;
    }
    if (gTesting) {
        botStopTest();
        botSetStatus(@"Hazir");
        return;
    }
    gLocked = YES;
    botApplyLock();
    gTesting = YES;
    gHaveBase = NO;
    gBaseAt = NSProcessInfo.processInfo.systemUptime + 1.0;
    gDetect = YES;
    [gTestBtn setTitle:@"Test dur" forState:UIControlStateNormal];
    botSetStatus(@"Referans aliniyor...");
}

static void botShutdown(void) {
    botStopBot();
    botStopTest();
    [gTimer invalidate];
    gTimer = nil;
    [gBox removeFromSuperview];
    [gM1 removeFromSuperview];
    [gM2 removeFromSuperview];
    [gPanel removeFromSuperview];
    gBox = nil;
    gM1 = nil;
    gM2 = nil;
    gPanel = nil;
}

static UIButton *botBtn(NSString *t, CGRect f, void (^act)(void)) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = f;
    b.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.92];
    b.layer.cornerRadius = 6;
    b.titleLabel.font = [UIFont systemFontOfSize:13];
    [b setTitle:t forState:UIControlStateNormal];
    [b setTitleColor:UIColor.blackColor forState:UIControlStateNormal];
    [b addAction:[UIAction actionWithHandler:^(UIAction *a) {
        act();
    }] forControlEvents:UIControlEventTouchUpInside];
    return b;
}

static UILabel *botLbl(NSString *t, CGRect f) {
    UILabel *l = [[UILabel alloc] initWithFrame:f];
    l.text = t;
    l.font = [UIFont systemFontOfSize:12];
    l.textColor = UIColor.blackColor;
    l.textAlignment = NSTextAlignmentCenter;
    l.userInteractionEnabled = NO;
    return l;
}

static BotBox *botMarker(NSString *t, UIColor *fill, UIColor *stroke, CGPoint c) {
    BotBox *m = [[BotBox alloc] initWithFrame:CGRectMake(0, 0, 44, 44)];
    m.center = c;
    m.backgroundColor = fill;
    m.layer.cornerRadius = 22;
    m.layer.borderColor = stroke.CGColor;
    m.layer.borderWidth = 2;
    [m addSubview:botLbl(t, CGRectMake(0, 12, 44, 20))];
    return m;
}

static void botBuildPanel(void) {
    gPanel = [[BotBox alloc] initWithFrame:CGRectMake(gPanelInit.x, gPanelInit.y, 320, 132)];
    gPanel.backgroundColor = [UIColor colorWithRed:0.95 green:0.94 blue:0.91 alpha:0.9];
    gPanel.layer.cornerRadius = 8;

    gLockBtn = botBtn(@"Kilitle", CGRectMake(4, 4, 76, 28), ^{
        if (gRunning) {
            botStopBot();
        }
        if (gTesting) {
            botStopTest();
        }
        gLocked = !gLocked;
        botApplyLock();
    });
    gStartBtn = botBtn(@"Baslat", CGRectMake(84, 4, 76, 28), ^{
        if (gRunning) {
            botStopBot();
        } else {
            botStartBot();
        }
    });
    gTestBtn = botBtn(@"Test", CGRectMake(164, 4, 76, 28), ^{
        botToggleTest();
    });
    UIButton *closeBtn = botBtn(@"Kapat", CGRectMake(244, 4, 72, 28), ^{
        botShutdown();
    });

    UIButton *thrMinus = botBtn(@"-", CGRectMake(4, 36, 34, 28), ^{
        if (gThr > 1) {
            gThr = MAX(1, gThr - 2);
        }
        botUpdateLabels();
        botSave();
    });
    gThrLbl = botLbl(@"", CGRectMake(40, 36, 90, 28));
    UIButton *thrPlus = botBtn(@"+", CGRectMake(132, 36, 34, 28), ^{
        gThr = MIN(100, gThr + 2);
        botUpdateLabels();
        botSave();
    });

    UILabel *waitLbl = botLbl(@"Bekle", CGRectMake(4, 68, 40, 28));
    UILabel *minTxt = botLbl(@"Min", CGRectMake(44, 68, 26, 28));
    UIButton *minMinus = botBtn(@"-", CGRectMake(70, 68, 30, 28), ^{
        gMinMs = MAX(1000, gMinMs - 500);
        botUpdateLabels();
        botSave();
    });
    gMinLbl = botLbl(@"", CGRectMake(102, 68, 34, 28));
    UIButton *minPlus = botBtn(@"+", CGRectMake(138, 68, 30, 28), ^{
        gMinMs = MIN(gMaxMs, gMinMs + 500);
        botUpdateLabels();
        botSave();
    });
    UILabel *maxTxt = botLbl(@"Maks", CGRectMake(172, 68, 34, 28));
    UIButton *maxMinus = botBtn(@"-", CGRectMake(206, 68, 30, 28), ^{
        gMaxMs = MAX(gMinMs, gMaxMs - 500);
        botUpdateLabels();
        botSave();
    });
    gMaxLbl = botLbl(@"", CGRectMake(238, 68, 34, 28));
    UIButton *maxPlus = botBtn(@"+", CGRectMake(274, 68, 30, 28), ^{
        gMaxMs = MIN(5500, gMaxMs + 500);
        botUpdateLabels();
        botSave();
    });

    gStatusLbl = botLbl(@"Hazir", CGRectMake(4, 100, 312, 28));
    gStatusLbl.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.7];

    NSArray *views = @[gLockBtn, gStartBtn, gTestBtn, closeBtn, thrMinus, gThrLbl, thrPlus,
                       waitLbl, minTxt, minMinus, gMinLbl, minPlus, maxTxt, maxMinus, gMaxLbl, maxPlus,
                       gStatusLbl];
    for (UIView *v in views) {
        [gPanel addSubview:v];
    }
    botUpdateLabels();
}

// ---------- Baslangic ----------

static void botStart(int tries) {
    UIWindow *win = botKeyWindow();
    if (win == nil) {
        if (tries < 10) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC),
                           dispatch_get_main_queue(), ^{ botStart(tries + 1); });
        }
        return;
    }

    botLoad();

    gBox = [[BotBox alloc] initWithFrame:gBoxInit];
    gBox.backgroundColor = UIColor.clearColor;
    gBox.layer.borderColor = UIColor.redColor.CGColor;
    gBox.layer.borderWidth = 2;
    BotHandle *h = [[BotHandle alloc] initWithFrame:CGRectMake(gBoxInit.size.width - 22, gBoxInit.size.height - 22, 20, 20)];
    h.backgroundColor = UIColor.redColor;
    h.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleTopMargin;
    [gBox addSubview:h];

    gM1 = botMarker(@"1", [UIColor colorWithRed:0.93 green:0.93 blue:1.0 alpha:0.7],
                    [UIColor colorWithRed:0.33 green:0.29 blue:0.72 alpha:1.0], gM1Init);
    gM2 = botMarker(@"2", [UIColor colorWithRed:1.0 green:0.92 blue:0.88 alpha:0.7],
                    [UIColor colorWithRed:0.6 green:0.24 blue:0.11 alpha:1.0], gM2Init);

    botBuildPanel();

    [win addSubview:gBox];
    [win addSubview:gM1];
    [win addSubview:gM2];
    [win addSubview:gPanel];
    NSLog(@"[Bot] hazir");

    gTimer = [NSTimer scheduledTimerWithTimeInterval:0.15 repeats:YES block:^(NSTimer *t) {
        botTick();
    }];
}

__attribute__((constructor))
static void botInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{ botStart(0); });
}
