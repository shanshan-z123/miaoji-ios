# 喵记账 iOS 版

安卓那套界面（`WebAssets/index.html` + `WebAssets/art/`）的原生 WebView 套壳，Swift + WKWebView。

- 页面跑在内置本地 HTTP 服务 `http://127.0.0.1:8787`，保证 localStorage 持久化。
- `WebAssets/` 与 App 图标由 Actions 从 `ASSETS_URL` 下载解压。

## 装到 iPhone（不需要付费开发者账号）

Windows + Sideloadly（免费）：选 ipa → 填 Apple ID → Start → 手机端信任开发者。免费签名 7 天有效，到期覆盖重签即可，数据不丢。
