# 喵记账 iOS 版

安卓那套界面（`WebAssets/index.html` + `WebAssets/art/`）的原生 WebView 套壳，Swift + WKWebView。

- 页面跑在内置本地 HTTP 服务 `http://127.0.0.1:8787`，保证 localStorage 持久化（`file://` 在部分 iOS 版本会丢数据）。
- 界面资源与安卓完全同源，改 `WebAssets/` 即可两边同步。
- `WebAssets/` 与 App 图标不在仓库里，由 Actions 从固定地址下载并解压（见 `.github/workflows/ios.yml` 的 `ASSETS_URL`）。

## 编出 ipa

推代码到 `main` 会自动跑 `Build iOS IPA`：

1. `brew install xcodegen` → `xcodegen generate` 生成 `Miaoji.xcodeproj`
2. `xcodebuild -sdk iphoneos CODE_SIGNING_ALLOWED=NO` 编出无签名 `.app`
3. 打成 `Miaoji-unsigned.ipa`，上传 Artifact，并把 base64 分片提交到 `dist/`

## 装到 iPhone（不需要付费开发者账号）

Windows + [Sideloadly](https://sideloadly.io/)（免费）或 AltStore：

1. iPhone 连电脑并信任，Sideloadly 里选 ipa、填 Apple ID、Start
2. 手机：设置 → 通用 → VPN与设备管理 → 开发者App → 信任
3. 免费账号签名有效期 7 天，到期用 Sideloadly 重新 Start 覆盖即可，数据不丢

想一年不折腾就上 $99 开发者账号，用 `xcodebuild archive` + `-exportArchive`（ad-hoc）签名。
