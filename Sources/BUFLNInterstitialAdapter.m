//
//  BUFLNInterstitialAdapter.m
//

#import "BUFLNInterstitialAdapter.h"
#import "BUFLNAdBidUtil.h"
#import <FLNAdSDK/FLNInterstitialAd.h>

@interface BUFLNInterstitialAdapter () <FLNInterstitialAdDelegate>
@property (nonatomic, strong, nullable) FLNInterstitialAd *interstitialAd;
@property (nonatomic, copy) NSDictionary *lastLoadParameter;
@end

@implementation BUFLNInterstitialAdapter

- (BUMMediatedAdStatus)mediatedAdStatus {
    if (self.interstitialAd && [self.interstitialAd isReady]) {
        return BUMMediatedAdStatusNormal;
    }
    return BUMMediatedAdStatusUnknown;
}

- (void)loadInterstitialAdWithSlotID:(NSString *)slotID andSize:(CGSize)__unused size parameter:(NSDictionary *)parameter {
    self.lastLoadParameter = parameter ?: @{};
    self.interstitialAd = [[FLNInterstitialAd alloc] initWithPosId:slotID];
    self.interstitialAd.delegate = self;
    [self.interstitialAd loadAd];
}

- (BOOL)showAdFromRootViewController:(UIViewController *)viewController parameter:(NSDictionary *)__unused parameter {
    if (!viewController || !self.interstitialAd || ![self.interstitialAd isReady]) {
        return NO;
    }
    [self.interstitialAd presentAdFromRootViewController:viewController];
    return YES;
}

- (void)didReceiveBidResult:(BUMMediaBidResult *)result {
    [BUFLNAdBidUtil applyMediaBidResult:result adObject:self.interstitialAd];
}

#pragma mark - FLNInterstitialAdDelegate

- (void)interstitialAdDidLoad:(FLNInterstitialAd *)interstitialAd {
    NSDictionary *ext = [BUFLNAdBidUtil loadExtWithECPM:[interstitialAd eCPM]
                                            requestId:interstitialAd.requestId
                                            parameter:self.lastLoadParameter];
    [self.bridge interstitialAd:self didLoadWithExt:ext];
}

- (void)interstitialAd:(FLNInterstitialAd *)interstitialAd didFailWithError:(NSError *)error {
    NSDictionary *ext = [BUFLNAdBidUtil loadExtWithECPM:-1
                                            requestId:interstitialAd.requestId
                                            parameter:nil];
    [self.bridge interstitialAd:self didLoadFailWithError:error ext:ext];
}

- (void)interstitialAdDidShow:(FLNInterstitialAd *)__unused interstitial {
    [self.bridge interstitialAdDidVisible:self];
}

- (void)interstitialAdShowFailed:(FLNInterstitialAd *)__unused interstitialAd error:(NSError *)error {
    [self.bridge interstitialAdDidShowFailed:self error:error];
}

- (void)interstitialAdDidClose:(FLNInterstitialAd *)__unused interstitialAd {
    [self.bridge interstitialAdDidClose:self];
    self.interstitialAd = nil;
}

- (void)interstitialAdDidClicked:(FLNInterstitialAd *)__unused interstitialAd {
    [self.bridge interstitialAdDidClick:self];
}

@end
