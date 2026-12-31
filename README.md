# BUFLNAdapter

GroMore Adapter。依赖 `FLNAdSDK` Pod，不内含 `FLNAdSDK.xcframework`。

## 要求

- iOS 13.0+
- `FLNAdSDK` >= 6.2.4.12（主工程 Pod 集成，需显式声明）
- `Ads-CN`（穿山甲 / GroMore，版本由主工程按 GroMore 文档指定）

## 用户接入

在 Podfile 中：

```ruby
platform :ios, '13.0'

pod 'BUFLNAdapter',
  :git => 'https://github.com/FlowXGroup/BUFLNAdapter.git',
  :tag => '1.0.0'

# FLNAdSDK 必须显式写，否则 CocoaPods 拉不到
pod 'FLNAdSDK',
  :git => 'https://github.com/FlowXGroup/FLNAdSDK-iOS.git',
  :tag => '6.2.4.12'

pod 'Ads-CN', '7.7.0.5', :subspecs => ['BUAdSDK', 'CSJMediation']
```

```bash
pod install
```

用 `.xcworkspace` 打开工程。不要再手拖 `FLNAdSDK.xcframework`。

## GroMore 控制台类名

| 用途 | 类名 |
|------|------|
| 初始化 | `BUFLNConfigAdapter` |
| 开屏 | `BUFLNSplashAdapter` |
| 激励视频 | `BUFLNRewardedVideoAdapter` |
| 插屏 | `BUFLNInterstitialAdapter` |
| 原生 | `BUFLNNativeAdapter` |

原生只走 FLN 模板渲染（`FLNNativeExpressAd`），不支持自渲染。
