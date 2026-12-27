<div align="center">

<br/>
<br/>

<img src="Logo.png" alt="Vani" width="420" />

### Aesthetic YouTube Music client
**Developed and maintained by Team Flocks**

<br/>

[![License](https://img.shields.io/github/license/pjneha66/Vani?style=for-the-badge&labelColor=0d1117)](https://github.com/pjneha66/Vani/blob/main/LICENSE)
[![Latest release](https://img.shields.io/github/v/release/pjneha66/Vani?style=for-the-badge&labelColor=0d1117)](https://github.com/pjneha66/Vani/releases)

<br/>

[**Download**](#download) · [**Features**](#features) · [**Build**](BUILD.md) · [**Upstream**](UPSTREAM.md) · [**Contributing**](#contributing)

</div>

> [!IMPORTANT]
> Vani is not affiliated with, endorsed by, or connected to YouTube or Google in any way. Use it at your own discretion.

---

<div align="center">

<img src="Banner.png" alt="Vani banner" width="100%" />

<h1><a id="features"></a>Features</h1>

<table>
  <tr>
    <td width="50%" valign="top">

#### Playback
- **Search, browse and play** anything available on YouTube Music.
- **Hi-Res lossless audio** — FLAC/ALAC from a configured module source, with YouTube Music as fallback.
- **Gapless playback with true crossfade**, adjustable 0–12s.
- **Automix [Beta]** — DJ-style transitions with beat-matching and tempo-stretching.
- **Offline downloads** — save tracks with embedded metadata.
- **Local music library** integration.
- **Background playback** via a proper foreground media session.
- **Apple-like lyrics animation** — credit to [binimum](https://github.com/binimum/am-lyrics).

    </td>
    <td width="50%" valign="top">

#### Connectivity & Accounts
- **Sign in with your Google account** for personalized content.
- **Spotify integration** — connect your account to play your playlists and Liked Songs.
- **Discord Rich Presence** — in-app login, live track/artist/album and progress.
- **Scrobbling** to Last.fm and ListenBrainz.
- **Pluggable sources** — add, edit, test and health-check module sources.
- **Proxy support** — HTTP and SOCKS5 proxies with optional authentication, plus per-source overrides. [Details](docs/PROXY.md).

    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">

#### Experience
- **Animated album canvas** — motion artwork on the now-playing screen.
- **Word-synced lyrics** — word/syllable-level highlighting from multiple sources.
- **Lyrics providers** — credit to [lrc.red](https://lrc.red), [BiniLyrics](https://github.com/binimum), [BetterLyrics](https://github.com/better-lyrics/better-lyrics), [LyricsPlus](https://github.com/ibratabian17/YouLyPlus), [SimpMusic](https://github.com/maxrave-dev/SimpMusic), [Unison](https://unison.boidu.dev), [Megalobiz](https://www.megalobiz.com), [KuGou](https://www.kugou.com), [LRCLIB](https://lrclib.net) and [Genius](https://genius.com).
- **Dynamic, artwork-driven theming** — Material palette extracted from album art.
- **Frosted-glass UI** — Telegram-style translucent bars via Haze, Material 3 theming.

    </td>
    <td width="50%" valign="top">

#### Controls & Tweaks
- **Per-network audio quality** — separate quality ceilings for Wi-Fi and mobile data.
- **Playback speed control** (0.5×–2.0×) and **skip silence**.
- **Sleep timer** — fixed presets or "stop after this track".
- **System equalizer** integration.
- **Bit-perfect USB exclusive output** — sends lossless tracks to a USB DAC unchanged, at each track's own rate and bit depth. Thanks to [Mornye](https://github.com/mornyeapp/Mornye) for the reference.
- **Stats for nerds** — codec, bit depth, sample rate, and more on the now-playing screen.

    </td>
  </tr>
</table>

</div>

---

<div align="center">

<h1><a id="download"></a>Download</h1>

Grab the latest signed APK from the [Releases](https://github.com/pjneha66/Vani/releases) page.
Sideloading requires enabling "Install unknown apps" for whichever app you download it with.

Vani installs **beside BitChord** — it has its own application id (`com.teamflocks.vani`) and
signing key, so neither replaces the other. The development build
(`com.teamflocks.vani.dev`) installs beside the release build.

</div>

---

<div align="center">

<h1><a id="contributing"></a>Contributing</h1>

Vani is a port of [BitChord](https://github.com/TeamBitChord/BitChord); the whole application —
architecture, playback engine, UI, animation, settings — is upstream's work. Please read
[`UPSTREAM.md`](UPSTREAM.md) before proposing changes: branding and release files belong to
Vani, everything else is best fixed upstream first and merged down.

See [`CONTRIBUTING.md`](CONTRIBUTING.md), [`BUILD.md`](BUILD.md) and [`AGENTS.md`](AGENTS.md).

### Credits

Vani exists because of **TeamBitChord** and BitChord's contributors — original project:
<https://github.com/TeamBitChord/BitChord>. Third-party credits and licences are listed in
[`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) and in the app (Settings → About).

</div>

---

<div align="center">

<h1><a id="disclaimer"></a>Disclaimer & Legal Notice</h1>

Vani is an independent, community-driven third-party audio player and client. It is **not** associated with Google LLC, YouTube Music, Deezer, Telegram, or any of their parent companies.

* **No Media Hosting:** Vani does not host, upload, or store copyrighted music files. It operates strictly as an interface to scan local device storage or stream media directly from public, public-facing, or user-authenticated APIs.
* **Fair Use & API Usage:** This software is created solely for personal research, educational, and fair-use purposes. The user is entirely responsible for ensuring their usage aligns with their local copyright laws and YouTube Terms of Service.
* **No Ad-Blocking Guarantee:** While Vani focuses on providing a clean listening environment, it does not guarantee permanent bypasses or modifications to commercial third-party platform conditions.
* **Copyleft:** Vani is free software under the GPLv3, as BitChord is. The license does not let anyone forbid others from selling or redistributing copies, but any distribution must come with the Corresponding Source under the same license.

</div>

---

<div align="center">

<h1><a id="license"></a>License</h1>

Vani is licensed under the **GNU General Public License v3.0 (GPLv3)**, the licence of the
BitChord project it is based on. See [LICENSE](LICENSE).

Vani — © 2026 Team Flocks.
Based on BitChord — © TeamBitChord and its contributors, <https://github.com/TeamBitChord/BitChord>.
Modifications for Vani are documented in [`UPSTREAM.md`](UPSTREAM.md) and
[`docs/REBRANDING.md`](docs/REBRANDING.md).

</div>
