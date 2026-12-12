"""Static verification for the Lantern Ledger app package.

This checks the parts that can be verified without macOS/Xcode:
- product naming (no test/demo/permission style names)
- bundle identifiers and App Group consistency
- entitlements in both the app and the widget
- 1024x1024 opaque app icon
- privacy manifest and no tracking declaration
- widget extension metadata
- unsigned IPA build workflow
"""

from __future__ import annotations

import plistlib
import re
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
APP_GROUP = "group.com.vikramrohan.lanternledger"
APP_BUNDLE = "com.vikramrohan.lanternledger"
WIDGET_BUNDLE = "com.vikramrohan.lanternledger.widget"
BAD_NAME = re.compile(r"\b(test|tests|testing|demo|dummy|sample|permission|privilege)\b", re.I)

fails: list[str] = []


def check(name: str, ok: bool, detail: str = "") -> None:
    print(("PASS " if ok else "FAIL ") + name + (f" | {detail}" if detail else ""))
    if not ok:
        fails.append(name)


def read_plist(path: Path) -> dict:
    return plistlib.loads(path.read_bytes())


app_info = read_plist(ROOT / "LanternLedger" / "Info.plist")
widget_info = read_plist(ROOT / "LanternLedgerWidget" / "Info.plist")
app_ent = read_plist(ROOT / "LanternLedger" / "LanternLedger.entitlements")
widget_ent = read_plist(ROOT / "LanternLedgerWidget" / "LanternLedgerWidget.entitlements")
app_privacy = read_plist(ROOT / "LanternLedger" / "PrivacyInfo.xcprivacy")
widget_privacy = read_plist(ROOT / "LanternLedgerWidget" / "PrivacyInfo.xcprivacy")

app_name = str(app_info.get("CFBundleDisplayName", ""))
widget_name = str(widget_info.get("CFBundleDisplayName", ""))
check("app display name is meaningful", bool(app_name.strip()), app_name)
check("app display name has no test/demo/permission style words", not BAD_NAME.search(app_name), app_name)
check("widget display name has no test/demo/permission style words", not BAD_NAME.search(widget_name), widget_name)
check("app bundle display name is Lantern Ledger", app_name == "Lantern Ledger", app_name)

project = (ROOT / "project.yml").read_text(encoding="utf-8")
check("project declares app bundle id", APP_BUNDLE in project, APP_BUNDLE)
check("project declares widget bundle id", WIDGET_BUNDLE in project, WIDGET_BUNDLE)
check("project links both targets", "LanternLedgerWidget" in project and "LanternLedger:" in project)

for label, ent in (("app", app_ent), ("widget", widget_ent)):
    groups = ent.get("com.apple.security.application-groups") or []
    check(f"{label} entitlements include App Group", APP_GROUP in groups, str(groups))

check("app and widget share the same App Group",
      (app_ent.get("com.apple.security.application-groups") or []) ==
      (widget_ent.get("com.apple.security.application-groups") or []))

shared = (ROOT / "Shared" / "LedgerData.swift").read_text(encoding="utf-8")
check("shared code declares the App Group", APP_GROUP in shared)
check("shared code uses the App Group UserDefaults suite",
      "UserDefaults(suiteName: identifier)" in shared)

app_source = "\n".join(
    p.read_text(encoding="utf-8")
    for p in (ROOT / "LanternLedger").glob("*.swift")
)
widget_source = (ROOT / "LanternLedgerWidget" / "LanternLedgerWidget.swift").read_text(encoding="utf-8")
check("app uses the shared ledger store", "LedgerStore" in app_source)
check("widget reads the shared App Group data", "loadEntries()" in widget_source)
check("widget declares WidgetKit extension", "com.apple.widgetkit-extension" in
      str(widget_info.get("NSExtension", {}).get("NSExtensionPointIdentifier", "")))
check("app has no networking API in Swift sources",
      not re.search(r"URLSession|NSURLConnection|Network\\.", app_source + widget_source))

icon_path = ROOT / "LanternLedger" / "Assets.xcassets" / "AppIcon.appiconset" / "icon-1024.png"
check("app icon exists", icon_path.exists(), str(icon_path))
if icon_path.exists():
    with Image.open(icon_path) as im:
        check("app icon is 1024x1024", im.size == (1024, 1024), str(im.size))
        check("app icon is opaque RGB", im.mode == "RGB", im.mode)
        check("app icon has no transparency", "A" not in im.mode, im.mode)

check("privacy manifest has no tracking", app_privacy.get("NSPrivacyTracking") is False)
check("privacy manifest declares UserDefaults access",
      any(x.get("NSPrivacyAccessedAPIType") == "NSPrivacyAccessedAPICategoryUserDefaults"
          for x in (app_privacy.get("NSPrivacyAccessedAPITypes") or [])))
check("widget privacy manifest has no tracking", widget_privacy.get("NSPrivacyTracking") is False)
check("privacy manifest collects no data", not (app_privacy.get("NSPrivacyCollectedDataTypes") or []))

workflow = (ROOT / ".github" / "workflows" / "build-unsigned-ipa.yml").read_text(encoding="utf-8")
check("CI builds an unsigned IPA", "CODE_SIGNING_ALLOWED=NO" in workflow and "unsigned.ipa" in workflow)
check("CI packages the app bundle", "Payload" in workflow)

readme = (ROOT / "README.md").read_text(encoding="utf-8") if (ROOT / "README.md").exists() else ""
check("README explains App Group setup", "App Group" in readme and APP_GROUP in readme)
check("README explains build/upload path", "Build" in readme and "upload" in readme.lower())

print()
print("RESULT", "PASS" if not fails else f"FAIL: {', '.join(fails)}")
raise SystemExit(0 if not fails else 1)
