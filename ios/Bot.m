#import <UIKit/UIKit.h>

#define SW 16
#define SH 12

// ---------- Suruklenebilir kutu ----------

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

@end

// ---------- Yardimcilar ----------

static BotBox *gBox;
static UILabel *gLabel;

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

// mode 0: drawViewHierarchyInRect, mode 1: renderInContext
static void botAvg(UIWindow *win, CGRect r, int mode, int *out) {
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
    if (mode == 0) {
        [win drawViewHierarchyInRect:win.bounds afterScreenUpdates:NO];
    } else {
        [win.layer renderInContext:c];
    }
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

static NSString *botLine(NSString *name, int *v) {
    BOOL black = (v[0] < 8 && v[1] < 8 && v[2] < 8);
    return [NSString stringWithFormat:@"%@  R%d G%d B%d%@", name, v[0], v[1], v[2], black ? @"  (siyah)" : @""];
}

static void botTick(void) {
    UIWindow *win = botKeyWindow();
    if (win == nil || gBox == nil) {
        return;
    }
    if (gBox.superview != win) {
        [win addSubview:gBox];
    }
    CGRect r = CGRectInset(gBox.frame, 4, 4);
    int a[3];
    int b[3];
    botAvg(win, r, 0, a);
    botAvg(win, r, 1, b);
    gLabel.text = [NSString stringWithFormat:@"%@\n%@", botLine(@"DH", a), botLine(@"RC", b)];
}

static void botStart(int tries) {
    UIWindow *win = botKeyWindow();
    if (win == nil) {
        if (tries < 10) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC),
                           dispatch_get_main_queue(), ^{ botStart(tries + 1); });
        }
        return;
    }

    gBox = [[BotBox alloc] initWithFrame:CGRectMake(120, 140, 90, 70)];
    gBox.backgroundColor = UIColor.clearColor;
    gBox.layer.borderColor = UIColor.redColor.CGColor;
    gBox.layer.borderWidth = 2;

    gLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, -44, 230, 40)];
    gLabel.numberOfLines = 2;
    gLabel.font = [UIFont systemFontOfSize:12];
    gLabel.textColor = UIColor.blackColor;
    gLabel.backgroundColor = UIColor.whiteColor;
    gLabel.text = @"Bot yüklendi";
    gLabel.userInteractionEnabled = NO;
    [gBox addSubview:gLabel];

    [win addSubview:gBox];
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
