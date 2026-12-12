#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "XcodeGen is required. Install it with: brew install xcodegen"
  exit 1
fi

xcodegen generate

xcodebuild \
  -project LanternLedger.xcodeproj \
  -scheme LanternLedger \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  DEVELOPMENT_TEAM="" \
  PROVISIONING_PROFILE_SPECIFIER="" \
  build

APP_PATH="$(find build/Build/Products/Release-iphoneos -maxdepth 1 -name 'LanternLedger.app' -print -quit)"
if [ -z "$APP_PATH" ]; then
  echo "LanternLedger.app was not produced."
  exit 1
fi

rm -rf artifacts
mkdir -p artifacts/Payload
cp -R "$APP_PATH" artifacts/Payload/
(cd artifacts && zip -qry LanternLedger-unsigned.ipa Payload)

echo "Built: $ROOT/artifacts/LanternLedger-unsigned.ipa"
