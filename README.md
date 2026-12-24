# HermesEnabler2

**中文** · [English](README.en.md)

基于 [`RyanChanUnknown/hermesenabler-installer`](https://github.com/RyanChanUnknown/hermesenabler-installer) 的修复版 macOS 图形安装器：用**免费 Apple ID** 给 [HermesEnabler](https://github.com/pookjw/HermesEnabler) 签名，把 iPhone 宿主 App 与内嵌 Watch App 一次装好，并正确写入 Watch 的 App Group 与 provisioning profile。

## 相关仓库

| 项目 | 链接 |
|---|---|
| 本仓库（HermesEnabler2 安装器） | https://github.com/Kisonmak/HermesEnabler2 |
| HermesEnabler 原仓库（表盘 / IPA 来源） | https://github.com/pookjw/HermesEnabler |
| 上游安装器（本项目的基线） | https://github.com/RyanChanUnknown/hermesenabler-installer |
| isideload（上游依赖） | https://github.com/nab138/isideload |

### HermesEnabler 1.7.1 原版 IPA 下载

上游 HermesEnabler 为 MIT 许可，允许再分发。本仓库 Release `v2.0` 附带**原版未改动**的 1.7.1 IPA，方便直接下载使用：

- [HermesEnabler-1.7.1.ipa（本仓库 Release 资产）](https://github.com/Kisonmak/HermesEnabler2/releases/download/v2.0/HermesEnabler-1.7.1.ipa)
- [上游原版发布页（pookjw/HermesEnabler v1.7.1）](https://github.com/pookjw/HermesEnabler/releases/tag/1.7.1)

SHA256：`fd8cb53469c89553a08adfa3a7ca2de1a4471246ce12cdaae320ea5dfd207c60`（与上游 `HermesEnabler.ipa` 逐字节一致；版权与 MIT 许可见 `THIRD_PARTY_LICENSES.md`）。

**必须使用原版 IPA**，不要使用手动改过 Bundle ID 的 IPA，否则 Watch App 的 `WKCompanionAppBundleIdentifier` 与宿主不匹配，会被系统拒装。

## 修复了什么问题

上游安装器在真机上会连续撞到几个阻塞，HermesEnabler2 从源码层面修掉：

1. **硬编码作者手表 UDID → `device not found`（核心修复）**
   上游 `src/main.rs` 把作者自己的 Apple Watch UDID 写死为默认值。任何其它手表运行到「正在把手表 App 推到 …」时都会报：
   `ERROR: The specified device was not found (com.apple.dt.CoreDeviceError error 1000)`。
   本版改为**通过 `xcrun devicectl list devices` 自动发现已配对的 Apple Watch**，并支持 `WATCH_UDID` 环境变量 / 界面输入框手动指定；源码与二进制中不含任何私人 UDID。

2. **Apple grandslam 503 → 登录 / 取开发者 token 失败**
   共享代理出口 IP 会被 Apple `gsa.apple.com/grandslam/GsService2` 限流，连续返回 `503 Service Temporarily Unavailable`，换 anisette 服务也无法解决。本版**默认直连 Apple 节点**（不继承 `HTTP_PROXY` / `HTTPS_PROXY` / `ALL_PROXY`），并在界面提供「使用系统代理」开关，供需要代理的网络环境自行启用。

3. **anisette 单点与硬编码**
   默认服务从 `ani.stikstore.app` 切到实测更快的 `ani.sidestore.io`，且界面与 `ANISETTE_URL` 均可自定义，服务失效时无需重新编译。

4. **Xcode 27.3 SwiftUI 宏编译失败**
   `swift-plugin-server` 在受限沙盒下报 `malformed response`，导致 `@State` 宏展开失败。构建脚本加入 `-disable-sandbox` 解决。

5. **继承上游的核心修复**（详见 [`docs/PATCHES.md`](docs/PATCHES.md)）
   - Watch App 的 App Group 关联改用 `DeveloperDeviceType::Watchos`，不再被 `continue` 跳过（否则手表打开即报 `MobileGestalt 访问失败`）；
   - anisette `client_info` 从服务端动态获取，避免 Apple 拒绝旧写死值；
   - iPhone 走 `installation_proxy`、手表走 `xcrun devicectl` 双通道，不依赖 legacy companion proxy。

## 真机验证

2026-12-24 实测通过：

- macOS 27.3 / Xcode 27.3
- iPhone（iOS 27.3.1，开发者模式已开启，USB 直连并信任）
- Apple Watch（**watchOS 27.3.1**，build `27C47`，开发者模式已开启，与 Mac 通过 Xcode Device Hub 完成开发配对）
- 免费 Apple ID 签名，IPA 为 HermesEnabler **1.7.1 原版官方包**
- 结果：iPhone 与 Watch 两端均安装完成，Watch App 正常启动

> 「支持 27.3.1」**仅指安装器能把 App 装到 27.3.1 设备并运行**，不等于 HermesEnabler 1.7.1 在该系统上能解锁全部 Hermès 表盘。其他 iOS / watchOS 版本未逐一验证，机制上同样适用。

## 表盘数量与风险（watchOS 27.3.x 必读）

装好后表盘列表里**只有 2 个 Hermès 表盘是正常的，不是安装失败或漏装**：

- `Hermès – Fathom and Wonder (2026)`
- `Hermès – Faubourg Party (2025)`

![iPhone「Watch」App 我的表盘：显示两个注入的 Hermès 表盘](assets/watch-faces-27.3.1.png)

原因（见上游 `HermesEnabler 1.7.1` 源码 `HermesCompanion/HermesFaceSync.m` 第 12–13、554–560 行）：watchOS 27.3 起 `MobileContainerManager` 拒绝写 MobileGestalt，原先靠伪装 `DeviceBrand` 解锁整批 Hermès 表盘的路子失效；现在改走 iPhone 端 FaceSync 表盘同步，而系统里自带的 Hermès 表盘包只有这两个。27.3.1 不在手表端 `WatchBuildSupport.swift` 白名单内，手表端会提示 Continue on Phone，需在 iPhone 端 `Add Hermès Faces` 注入这两个表盘。

**⚠️ 风险警告：在非 Hermès 硬件上选中/切换到任一注入表盘，会导致 ClockFace 反复重启或黑屏。** App 默认不会主动切换当前表盘，点选属于自愿操作；若已出现黑屏或重启循环，在 iPhone「Watch」App 里切回任意普通表盘即可恢复。

## 使用

1. 从 Releases 下载 `HermesEnabler2-2.0.dmg`，把 `HermesEnabler2.app` 拖进「应用程序」。
2. 首次打开：右键 → 打开 → 再点打开；或终端执行 `xattr -cr /Applications/HermesEnabler2.app`。
3. 下载**原版 IPA**：可直接用本仓库 Release 附带的 [HermesEnabler-1.7.1.ipa](https://github.com/Kisonmak/HermesEnabler2/releases/download/v2.0/HermesEnabler-1.7.1.ipa)，或去 [pookjw/HermesEnabler/releases](https://github.com/pookjw/HermesEnabler/releases) 下载最新版本（不要使用改过 Bundle ID 的 IPA）。
4. 前期准备：
   - iPhone：设置 → 隐私与安全性 → 开发者模式开启并重启确认；USB 连 Mac 并信任；设置 → 通用 → VPN 与设备管理 → 信任开发者证书。
   - Apple Watch：与 iPhone 配对，通过 Xcode Device Hub 与 Mac 完成开发配对，使「设置 → 隐私与安全性 → 开发者模式」出现，开启并重启确认。
   - 配对过程中保持 iPhone 解锁、USB 插着、手表解锁且靠近 iPhone。
5. 打开 HermesEnabler2：填 Apple ID / 密码 → 选原版 IPA → 手表 UDID 会自动检测（可手动改）→ 点「开始安装」→ 2FA 弹窗填 6 位码。
6. 跑完后在手表上打开 HermesEnabler，**先点 `Backup MG` 备份干净 MobileGestalt**，再去开 Hermès 表盘。改过 MobileGestalt 后**不要再点 `Backup MG`**，否则会用改后的状态覆盖干净备份。

### 命令行

```bash
APPLE_ID=you@example.com ./hcli /path/to/HermesEnabler.ipa [iphone-udid]
# 可选：WATCH_UDID=... ANISETTE_URL=...
```

源码构建版会自动发现手表 UDID；预编译 `hcli` 二进制中该默认值为占位符，需通过 `WATCH_UDID` 或 GUI 传入。

## 已知限制

- 免费证书 **7 天**过期，到期后重跑一次安装器续期，Bundle ID 不变、数据不丢。
- 免费账号仅有 1 张开发证书，遇到 `7460` 时安装器会吊销旧证书，用该证书签过的其它 App 会失效。
- 改 MobileGestalt 属于非官方操作，可能导致设备异常，风险自负；与 Apple Inc. 无关。
- 若运行环境的 Apple 服务只能经代理访问，勾选「使用系统代理」；若该出口 IP 被 Apple 限流，仍可能返回 503，需更换网络后重试。

## 从源码构建

依赖 Rust（`cargo`）与 Xcode Command Line Tools：

```bash
cargo build --release
bash scripts/build.sh
bash scripts/make-dmg.sh
```

目录结构：

```
src/main.rs          命令行：登录 → 签名 → 装手机 → 推手表
gui/main.swift       SwiftUI 外壳
vendor/isideload/    打过补丁的 isideload 0.3.17
scripts/build.sh     组装 HermesEnabler2.app
scripts/make-dmg.sh  打 DMG
assets/AppIcon.icns  图标（SF Symbol 手表）
docs/PATCHES.md      改了 isideload 哪些地方、为什么
```

## 许可

本项目沿用上游 [MIT License](LICENSE)；第三方依赖许可见 [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)。原始版权归 HermesEnabler、iloader、isideload 各作者所有。
