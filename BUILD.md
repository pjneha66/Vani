# Building Vani

Vani is a normal Gradle Android project — the same five modules as upstream
(`:app`, `:shared`, `:sharedUi`, `:tv`, `:wearos`) with the same toolchain.

## Requirements

| Tool | Version | Notes |
| --- | --- | --- |
| JDK | **17 or 21** | The build compiles to Java 17. JDK 21 is what this release was built with; Gradle 8.11.1 does not run on JDK 27 (upstream wrapper). |
| Android SDK | **Platform 37**, Build-Tools 36/37, Platform-Tools | `compileSdk = 37`, `targetSdk = 36`, `minSdk = 26` |
| NDK | **27.0.12077973** | Auto-installed by AGP if missing and licences are accepted |
| CMake | **3.22.1** | Installed via `sdkmanager "cmake;3.22.1"` |
| Gradle | 8.11.1 (wrapper) | Downloaded automatically |
| Network | first build only | Gradle dependencies **and** CMake `FetchContent` (Oboe 1.11.0, libusb 1.0.27) |

`local.properties` (git-ignored) must point at the SDK:

```properties
sdk.dir=/path/to/Android/sdk
```

> **Paths with spaces.** If the SDK lives under a path with spaces (e.g. an
> external volume), `sdkmanager` itself fails, and CMake can be fragile. Create
> a space-free symlink and point `sdk.dir` at it:
> `ln -s "/Volumes/PJ DRIVE/…/Android/sdk" /tmp/android-sdk` →
> `sdk.dir=/tmp/android-sdk`. See `docs/BUILD.md` for the exact steps used to
> build this release.

Optional build-time settings (also read from environment variables):

```properties
LASTFM_API_KEY=…          # Last.fm scrobbling (empty: feature reports unconfigured)
LASTFM_SECRET=…
LISTEN_TOGETHER_SERVER=https://your-party-server   # default party server
ADDON_AUTH_SERVER=https://your-attestation-server  # addon attestation
```

Signing (release only), in `keystore.properties` (git-ignored):

```properties
storeFile=/absolute/path/to/vani-release.keystore
storePassword=…
keyAlias=vani
keyPassword=…
```

Without it the release build still runs and produces an **unsigned** APK —
which is not a shippable release.

## Commands

```sh
chmod +x gradlew

./gradlew projects                              # :app :shared :sharedUi :tv :wearos
./gradlew :app:tasks --all

# Development builds (installable beside the prod app: com.teamflocks.vani.dev)
./gradlew :app:assembleDevDebug                 # arm64-v8a, armeabi-v7a, x86_64 + universal
./gradlew :app:installDevDebug

# Tests
./gradlew testDevDebugUnitTest :shared:jvmTest :sharedUi:jvmTest :tv:testDevDebugUnitTest

# Production release (signed with keystore.properties)
./gradlew :app:assembleProdRelease              # APK splits + universal APK
./gradlew :app:bundleProdRelease                # AAB
./gradlew :tv:assembleProdRelease               # Android TV
./gradlew :wearos:assembleProdRelease           # Wear OS (also bundled into the phone APK)
```

The phone build bundles the matching watch APK (`bundleWearApk*` tasks). Pass
`-Pvani.bundleWear=false` to skip it for a quick local iteration.

Outputs:

| Build | Path |
| --- | --- |
| Phone APKs | `app/build/outputs/apk/prod/release/app-prod-{arm64-v8a,armeabi-v7a,x86_64,universal}-release.apk` |
| Phone AAB | `app/build/outputs/bundle/prodRelease/app-prod-release.aab` |
| Watch APK | `wearos/build/outputs/apk/prod/release/VaniWear-prod-*.apk` |
| TV APK | `tv/build/outputs/apk/prod/release/app-prod-*.apk` (application id `com.teamflocks.vani.tv`) |

## Release signing

`docs/BUILD.md` covers creating the keystore (`vani-release.keystore`, alias
`vani`, organisation Team Flocks), the CI secrets, and verifying an APK with
`apksigner` / `aapt2`. Keep the keystore **outside** the repository and back it
up: losing it means future Vani builds cannot update an existing install.

## Publishing a release

1. Tag: `git tag -a v1.0.0 -m "Vani v1.0.0" && git push origin v1.0.0`.
2. The `.github/workflows/android.yml` workflow builds and signs the APKs/AAB
   from the tag, verifies them and attaches them to a **draft** GitHub release
   named *Vani vX.Y.Z*.
3. Asset names must keep the prefixes the updater looks for:
   `Vani-vX.Y.Z.apk`, `Vani-vX.Y.Z_<abi>.apk`, `VaniTV-vX.Y.Z.apk`,
   `VaniWear-vX.Y.Z.apk` — plus the optional `model_*.onnx` weights.

More detail, troubleshooting and the exact environment used for the 1.0.0
build are in [`docs/BUILD.md`](docs/BUILD.md).
