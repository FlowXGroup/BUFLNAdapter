//
//  BUFLNConfigAdapter.m
//

#import "BUFLNConfigAdapter.h"
#import <BUAdSDK/BUMPrivacyConfig.h>
#import <FLNAdSDK/FLNAdSDKManager.h>
#import <FLNAdSDK/FLNInitConfig.h>

@interface BUFLNConfigAdapter ()
@property (nonatomic, strong) NSMutableDictionary *flnInitMetrics;
@property (nonatomic, assign) NSInteger personalizedEnable;
@property (nonatomic, assign) NSInteger sensorEnable;
@end

@implementation BUFLNConfigAdapter

- (instancetype)init {
    if (self = [super init]) {
        _flnInitMetrics = [@{ @"status" : @(NO), @"duration" : @(0) } mutableCopy];
        _personalizedEnable = 0;
        _sensorEnable = 0;
    }
    return self;
}

- (BUMCustomAdapterVersion *)basedOnCustomAdapterVersion {
    return BUMCustomAdapterVersion1_1;
}

- (void)initializeAdapterWithConfiguration:(BUMSdkInitConfig *)initConfig {
    NSString *appId = initConfig.appID;
    if (appId.length == 0) {
        return;
    }
    FLNInitConfig *cfg = [[FLNInitConfig alloc] init];
    cfg.appId = appId;
    cfg.userId = @"";
    cfg.personalizedEnable = self.personalizedEnable;
    cfg.sensorEnable = self.sensorEnable;

    CFAbsoluteTime begin = CFAbsoluteTimeGetCurrent();
    __weak typeof(self) weakSelf = self;
    [[FLNAdSDKManager sharedInstance] startWithConfig:cfg
                                    completionHandler:^(BOOL success, NSError * _Nullable __unused error) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!self) {
            return;
        }
        NSInteger ms = (NSInteger)((CFAbsoluteTimeGetCurrent() - begin) * 1000);
        self.flnInitMetrics[@"status"] = @(success);
        self.flnInitMetrics[@"duration"] = @(ms);
    }];
}

- (NSString *)adapterVersion {
    return @"1.0.0";
}

- (NSString *)networkSdkVersion {
    return [FLNAdSDKManager sdkVersion] ?: @"";
}

- (NSMutableDictionary *)adnInitInfo {
    return self.flnInitMetrics;
}

- (void)didRequestAdPrivacyConfigUpdate:(NSDictionary *)config {
    // GroMore：初始化方法调用前一定会触发一次。
    id personal = config[(NSString *)kBUMPrivacyLimitPersonalAds];
    if ([personal respondsToSelector:@selector(integerValue)]) {
        // 0 不限制 / 1 限制，与 FLN personalizedEnable 一致。
        self.personalizedEnable = [personal integerValue];
    }
    id motion = config[(NSString *)kBUMPrivacyMotionInfo];
    if ([motion respondsToSelector:@selector(integerValue)]) {
        // GroMore motion_info：0 不允许采集，1 允许。FLN sensorEnable：0 开，1 关。
        self.sensorEnable = [motion integerValue] == 0 ? 1 : 0;
    }
}

- (void)didReceiveConfigUpdateRequest:(BUMUserConfig *)__unused config {
}

@end
