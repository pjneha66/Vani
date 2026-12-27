# Changelog

All notable changes to Vani. Format follows [Keep a Changelog](https://keepachangelog.com);
versions follow [SemVer](https://semver.org). Upstream BitChord's history is in
the same git history — this file records Vani's releases only.

## [1.0.0] — 2026-12-27

First Vani release. A complete port of BitChord v1.12
(`7709344e7a1210945693155a7d61649e04b7bb0e`) with independent Vani identity,
branding, signing and release infrastructure. Everything BitChord v1.12 does,
Vani does — see [`docs/FEATURE_PARITY.md`](docs/FEATURE_PARITY.md).

### Added — Vani identity
- Application id `com.teamflocks.vani` (dev `com.teamflocks.vani.dev`, TV
  `com.teamflocks.vani.tv`), so Vani installs beside BitChord without conflict.
- Original Vani brand mark — a rounded **V** with a three-bar waveform in a
  violet → electric-blue gradient on a dark tile — as adaptive launcher icon,
  monochrome icon, notification icon, in-app logo (Home, onboarding, lock
  screen, Replay, lyrics share, TV, watch), all 23 optional launcher-icon
  styles, Android TV banner, watch icons, README logo and banner.
- Vani strings in all 22 translations, widget labels, share texts, About
  block in Settings ("Developed and maintained by Team Flocks. Based on
  BitChord by TeamBitChord and its contributors. Licensed under GNU GPL v3.").
- Vani update channel (`pjneha66/Vani`), `Vani-*` / `VaniTV-*` release asset
  names, `VaniWear.apk`; the updater refuses any APK that is not Vani's.
- Vani download folder `Music/Vani`, custom scheme `vani://party`, Android
  Auto accent in Vani violet/blue, `Theme.Vani*` styles.
- Vani release signing identity (`vani-release.keystore`, alias `vani`,
  Team Flocks), kept outside the repository.
- GitHub Actions: PR tests + lint + dev APK, and a signed tag-driven release
  pipeline (APKs per ABI + universal, AAB, TV, watch, verification, SHA-256,
  draft release).
- Documentation: `UPSTREAM.md`, `BUILD.md`, `AGENTS.md`, `THIRD_PARTY_NOTICES.md`,
  `docs/UPSTREAM_AUDIT.md`, `docs/FEATURE_PARITY.md`, `docs/REBRANDING.md`,
  `docs/KNOWN_ISSUES.md`, `docs/TEST_REPORT.md`, `docs/VISUAL_COMPARISON.md`,
  `docs/BUILD.md`, and `tools/sync-upstream.sh`.

### Changed
- Version 1.0.0 (versionCode 1).
- Automix / karaoke model downloads now try Vani's release first and fall back
  to the upstream release asset (HTTP 404) until Vani attaches the weights.
- User agents, Discord presence link/text, MusicBrainz contact, ListenBrainz
  client name and FLAC vendor tag say Vani.
- `app/build.gradle.kts`: AAB builds run with `-Pvani.abiSplits=false` (AGP's
  bundle task cannot consume per-split resource outputs); APK splits unchanged.

### Fixed
- Instrumented test asserted the prod package on dev builds
  (`ExampleInstrumentedTest`).
- TV module ignored the shared release pre-release suffix.
- `JamInviteLink.schemeUrl` hard-coded the custom scheme instead of using the
  scheme constant.

### Preserved (unchanged from BitChord v1.12)
- Whole application: playback engine (Media3, gapless, crossfade, Automix,
  bit-perfect USB, DSD), sync lyrics + 10 providers, home/search/library,
  downloads/local music, accounts/integrations, module sources + proxy,
  every setting, Haze frosted-glass UI, artwork-driven themes, all animations.
- Internal package `com.music.bitchord`, JNI exports, addon protocol headers,
  Wear data-layer paths, BitChord Connect protocol, storage keys.

[1.0.0]: https://github.com/pjneha66/Vani/releases/tag/v1.0.0
