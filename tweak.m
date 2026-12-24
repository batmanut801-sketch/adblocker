#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static NSArray<NSString *> *BlockedDomains(void) {
    static NSArray<NSString *> *domains = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        domains = @[
            // Google Ads & Analytics
            @"doubleclick.net",
            @"googlesyndication.com",
            @"googleadservices.com",
            @"google-analytics.com",
            @"app-measurement.com",
            @"crashlytics.com",
            @"crashlytics.com",
            
            // Meta / Facebook
            @"facebook.com",
            @"connect.facebook.net",
            @"facebook.com",
            @"facebook.com",
            
            // Mobile Ad Networks & Mediation
            @"applovin.com",
            @"applvn.com",
            @"unity3d.com",
            @"vungle.com",
            @"ironsrc.com",
            @"inmobi.com",
            @"chartboost.com",
            @"adcolony.com",
            @"mopub.com",
            @"pangle.io",
            @"bytedance.com",
            @"fyber.com",
            @"tapjoy.com",
            @"startappservice.com",
            @"mbridge.com",
            @"smaato.net",
            @"pubmatic.com",
            @"openx.net",
            @"rubiconproject.com",
            @"criteo.com",
            @"taboola.com",
            @"outbrain.com",
            
            // Attribution & Analytics SDKs
            @"appsflyer.com",
            @"appsflyersdk.com",
            @"adjust.com",
            @"branch.io",
            @"app.link",
            @"kochava.com",
            @"singular.net",
            @"mixpanel.com",
            @"amplitude.com",
            @"segment.io",
            @"segment.com",
            @"flurry.com",
            @"braze.com",
            @"appboy.com",
            @"onesignal.com",
            @"urbanairship.com",
            @"airship.com",
            @"sentry.io",
            @"bugsnag.com",
            @"datadoghq.com",
            @"newrelic.com"
        ];
    });
    return domains;
}

static BOOL IsBlockedURL(NSURL *url) {
    if (!url || !url.host) return NO;
    NSString *host = url.host.lowercaseString;
    NSString *fullString = url.absoluteString.lowercaseString;
    
    for (NSString *blocked in BlockedDomains()) {
        if ([host isEqualToString:blocked] || 
            [host hasSuffix:[@"." stringByAppendingString:blocked]] ||
            [fullString containsString:blocked]) {
            return YES;
        }
    }
    return NO;
}

static NSURLRequest *SanitizeRequest(NSURLRequest *request) {
    if (request && IsBlockedURL(request.URL)) {
        NSMutableURLRequest *blockedReq = [request mutableCopy];
        blockedReq.URL = [NSURL URLWithString:@"http://0.0.0"];
        return blockedReq;
    }
    return request;
}

static NSURL *SanitizeURL(NSURL *url) {
    if (IsBlockedURL(url)) {
        return [NSURL URLWithString:@"http://0.0.0"];
    }
    return url;
}

// Swizzling Helper
static void SwizzleInstanceMethod(Class cls, SEL originalSelector, SEL swizzledSelector) {
    Method originalMethod = class_getInstanceMethod(cls, originalSelector);
    Method swizzledMethod = class_getInstanceMethod(cls, swizzledSelector);
    if (!originalMethod || !swizzledMethod) return;
    
    BOOL didAddMethod = class_addMethod(cls, originalSelector, method_getImplementation(swizzledMethod), method_getTypeEncoding(swizzledMethod));
    if (didAddMethod) {
        class_replaceMethod(cls, swizzledSelector, method_getImplementation(originalMethod), method_getTypeEncoding(originalMethod));
    } else {
        method_exchangeImplementations(originalMethod, swizzledMethod);
    }
}

@implementation NSURLSession (AdBlock)

- (NSURLSessionDataTask *)ab_dataTaskWithRequest:(NSURLRequest *)request {
    return [self ab_dataTaskWithRequest:SanitizeRequest(request)];
}

- (NSURLSessionDataTask *)ab_dataTaskWithRequest:(NSURLRequest *)request completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    return [self ab_dataTaskWithRequest:SanitizeRequest(request) completionHandler:completionHandler];
}

- (NSURLSessionDataTask *)ab_dataTaskWithURL:(NSURL *)url {
    return [self ab_dataTaskWithURL:SanitizeURL(url)];
}

- (NSURLSessionDataTask *)ab_dataTaskWithURL:(NSURL *)url completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    return [self ab_dataTaskWithURL:SanitizeURL(url) completionHandler:completionHandler];
}

- (NSURLSessionUploadTask *)ab_uploadTaskWithRequest:(NSURLRequest *)request fromData:(NSData *)bodyData {
    return [self ab_uploadTaskWithRequest:SanitizeRequest(request) fromData:bodyData];
}

- (NSURLSessionUploadTask *)ab_uploadTaskWithRequest:(NSURLRequest *)request fromData:(NSData *)bodyData completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    return [self ab_uploadTaskWithRequest:SanitizeRequest(request) fromData:bodyData completionHandler:completionHandler];
}

@end

// Constructor runs automatically when dylib is injected
__attribute__((constructor))
static void InitializeAdBlocker(void) {
    @autoreleasepool {
        Class sessionClass = [NSURLSession class];
        SwizzleInstanceMethod(sessionClass, @selector(dataTaskWithRequest:), @selector(ab_dataTaskWithRequest:));
        SwizzleInstanceMethod(sessionClass, @selector(dataTaskWithRequest:completionHandler:), @selector(ab_dataTaskWithRequest:completionHandler:));
        SwizzleInstanceMethod(sessionClass, @selector(dataTaskWithURL:), @selector(ab_dataTaskWithURL:));
        SwizzleInstanceMethod(sessionClass, @selector(dataTaskWithURL:completionHandler:), @selector(ab_dataTaskWithURL:completionHandler:));
        SwizzleInstanceMethod(sessionClass, @selector(uploadTaskWithRequest:fromData:), @selector(ab_uploadTaskWithRequest:fromData:));
        SwizzleInstanceMethod(sessionClass, @selector(uploadTaskWithRequest:fromData:completionHandler:), @selector(ab_uploadTaskWithRequest:fromData:completionHandler:));
    }
}
