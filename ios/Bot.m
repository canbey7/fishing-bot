#import <UIKit/UIKit.h>

#pragma clang diagnostic ignored "-Warc-performSelector-leaks"

#define SW 16
#define SH 12

// ---------- Suruklenebilir kutu ----------

@interface BotBox : UIView
@end

@implementation BotBox {
    CGPoint _start;
    CGPoint _origin;
}

- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    if ([super pointInside:point withEvent:event]) {
        return YES;
    }
    for (UIView *s in self.subviews) {
        if (!s.hidden && s.userInteractionEnabled) {
            CGPoint q = [s convertPoint:point fromView:self];
            if ([s pointInside:q withEvent:event]) {
                return YES;
            }
        }
    }
    return NO;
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
static BotBox *gMark;
static UILabel *gLabel;
static NSString *gMsg = @"hazir";
static NSString *gColor = @"";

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

static void botRefreshLabel(void) {
    gLabel.text = [NSString stringWithFormat:@"%@\n%@", gColor, gMsg];
}

// ---------- Ekran okuma (DH) ----------

static void botAvg(UIWindow *win, CGRect r, int *out) {
    out[0] = 0;
    out[1] = 0;
    out[2] = 0;
    if (r.size.width < 2 || r.size.height < 2) {
        return;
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
        return;
    }

    uint8_t buf[SW * SH * 4];
    memset(buf, 0, sizeof(buf));
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef bc = CGBitmapContextCreate(buf, SW, SH, 8, SW * 4, cs,
                                            kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(cs);
    if (bc == NULL) {
        return;
    }
    CGContextDrawImage(bc, CGRectMake(0, 0, SW, SH), img.CGImage);
    CGContextRelease(bc);

    long sr = 0;
    long sg = 0;
    long sb = 0;
    for (int i = 0; i < SW * SH; i++) {
        sr += buf[i * 4];
        sg += buf[i * 4 + 1];
        sb += buf[i * 4 + 2];
    }
    out[0] = (int)(sr / (SW * SH));
    out[1] = (int)(sg / (SW * SH));
    out[2] = (int)(sb / (SW * SH));
}

static void botTick(void) {
    UIWindow *win = botKeyWindow();
    if (win == nil || gBox == nil) {
        return;
    }
    if (gBox.superview != win) {
        [win addSubview:gBox];
    }
    if (gMark != nil && gMark.superview != win) {
        [win addSubview:gMark];
    }
    CGRect r = CGRectInset(gBox.frame, 4, 4);
    int a[3];
    botAvg(win, r, a);
    gColor = [NSString stringWithFormat:@"DH  R%d G%d B%d", a[0], a[1], a[2]];
    botRefreshLabel();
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

static void botTap(CGPoint p) {
    UIWindow *win = botKeyWindow();
    if (win == nil) {
        gMsg = @"pencere yok";
        botRefreshLabel();
        return;
    }
    gMark.hidden = YES;
    gBox.hidden = YES;
    UIView *target = [win hitTest:p withEvent:nil];
    gMark.hidden = NO;
    gBox.hidden = NO;
    if (target == nil) {
        gMsg = @"hedef bulunamadi";
        botRefreshLabel();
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
    gMsg = [NSString stringWithFormat:@"dokunuldu: %@", NSStringFromClass([target class])];
    botRefreshLabel();

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.06 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        t->ph = UITouchPhaseEnded;
        t->ts = NSProcessInfo.processInfo.systemUptime;
        [target touchesEnded:set withEvent:ev];
    });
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

    gBox = [[BotBox alloc] initWithFrame:CGRectMake(120, 160, 90, 70)];
    gBox.backgroundColor = UIColor.clearColor;
    gBox.layer.borderColor = UIColor.redColor.CGColor;
    gBox.layer.borderWidth = 2;

    gLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, -44, 260, 40)];
    gLabel.numberOfLines = 2;
    gLabel.font = [UIFont systemFontOfSize:12];
    gLabel.textColor = UIColor.blackColor;
    gLabel.backgroundColor = UIColor.whiteColor;
    gLabel.userInteractionEnabled = NO;
    [gBox addSubview:gLabel];

    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = CGRectMake(0, 74, 90, 30);
    btn.backgroundColor = UIColor.whiteColor;
    [btn setTitle:@"Dokun" forState:UIControlStateNormal];
    [btn addAction:[UIAction actionWithHandler:^(UIAction *a) {
        gMsg = @"3 sn sonra dokunulacak";
        botRefreshLabel();
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC),
                       dispatch_get_main_queue(), ^{
            botTap(gMark.center);
        });
    }] forControlEvents:UIControlEventTouchUpInside];
    [gBox addSubview:btn];

    gMark = [[BotBox alloc] initWithFrame:CGRectMake(300, 160, 44, 44)];
    gMark.backgroundColor = [UIColor colorWithRed:1.0 green:0.8 blue:0.6 alpha:0.6];
    gMark.layer.cornerRadius = 22;
    gMark.layer.borderColor = UIColor.orangeColor.CGColor;
    gMark.layer.borderWidth = 2;
    UILabel *ml = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 44, 44)];
    ml.text = @"2";
    ml.textAlignment = NSTextAlignmentCenter;
    ml.textColor = UIColor.blackColor;
    ml.userInteractionEnabled = NO;
    [gMark addSubview:ml];

    [win addSubview:gBox];
    [win addSubview:gMark];
    gColor = @"Bot yuklendi";
    botRefreshLabel();
    NSLog(@"[Bot] kutu eklendi");

    [NSTimer scheduledTimerWithTimeInterval:0.25 repeats:YES block:^(NSTimer *t) {
        botTick();
    }];
}

__attribute__((constructor))
static void botInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{ botStart(0); });
}
