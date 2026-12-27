# Test report — Vani v1.0.0

Everything below was actually executed on the build machine / emulator described.
Nothing is marked PASS without evidence. Statuses: **PASS**, **FAIL**,
**BLOCKED**, **NOT TESTED**, **NOT APPLICABLE**.

## 1. Environment

| | |
| --- | --- |
| Host | macOS 27.2.1 (Apple Silicon, arm64), JDK 21.0.13, Gradle 8.11.1 |
| Android SDK | platform 37, build-tools 36/37, platform-tools, NDK 27.0.12077973, CMake 3.22.1 |
| Emulator | Android 15 (API 35) `default;arm64-v8a`, 1080×2400 @ 420 dpi (AVD `praha_test`), headless |
| APK under test | `Vani-v1.0.0-arm64-v8a.apk` (signed prod release), `app-dev-arm64-v8a-debug.apk` (dev) |

## 2. Builds

| Build | Result | Time | Evidence |
| --- | --- | --- | --- |
| Upstream baseline `:app:assembleDevDebug` (unmodified, `7709344`) | PASS | 6 m 48 s | 4 APKs + watch APK; badging `com.dev.bitchord` 48 / 1.12 |
| Vani `:app:assembleDevDebug` | PASS | 2 m 23 s | `app-dev-*-debug.apk`, `com.teamflocks.vani.dev`, label `Vani Dev` |
| Vani `:app:assembleProdRelease` + `:tv:assembleProdRelease` | PASS | 7 m 07 s | 4 phone APKs (arm64-v8a, armeabi-v7a, x86_64, universal), 4 TV APKs, wear prod APK |
| Vani `:app:bundleProdRelease -Pvani.abiSplits=false` | PASS | 5 m 07 s | `app-prod-release.aab` 71,382,239 B, signed `CN=Vani, OU=Team Flocks` |
| `testDevDebugUnitTest :shared:jvmTest :sharedUi:jvmTest :tv:testDevDebugUnitTest` | PASS | 55 s | 2,210 tests — see §3 |
| `:app:lintDevDebug` | FAIL (exit 1) — **pre-existing upstream findings** | 2 m 46 s | 313 errors / 892 warnings / 11 hints; 0 errors in files Vani touched (all `UnsafeOptInUsageError`, `LocalContextGetResourceValueCall`, `NewApi` in upstream code) |

AAB note: with ABI splits on, AGP 8.10.1's bundle task fails
(`PerModuleBundleTask.getResourcesFile`: "Sequence contains more than one
matching element") because `processResources` emits one `.ap_` per split. The
bundle is therefore built with `-Pvani.abiSplits=false` (added as a Gradle
property), which is how an AAB is meant to be built anyway.

## 3. Unit tests

| Module | Suites | Tests | Pass | Fail | Skipped |
| --- | --- | --- | --- | --- | --- |
| `:app` testDevDebugUnitTest | 209 | 1826 | 1825 | 0 | 1 |
| `:shared` jvmTest | 40 | 247 | 247 | 0 | 0 |
| `:sharedUi` jvmTest | 17 | 121 | 121 | 0 | 0 |
| `:tv` testDevDebugUnitTest | 2 | 16 | 16 | 0 | 0 |
| **Total** | **268** | **2210** | **2209** | **0** | **1** |

The one skipped test is upstream's `GeniusTest` live-network case, gated by
`assumeTrue(System.getenv("LIVE_TESTS") == "1")`.

New Vani tests (`VaniBrandingTest`, 5 cases — all pass): application id is
Vani's own, version + `Vani-` prefix, updater never offers a BitChord APK,
updater picks the Vani ABI split, package check refuses a BitChord APK.
Updated fixtures: `JamInviteLinkTest` (`vani://party`), `UpdateAssetSelectionTest`
(`VaniTV-`), `ExampleInstrumentedTest` (asserts `BuildConfig.APPLICATION_ID`),
`JamInviteTest` (case-insensitivity against the real upstream host).

## 4. Release artifact verification (Android build tools)

| Check | Expected | Observed | Status |
| --- | --- | --- | --- |
| `apksigner verify` (universal APK) | verified | `Verifies` (APK Signature Scheme v2; minSdk 26 needs no v1) | PASS |
| Signer certificate | `CN=Vani, OU=Team Flocks, O=Team Flocks` | identical; SHA-256 `35:59:27:58:29:94:D8:4A:EF:31:44:26:39:10:6A:99:D6:FF:E5:85:70:14:BA:E3:06:37:2A:8A:56:B5:9C:15` | PASS |
| Package (phone) | `com.teamflocks.vani` | `com.teamflocks.vani` | PASS |
| Version | 1.0.0 / 1 | versionName `1.0.0`, versionCode `1` | PASS |
| SDK | min 26, target 36, compile 37 | 26 / 36 / 37 | PASS |
| Label | `Vani` | `Vani` (dev APK: `Vani Dev`) | PASS |
| Debuggable | absent | absent | PASS |
| ABIs in universal APK | arm64-v8a, armeabi-v7a, x86_64 (+x86 from deps) | `arm64-v8a armeabi-v7a x86 x86_64` | PASS |
| ABIs in arm64 split | arm64-v8a only | `arm64-v8a` | PASS |
| Permissions | unchanged vs upstream (INTERNET, FOREGROUND_SERVICE(_MEDIA_PLAYBACK/_DATA_SYNC), POST_NOTIFICATIONS, BLUETOOTH_CONNECT, READ_MEDIA_AUDIO, REQUEST_INSTALL_PACKAGES, …) | identical list | PASS |
| AAB signature | signed by Vani cert | `jarsigner -verify`: X.509 `CN=Vani, OU=Team Flocks,…` | PASS |
| TV APK | `com.teamflocks.vani.tv`, label `Vani TV` | identical, 1 / 1.0.0, 26 / 36 | PASS |
| Watch APK | `com.teamflocks.vani`, label `Vani` | identical, 1 / 1.0.0, min 30 | PASS |
| Watch inside phone APK | `assets/wear/VaniWear.apk` + `.sha256` | present (4,558,428 B) | PASS |
| SHA-256 checksums | written | `dist/v1.0.0/SHA256SUMS.txt` | PASS |

## 5. On-device tests (Android 15 / API 35 emulator, arm64)

| # | Check | Result | Evidence |
| --- | --- | --- | --- |
| 01 | Fresh installation of signed release APK | PASS | `adb install -r` → `Success` |
| 02 | First launch | PASS | MainActivity resumed, no `AndroidRuntime` error; welcome screen shows Vani mark + "stream on Vani" (screenshot 01) |
| 03 | Onboarding (name → Google sign-in step → skip) | PASS | entered name, reached "Connect your YouTube account", skipped to Home (screenshots 01–03) |
| 04 | Home feed | PASS | live Top Picks / moods / Albums renders from YouTube Music (screenshot 03, 09) |
| 05 | Search tab | PASS | opens, source switcher YouTube / Library / Addons, placeholder shown (screenshot 08) |
| 27 | Network interruption (airplane mode on, cold start, Search) | PASS | app opened and stayed responsive offline, no crash (screenshot 08) |
| 30 | Force close and reopen | PASS | `am force-stop` then relaunch → Home rebuilt with content (screenshot 09) |
| 34 | Installs alongside other packages | PASS | release `com.teamflocks.vani` and dev `com.teamflocks.vani.dev` installed together and both listed ("Vani", "Vani Dev"); BitChord's ids (`com.music.bitchord`, `com.dev.bitchord`) are disjoint by badging, manifest authorities are `${applicationId}`-based. A literal BitChord APK was not co-installed (its baseline build output was replaced by the rebrand build) |
| — | Launcher icon on device | PASS | app drawer shows Vani adaptive icon (dark tile, gradient V) — screenshot 04/05 |
| — | Settings screen + About attribution | PASS | Settings opens from the profile button; About block reads "Vani 1.0.0 · GitHub · Upstream · License / Developed and maintained by Team Flocks. / Based on BitChord by TeamBitChord and its contributors. / Licensed under GNU GPL v3." (screenshot 07) |
| — | No crashes during any of the above | PASS | `adb logcat -s AndroidRuntime:E` empty throughout |

## 6. Scenario matrix (the 40 required scenarios)

| # | Scenario | Status | Note |
| --- | --- | --- | --- |
| 01 | Fresh installation | PASS | signed release APK installed |
| 02 | First launch | PASS | |
| 03 | Onboarding | PASS | |
| 04 | Home feed | PASS | |
| 05 | Search | PASS | UI + offline; live query typing not exercised |
| 06 | Authorized playback | NOT TESTED | needs a signed-in/authorised account + audio output |
| 07 | Background playback | NOT TESTED | needs audio playback |
| 08 | Lock-screen controls | NOT TESTED | |
| 09 | Notification controls | NOT TESTED | |
| 10 | Headphone controls | NOT TESTED | hardware |
| 11 | Bluetooth controls | NOT TESTED | hardware |
| 12 | Queue management | NOT TESTED | needs playback |
| 13 | Shuffle and repeat | NOT TESTED | needs playback |
| 14 | Crossfade | NOT TESTED | needs playback |
| 15 | Automix | NOT TESTED | needs playback + downloaded ONNX weights |
| 16 | Synchronized lyrics | NOT TESTED | needs playback; provider test-suite passes |
| 17 | Local music scanning | NOT TESTED | needs audio files on device |
| 18 | Authorized offline playback | NOT TESTED | |
| 19 | Playlist creation | NOT TESTED | needs sign-in / local playlist UI flow |
| 20 | Playlist editing | NOT TESTED | |
| 21 | Liked songs | NOT TESTED | needs sign-in |
| 22 | Account authentication | NOT TESTED | Google OAuth needs a real account; UI reachable |
| 23 | Third-party integrations | NOT TESTED | Discord/Last.fm/ListenBrainz need credentials |
| 24 | Theme switching | NOT TESTED | setting present; not toggled on device (dark theme in use) |
| 25 | Dynamic artwork colours | NOT TESTED | code path unchanged from upstream |
| 26 | Sleep timer | NOT TESTED | needs playback |
| 27 | Network interruption | PASS | airplane mode |
| 28 | Airplane mode | PASS | same run (search tab under airplane mode) |
| 29 | Low-memory recovery | NOT TESTED | no `am send-trim-memory` run |
| 30 | Force close and reopen | PASS | |
| 31 | Backup and restore | NOT TESTED | unit tests cover format; needs file picker flow |
| 32 | Update checking | PASS (logic) | unit tests (`VaniBrandingTest`, `UpdateAssetSelectionTest`, `AppUpdateDownloadTest`); no published Vani release exists yet, so the network path gracefully finds nothing |
| 33 | App upgrade without data loss | NOT TESTED | no older Vani build exists to upgrade from (Vani 1.0.0 is the first) |
| 34 | Installation alongside BitChord | PASS | see §5; distinct ids + authorities |
| 35 | Android TV compatibility | NOT TESTED | no Android TV emulator image installed; TV APK builds, verifies and its identity checked |
| 36 | Wear OS compatibility | NOT TESTED | no Wear emulator image installed; watch APK builds, verifies, is bundled into the phone APK |
| 37 | USB DAC | NOT TESTED | hardware (JNI/bit-perfect unit tests pass) |
| 38 | Permission denial | NOT TESTED | |
| 39 | Invalid credentials | NOT TESTED | |
| 40 | Backend unavailability | NOT TESTED | Listen Together server offline path covered by unit tests only |

Totals: **10 PASS, 0 FAIL, 0 BLOCKED, 30 NOT TESTED** (device-dependent or
credential-dependent). Screenshots are in the chat scratchpad
(`screenshots/vani-01…09`).

## 7. Instrumented tests (`connectedAndroidTest`)

NOT TESTED — the emulator ran the release APK for manual verification; the
upstream `androidTest` suite (9 files) was not executed on it. Its package
assertion was fixed (`BuildConfig.APPLICATION_ID`) so it no longer fails on
dev builds.

## 8. What remains unverified, and why it matters

- Audio output paths (ExoPlayer → AudioTrack, bit-perfect, DSD, USB DAC) and
  anything needing a signed-in YouTube account could not be exercised headless
  without credentials/hardware; the underlying code is upstream's, untouched.
- TV/Wear are build-verified and their identities checked with `aapt2`, but
  not launched.
- The update checker was tested against its logic, not against a live Vani
  release (none is published yet — see `docs/KNOWN_ISSUES.md` V1).
