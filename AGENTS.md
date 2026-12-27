# AGENTS.md — working on Vani

Instructions for coding agents (and humans in a hurry). Vani is a **port** of
BitChord, not a new app: read this before touching anything.

## Ground rules

1. **Do not rewrite, simplify or redesign.** Vani keeps upstream's structure —
   `PlaybackService.kt` (12.8k lines), `MainActivity.kt` (7.1k),
   `SettingsSheet.kt` (3.7k) are intentional. Change the smallest thing that
   fixes the task.
2. **Do not remove features** to make a build pass, and never replace a real
   implementation with a placeholder.
3. **Branding lives in the places listed in `docs/REBRANDING.md`.** Never revert
   or "clean up" the Vani identity (`com.teamflocks.vani`, `Vani-` assets,
   Vani strings, icons, About block). `VaniBrandingTest` fails if you do.
4. **Preserved upstream identifiers are not bugs.** `com.music.bitchord` (Java
   package, JNI symbols, namespace), `X-BitChord-*` addon headers,
   `_bitchord._tcp`, `/bitchord/*` wear paths, `bitchord_*` storage keys,
   `mean=com.music.bitchord` in MP4 tags, copyright headers and
   `bitchord.kushagrasingh.in` invite links must stay — `docs/REBRANDING.md` §2
   and §6 explain why.
5. **No new dependencies, frameworks or paid services.** Ask first if one seems
   needed.
6. **Fix root causes.** If a build fails, read the actual error down to the
   compiler/AGP frame before changing code.
7. **Test what you change.** The suite is fast once warm:

   ```sh
   ./gradlew testDevDebugUnitTest :shared:jvmTest :sharedUi:jvmTest :tv:testDevDebugUnitTest
   ```

## Layout cheat-sheet

| Path | What lives there |
| --- | --- |
| `app/src/main/java/com/music/bitchord/playback/` | media session, queue, crossfade, Automix, DSD, bit-perfect, cast, karaoke |
| `app/src/main/java/com/music/bitchord/data/` | sources, addons, lyrics glue, settings, integrations, backup, stats |
| `app/src/main/java/com/music/bitchord/ui/` | screens, player, sheets, theme, icons, replay, onboarding, lock screen |
| `app/src/main/cpp/`, `native/` | CMake native libs (analysis DSP, DSD/DST, exclusive USB audio) |
| `shared/` | KMP library: models, lyrics providers, sources, scrobbling, analysis |
| `sharedUi/` | Compose Multiplatform UI shared with TV/desktop |
| `tv/`, `wearos/` | TV and watch apps (TV compiles `app` sources too) |
| `backend/` | Go Listen Together party server (optional deployment) |
| `docs/` | audit, parity, rebranding, known issues, build, test report |
| `.github/workflows/` | `check.yml` (PR), `android.yml` (signed release), `tv.yml`, `backend.yml` |

## Building

See [`BUILD.md`](BUILD.md). Short version:

```sh
export JAVA_HOME=…/jdk-17-or-21          # Gradle 8.11.1 does not run on JDK 27
./gradlew :app:assembleDevDebug           # dev build, installs beside prod
./gradlew :app:assembleProdRelease        # signed release (needs keystore.properties)
./gradlew :app:bundleProdRelease -Pvani.abiSplits=false   # AAB (splits break AGP's bundle task)
```

## Gotchas that have bitten

- **Strings**: resource **names** keep upstream spelling
  (`saved_to_bitchord_folder`, `widget_open_bitchord`); only their text says
  Vani. Translations live in 22 `values-*` folders plus
  `sharedUi/src/commonMain/composeResources/values*`.
- **Theme styles** are `Theme.Vani*`; manifests reference them — renaming one
  without the other fails resource linking.
- **In-app logo** `ic_logo.xml` keeps the 730×484 viewport on purpose; layout
  constants (`LOGO_ASPECT`, Santa cap anchors) depend on it.
- **`app/build.gradle.kts` `splits`**: ABI splits are on by default (APK
  artifacts). The AAB build must pass `-Pvani.abiSplits=false`.
- **Watch APK** is bundled into the phone APK as `assets/wear/VaniWear.apk`
  (+ `.sha256`); `WatchInstaller.kt` reads those exact names.
- **The update checker** only accepts assets whose name starts with
  `BuildConfig.UPDATE_APK_PREFIX` (`Vani-` / `VaniTV-`) and refuses an APK
  whose package isn't the installed one.
- **R8** is enabled for release; new reflective/serialized code may need a keep
  rule in `app/proguard-rules.pro`.

## Release checklist

1. Bump `vaniVersionCode` / `vaniVersionName` in the root `build.gradle.kts`.
2. Update `CHANGELOG.md` and `docs/RELEASE_NOTES.md`.
3. Run the whole test suite and `:app:assembleDevDebug`.
4. Build `:app:assembleProdRelease`, `:app:bundleProdRelease -Pvani.abiSplits=false`,
   `:tv:assembleProdRelease` with `keystore.properties` in place.
5. Verify with `apksigner verify --print-certs` and `aapt2 dump badging`
   (package, version, label, not debuggable).
6. Tag `vX.Y.Z`; the `android.yml` workflow produces a **draft** release with
   `Vani-*` assets and `SHA256SUMS.txt`.
