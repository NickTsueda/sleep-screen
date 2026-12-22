#import "ViewController.h"
#import <WebKit/WebKit.h>

// The page sends the screen brightness it wants (0..1) under this name.
static NSString *const kBrightnessMessage = @"brightness";
// Each new value is reached gradually over this long, so the page's
// ten-second sunrise steps blend into one smooth rise.
static const NSTimeInterval kGlideSeconds = 2.0;

@interface ViewController () <WKNavigationDelegate, WKScriptMessageHandler>
@property (strong, nonatomic) WKWebView *webView;
@property (assign, nonatomic) BOOL hasBrightness;      // has the page sent a value yet?
@property (assign, nonatomic) CGFloat targetBrightness;
@property (strong, nonatomic) NSTimer *glideTimer;
@end

@implementation ViewController

- (void)loadView {
    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    // Ready for the sound-machine version: let audio start without a tap.
    config.allowsInlineMediaPlayback = YES;
    config.mediaTypesRequiringUserActionForPlayback = WKAudiovisualMediaTypeNone;
    // The content controller keeps a strong reference to its handler. This
    // view controller lives as long as the app, so that cycle is harmless.
    [config.userContentController addScriptMessageHandler:self name:kBrightnessMessage];

    WKWebView *webView = [[WKWebView alloc] initWithFrame:CGRectZero configuration:config];
    webView.navigationDelegate = self;
    webView.opaque = NO;                          // no white flash before the page paints
    webView.backgroundColor = [UIColor blackColor];
    webView.scrollView.backgroundColor = [UIColor blackColor];
    webView.scrollView.scrollEnabled = NO;
    webView.scrollView.bounces = NO;
    webView.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    webView.allowsLinkPreview = NO;
    webView.allowsBackForwardNavigationGestures = NO;

    self.webView = webView;
    self.view = webView;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self loadPage];
}

- (void)loadPage {
    // index.html ships inside the app bundle: no network needed, ever.
    NSURL *page = [[NSBundle mainBundle] URLForResource:@"index" withExtension:@"html"];
    [self.webView loadFileURL:page allowingReadAccessToURL:[page URLByDeletingLastPathComponent]];
}

#pragma mark - Staying alive 24/7

// The A7 has 1 GB of RAM. If iOS kills the web content process to free
// memory, the view goes blank; reload so the screen comes back by itself.
- (void)webViewWebContentProcessDidTerminate:(WKWebView *)webView {
    [self loadPage];
}

// Only our own bundled page may load. Nothing a child taps can navigate away.
- (void)webView:(WKWebView *)webView
    decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction
                    decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    decisionHandler(navigationAction.request.URL.isFileURL ? WKNavigationActionPolicyAllow
                                                          : WKNavigationActionPolicyCancel);
}

#pragma mark - Brightness

- (void)userContentController:(WKUserContentController *)userContentController
      didReceiveScriptMessage:(WKScriptMessage *)message {
    if (![message.name isEqualToString:kBrightnessMessage]) return;
    if (![message.body isKindOfClass:[NSNumber class]]) return;
    double value = [message.body doubleValue];
    if (isnan(value)) return;
    CGFloat target = (CGFloat)MAX(0.0, MIN(1.0, value));

    if (!self.hasBrightness) {
        // First value after launch: apply it at once. Gliding down from
        // whatever iOS had would light up the room for a moment.
        self.hasBrightness = YES;
        self.targetBrightness = target;
        [self.glideTimer invalidate];
        [UIScreen mainScreen].brightness = target;
        return;
    }
    self.targetBrightness = target;
    [self glideToTarget];
}

- (void)reapplyBrightness {
    if (!self.hasBrightness) return;   // page hasn't asked for anything yet
    [self.glideTimer invalidate];
    [UIScreen mainScreen].brightness = self.targetBrightness;
}

// Move from the current brightness to the target over kGlideSeconds.
- (void)glideToTarget {
    [self.glideTimer invalidate];
    CGFloat from = [UIScreen mainScreen].brightness;
    CGFloat to = self.targetBrightness;
    if (fabs(to - from) < 0.001) return;
    NSDate *start = [NSDate date];
    self.glideTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 / 30.0 repeats:YES block:^(NSTimer *timer) {
        double t = MIN(1.0, -[start timeIntervalSinceNow] / kGlideSeconds);
        [UIScreen mainScreen].brightness = from + (to - from) * (CGFloat)t;
        if (t >= 1.0) [timer invalidate];
    }];
}

#pragma mark - Full screen

- (BOOL)prefersStatusBarHidden {
    return YES;
}

@end
