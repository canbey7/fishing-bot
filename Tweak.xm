#import <UIKit/UIKit.h>

__attribute__((constructor))
static void BotCoreInit(void) {
    NSLog(@"[BotCore] dylib loaded (v0.1.0)");
}
