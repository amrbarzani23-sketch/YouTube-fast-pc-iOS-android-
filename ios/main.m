#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

@interface YTPlusVC : UIViewController <WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler, NSURLSessionDownloadDelegate>
@property (nonatomic, strong) WKWebView *webView;
@property (nonatomic, strong) NSURLSession *dlSession;
@end

@implementation YTPlusVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.02 green:0.02 blue:0.04 alpha:1.0];

    NSURLSessionConfiguration *sc = [NSURLSessionConfiguration defaultSessionConfiguration];
    sc.networkServiceType = NSURLNetworkServiceTypeVideo;
    sc.allowsCellularAccess = YES;
    sc.waitsForConnectivity = YES;
    sc.HTTPMaximumConnectionsPerHost = 12;
    sc.timeoutIntervalForRequest = 30.0;
    self.dlSession = [NSURLSession sessionWithConfiguration:sc delegate:self delegateQueue:[NSOperationQueue mainQueue]];

    WKWebViewConfiguration *cfg = [[WKWebViewConfiguration alloc] init];
    cfg.allowsInlineMediaPlayback = YES;
    cfg.allowsPictureInPictureMediaPlayback = YES;
    if (@available(iOS 10.0, *)) {
        cfg.mediaTypesRequiringUserActionForPlayback = WKAudiovisualMediaTypeNone;
    }
    if (@available(iOS 13.0, *)) {
        cfg.defaultWebpagePreferences.preferredContentMode = WKContentModeDesktop;
    }

    NSString *js =
        @"(function(){"
        @"if(window.__ytfpcReady)return;window.__ytfpcReady=true;"
        @"const s=document.createElement('style');"
        @"s.textContent='ytd-ad-slot-renderer,.ytp-ad-module,.ytp-ad-overlay-container{display:none!important}';"
        @"document.documentElement.appendChild(s);"
        @"setInterval(()=>{"
        @"document.querySelectorAll('.ytp-ad-skip-button,.ytp-ad-skip-button-modern,.ytp-skip-ad-button').forEach(b=>b.click());"
        @"const v=document.querySelector('video');"
        @"if(v&&document.querySelector('.ad-showing')&&isFinite(v.duration)&&v.duration>0)v.currentTime=v.duration;"
        @"},650);"
        @"})();";
    [cfg.userContentController addUserScript:[[WKUserScript alloc] initWithSource:js injectionTime:WKUserScriptInjectionTimeAtDocumentEnd forMainFrameOnly:NO]];
    [cfg.userContentController addScriptMessageHandler:self name:@"ytfpc"];

    self.webView = [[WKWebView alloc] initWithFrame:self.view.bounds configuration:cfg];
    self.webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.webView.navigationDelegate = self;
    self.webView.UIDelegate = self;
    self.webView.scrollView.bounces = NO;
    self.webView.customUserAgent = @"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.4 Safari/605.1.15";
    [self.view addSubview:self.webView];

    NSString *htmlPath = [[NSBundle mainBundle] pathForResource:@"index" ofType:@"html" inDirectory:@"Resources"];
    if (htmlPath) {
        NSURL *u = [NSURL fileURLWithPath:htmlPath];
        [self.webView loadFileURL:u allowingReadAccessToURL:[u URLByDeletingLastPathComponent]];
    } else {
        [self.webView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:@"https://www.youtube.com/"]]];
    }
}

- (NSString *)vaultDir {
    NSString *doc = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    NSString *dir = [doc stringByAppendingPathComponent:@"YouTubeFast"];
    [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    return dir;
}

- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message {
    NSString *body = [NSString stringWithFormat:@"%@", message.body];
    if ([body hasPrefix:@"save:"]) {
        NSString *path = [[self vaultDir] stringByAppendingPathComponent:@"ytfpc_saved_links.txt"];
        NSString *cur = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil] ?: @"";
        [[cur stringByAppendingFormat:@"%@\n", [body substringFromIndex:5]] writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
    } else if ([body hasPrefix:@"dl:"]) {
        NSURL *u = [NSURL URLWithString:[body substringFromIndex:3]];
        if (u) [[self.dlSession downloadTaskWithURL:u] resume];
    }
}

- (void)URLSession:(NSURLSession *)session downloadTask:(NSURLSessionDownloadTask *)downloadTask didFinishDownloadingToURL:(NSURL *)location {
    NSString *name = downloadTask.response.suggestedFilename ?: [NSString stringWithFormat:@"ytfast_%ld.mp4", (long)[[NSDate date] timeIntervalSince1970]];
    NSString *dest = [[self vaultDir] stringByAppendingPathComponent:name];
    [[NSFileManager defaultManager] removeItemAtPath:dest error:nil];
    [[NSFileManager defaultManager] moveItemAtURL:location toURL:[NSURL fileURLWithPath:dest] error:nil];
}
@end

@interface YTPlusApp : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@implementation YTPlusApp
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.rootViewController = [[YTPlusVC alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool { return UIApplicationMain(argc, argv, nil, NSStringFromClass([YTPlusApp class])); }
}
