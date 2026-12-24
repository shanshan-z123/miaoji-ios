# 喵记账 iOS 版

安卓那套界面（`WebAssets/index.html` + `WebAssets/art/`）的原生 WebView 套壳，Swift + WKWebView。

## 构建

推代码到 `main` 跑 `Build iOS IPA`：编译产物为 `Miaoji-unsigned.ipa`，上传为 Artifact。

- runner：`macos-15-intel`（本账号不支持 `macos-14` 的 arm64 配置）
- XcodeGen 用官方预编译包
- 页面跑在内置本地 HTTP 服务 `http://127.0.0.1:8787`，保证 localStorage 持久化

## 装到 iPhone

Windows + Sideloadly：选 ipa → 填 Apple ID → Start → 手机「设置 → 通用 → VPN与设备管理」里信任。免费签名 7 天，到期覆签即可，数据不丢。
