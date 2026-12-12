# Privacy

Lantern Ledger is local-first.

- No account.
- No network requests.
- No advertising.
- No analytics.
- No tracking.
- No third-party SDKs.
- No contacts, location, camera, microphone, or photo access.

Entries are stored in the app's private App Group container:

```
group.com.vikramrohan.lanternledger
```

The App Group lets the main app and the Lantern Ledger widget read the same entries. The group is part of the app's sandbox and is not shared with other apps outside the same Team.

The privacy manifest in `LanternLedger/PrivacyInfo.xcprivacy` and `LanternLedgerWidget/PrivacyInfo.xcprivacy` declares:

- `NSPrivacyTracking` = false
- no collected data types
- UserDefaults access for app functionality (`CA92.1`)

Deleting the app removes its local entries. There is no server-side copy.
