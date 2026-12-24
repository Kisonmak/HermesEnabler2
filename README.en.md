# HermesEnabler2

**English** · [中文](README.md)

A patched macOS GUI installer for [HermesEnabler](https://github.com/pookjw/HermesEnabler),
based on [`RyanChanUnknown/hermesenabler-installer`](https://github.com/RyanChanUnknown/hermesenabler-installer).
It signs the official IPA with a **free Apple ID** and installs both the iPhone
companion app and the embedded Watch app with the proper App Group entitlement.

## Links

| Project | URL |
|---|---|
| This repo | https://github.com/Kisonmak/HermesEnabler2 |
| HermesEnabler (faces / IPA source) | https://github.com/pookjw/HermesEnabler |
| Upstream installer (baseline) | https://github.com/RyanChanUnknown/hermesenabler-installer |

### Official HermesEnabler 1.7.1 IPA

HermesEnabler is MIT-licensed, so redistribution is permitted. Release `v2.0` of
this repo bundles the **unmodified** official 1.7.1 IPA for convenience:

- [HermesEnabler-1.7.1.ipa (this repo's Release asset)](https://github.com/Kisonmak/HermesEnabler2/releases/download/v2.0/HermesEnabler-1.7.1.ipa)
- [Upstream release page (pookjw/HermesEnabler v1.7.1)](https://github.com/pookjw/HermesEnabler/releases/tag/1.7.1)

SHA256: `fd8cb53469c89553a08adfa3a7ca2de1a4471246ce12cdaae320ea5dfd207c60`
(byte-identical to upstream `HermesEnabler.ipa`; copyright and MIT notice in
`THIRD_PARTY_LICENSES.md`).

**Always use the unmodified IPA.** A IPA with a hand-edited Bundle ID will fail
Watch app installation because `WKCompanionAppBundleIdentifier` no longer matches
the companion app.

## Fixes over upstream

1. **Hardcoded author Watch UDID → `device not found` (core fix).** Upstream
   `src/main.rs` defaults `WATCH_UDID` to the author's own Apple Watch UDID,
   so pushing the Watch app fails with
   `CoreDeviceError 1000` on any other watch. This fork auto-detects the paired
   Apple Watch via `xcrun devicectl list devices`, with `WATCH_UDID` / GUI
   override, and contains no private UDID anywhere.
2. **Apple grandslam 503 on login / token.** Shared proxy egress IPs get throttled
   by `gsa.apple.com/grandslam/GsService2` (HTTP 503). Proxy env vars are now
   stripped by default (direct Apple connection), with a GUI toggle to opt back
   into the system proxy.
3. **Configurable anisette.** Default changed to `https://ani.sidestore.io`;
   overridable via `ANISETTE_URL` or the GUI.
4. **Xcode 27.3 SwiftUI macro build failure.** `scripts/build.sh` passes
   `-disable-sandbox` to `swiftc` so `swift-plugin-server` expands `@State`.
5. Inherits upstream's App Group and dynamic `client_info` patches
   (see [docs/PATCHES.md](docs/PATCHES.md)).

## Verified on

2026-12-24: macOS 27.3 / Xcode 27.3, iPhone (iOS 27.3.1), Apple Watch
(**watchOS 27.3.1**, build `27C47`), free Apple ID, HermesEnabler 1.7.1 official
IPA. Both installs succeeded. Other OS versions are not individually verified.

> "Supports 27.3.1" means **the installer can install and run the app on 27.3.1
> devices** — it does not mean HermesEnabler 1.7.1 unlocks every Hermès watch face
> on that OS version.

## Watch faces and risk (watchOS 27.3.x — read first)

Seeing **only 2 Hermès watch faces** after setup is expected, not a failed or
incomplete install:

- `Hermès – Fathom and Wonder (2026)`
- `Hermès – Faubourg Party (2025)`

![iPhone Watch app "My Faces" showing the two injected Hermès faces](assets/watch-faces-27.3.1.png)

Why (see upstream `HermesEnabler 1.7.1`, `HermesCompanion/HermesFaceSync.m`,
lines 12–13 and 554–560): starting with watchOS 27.3, `MobileContainerManager`
refuses writes to MobileGestalt, so the old `DeviceBrand` spoof that unlocked the
whole Hermès face catalog no longer works. It now relies on the iPhone-side
FaceSync injection, and only those two Hermès face bundles ship with the system.
27.3.1 is not in the watch-side `WatchBuildSupport.swift` allowlist, so the Watch
app shows "Continue on Phone" and the two faces are injected via `Add Hermès Faces`
on the iPhone.

**⚠️ Selecting either injected face on non-Hermès hardware makes ClockFace
restart repeatedly or go black.** The app does not switch your active face by
default; selecting one is at your own risk. If it happens, switch back to any
normal face in the iPhone Watch app to recover.

## Usage

Download `HermesEnabler2-2.0.dmg` from Releases, drag the app to Applications,
clear quarantine if needed (`xattr -cr /Applications/HermesEnabler2.app`), then
enter your Apple ID, pick the **unmodified** official IPA (also attached to
Release `v2.0`), and click Install.
Enable Developer Mode on both iPhone and Watch first (Mac ↔ Watch development
pairing via Xcode Device Hub is required for the Watch Developer Mode switch to
appear). On the Watch, tap **Backup MG** before changing anything.

## License

MIT — see [LICENSE](LICENSE) and [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
Modifying MobileGestalt is unofficial and at your own risk. Not affiliated with Apple Inc.
