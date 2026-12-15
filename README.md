# Toll

Toll is an iPhone app that puts a toll in front of the apps you choose. To cross, you read a short passage or say what you are opening it for. Each crossing is written to a ledger that stays on the phone.

The on-device name is **Toll**. The App Store name is **Toll: Pay to Scroll** (Apple ID 6841782657, SKU `toll-ios-01`, bundle `com.keremsekerci.toll`).

There is no account and no backend. Turning Screen Time off in Settings lowers the gate. The ledger records that the next time you open Toll.

## What v1 does

- Family Controls authorization for the signed-in adult (`.individual` only).
- A shield on the apps, categories, and sites you pick.
- A reading toll: 1–8 pages, reset at 04:00. A page counts when you have scrolled to the end (the last line held for a second) and the minimum time has passed in the foreground. Minimum time is words ÷ 520 words per minute. You keep one line from the second half of the page. It buys 15 minutes.
- A spoken toll: at least 20 seconds of detected speech, on device, microphone only. The words have to include what it is for and how long you mean to stay. The gate opens for 5 minutes either way. The 5 minute window is a backdated DeviceActivity schedule, because an interval has to be at least 15 minutes.
- When the interval ends, the shield comes back.
- An on-device ledger: crossings, turn-backs, early exits, emergency opens, rule changes, and days Screen Time authorization was off.
- A hard paywall. One plan, `com.keremsekerci.toll.annual`, $39.99 a year, 7 days free, StoreKit 2, with Restore. `Toll/Products.storekit` is the local StoreKit configuration. No RevenueCat, Superwall, or analytics SDK. A few step counts can stay on the phone; they are never sent.
- Sounds and haptics for paying, turning back, turning a page and keeping a line (`Toll/Feedback.swift`, `Toll/Sounds`). The WAV files are synthesized placeholders. One switch in Rules turns sounds off.
- One system rating request, after seven days and five turn-backs, never with a toll waiting (`ReviewMath`).
- A diagnostic log in the App Group. Rules → Diagnostics. The shield appearance extension does not write it.

Out of scope: widgets, Live Activities, and a Device Activity report extension.

The interface does not match the concept kit yet. `docs/design-port.md` lists what has to change.

## Targets

| Target | Bundle ID | Extension point |
|---|---|---|
| Toll | `com.keremsekerci.toll` | — |
| TollMonitor | `com.keremsekerci.toll.monitor` | `com.apple.deviceactivity.monitor-extension` |
| TollShieldAction | `com.keremsekerci.toll.shieldaction` | `com.apple.ManagedSettings.shield-action-service` |
| TollShieldConfig | `com.keremsekerci.toll.shieldconfig` | `com.apple.ManagedSettingsUI.shield-configuration-service` |

Team `Y2QMC43SDB`. Minimum iOS 26.5. App Group `group.com.keremsekerci.toll` on every target. Every target has `com.apple.developer.family-controls`. The App and Website Usage entitlement is not set.

The project is `project.yml` (XcodeGen). CI generates the Xcode project. It is not committed.

```bash
brew install xcodegen
xcodegen generate
```

Shared logic that does not need Apple frameworks lives in `TollKit` and is covered by `swift test --package-path TollKit`.

The shield opens Toll directly. If device test S-05 fails, set `TollConfig.handoffMode` to `.banner` in `TollKit/Sources/TollKit/Config.swift` and ship another build. That path posts a local notification, waits 0.4 seconds, and defers. If notifications are off, the shield only offers Close and tells you to open Toll from the Home Screen.

## Continuous integration

Two workflows, both on `macos-26` with Xcode 26.5 (`/Applications/Xcode_26.5.app`).

**CI** (`.github/workflows/ci.yml`) runs on pull requests and on pushes to `main`. It does not read secrets. It runs the unit tests and compiles a Release build with `CODE_SIGNING_ALLOWED=NO`.

**TestFlight** (`.github/workflows/testflight.yml`) runs on `workflow_dispatch` and on pushes to `main`. It does not run on pull requests. It decodes the distribution certificate into a temporary keychain and installs the four App Store profiles. A preflight step checks that each profile contains `com.apple.developer.family-controls` and `group.com.keremsekerci.toll`.

- If preflight fails, the workflow still produces an unsigned archive, prints what is missing, and stops before upload.
- If preflight passes, it archives with manual signing, exports an App Store package, and uploads with `xcrun altool --upload-app` using the App Store Connect API key. The build number is the GitHub Actions run number (with the attempt appended if the run is retried). The keychain and key files are deleted at the end.

Secrets, already stored in the repository, and never printed by the workflow:

| Secret | Use |
|---|---|
| `IOS_DIST_P12_BASE64`, `IOS_DIST_P12_PASSWORD` | Apple Distribution certificate |
| `PROFILE_APP_BASE64` | App Store profile for `com.keremsekerci.toll` |
| `PROFILE_MONITOR_BASE64` | App Store profile for the monitor |
| `PROFILE_SHIELDACTION_BASE64` | App Store profile for the shield action |
| `PROFILE_SHIELDCONFIG_BASE64` | App Store profile for the shield configuration |
| `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64` | App Store Connect API key |
| `ASC_APP_ID` | Apple ID of the Toll app record (`6841782657`) |
| `APPLE_TEAM_ID` | `Y2QMC43SDB` |

Logs are public. The workflows do not enable command tracing.

## Still manual

The upload can succeed only when the secrets match the current App Store profiles. Preflight is the check.

1. Confirm the four regenerated App Store profiles include Family Controls (Distribution) and the app group, and that the `PROFILE_*` secrets are those profiles. Enabling the capability on the App ID is not enough until the profiles are regenerated.
2. The App Store Connect app record exists: **Toll: Pay to Scroll**, Apple ID **6841782657**, SKU `toll-ios-01`. `ASC_APP_ID` should be `6841782657`.
3. Create the auto-renewable subscription in App Store Connect before the gate can go up on a device. Product ID `com.keremsekerci.toll.annual`, $39.99 per year, 7-day free introductory offer, in a subscription group. Until that product exists, TestFlight installs and the paywall explains that the subscription is not available yet. There is no bypass.
4. After a green upload, wait for processing, then add yourself as an internal tester. Internal testing does not require Beta App Review.
5. Walk `docs/device-tests.md` (S-01 through S-13) on a phone.
6. Before a public release, add a privacy policy URL in App Store Connect. The in-app Privacy screen is the text. There is no account, so account deletion does not apply. Offer an in-app erase that clears the ledger on the phone.

## Words that do not appear in the interface

The product does not describe itself with: unbypassable, can't be turned off, no way out, parental, bulletproof. `scripts/check_banned_words.py` scans Swift string literals. The price is attention, and the ledger is honest about Settings.
