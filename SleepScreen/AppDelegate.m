#import "AppDelegate.h"
#import "ViewController.h"

// Kiosk app for the toddler sleep screen. Everything visible lives in
// index.html; this app only shows it full screen, offline, and awake.
//
// Target is iOS 12.0 (the iPad Mini 2's ceiling), so: no scene delegate
// (iOS 13+), no SwiftUI, plain UIKit window.
@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.backgroundColor = [UIColor blackColor];
    self.window.rootViewController = [[ViewController alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    // Keep the screen on while the app is in front, whatever Auto-Lock says.
    // Set again on every activation because iOS can reset it.
    application.idleTimerDisabled = YES;
    // iOS can change the brightness while the app is away; put the page's back.
    [(ViewController *)self.window.rootViewController reapplyBrightness];
}

@end
