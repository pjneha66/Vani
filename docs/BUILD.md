# Build environment, signing and verification (detailed)

Companion to the root [`BUILD.md`](../BUILD.md). This file records the exact
toolchain the 1.0.0 release was built with, how to recreate it, and how to
verify what came out.

## 1. The environment the 1.0.0 artifacts were built on

| Component | Value used |
| --- | --- |
| Machine | Mac mini M4, Apple Silicon, 16 GB RAM, macOS 27.2.1 |
| JDK | Homebrew OpenJDK **21.0.13.1** (`JAVA_HOME=/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home`) |
| Gradle | 8.11.1 (wrapper `gradle/wrapper/gradle-wrapper.properties`) |
| Android SDK | at `~/Library/Android/sdk`; packages below |
| NDK | 27.0.12077973 (AGP's default, auto-installed) |
| CMake | 3.22.1 (SDK package) |
| Build-Tools | 36.0.0, 37.0.0 (AGP also pulls 35.0.0) |

SDK packages installed for the build:

```sh
sdkmanager "platforms;android-37.0" "build-tools;37.0.0" "build-tools;36.0.0" "cmake;3.22.1"
```

### Space-free SDK path (important on this machine)

The SDK lives under a path containing a space (`/Volumes/PJ DRIVE/…`).
`sdkmanager`'s launcher script breaks on that (`Could not find or load main
class DRIVE.Users…`), and build tools generally prefer no spaces. Two fixes
were applied:

```sh
# 1. a space-free symlink used as ANDROID_HOME / sdk.dir
ln -sfn "$HOME/Library/Android/sdk" /tmp/android-sdk
echo "sdk.dir=/tmp/android-sdk" > local.properties

# 2. Gradle 8.10/AGP 8.10 looks for the platform by the hash 'android-37',
#    but the SDK now installs it as 'android-37.0'. Provide a real directory:
cp -R "$HOME/Library/Android/sdk/platforms/android-37.0" \
      "$HOME/Library/Android/sdk/platforms/android-37"
sed -i '' 's/^AndroidVersion.ApiLevel=37.0$/AndroidVersion.ApiLevel=37/' \
      "$HOME/Library/Android/sdk/platforms/android-37/source.properties"
```

If `sdkmanager` must be run directly, invoke its Java entry point:

```sh
java -classpath "/tmp/android-sdk/cmdline-tools/latest/lib/*" \
  com.android.sdklib.tool.sdkmanager.SdkManagerCli --sdk_root=/tmp/android-sdk --list
```

On a normal machine (no spaces, platform installed as `android-37`) none of
this is needed.

### Builds actually run for 1.0.0

```
./gradlew :app:assembleDevDebug                     6m 48s  (baseline, unmodified upstream)
./gradlew :app:assembleDevDebug                     2m 23s  (rebranded Vani)
./gradlew testDevDebugUnitTest :shared:jvmTest :sharedUi:jvmTest :tv:testDevDebugUnitTest
./gradlew :app:assembleProdRelease :app:bundleProdRelease :tv:assembleProdRelease
```

The release build also builds `:wearos:assembleProdRelease` because the phone
APK bundles the watch APK (must be signed with the same key to pair).

## 2. Signing key

- File: `~/vani-signing/vani-release.keystore` (outside the repository; 4096-bit
  RSA, validity 10,000 days)
- Alias: `vani`
- Certificate subject: `CN=Vani, OU=Team Flocks, O=Team Flocks, L=Pune, ST=Maharashtra, C=IN`
- `keystore.properties` at the repository root (git-ignored):

  ```properties
  storeFile=/Users/<you>/vani-signing/vani-release.keystore
  storePassword=<password>
  keyAlias=vani
  keyPassword=<password>
  ```

Creating a fresh one (do this once, then back it up):

```sh
keytool -genkeypair -v -keystore ~/vani-signing/vani-release.keystore \
  -alias vani -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "CN=Vani, OU=Team Flocks, O=Team Flocks, L=Pune, ST=Maharashtra, C=IN"
```

Certificate fingerprint (SHA-256) of the 1.0.0 key:

```
SHA-256 35:59:27:58:29:94:D8:4A:EF:31:44:26:39:10:6A:99:D6:FF:E5:85:70:14:BA:E3:06:37:2A:8A:56:B5:9C:15
```

## 3. Verifying a release APK

```sh
BT="$HOME/Library/Android/sdk/build-tools/37.0.0"
APK=app/build/outputs/apk/prod/release/app-prod-arm64-v8a-release.apk

"$BT/apksigner" verify --verbose --print-certs "$APK"
"$BT/aapt2" dump badging "$APK" | head -4
"$BT/aapt2" dump xmltree "$APK" --file AndroidManifest.xml | grep -E "debuggable|package="
shasum -a 256 "$APK"
```

Expected for 1.0.0:

| Check | Expected |
| --- | --- |
| package | `com.teamflocks.vani` |
| versionCode / versionName | `1` / `1.0.0` |
| minSdk / targetSdk | `26` / `36` |
| application-label | `Vani` (dev build: `Vani Dev`) |
| `android:debuggable` | absent (false) |
| signer | `CN=Vani, OU=Team Flocks, O=Team Flocks` (v2+v3 schemes) |

## 4. CI secrets for signed releases

| Secret | Purpose |
| --- | --- |
| `KEYSTORE_BASE64` | base64 of `vani-release.keystore` |
| `KEYSTORE_PASSWORD` | store password |
| `KEY_ALIAS` | `vani` |
| `KEY_PASSWORD` | key password |
| `LASTFM_API_KEY`, `LASTFM_SECRET` | optional, enables Last.fm |
| `LISTEN_TOGETHER_SERVER` | optional, default party server |
| `ADDON_AUTH_SERVER` | optional, addon attestation |
| `DEBUG_KEYSTORE_BASE64` | optional, stable debug signing for PR builds |

Without the keystore secrets the release workflow still runs and emits an
unsigned build (marked as such in the workflow log).

## 5. Reproducing the branding assets

All icons/banners were generated from one geometric definition (1024-space
stroked paths) by Python/Pillow scripts kept with the release notes. The
Android vector drawables are the source of truth:

- mark stroke: `M300,318 L512,754 L724,318`, width 120, round cap/join
- waveform bars: vertical lines at x = 452 / 512 / 572, width 46, round caps
- gradient: `#8B5CF6` → `#2E9BFF` (linear, 240,200 → 800,860)
- tile: `#0C0C16` → `#16182E`, violet radial bloom

If you edit `ic_launcher_foreground.xml`, re-render the matching raster icons
(`mipmap-*/ic_launcher*.webp`, the 23 optional icon styles, TV banner, repo
`Logo.png`/`Banner.png`) with the same geometry so the launcher icon and the
in-app mark stay one design.

## 6. Common problems

| Symptom | Cause / fix |
| --- | --- |
| `Failed to find target with hash string 'android-37'` | platform installed as `android-37.0`; see §1 |
| `Could not find or load main class DRIVE.Users…` | space in SDK path; see §1 |
| `NDK not configured` | accept licences (`sdkmanager --licenses`) and let AGP install 27.0.12077973, or set `ANDROID_NDK_HOME` |
| CMake `FetchContent` download fails | first build needs network for Oboe/libusb; retry, the pinned URLs have mirrors |
| Gradle fails on JDK 27 | use JDK 17 or 21 (`JAVA_HOME`) — Gradle 8.11.1 does not support 27 |
| Release APK is `-unsigned.apk` | no `keystore.properties`/keystore found — see §2 |
| `com.teamflocks.vani` installs but watch won't pair | the watch APK must be signed with the same key and use the same application id; install the bundled one from Settings |
