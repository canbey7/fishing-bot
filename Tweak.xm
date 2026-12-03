#import <UIKit/UIKit.h>

static UIWindow *botWindow = nil;

__attribute__((constructor))
static void BotCoreInit(void) {
    NSLog(@"[BotCore] dylib loaded (v0.1.0)");
    
    // Oyun tamamen açıldığında (ekrana geldiğinde) çalışır
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification * _Nonnull note) {
        if (botWindow) return; // Zaten eklendiyse tekrar ekleme
        
        // Ekranda küçük bir pencere oluştur
        botWindow = [[UIWindow alloc] initWithFrame:CGRectMake(50, 100, 250, 50)];
        botWindow.backgroundColor = [UIColor blackColor];
        botWindow.windowLevel = UIWindowLevelAlert + 1;
        botWindow.layer.cornerRadius = 10;
        botWindow.layer.masksToBounds = YES;
        botWindow.hidden = NO;
        
        // İçine yazı ekle
        UILabel *label = [[UILabel alloc] initWithFrame:botWindow.bounds];
        label.text = @"🎣 BotCore Başarıyla Yüklendi!";
        label.textColor = [UIColor greenColor];
        label.textAlignment = NSTextAlignmentCenter;
        label.font = [UIFont boldSystemFontOfSize:14];
        [botWindow addSubview:label];
    }];
}
