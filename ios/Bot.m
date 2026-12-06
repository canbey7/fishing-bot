#import <UIKit/UIKit.h>

static void botShow(int tries) {
    UIWindow *win = nil;
    for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
        if ([sc isKindOfClass:[UIWindowScene class]]) {
            for (UIWindow *w in ((UIWindowScene *)sc).windows) {
                if (w.isKeyWindow) { win = w; break; }
            }
        }
        if (win) break;
    }
    if (!win) {
        if (tries < 10) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC),
                           dispatch_get_main_queue(), ^{ botShow(tries + 1); });
        }
        return;
    }
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(40, 60, 220, 40)];
    l.text = @"Bot yüklendi";
    l.textAlignment = NSTextAlignmentCenter;
    l.textColor = UIColor.blackColor;
    l.backgroundColor = UIColor.whiteColor;
    [win addSubview:l];
    NSLog(@"[Bot] dylib yüklendi");
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 8 * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{ [l removeFromSuperview]; });
}

__attribute__((constructor))
static void botInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{ botShow(0); });
}
