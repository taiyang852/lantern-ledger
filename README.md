# Lantern Ledger

A small, local-first daily ledger for iPhone. The app records small amounts and notes, and a WidgetKit widget shows today's total. The app and widget share data through the App Group `group.com.vikramrohan.lanternledger`.

## Product

- **Name:** Lantern Ledger
- **Category:** Finance
- **Bundle ID:** `com.vikramrohan.lanternledger`
- **Widget Bundle ID:** `com.vikramrohan.lanternledger.widget`
- **App Group:** `group.com.vikramrohan.lanternledger`
- **Minimum iOS:** 17.0
- **Icon:** 1024×1024, opaque RGB
- **Network:** none
- **Tracking / ads / analytics:** none
- **Third-party SDKs:** none

## Why the App Group is real

`Shared/LedgerData.swift` stores the entries in:

```swift
UserDefaults(suiteName: "group.com.vikramrohan.lanternledger")
```

The app writes entries and calls `WidgetCenter.shared.reloadAllTimelines()`. The widget reads the same suite and renders today's total. This is a normal app + widget App Group use case.

## App Group signing setup

For a signed build under the target Apple Developer Team:

1. Create an App Group named `group.com.vikramrohan.lanternledger` in the target Team.
2. Enable **App Groups** on `com.vikramrohan.lanternledger` and add the group.
3. Enable **App Groups** on `com.vikramrohan.lanternledger.widget` and add the same group.
4. Regenerate the provisioning profiles for both App IDs.
5. Sign the app and widget with profiles that contain the group.
6. Install on a device or TestFlight and confirm the widget shows the same total as the app.

The entitlement files are already included:

- `LanternLedger/LanternLedger.entitlements`
- `LanternLedgerWidget/LanternLedgerWidget.entitlements`

## Build

The project uses XcodeGen, so the `.xcodeproj` is generated from `project.yml`.

On macOS:

```bash
brew install xcodegen
./scripts/build-unsigned-ipa.sh
```

The script produces:

```
artifacts/LanternLedger-unsigned.ipa
```

The GitHub Actions workflow `.github/workflows/build-unsigned-ipa.yml` does the same on a macOS runner and uploads the IPA as an artifact. It builds with code signing disabled, so the IPA is ready for the platform's signing pipeline.

## Upload

Upload the signed or unsigned IPA through the platform's admin release flow. The target App ID must already have the App Group enabled and the profile regenerated; the widget extension must have its own App Group-enabled profile.

If the platform strips app extensions during re-signing, the widget may be removed from the distributed build. In that case the main app still uses the App Group, but the shared widget use case is only present in the original signed build.

## Verification

Static checks:

```bash
python scripts/verify_project.py
```

The script checks:

- product naming (no test/demo/permission style names);
- bundle IDs;
- App Group in both entitlements;
- App Group UserDefaults usage in shared code;
- 1024×1024 opaque icon;
- privacy manifest;
- widget extension metadata;
- unsigned IPA workflow.

## App Store copy

See `docs/AppStore.md` for the listing, privacy summary, and review notes.

## Repository hygiene

Build outputs, DerivedData, and artifacts are ignored by `.gitignore`.
