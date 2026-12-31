//
//  BUFLNSplashAdapter.m
//

#import "BUFLNSplashAdapter.h"
#import "BUFLNAdBidUtil.h"
#import <FLNAdSDK/FLNSplashAd.h>

@interface BUFLNSplashAdapter () <FLNSplashAdDelegate>
@property (nonatomic, strong, nullable) FLNSplashAd *splashAd;
@property (nonatomic, weak, nullable) UIView *customBottomView;
@property (nonatomic, copy) NSDictionary *lastLoadParameter;
@property (nonatomic, assign) BOOL didRenderSuccess;
@end

@implementation BUFLNSplashAdapter

- (BUMMediatedAdStatus)mediatedAdStatus {
    if (self.didRenderSuccess && self.splashAd && [self.splashAd isReady]) {
        return BUMMediatedAdStatusNormal;
    }
    return BUMMediatedAdStatusUnknown;
}

- (void)loadSplashAdWithSlotID:(NSString *)slotID andParameter:(NSDictionary *)parameter {
    self.lastLoadParameter = parameter ?: @{};
    self.customBottomView = parameter[BUMAdLoadingParamSPCustomBottomView];
    self.didRenderSuccess = NO;
    self.splashAd.delegate = nil;
    self.splashAd = [[FLNSplashAd alloc] initWithPosId:slotID];
    self.splashAd.delegate = self;
    id timeoutVal = parameter[BUMAdLoadingParamSPTolerateTimeout];
    if ([timeoutVal respondsToSelector:@selector(doubleValue)]) {
        NSTimeInterval t = [timeoutVal doubleValue];
        if (t > 0) {
            self.splashAd.timeout = t;
        }
    }
    [self.splashAd loadAd];
}

- (void)showSplashAdInWindow:(UIWindow *)window parameter:(NSDictionary *)__unused parameter {
    if (!window || !self.didRenderSuccess || !self.splashAd || ![self.splashAd isReady]) {
        return;
    }
    [self.splashAd showAdInWindow:window withBottomView:self.customBottomView];
}

- (void)dismissSplashAd {
    self.didRenderSuccess = NO;
    self.splashAd.delegate = nil;
    self.customBottomView = nil;
    self.splashAd = nil;
}

- (void)didReceiveBidResult:(BUMMediaBidResult *)result {
    [BUFLNAdBidUtil applyMediaBidResult:result adObject:self.splashAd];
}

#pragma mark - FLNSplashAdDelegate

- (void)splashAdDidLoad:(FLNSplashAd *)__unused splashAd {
    // 6.2.3.15+ 等待素材就绪回调 splashAdRenderSuccess: 后再通知 GroMore 加载成功
}

- (void)splashAdLoadFail:(FLNSplashAd *)splashAd error:(NSError *)error {
    if (splashAd != self.splashAd) {
        return;
    }
    self.didRenderSuccess = NO;
    NSDictionary *ext = [BUFLNAdBidUtil loadExtWithECPM:-1
                                            requestId:splashAd.requestId
                                            parameter:nil];
    [self.bridge splashAd:self didLoadFailWithError:error ext:ext];
}

- (void)splashAdRenderSuccess:(FLNSplashAd *)splashAd {
    if (splashAd != self.splashAd) {
        return;
    }
    self.didRenderSuccess = YES;
    NSDictionary *ext = [BUFLNAdBidUtil loadExtWithECPM:splashAd.eCPM
                                            requestId:splashAd.requestId
                                            parameter:self.lastLoadParameter];
    [self.bridge splashAd:self didLoadWithExt:ext];
}

- (void)splashAdRenderFail:(FLNSplashAd *)splashAd error:(NSError *)error {
    if (splashAd != self.splashAd) {
        return;
    }
    self.didRenderSuccess = NO;
    NSDictionary *ext = [BUFLNAdBidUtil loadExtWithECPM:-1
                                            requestId:splashAd.requestId
                                            parameter:nil];
    [self.bridge splashAd:self didLoadFailWithError:error ext:ext];
}

- (void)splashAdDidShow:(FLNSplashAd *)__unused splashAd {
    [self.bridge splashAdWillVisible:self];
}

- (void)splashAdShowFailed:(FLNSplashAd *)__unused splashAd withError:(NSError *)error {
    [self.bridge splashAdDidShowFailed:self error:error];
}

- (void)splashAdClicked:(FLNSplashAd *)__unused splashAd {
    [self.bridge splashAdDidClick:self];
}

- (void)splashAdClosed:(FLNSplashAd *)__unused splashAd {
    [self.bridge splashAdDidClose:self];
    self.didRenderSuccess = NO;
    self.splashAd.delegate = nil;
    self.customBottomView = nil;
    self.splashAd = nil;
}

- (void)splashAdSkip:(FLNSplashAd *)__unused splashAd time:(NSInteger)__unused time {
    [self.bridge splashAdDidClickSkip:self];
}

@end
