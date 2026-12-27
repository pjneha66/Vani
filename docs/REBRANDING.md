# Rebranding — what changed, what stayed, and why

Vani keeps BitChord's code. This document is the map of every branding
decision so future upstream merges can keep them intact.

## 1. Identity

| Item | Upstream (BitChord) | Vani |
| --- | --- | --- |
| App name / launcher label | BitChord | **Vani** (dev: **Vani Dev**) |
| Application id (prod) | `com.music.bitchord` | **`com.teamflocks.vani`** |
| Application id (dev) | `com.dev.bitchord` | **`com.teamflocks.vani.dev`** |
| TV application id | `com.music.bitchord.tv` | **`com.teamflocks.vani.tv`** (dev `.tv.dev`) |
| Watch application id | matches phone app | **`com.teamflocks.vani`** / **`.dev`** |
| Version | 1.12 (48) | **1.0.0 (1)** |
| Gradle project | `BitChord` | **`Vani`** |
| Release assets | `BitChord-*`, `BitChordTV-*`, `BitChordWear.apk` | **`Vani-*`**, **`VaniTV-*`**, **`VaniWear.apk`** |
| Update channel | `TeamBitChord/BitChord` | **`pjneha66/Vani`** |
| Background benchmark id | `.benchmark` suffix | unchanged (`.benchmark` on Vani ids) |
| Signing key | `bitchord-release.jks` (not in repo) | **`vani-release.keystore`**, alias `vani`, outside the repo |

Vani and BitChord install side by side: the application ids do not overlap, and
FileProvider authorities are `${applicationId}.fileprovider` (already
applicationId-derived upstream).

## 2. What was deliberately **not** renamed

`com.music.bitchord` is still the internal Kotlin package and Android
`namespace` of `:app` (and `com.music.bitchord.shared` / `.sharedui` / `.wear`
for the libraries). Renaming the Java package is not user-visible, and these
things are bound to the name:

- **JNI exports** in `app/src/main/cpp` and `native/`: `Java_com_music_bitchord_playback_smart_*`,
  `…_dsd_*`, `…_bitperfect_*`, plus the linker version script
  `bitperfect/exports.map`. Renaming means rebuilding and re-verifying every
  native library.
- **ProGuard keep rules** (`-keep @kotlinx.serialization.Serializable class com.music.bitchord.**`)
  and the R8-shrunk release path, which has historically had verifier bugs
  (see the R8 comment in the root `build.gradle.kts`).
- **The addon protocol**: `X-BitChord-Token`, `X-BitChord-Proof`,
  `WWW-Authenticate: BitChord`, `manifest.bitchordAuth`, UA `BitChord/v…`.
  Addon servers in the wild speak this protocol and check for the app.
- **BitChord Connect** (phone ↔ BitChord-PC desktop): mDNS service
  `_bitchord._tcp`, pairing context `bitchord-connect/v1 …`, and the
  WebSocket protocol shared with the desktop app. Renaming breaks the desktop
  client.
- **Wear OS data-layer paths** (`/bitchord/now_playing`, `/bitchord/command`,
  `/bitchord/speaker`, `/bitchord/watch/*`): shared with the watch build.
- **Storage keys** (`bitchord_settings`, `bitchord_*` SharedPreferences,
  `bitchord_playback` channel id, `BitChordPlayback` media-session id, MP4
  `mean=com.music.bitchord`): user data lives under these names, so keeping
  them preserves libraries across Vani updates and keeps future upstream
  migrations working.
- **Activity class names** (`BitChordApplication`, `BitChordIcons`,
  `BitChordTypography`, `BitChordApp`, …): internal symbols. The two launcher
  aliases' component names (`com.music.bitchord.LauncherDefault` …) are
  resolved against the package name at runtime by `AppIcon.kt`, so they follow
  the manifest class name, not the application id.
- **Deep-link host** `bitchord.kushagrasingh.in` (invite web page + assetlinks),
  the `presence` endpoint (disabled on Android), and the public Listen Together
  default server (see §5).

`docs/REBRANDING.md` §6 lists every remaining occurrence of "BitChord" in the
source tree with its reason.

## 3. User-facing branding that changed

- **Strings**: every resource string (all 22 locales + sharedUi compose
  resources + wear strings) with the word BitChord now says Vani — app name,
  onboarding, settings descriptions, errors, share texts, widget labels
  ("Open Vani"), the download folder string ("Saved to Music/Vani"),
  "Listen with me on Vani", etc. Resource **names** (`saved_to_bitchord_folder`,
  `widget_open_bitchord`, …) were kept so code and translations stay aligned.
- **In-code user-facing messages** (addons, backup errors, Connect) now say
  Vani; log tags were renamed along with them (harmless, helps log reading).
- **Download folder** `Music/BitChord` → **`Music/Vani`**
  (`DownloadStore.FOLDER`), and the local scanner follows it.
- **Automix/Karaoke model downloads**: Vani's own release first
  (`github.com/pjneha66/Vani/releases/latest/download/model_*`), falling back to
  the upstream release asset on HTTP 404 (no Vani release has attached the
  weights yet — nothing about the user is sent with the GET).
- **Update checker**: repo `pjneha66/Vani`, TV prefix `VaniTV-`, cached
  APK `vani-<version>.apk`, refuses an APK whose package isn't Vani's
  (`isExpectedPackage`). Vani can never install a BitChord APK.
- **User agents** (OkHttp global, Last.fm, MusicBrainz) and Discord: `Vani`,
  `https://github.com/pjneha66/Vani`, button "Visit Vani".
- **ListenBrainz** `submission_client: "Vani"`.
- **FLAC vendor tag** `Vani` for newly saved files.
- **Settings About block** (the colophon at the bottom of Settings): Vani
  version, GitHub / Upstream / License links, "Developed and maintained by Team
  Flocks.", "Based on BitChord by TeamBitChord and its contributors.",
  "Licensed under GNU GPL v3."
- **Custom URL scheme** `bitchord://party/<CODE>` → **`vani://party/<CODE>`**
  (`JamInviteLink`, manifests of phone and TV). Web invite links keep the
  upstream host (`bitchord.kushagrasingh.in`), which is where invites are
  hosted.
- **Theme style names**: `Theme.BitChord*` → `Theme.Vani*` (and
  `Theme.VaniWear`).
- **Android Auto accent/tiles**: `@color/bitchord_red` → `@color/vani_primary`
  (#8B5CF6 violet) / `vani_primary_light` (#2E9BFF electric blue).

## 4. Icon and brand assets

An original Vani mark was designed for this fork: a bold rounded **V** with a
**three-bar waveform** nestled in its mouth, in a violet → electric-blue
gradient on a near-black tile. It replaces BitChord's red "wave" mark
everywhere:

| Asset | What it is |
| --- | --- |
| `drawable/ic_launcher_foreground.xml` | adaptive foreground: gradient mark, fitted to the 66dp safe circle |
| `drawable/ic_launcher_background.xml` | near-black navy gradient with a violet bloom |
| `drawable/ic_monochrome_background.xml`, `mipmap-*/ic_monochrome_foreground.png` | monochrome icon style |
| `mipmap-*/ic_launcher.webp`, `ic_launcher_round.webp` | legacy launcher bitmaps (all 5 densities) |
| `mipmap-*/ic_liquid_glass_*`, `ic_samsung_glass_*`, `ic_pixel_glass_*` | the 12 glass icon styles, repainted for Vani |
| `mipmap-*/ic_neon_*`, `ic_samsung_neon_*`, `ic_pixel_neon_*` | the 9 neon icon styles |
| `mipmap-*/ic_glass_*_background.png`, `ic_glass_monochrome.png` | their backdrops and monochrome layer |
| `drawable/ic_notification_logo.xml`, `wearos/.../ic_notification.xml` | status-bar / notification silhouette |
| `drawable/ic_logo.xml`, `sharedUi/.../ic_logo.xml`, `wearos/.../ic_logo.xml` | in-app mark (Home title, onboarding, lock screen, Replay, lyrics share, TV, watch ambient) |
| `wearos/.../ic_launcher_foreground.xml`, `ic_launcher_background.xml`, `mipmap-*/ic_launcher.webp` | watch launcher + adaptive icon |
| `tv/.../tv_banner.png` (4 densities) | Android TV banner |
| `app/src/main/assets/Logo.svg`, `LogoTransparent.svg` | vector sources |
| `Logo.png`, `Banner.png` (repo root) | README assets |

Pillow only; the generator scripts live in the chat scratchpad and are
reproducible from the geometry in `ic_launcher_foreground.xml` (the vectors
are the source of truth). The in-app logo keeps upstream's **730 × 484**
viewport so every layout constant (`LOGO_ASPECT`, the Santa-cap anchors, card
proportions) stays exact — only the drawing inside changed.

## 5. Backend dependencies

| Feature | Endpoint | Vani behaviour |
| --- | --- | --- |
| Update checking | GitHub Releases | **Vani**: `pjneha66/Vani`. No Vani release yet → the checker silently finds nothing (`runCatching` → null) and the UI shows no update. |
| Automix / karaoke weights | GitHub release assets | Vani release first, upstream release as fallback on 404. |
| YouTube Music | Google | Unchanged, public. |
| Listen Together | party server | Default is still upstream's public server (`bitchord-listen-together.onrender.com`), overridable at build time with `LISTEN_TOGETHER_SERVER` or per install in the screen's server field. Vani does not run its own party server; `backend/` contains the Go server if you want to deploy one. |
| Listen Together invites | `bitchord.kushagrasingh.in` | Kept — the invite page/assetlinks live there. `vani://party` works for custom servers. |
| Addon attestation | `ADDON_AUTH_SERVER` | **Empty by default** (as upstream). Addons that demand BitChord attestation cannot verify a Vani build; the app reports that clearly. |
| Presence counter | `api.bitchord.kushagrasingh.in` | Not sent on Android (`enabled = false` upstream). |
| Last.fm | last.fm | Needs `LASTFM_API_KEY` / `LASTFM_SECRET` in `local.properties` or CI secrets; shipped builds have empty keys (as upstream forks do) and Last.fm reports itself unconfigured. |
| Google Drive backup | user's own Drive | Unchanged. |

## 6. Every remaining "BitChord" in the tree, and why

| Where | Reason |
| --- | --- |
| `Copyright (C) 2026 BitChord Project` headers (35 files) | GPL attribution — must stay |
| `LICENSE`, `NOTICE` files, `licenses/` | GPL / third-party notices |
| Gradle namespace/package `com.music.bitchord*` | see §2 |
| JNI symbols, `exports.map`, CMake target names `bitchord_*` | JNI / native build (not user-facing) |
| `X-BitChord-Token`, `X-BitChord-Proof`, `WWW-Authenticate: BitChord`, `USER_AGENT = "BitChord/v…"`, `requiresBitChordAuth` | addon protocol |
| `_bitchord._tcp`, `bitchord-connect/v1 …`, Connect protocol | BitChord-PC desktop compatibility |
| Wear data-layer paths `/bitchord/*`, `bitchord-wear://` scheme host | phone↔watch protocol |
| SharedPreferences / channel / session ids `bitchord_*`, `BitChordPlayback` | persisted user data |
| `MP4 mean=com.music.bitchord` | saved-file metadata compatibility |
| `bitchord.kushagrasingh.in`, `bitchord-listen-together.onrender.com` | upstream-hosted invite page / default party server |
| Log tags (`BitChordCast`, `BitChordWear`, …) | developer-only; kept to avoid churn |
| `docs/UPSTREAM_AUDIT.md`, `UPSTREAM.md`, `THIRD_PARTY_NOTICES.md`, README | factual references to the upstream project |
| Tests: protocol fixtures, copyright headers | exercise the preserved contracts |

## 7. Conflict hot-spots for upstream merges

These are the files where Vani intentionally differs from upstream; a conflict
here usually means "keep Vani's value":

- `build.gradle.kts` (extras `vaniVersionCode/Name/BetaSuffix`)
- `app/build.gradle.kts` (applicationId, flavors, `UPDATE_APK_PREFIX`, `VaniWear.apk`, listen-together default)
- `tv/build.gradle.kts`, `wearos/build.gradle.kts` (ids, labels, archive name)
- `settings.gradle.kts` (`rootProject.name`)
- `app/src/main/AndroidManifest.xml`, `tv/src/main/AndroidManifest.xml` (`vani` scheme, `Theme.Vani*`), `app/src/dev/AndroidManifest.xml`, `wearos/src/main/AndroidManifest.xml`
- `app/src/main/res/values*/strings.xml` (+ sharedUi, wear) — translations
- `app/src/main/res/values/colors.xml`, `themes.xml` (`vani_primary`, `Theme.Vani`)
- `app/src/main/res/drawable/ic_launcher_*`, `ic_logo.xml`, `ic_notification_logo.xml`, icon PNGs/webps, `tv_banner.png`
- `AppUpdateChecker.kt` (repo, prefixes, cache file name), `AutomixModels.kt` (URLs + fallback), `DiscordRPC.kt`, `LastFM.kt`, `ArtistFacts.kt`, `ListenBrainzManager.kt`, `BitChordApplication.kt` (UA), `SettingsSheet.kt` (colophon), `JamInviteLink.kt` (scheme), `WatchInstaller.kt`, `WearBridge`/`SelfUpdate` cache names
- `.github/workflows/*` (Vani signing and release steps)
- `README.md`, `UPSTREAM.md`, `THIRD_PARTY_NOTICES.md`, `docs/*`

`app/src/test/java/com/music/bitchord/VaniBrandingTest.kt` guards the identity
after every merge.
