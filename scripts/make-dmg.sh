#!/bin/bash
# 生成 DMG（ad-hoc 签名，不分发证书）
set -euo pipefail
cd "$(dirname "$0")/.."
APP=build/HermesEnabler2.app
[ -d "$APP" ] || { echo "先运行 scripts/build.sh"; exit 1; }

STAGE=build/dmgstage
rm -rf "$STAGE"; mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
cp README.md LICENSE THIRD_PARTY_LICENSES.md "$STAGE/"
mkdir -p "$STAGE/assets"
cp assets/watch-faces-27.3.1.png "$STAGE/assets/"

mkdir -p dist
rm -f dist/*.dmg
hdiutil create -volname "HermesEnabler2 Installer" -srcfolder "$STAGE" \
  -ov -format UDZO -fs HFS+ "dist/HermesEnabler2-2.0.dmg"
echo "==> dist/HermesEnabler2-2.0.dmg"
