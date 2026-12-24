# 喵记账 iOS 版

安卓那套界面（`WebAssets/index.html` + `WebAssets/art/`）的原生 WebView 套壳，Swift + WKWebView。

## 编出 ipa —— 两条路任选

### 路 1：GitHub Actions
`.github/workflows/ios.yml`，推代码自动跑。runner 用 `macos-15-intel`（本账号不支持 `macos-14` arm64）。产物在 Artifacts → `Miaoji-unsigned-ipa`。

### 路 2：Codemagic（免费 macOS 云，排队短）
`codemagic.yaml` 已就绪：

1. 浏览器打开 https://codemagic.io ，用 GitHub 账号登录
2. Add application → 选 `miaoji-ios` → Finish
3. workflow 选 `ios-unsigned` → **Start new build**
4. 几分钟后构建页 **Artifacts** 下载 `Miaoji-unsigned.ipa`

## 装到 iPhone（不需要付费开发者账号）

Windows + Sideloadly（免费）：

1. 装 Sideloadly 与 iTunes（提供驱动），iPhone 连电脑并「信任」
2. ipa 拖进 Sideloadly，Apple ID 填自己的，Start
3. 手机：设置 → 通用 → VPN 与设备管理 → 开发者 App → 信任
4. 免费签名 7 天，到期重新 Start 覆盖即可，数据不丢

## 实现要点

- 页面跑在内置本地 HTTP 服务 `http://127.0.0.1:8787`，保证 localStorage 持久化（`file://` 在部分 iOS 版本会丢数据）
- WebView 约束在安全区内，底部导航不会被 Home 指示条压住
- App 图标：趴在本子上睡觉的小猫（1024，不透明底）
