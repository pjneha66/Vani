# Feature parity — Vani 1.0.0 vs BitChord v1.12 (`7709344`)

Because Vani is a port of the whole upstream source tree rather than a
reimplementation, parity is mostly a question of *what was changed*. Every
change is listed in `REBRANDING.md`; this file checks the parity area by area
and records the evidence.

**Method.** For each area: the upstream implementation was located in the
source tree (file/class named), the Vani diff was checked to confirm only
branding touched it, and the area was built (and where testable on a headless
machine, exercised by the unit-test suite, 2,210 tests). Runtime behaviours
that need a device are marked as such and **not** counted as verified on
device.

Legend: ✅ present and unchanged from upstream code (verified in source +
compiles into the release build) · 🔧 present, branding changed · 🧪 covered by
unit tests that pass · 📱 needs a device, not exercised here.

## Playback engine

| Feature | Status | Evidence |
| --- | --- | --- |
| Media3 `MediaSessionService` background playback, notification, media session | ✅🧪 | `playback/PlaybackService.kt` (12.8k lines) untouched except log tags |
| Lock-screen controls, headphones/Bluetooth buttons, audio focus, calls | ✅🧪 | `MediaSessionAuthorizationTest`, `PlaybackService` |
| Gapless, crossfade 0–12 s, Automix (beat match/tempo) | ✅🧪 | `playback/CrossfadeController.kt`, `smart/*`; model fetch URL 🔧 |
| Playback speed 0.5×–2.0×, skip silence, sleep timer | ✅ | `PlaybackService`, `SleepTimer.kt` |
| Queue, reorder, play next, add/remove, history, undo, shuffle | ✅🧪 | `QueueCoordinator`, `QueueHistory`, `QueueShuffle`, tests |
| Bit-perfect USB exclusive output, USB DAC volume, DSD (DSF/DFF) | ✅🧪 | `playback/audio/bitperfect/*`, `playback/dsd/*`, JNI unchanged |
| FLAC/ALAC/Hi-Res, FFmpeg decoder for AC-4/E-AC-3/TrueHD/DTS | ✅ | `libffmpegJNI.so` prebuilt per ABI unchanged |
| Per-network quality (Wi-Fi/mobile), downloads quality, lossless source fallback | ✅ | `DirectSourceGate`, `QualityUpgrade`, settings |
| Cast, phone↔watch speaker, PC speaker over Connect, Android Auto, widgets | ✅ | `playback/cast/*`, `wear/*`, `widget/*` |
| Stats for nerds, audio output status, equalizer/loudness | ✅🧪 | `NerdStatsRegressionTest`, `EqualizerProcessor` |
| Sleep timer, autoplay, radio | ✅ | `SleepTimer`, `Autoplay` |

## Lyrics

| Feature | Status | Evidence |
| --- | --- | --- |
| Word/syllable-synced lyrics, smooth scroll, line animation, offset, seeking | ✅🧪 | `sharedUi/.../player/PlayerLyrics.kt`, `shared/.../lyrics/*` |
| Providers: lrc.red, BiniLyrics, BetterLyrics, LyricsPlus, SimpMusic, Unison, Megalobiz, KuGou, LRCLIB, Genius | ✅🧪 | one class each under `shared/.../data/lyrics/`; provider tests pass |
| Translation, romanisation, embedded lyrics, karaoke/stems | ✅🧪 | `LyricsTranslation.kt`, `EmbeddedLyrics.kt`, `playback/karaoke/*` |
| Lyrics share card + logo | 🔧 | draws the new `ic_logo`; brand wordmark says "Vani" |

## Home, search, library

| Feature | Status | Evidence |
| --- | --- | --- |
| Personalized home feed, quick picks, recents, mixes, radio, charts, moods | ✅ | `sharedUi/.../screens/HomeScreen.kt`, `MixesScreen.kt`, `RadioScreen` |
| Search: instant, suggestions, history, all categories, pagination | ✅🧪 | `SearchScreen.kt`, search-history/source tests |
| Library: liked, artists, albums, playlists, local, downloads, filters | ✅🧪 | `LibraryScreen.kt`, `LocalMediaRepository` |
| Playlists: create/edit/delete/cover/sort/share/reorder/multi-select | ✅ | `DetailScreen.kt`, `spotify/LocalPlaylistStore.kt` |
| Listening history, stats, Replay (stories + posters) | ✅ | `data/stats/*`, `ui/replay/*` (poster brand text 🔧) |
| Backup/restore: file + Google Drive | ✅🧪 | `data/stats/Backup.kt`, `data/backup/*`; legacy Drive file name kept |

## Offline and local music

| Feature | Status | Evidence |
| --- | --- | --- |
| Download manager: queue, pause/resume, retry, progress, notifications | ✅🧪 | `download/*`, tests incl. process-death test script |
| Download destination & scanner | 🔧 | `Music/Vani` (was `Music/BitChord`) — `DownloadStore.FOLDER` |
| Metadata/embedded artwork/FLAC+MP4 taggers | 🔧 | tagger vendor string "Vani"; MP4 `mean` kept for compatibility |
| Local audio scanning, folder selection, MediaStore, scoped storage | ✅ | `LocalMediaRepository`, `LocalFolder.kt` |

## Accounts and integrations

| Feature | Status | Evidence |
| --- | --- | --- |
| Google / YouTube Music sign-in, accounts, session restore | ✅🧪 | `auth/*` (WebView cookie flow), account tests |
| Spotify auth (PKCE), library import, playlists, canvas | ✅🧪 | `data/spotify/*`, `SpotifyCanvasAuthScreen` |
| Discord Rich Presence | 🔧 | link + button text now Vani (`DiscordRPC.kt`) |
| Last.fm, ListenBrainz, Resonance scrobbling | 🔧 | user agents / client name Vani; **Last.fm needs API keys** |
| Listen Together party sync, invites, QR | 🔧 | invite scheme `vani://party`; web host kept; server default configurable |
| BitChord Connect (desktop), Cast, Wear OS, Android Auto, widgets | ✅ | protocol strings kept on purpose |

## Sources and networking

| Feature | Status | Evidence |
| --- | --- | --- |
| YouTube Music (InnerTube/NewPipe), JioSaavn, addons, JS modules, WebDAV, SMB, local | ✅🧪 | `data/sources/*`, `data/innertube/*`, source tests |
| Add source / edit / remove / test / health / order / fallback | ✅🧪 | `SourceRegistry`, `SourcesScreen.kt` |
| HTTP + SOCKS5 proxy, per-source proxy, timeouts, retries, offline detection | ✅🧪 | `data/proxy/*`, `docs/PROXY.md` |
| Addon auth protocol | ✅ | headers/challenge unchanged (`X-BitChord-*`) |

## Settings and customisation

| Feature | Status | Evidence |
| --- | --- | --- |
| 12 settings categories, every upstream preference kept | ✅ | `SettingsSheet.kt` (only the colophon changed) |
| Appearance: themes, dynamic colour, AMOLED, fonts, icon styles (23) | ✅🔧 | `Theme.kt`, `AppIcon.kt`; **icon artwork repainted** |
| High-refresh performance mode, gestures, haptics | ✅ | `ui/performance/*`, `ui/haptics/*` |
| Audio quality pages (Wi-Fi / mobile / download), Automix perf, bit-perfect page | ✅ | `SettingsChoicePage` |
| Language (22 locales), backup/restore, updates, developer options | ✅🔧 | strings translated; update channel Vani |
| Open-source licences screen | ✅ | present upstream, unchanged |

## UI / visual parity

| Aspect | Status | Notes |
| --- | --- | --- |
| Screens, navigation, layout, typography, spacing, radii | ✅ | no layout code changed; see `docs/VISUAL_COMPARISON.md` |
| Haze frosted bars, mesh gradient, artwork palette, animations, haptics | ✅ | untouched |
| Light / dark / AMOLED, dynamic colour, tablet/landscape layouts | ✅ | untouched |
| Branding – icon, app label, in-app logo, About block, Auto accent | 🔧 | intended difference |

## Branding & release (Vani-specific)

| Item | Status | Evidence |
| --- | --- | --- |
| Application id, dev id, TV id, watch id | 🔧✅ | `VaniBrandingTest`, `aapt2 dump badging` |
| Labels, icons (default + 23 styles), notification, webp/png, TV banner | 🔧✅ | build + asset review |
| Version 1.0.0 (code 1), release tag `v1.0.0` | 🔧✅ | `build.gradle.kts`, `aapt2` |
| Update checker points at Vani, never at BitChord | 🔧✅🧪 | `AppUpdateChecker.kt`, `VaniBrandingTest` |
| Signing (vani-release.keystore, alias `vani`), verified release APKs | 🔧✅ | `docs/RELEASE_VERIFICATION` section in `TEST_REPORT.md` |
| Dist artifacts, checksums, source zip | 🔧✅ | `dist/v1.0.0/` |
| GPL compliance: LICENSE, notices, attribution, corresponding source | ✅ | `THIRD_PARTY_NOTICES.md`, `UPSTREAM.md`, About block |

## Summary

- **Code parity**: 100 % of upstream's source files are present and compiled
  into the release build. No upstream feature was removed, simplified or
  replaced.
- **Intentional differences**: branding, identity, release infrastructure, and
  two bug fixes (`docs/UPSTREAM_AUDIT.md` §7). All are enumerated in
  `REBRANDING.md`.
- **Verified automatically**: 2,210 unit tests (2,209 pass, 1 skipped live test
  upstream-gated by `LIVE_TESTS=1`), plus release APK verification (signature,
  manifest identity, checksums) recorded in `docs/TEST_REPORT.md`.
- **Not verified here**: anything that needs a physical device or emulator —
  audio output paths, USB DAC, Wear OS pairing, Cast, Android Auto, sign-in
  flows. Those are listed as **NOT TESTED** in `docs/TEST_REPORT.md`, not as
  passed.
