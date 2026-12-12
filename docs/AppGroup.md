# App Group setup

## Identifier

```
group.com.vikramrohan.lanternledger
```

## Targets

| Target | Bundle ID | Entitlement file |
|---|---|---|
| Lantern Ledger | `com.vikramrohan.lanternledger` | `LanternLedger/LanternLedger.entitlements` |
| Lantern Ledger Widget | `com.vikramrohan.lanternledger.widget` | `LanternLedgerWidget/LanternLedgerWidget.entitlements` |

Both entitlement files contain the same group.

## Apple Developer setup

1. In the target Team, create the App Group `group.com.vikramrohan.lanternledger`.
2. Open the App ID for `com.vikramrohan.lanternledger`; enable **App Groups**; add the group.
3. Open the App ID for `com.vikramrohan.lanternledger.widget`; enable **App Groups**; add the same group.
4. Regenerate both provisioning profiles.
5. Sign both targets with profiles that contain the group.
6. Install and verify that the widget reads the same entries as the app.

## Why both targets need it

The widget is a separate app extension with its own Bundle ID and provisioning profile. It reads the shared container from the group. If only the host app has the group, the widget's profile will not authorize access. If only the widget has it, the host app will not be able to write the shared data.

## Platform signing

The platform's release pipeline must use a profile for the host App ID and a profile for the widget App ID that both include the group. If the pipeline strips extensions, the widget is removed; the host app can still use the group, but the widget is not part of the distributed build.

## Source group IDs

Do not copy a group ID from another developer team. App Groups are Team-scoped. Use the group created in the target Team.
