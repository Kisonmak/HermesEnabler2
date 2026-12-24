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

This repo does **not** bundle any IPA. Download the original from
[pookjw/HermesEnabler/releases](https://github.com/pookjw/HermesEnabler/releases).

## Fixes over upstream

1. **Hardcoded author Watch UDID → `device not found` (core fix).** Upstream
   `src/main.rs` defaults `WATCH_UDID` to the author's own Apple Watch UDID
   (`00008310-000A4A103A88E01E`), so pushing the Watch app fails with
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

2026-12-24: macOS 27.3 / Xcode 27.3, iPhone Air (iOS 27.3.1), Apple Watch S12
(**watchOS 27.3.1**, build `27C47`), free Apple ID, HermesEnabler 1.7.1 official
IPA. Both installs succeeded. Other OS versions are not individually verified.

## Usage

Download `HermesEnabler2-2.0.dmg` from Releases, drag the app to Applications,
clear quarantine if needed (`xattr -cr /Applications/HermesEnabler2.app`), then
enter your Apple ID, pick the **unmodified** official IPA, and click Install.
Enable Developer Mode on both iPhone and Watch first (Mac ↔ Watch development
pairing via Xcode Device Hub is required for the Watch Developer Mode switch to
appear). On the Watch, tap **Backup MG** before changing anything.

## License

MIT — see [LICENSE](LICENSE) and [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
Modifying MobileGestalt is unofficial and at your own risk. Not affiliated with Apple Inc.
