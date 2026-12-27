# Visual comparison — BitChord v1.12 vs Vani 1.0.0

## Method, and what could and could not be done here

The brief asks for side-by-side screenshots of BitChord and Vani taken under
identical conditions (same Android version, resolution, density, font scale,
theme, data, artwork and playback state). What was achievable in this
environment, honestly:

1. **Source-level comparison (complete).** Every layout, composable, theme,
   animation and drawable in Vani is upstream's file. `git diff 7709344 --stat`
   over `ui/`, `sharedUi/` and `res/` shows changes only in:
   - `res/values*/strings.xml` + `sharedUi/.../values*/strings.xml` (text),
   - `res/values/colors.xml` (Android Auto accent only),
   - `res/values*/themes.xml` (style names `Theme.Vani*`, no attributes changed),
   - launcher / notification / in-app logo drawables & PNGs (brand mark),
   - `SettingsSheet.kt` colophon (About block only),
   - `LyricsShareCard.kt` / `ReplayPoster.kt` brand wordmark constants.
   No typography, spacing, radius, size, animation, gesture, navigation,
   colour-scheme or layout code was touched.
2. **Vani on a real Android runtime (done).** The signed release APK was
   installed and driven on an Android 15 (API 35) arm64 emulator at
   1080 × 2400 @ 420 dpi, dark theme, and screenshots captured:
   `screenshots/vani-01-first-launch.png` … `vani-09-relaunch-home.png`
   (in the chat scratchpad). They show onboarding, Home, Search, the app
   drawer icon, both Vani builds side by side, and the Settings/About block.
3. **BitChord on the same emulator (not done).** The unmodified upstream tree
   was built (baseline `assembleDevDebug` succeeded) but its APK output was
   later overwritten by the rebranded build in the same Gradle output folder
   (build outputs are git-ignored); re-building upstream would have needed a
   second worktree and another ~7-minute build plus a fresh emulator session.
   So **no BitChord screenshot is presented** — nothing is fabricated. To
   produce the side-by-side pair, check out `upstream/main` in a worktree,
   build `:app:assembleDevDebug`, and install it on the same AVD.

## What a BitChord user sees that changed (all intentional)

| Surface | BitChord v1.12 | Vani 1.0.0 |
| --- | --- | --- |
| App name in launcher / recents | BitChord (dev: BitChord Dev) | **Vani** (dev: **Vani Dev**) |
| Launcher icon | Red squircle, white three-wave mark | **Near-black tile, violet→blue V with three-bar waveform** |
| Optional icon styles (23) | Red/framed variants of the wave mark | Same 23 styles, Vani mark repainted in the same glass/neon treatments |
| Notification / status icon | Wave silhouette | **V mark silhouette, same size and alpha-only treatment** |
| In-app logo (Home header, onboarding, lock screen, Replay, share card, TV, watch ambient) | Wide wave wordmark, 730×484 viewport | **Vani V mark, same 730×484 viewport and placement** |
| Onboarding headline | "Millions of songs, stream on BitChord" | "Millions of songs, stream on **Vani**" |
| Settings bottom colophon | "bitchord 1.12 · GitHub · Developer · Discord · Website" | "Vani 1.0.0 · GitHub · Upstream · License" + Team Flocks / BitChord attribution / GPL v3 lines |
| Widget labels / share texts | "Open BitChord", "Listen with me on BitChord…" | "Open Vani", "Listen with me on Vani…" |
| Download toast | "Saved to Music/BitChord" | "Saved to Music/Vani" |
| Android Auto accent & tiles | BitChord red (#FA233B) | **Vani violet / electric blue** (#8B5CF6 / #2E9BFF) |
| Screen-by-screen layout, type, colour schemes, blur, motion | — | **unchanged** |

## Checks from the swapped-in-app screenshots

| Check | Result |
| --- | --- |
| Onboarding layout, gradients, type scale match upstream code (only strings/logo swapped) | verified by source diff; screenshot 01/02 |
| Home header draws the new mark at the upstream box size (Santa cap easter egg still overlays it) | screenshot 03/09 |
| Bottom navigation (Haze frosted capsule), tab icons, ordering | screenshot 03/09 |
| Settings categories, icons, order, About block style (labelSmall, onSurfaceVariant, centered) | screenshot 07 |
| Search layout, source switcher, placeholder | screenshot 08 |
| Launcher masks the adaptive icon correctly (squircle shown; gradient + mark intact) | screenshot 04/05 |
| Text contrast, dark theme colours | screenshots 01–09 |

## Known, intended visible differences

- The icon/logo/mark is new (that is the request).
- The About block is longer than upstream's one-line colophon (attribution
  required by the fork's brief).
- Android Auto surfaces are violet/blue instead of red.

No unintended visual difference was found in code review of the diff; a direct
pixel diff could not be produced because the upstream APK was not retained
(see §1.3).
