# Upstream audit — BitChord → Vani

This is the Phase 1 repository audit for porting
[TeamBitChord/BitChord](https://github.com/TeamBitChord/BitChord) into Vani.
Every fact below was read from the checked-out upstream tree, not assumed.

## 1. Upstream identity

| Item | Value |
| --- | --- |
| Repository | https://github.com/TeamBitChord/BitChord |
| Default branch | `main` |
| Audited commit (HEAD) | `7709344e7a1210945693155a7d61649e04b7bb0e` |
| Commit subject | `Merge pull request #2619 from TeamBitChord/v1.12` |
| Commit date / author | 2026-12-24, Kushagra Singh |
| Latest stable tag | `v1.12` (`115cde8e55dd189baed086b0a4f4f2ac4cf13348`, the first parent of HEAD) |
| Commit count at HEAD | 2143 |
| Licence | GNU GPL v3 (`LICENSE`, unmodified upstream text) |
| Version at HEAD | `versionCode 48`, `versionName 1.12` (phone, TV and watch) |

`HEAD` is the `v1.12` release commit plus its merge commit; the trees are
identical (`git log HEAD..v1.12` is empty). The port therefore targets **v1.12 /
`7709344…`** — the newest stable release at the time of the fork.

The clone kept the full commit history, all tags and the original author
attribution. `origin` now points at the Vani repository and `upstream` at
BitChord (see `UPSTREAM.md`).

## 2. Repository shape

```
app/          Android phone app (Kotlin, Jetpack Compose) + CMake native code
shared/       Kotlin Multiplatform library (Android + JVM): models, network,
              lyrics providers, sources, scrobbling, playback analysis
sharedUi/     Compose Multiplatform UI library shared by the phone/TV apps and
              the separate desktop app (BitChord-PC, not in this repo)
tv/           Android TV app — builds from app/ sources + TV-only screens
wearos/       Wear OS app — a remote/speaker for the phone, with the shared
              wear protocol source set
backend/      Go "Listen Together" party server (deployment-specific)
native/       C/C++ DSP sources used by app/src/main/cpp (ffmpeg, onnxruntime,
              analyzer)
tools/        scripts (download process-death test)
docs/         upstream docs (PROXY.md, LYRICS_TRANSLATION.md)
```

| Module | Kotlin files | Notes |
| --- | --- | --- |
| `:app` | 365 main (+ 212 unit test, 9 instrumentation) | 587 `.kt` files including tests |
| `:shared` | 169 | commonMain / jvmSharedMain; Android + JVM targets |
| `:sharedUi` | 116 | Compose Multiplatform 1.10.3; Android + JVM targets |
| `:tv` | 40 | draws from `app/src/main` sources and resources |
| `:wearos` | 16 | watch remote, Wear Compose |
| **Total** | **928 `.kt` files, ~273,600 lines** | |

Largest single sources: `PlaybackService.kt` (12,842 lines), `MainActivity.kt`
(7,112), `SettingsSheet.kt` (3,679) — the app is deliberately monolithic in a
few files; Vani keeps that structure untouched.

No desktop module is included by `settings.gradle.kts`; `:shared` and `:sharedUi`
do expose JVM targets (the desktop client lives in a separate repository).

## 3. Technology stack (verified from Gradle files)

| Area | Choice |
| --- | --- |
| Language / UI | Kotlin 2.4.21, Jetpack Compose (BOM 2024.12.01, foundation 1.10.0), Material 3, Compose Multiplatform 1.10.3 for `:sharedUi` |
| Build | Gradle 8.11.1 wrapper, AGP 8.10.1, R8 8.13.23 override, JDK 17 target |
| SDK | `minSdk 26`, `targetSdk 36`, `compileSdk 37` (InnerTubeX AAR needs 37) |
| Concurrency | Coroutines 1.10.x, Flow / StateFlow |
| Playback | Media3 / ExoPlayer 1.11.1 (session, exoplayer, dash, hls, transformer, effect, datasource-okhttp) + Media3 FFmpeg decoder shim (vendored Java + prebuilt `libffmpegJNI.so` for arm64-v8a / armeabi-v7a / x86_64) |
| Images | Coil 3.0.4 (+ okhttp, svg), androidx Palette |
| Blur / glass | Haze 1.3.1 (`haze`, `haze-materials`) + vendored Kyant0 `backdrop` shaders |
| Network | OkHttp (via Ktor 3.5.2 client for InnerTube/Spotify/etc.), kotlinx-serialization 1.11.0 |
| YouTube | InnerTubeX `v0.14.0`, NewPipeExtractor `v0.26.3` (stripped of its duplicate `Utils`), Rhino 1.8.1, QuickJS (`io.github.dokar3:quickjs-kt-android:1.0.14`) for module sources |
| ML on device | ONNX Runtime 1.28.0 (trimmed AAR in `app/libs`), Beat This! beat model, open-unmix vocals, SCNet stems (downloaded on demand) |
| Casting / wearables | play-services-cast-framework 22.2.0, mediarouter, play-services-wearable, wear-remote-interactions |
| Backup / auth | play-services-auth (Google Drive `appDataFolder`), security-crypto EncryptedSharedPreferences, AndroidX WebKit for Spotify sign-in |
| Other | SMBJ (SMB shares), zxing core (QR), compose-richtext (release notes), libadb-android (watch installer), BouncyCastle, Conscrypt |

### Native build

`app/src/main/cpp/CMakeLists.txt` (CMake 3.22.1, NDK chosen by AGP) builds four
shared libraries and fetches two pinned third-party sources at build time:

- `bitchord_analysis` — Automix DSP front end (`native/analyzer`, `jni/*.cpp`)
- `bitchord_dsd` — 1-bit DSD decimator
- `bitchord_dst` — DST decoder (LGPL-2.1, `dsd/dst/NOTICE.md`)
- `bitchord_exclusive` — AAudio exclusive output through Oboe 1.11.0
  (FetchContent), adapted from Mornye (LGPL-3.0)
- `bitchord_usb` — userspace USB Audio Class driver on libusb 1.0.27
  (FetchContent), adapted from Mornye

JNI entry points are named on the Kotlin package: `Java_com_music_bitchord_*`.

## 4. Feature inventory (all preserved)

**Playback / audio** — Media3 `MediaSessionService` (`PlaybackService`),
gapless, crossfade 0–12 s, Automix (beat matching, tempo stretch, on-device
models), playback speed 0.5×–2.0×, skip silence, system equalizer + in-app
equalizer/loudness, per-network quality ceilings (Wi-Fi / mobile), Hi-Res
lossless (FLAC/ALAC) from module sources, DSD (DSF/DFF), bit-perfect USB
exclusive output (AAudio + direct USB), USB DAC volume handling, audio routing
picker, sleep timer, queue history/undo/shuffle, cast, phone↔watch speaker,
PC speaker over BitChord Connect, Android Auto, lock-screen player, widgets
(square / wide / pill), stats-for-nerds.

**Sources / networking** — YouTube Music (InnerTube), JioSaavn source, addon
(HTTP) sources with manifest detection + optional BitChord attestation, JS
module sources (QuickJS), WebDAV, SMB, local files (MediaStore), source
ordering / fallback, HTTP + SOCKS5 proxy with per-source overrides, cleartext
policy, network retries.

**Lyrics** — word/syllable-synced lyrics with multiple providers: lrc.red,
BiniLyrics, BetterLyrics, LyricsPlus, SimpMusic, Unison, Megalobiz, KuGou,
LRCLIB, Genius, plus embedded lyrics (local files), translation/romanisation,
lyrics share card, karaoke (vocal separation / stems).

**Library / data** — liked songs, saved albums/artists/playlists, local
playlists, offline playlists, listening history/stats, Replay (year in review
with stories/posters), backups (file + Google Drive `appDataFolder`), search
history, downloads (MediaStore into `Music/<app>`, tags/metadata/embedded art,
queue with pause/retry/notifications, Wi-Fi-only, quality), local library scan
with folder selection.

**Integrations** — Google/YouTube Music sign-in (WebView cookie flow, multiple
accounts), Spotify (OAuth PKCE, library import, playlists, canvas artwork
token bridge), Discord Rich Presence (in-app login), Last.fm, ListenBrainz,
Resonance (self-hosted scrobbler), Listen Together (party sync over a Go
server, invites, QR), BitChord Connect (phone as WebSocket server for the
desktop app), Cast, Wear OS bridge, Android Auto, home-screen widgets.

**Settings** — 12 categories in `SettingsSheet` (Downloads, Playback, Content
preferences, Appearance, Lock screen, Performance, Local music, Storage,
Network, Your data, Miscellaneous, Language) with sub-pages for audio
quality (Wi-Fi / mobile / download), Automix performance, bit-perfect mode,
fonts, icon styles (23 `activity-alias` launcher icons), high-refresh
performance mode, and a full developer/experimental surface.

**UI** — single-Activity Compose app: Home ("Listen Now"), Explore/Mixes,
Radio, Library, Search, Detail pages, full-screen player (portrait/landscape),
mini-player, queue, lyrics, bottom sheets, Haze frosted bars, artwork-driven
mesh gradients, AMOLED/dark/light themes, dynamic color, 22 translation
locales (plus RTL: fa/he).

## 5. External endpoints discovered

| Endpoint | Used for | Notes |
| --- | --- | --- |
| `music.youtube.com`, `www.youtube.com`, `i.ytimg.com`, `yt3.ggpht.com`, `*.googlevideo.com` | YouTube Music browse/search/stream | Public InnerTube + media CDN |
| `accounts.google.com`, `www.googleapis.com`, `lh3.googleusercontent.com` | Google sign-in, Drive backup (`appDataFolder`) | User's own account |
| `accounts.spotify.com`, `api.spotify.com`, `api-partner.spotify.com`, `open.spotify.com`, `i.scdn.co`, `www.spotify.com` | Spotify auth / library / canvas | Public Spotify web APIs |
| `music.apple.com`, `itunes.apple.com` | Artist artwork, Apple canvas artwork | Public |
| `discord.com` | Rich Presence gateway | Public |
| `www.last.fm` / `ws.audioscrobbler.com` | Scrobbling | Needs build-time API key |
| `api.listenbrainz.org`, `libre.fm`, self-hosted Resonance | Scrobbling | Public / user-configured |
| `lrc.red`, `lyrics-api.binimum.org`, `lyrics-api.boidu.dev` (Unison), `lyrics.kugou.com`, `lrclib.net`, `genius.com`, `megalobiz.com`, BetterLyrics/LyricsPlus/SimpMusic hosts | Lyrics | Public lyric providers |
| `saavncdn.com` (JioSaavn) | Source | Public |
| `api.github.com/repos/TeamBitChord/BitChord/releases` | **Update checker** | **Changed to `pjneha66/Vani`** |
| `github.com/TeamBitChord/BitChord/releases/latest/download/model_*` | **Automix ONNX weights** | **Vani release first, upstream as mirror** |
| `bitchord-listen-together.onrender.com` | **Listen Together party server default** | Build-time override `LISTEN_TOGETHER_SERVER`; in-app server field |
| `bitchord.kushagrasingh.in` | **Listen Together invite web page + asset links + QR** | Kept (invites are hosted there by upstream) |
| `api.bitchord.kushagrasingh.in/api/presence` | Open-app counter | `AndroidPresence` constructs it with `enabled = false` — phone sends nothing |
| addon-auth server (`ADDON_AUTH_SERVER`) | Addon attestation | Empty by default; BitChord's service only trusts BitChord-signed tokens |
| User-configured WebDAV / SMB / proxy / addon hosts | User's own servers | |

## 6. Build before modification (baseline)

Environment: macOS (Apple Silicon), JDK 21 (Homebrew), Android SDK with
platform 37 + build-tools 36/37 + NDK 27.0.12077973 (auto-installed by AGP) +
CMake 3.22.1; network available for dependency and FetchContent downloads.

```
./gradlew :app:assembleDevDebug   →  BUILD SUCCESSFUL in 6m 48s
```

Baseline outputs (upstream, unmodified):

| File | Size |
| --- | --- |
| `app-dev-arm64-v8a-debug.apk` | 104,993,995 B |
| `app-dev-armeabi-v7a-debug.apk` | 98,408,347 B |
| `app-dev-x86_64-debug.apk` | 107,458,495 B |
| `app-dev-universal-debug.apk` | 145,258,591 B |
| `BitChordWear-dev-debug.apk` | 4,553,040 B |

`aapt2 dump badging`: `package com.dev.bitchord versionCode 48 versionName 1.12`,
`minSdk 26`, `targetSdk 36`, `compileSdk 37`.

Build warnings observed on the untouched tree (upstream, not caused by Vani):
Kotlin "unnecessary safe call"/"redundant when" warnings in `:sharedUi`/`:shared`,
R8 Kotlin-metadata warning for R8 8.13 vs Kotlin 2.4 metadata, and
`android.suppressUnsupportedCompileSdk=36,37` not covering `37.0`.

## 7. Upstream issues and quirks found (tracked, not silently changed)

| # | Finding | Where | Vani handling |
| --- | --- | --- | --- |
| U1 | Instrumented test asserted package `com.music.bitchord`, which is never true on a `dev` build (`com.dev.bitchord`) | `app/src/androidTest/.../ExampleInstrumentedTest.kt` | fixed — asserts `BuildConfig.APPLICATION_ID` |
| U2 | TV module hard-coded `val betaSuffix = ""` instead of reading the shared beta suffix, so a pre-release tag could never reach the TV app | `tv/build.gradle.kts` | fixed — reads the shared `vaniBetaSuffix` |
| U3 | `android.suppressUnsupportedCompileSdk=36,37` does not cover the installed `37.0` platform id, so every build prints the warning | `gradle.properties` | kept (harmless warning), documented |
| U4 | R8 8.13 prints "error occurred when parsing kotlin metadata" for Kotlin 2.4 classes | root `build.gradle.kts` | kept (build succeeds; R8 pin is needed for dex verification) |
| U5 | `shared/build.gradle.kts` compiles against SDK 36 while apps use 37 | `shared/build.gradle.kts` | kept as upstream |
| U6 | Addon attestation only succeeds against BitChord's own service (its key signs the tokens), and the build ships with `ADDON_AUTH_SERVER` empty | `AddonAuth.kt`, `app/build.gradle.kts` | kept; documented in `docs/KNOWN_ISSUES.md` |
| U7 | Presence endpoint is constructed but disabled (`enabled = false`) on Android | `AndroidPresence.kt` | kept |
| U8 | `Mp4Tagger` writes `mean = com.music.bitchord` into saved MP4/M4A atoms | `Mp4Tagger.kt` | kept (files written by BitChord read back identically) |

## 8. Parity checklist (feature-by-feature, before editing)

The checklist lives in [`FEATURE_PARITY.md`](FEATURE_PARITY.md); each item was
verified against the source tree above, and the verification evidence is
recorded there after the build/test phase.
