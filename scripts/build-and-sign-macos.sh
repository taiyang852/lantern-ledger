#!/bin/bash
# 在 macOS 上构建 + 签名 Lantern Ledger（App + Widget 双 profile）。
#
# 用法：
#   P12=/path/dist.p12 P12_PASSWORD=123456 \
#   HOST_PROFILE=/path/host.mobileprovision \
#   WIDGET_PROFILE=/path/widget.mobileprovision \
#   ./scripts/build-and-sign-macos.sh
#
# 产物：artifacts/LanternLedger-signed.ipa
set -euo pipefail

P12="${P12:?需要 P12=/path/to/dist.p12}"
P12_PASSWORD="${P12_PASSWORD:?需要 P12_PASSWORD}"
HOST_PROFILE="${HOST_PROFILE:?需要 HOST_PROFILE=/path/host.mobileprovision}"
WIDGET_PROFILE="${WIDGET_PROFILE:?需要 WIDGET_PROFILE=/path/widget.mobileprovision}"

cd "$(dirname "$0")/.."
echo "== 1/6 生成工程"
command -v xcodegen >/dev/null || brew install xcodegen
xcodegen generate

echo "== 2/6 编译（不签名）"
xcodebuild \
  -project LanternLedger.xcodeproj \
  -scheme LanternLedger \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" DEVELOPMENT_TEAM="" PROVISIONING_PROFILE_SPECIFIER="" \
  build

echo "== 3/6 导入签名身份"
KEYCHAIN=lantern-build.keychain
security delete-keychain "$KEYCHAIN" 2>/dev/null || true
security create-keychain -p "" "$KEYCHAIN"
security set-keychain-settings -lut 3600 "$KEYCHAIN"
security unlock-keychain -p "" "$KEYCHAIN"
security list-keychains -d user -s "$KEYCHAIN"
security import "$P12" -k "$KEYCHAIN" -P "$P12_PASSWORD" -T /usr/bin/codesign -T /usr/bin/security
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "" "$KEYCHAIN" >/dev/null
IDENTITY=$(security find-identity -v -p codesigning "$KEYCHAIN" | grep -m1 '"' | sed -E 's/.*"(.+)".*/\1/')
echo "   identity: $IDENTITY"

echo "== 4/6 安装描述文件 + 提取 entitlements"
PDIR="$HOME/Library/MobileDevice/Provisioning Profiles"
mkdir -p "$PDIR"
cp "$HOST_PROFILE" "$PDIR/host.mobileprovision"
cp "$WIDGET_PROFILE" "$PDIR/widget.mobileprovision"
security cms -D -i "$PDIR/host.mobileprovision" -o host.plist
security cms -D -i "$PDIR/widget.mobileprovision" -o widget.plist
plutil -extract Entitlements xml1 -o host.entitlements host.plist
plutil -extract Entitlements xml1 -o widget.entitlements widget.plist

echo "== 5/6 签名（先 widget，再外层 app）"
APP="build/Build/Products/Release-iphoneos/LanternLedger.app"
APPEX="$APP/PlugIns/LanternLedgerWidget.appex"
test -d "$APP"
if [ -d "$APPEX" ]; then
  cp "$PDIR/widget.mobileprovision" "$APPEX/embedded.mobileprovision"
  codesign --force --generate-entitlement-der --timestamp=none \
    --sign "$IDENTITY" --entitlements widget.entitlements "$APPEX"
  echo "   widget signed"
else
  echo "   !! 没找到 $APPEX"
fi
cp "$PDIR/host.mobileprovision" "$APP/embedded.mobileprovision"
codesign --force --generate-entitlement-der --timestamp=none \
  --sign "$IDENTITY" --entitlements host.entitlements "$APP"
codesign --verify --deep --strict --verbose=2 "$APP"

echo "== 6/6 打包"
rm -rf artifacts && mkdir -p artifacts/Payload
cp -R "$APP" artifacts/Payload/
( cd artifacts && zip -qry LanternLedger-signed.ipa Payload )
ls -la artifacts/

security delete-keychain "$KEYCHAIN" 2>/dev/null || true
echo "完成: $(pwd)/artifacts/LanternLedger-signed.ipa"
