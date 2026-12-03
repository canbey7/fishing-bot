#import <UIKit/UIKit.h>

static UIWindow *botWindow = nil;

__attribute__((constructor))
static void BotCoreInit(void) {
    // Cihazın içine log yaz (Ne olduğunu anlamak için)
    NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    NSString *logPath = [docPath stringByAppendingPathComponent:@"bot_log.txt"];
    [@"[BotCore] Dylib yüklendi!\n" writeToFile:logPath atomically:YES encoding:NSUTF8StringEncoding error:nil];

    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification * _Nonnull note) {
        if (botWindow) return;
        
        // iOS 13+ için aktif WindowScene'i bul
        UIWindowScene *activeScene = nil;
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
                activeScene = (UIWindowScene *)scene;
                break;
            }
        }
        
        if (activeScene) {
            botWindow = [[UIWindow alloc] initWithWindowScene:activeScene];
        } else {
            botWindow = [[UIWindow alloc] initWithFrame:CGRectMake(50, 100, 280, 50)];
        }
        
        botWindow.frame = CGRectMake(50, 100, 280, 50);
        botWindow.backgroundColor = [UIColor blackColor];
        botWindow.windowLevel = UIWindowLevelAlert + 1;
        botWindow.layer.cornerRadius = 10;
        botWindow.layer.masksToBounds = YES;
        botWindow.hidden = NO;
        
        UILabel *label = [[UILabel alloc] initWithFrame:botWindow.bounds];
        label.text = @"🎣 BotCore Başarıyla Yüklendi!";
        label.textColor = [UIColor greenColor];
        label.textAlignment = NSTextAlignmentCenter;
        label.font = [UIFont boldSystemFontOfSize:14];
        [botWindow addSubview:label];
    }];
}
