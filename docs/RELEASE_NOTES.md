# Vani v1.0.0 — Initial Release

**Team Flocks · 2026-12-27 · GNU GPL v3**

Vani is the complete port of [BitChord v1.12](https://github.com/TeamBitChord/BitChord)
(upstream commit `7709344e7a1210945693155a7d61649e04b7bb0e`) with independent
Vani identity, branding, signing and release infrastructure. Every screen,
gesture, setting, animation and playback feature is upstream's — nothing was
rebuilt, simplified or removed.

## What's in this release

### The whole BitChord v1.12 experience
- YouTube Music streaming, search, home feed, mixes, radio, library, playlists
- Gapless playback, crossfade (0–12 s), Automix beta (beat-match, tempo stretch),
  playback speed 0.5×–2.0×, skip silence, sleep timer
- Hi-Res lossless (FLAC/ALAC) from module sources, DSD (DSF/DFF), bit-perfect
  USB exclusive output, USB DAC support, stats for nerds
- Word/syllable-synced lyrics with 10 providers, translation/romanisation,
  karaoke, lyrics share cards
- Downloads with metadata/artwork, local music scanning, offline playlists
- Google/YouTube sign-in, Spotify import, Discord Rich Presence, Last.fm &
  ListenBrainz scrobbling, Listen Together parties, Cast, Android Auto, Wear OS
  companion, widgets, BitChord Connect (desktop)
- Module/addon sources, HTTP/SOCKS5 proxy, backups (file and Google Drive), Replay
- All 12 settings categories, 23 launcher-icon styles, 22 languages, Haze
  frosted-glass UI, artwork-driven dynamic theming

### Vani identity
- New app identity: **`com.teamflocks.vani`** (`com.teamflocks.vani.dev` for
  dev, `com.teamflocks.vani.tv` for Android TV; watch matches the phone) —
  installs beside BitChord without conflicts
- Original Vani mark — rounded **V** with a three-bar waveform, violet →
  electric-blue gradient on a dark tile: adaptive icon, medallion/monochrome,
  notification silhouette, in-app logo, all 23 optional icon styles, TV banner,
  watch icons
- Vani naming across every user-facing string in all 22 translations, user
  agents, Discord link/button, ListenBrainz client, FLAC vendor tag, download
  folder `Music/Vani`, custom scheme `vani://party`
- Settings About block: *Vani 1.0.0 · Developed and maintained by Team Flocks ·
  Based on BitChord by TeamBitChord and its contributors · Licensed under GNU
  GPL v3*
- Vani update channel (`pjneha66/Vani`, `Vani-*` / `VaniTV-*` assets); the
  updater refuses any APK that is not Vani's
- Vani release signing key (`vani-release.keystore`, alias `vani`, Team Flocks)

### Fixes over upstream
- Instrumented test asserted the prod package on dev builds
- TV app ignored the shared pre-release version suffix
- Invite URL builder hard-coded the old custom scheme instead of the scheme
  constant

## Artifacts

| File | Size | SHA-256 |
| --- | --- | --- |
| `Vani-v1.0.0-arm64-v8a.apk` | 48,986,659 B | `50af85088433dd27633825f5c11c43067f54c3036353871d3d18e5e1c1f8b7cb` |
| `Vani-v1.0.0-armeabi-v7a.apk` | 42,401,011 B | `84d6610730960cf8a1fce2e4bfc444db96dc2b1b15ec09dc8d105b7f2025bb6a` |
| `Vani-v1.0.0-x86_64.apk` | 51,451,159 B | `21bce39789cb4a1ed745f4a434101deadebba6f98d01aea3558d0f3f011002ca` |
| `Vani-v1.0.0-universal.apk` | 89,054,647 B | `8b0ee025a9fc43adc6955722dea66558dbd667e1bfec7ff3ae1a122a42a15e7a` |
| `Vani-v1.0.0.aab` | 71,382,239 B | `8930aa55aa3ebae53febb077f29c2fb6940160218a03b28ad78048e56ae244d9` |
| `extras/VaniTV-v1.0.0-universal.apk` | 73,675,506 B | (see `SHA256SUMS.txt`) |
| `extras/VaniWear-v1.0.0.apk` | 4,558,232 B | (see `SHA256SUMS.txt`) |

Signed with certificate `CN=Vani, OU=Team Flocks, O=Team Flocks`
(SHA-256 `35:59:27:58:29:94:D8:4A:EF:31:44:26:39:10:6A:99:D6:FF:E5:85:70:14:BA:E3:06:37:2A:8A:56:B5:9C:15`).

## Install

1. Pick the APK for your phone's ABI (`arm64-v8a` for modern phones; `universal`
   if unsure) — the `universal` APK also carries the Wear OS watch app.
2. Allow "Install unknown apps" for your file manager/browser if asked.
3. Open the APK and install. Vani installs beside BitChord.

## Notes and limitations

- Update checking points at this repository; until a release is published it
  finds nothing (by design).
- Automix/karaoke model weights are fetched on first use — Vani's release may
  not attach them yet, in which case the app falls back to the identical
  upstream release asset.
- Listen Together ships pointing at the public upstream party server; change it
  in the Listen Together screen or at build time.
- Last.fm and addon attestation need build-time credentials; the prebuilt APKs
  ship without them (see `docs/KNOWN_ISSUES.md`).

Full details: `docs/FEATURE_PARITY.md`, `docs/REBRANDING.md`,
`docs/KNOWN_ISSUES.md`, `docs/TEST_REPORT.md`, `UPSTREAM.md`.
