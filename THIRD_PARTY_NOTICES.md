# Third-party notices

Vani is distributed under **GNU GPL v3** (see [`LICENSE`](LICENSE)). It contains
and depends on the third-party software listed here; the full licence texts
shipped with the sources are preserved in the repository, and the in-app
open-source licences screen lists the Gradle dependencies.

Inherited from BitChord: every dependency, vendored file and credit below was
already part of BitChord v1.12 (`7709344`). Vani adds no new third-party code.

## Bundled native code

| Component | Source / version | Licence | Notes |
| --- | --- | --- | --- |
| Oboe | google/oboe 1.11.0 (fetched by CMake, SHA-256 pinned) | Apache-2.0 | AAudio exclusive output (`bitchord_exclusive`) |
| libusb | libusb 1.0.27 (fetched by CMake, SHA-256 pinned) | LGPL-2.1-or-later | direct USB output (`bitchord_usb`) |
| Mornye (adapted) | github.com/mornyeapp/Mornye | LGPL-3.0-only | bit-perfect / USB transport logic, per-file headers keep the licence |
| FFmpeg / librempeg | `native/ffmpeg/` + prebuilt `libffmpegJNI.so` per ABI | LGPL/GPL as built | Media3 FFmpeg decoder shim for ALAC, AC-4, E-AC-3, TrueHD, DTS |
| DST decoder | FFmpeg's DST decoder via DSD-Nexus `b3f443d` | LGPL-2.1-or-later | `app/src/main/cpp/dsd/dst/` (+ `COPYING.LGPL-2.1`, `NOTICE.md`) |
| ONNX Runtime | Microsoft, 1.28.0 (trimmed AAR in `app/libs`) | MIT | Automix / karaoke inference |
| Beat This! model | MIT | MIT | beat/downbeat detection (`model_beat_this_final0_q8.onnx`, downloaded) |
| open-unmix / SCNet weights | as published upstream | see upstream model cards | vocal separation / stems (downloaded) |
| Kyant0 `backdrop` | github.com/Kyant0/backdrop | Apache-2.0 | vendored blur/backdrop shaders under `ui/components/backdrop/` |
| compose-floating-tab-bar | github.com/elyesmansour/compose-floating-tab-bar | Apache-2.0 | vendored tab bar |

## Fonts and assets

| Asset | Licence |
| --- | --- |
| Vazirmatn (Persian) | SIL Open Font License 1.1 — `licenses/Vazirmatn-OFL.txt`, `sharedUi/.../files/OFL-Vazirmatn.txt` |
| SF Pro Display (iOS-style typeface files bundled upstream) | Apple font licence (as shipped by BitChord, unchanged) |
| Jetpack SF Symbols (`sfsymbols-android`) | see its repository licence |

## Android / Kotlin libraries (Gradle)

Selected by `app/build.gradle.kts`, `shared/build.gradle.kts`,
`sharedUi/build.gradle.kts`, `tv/build.gradle.kts`, `wearos/build.gradle.kts` —
versions are in those files.

- **AndroidX / Jetpack**: Compose (BOM 2024.12.01, foundation 1.10.0), Material 3,
  Activity Compose, Navigation Compose, Lifecycle, WorkManager, Core, AppCompat,
  WebKit, Palette, Security Crypto, MediaRouter, Wear Compose, Wear / Wear
  Ongoing, Profile Installer — Apache-2.0.
- **Media3 / ExoPlayer** 1.11.1 (session, exoplayer, hls, dash, transformer, effect,
  datasource-okhttp) — Apache-2.0.
- **Ktor** 3.5.2 (client core/okhttp/websockets/content-negotiation, server cio/websockets) — Apache-2.0.
- **kotlinx**: coroutines, serialization-json, coroutines-guava, coroutines-test,
  coroutines-play-services — Apache-2.0.
- **Coil** 3.0.4 (+ okhttp, svg) — Apache-2.0.
- **Haze** 1.3.1 / haze-materials — Apache-2.0.
- **OkHttp** (and mockwebserver in tests) — Apache-2.0.
- **InnerTubeX** (`com.github.MetrolistGroup.innertubex`) v0.14.0 — see repository licence (GPL-compatible per upstream).
- **NewPipeExtractor** v0.26.3 — GPL-3.0 (stripped jar at build time, see `app/build.gradle.kts`).
- **Rhino** 1.8.1 / rhino-engine, **jsoup** 1.22.2, **nanojson**, **jsr305**,
  **protobuf-javalite** 4.35.0, **quickjs-kt-android** 1.0.14, **smbj** 0.15.0,
  **zxing core** 3.5.3, **compose-richtext** 0.20.0 (Halilibo), **play-services-cast-framework**,
  **play-services-wearable**, **play-services-auth**, **wear-remote-interactions**,
  **libadb-android** 3.1.1 (GPL-3.0/Apache-2.0), **conscrypt** 2.5.3,
  **BouncyCastle bcpkix-jdk18on** 1.85 — their respective licences (Apache-2.0,
  MIT, BSD, MPL-2.0, GPL-3.0 dual, etc.), all GPLv3-compatible.

## Services and credits

- **Listen Together party server** — `backend/` (Go), upstream's own code.
- **Lyrics**: lrc.red, [BiniLyrics](https://github.com/binimum),
  [BetterLyrics](https://github.com/better-lyrics/better-lyrics),
  [LyricsPlus](https://github.com/ibratabian17/YouLyPlus),
  [SimpMusic](https://github.com/maxrave-dev/SimpMusic),
  [Unison](https://unison.boidu.dev), Megalobiz, KuGou, LRCLIB, Genius —
  each used under its own access terms, credited in the README and in-app.
- **Apple-like lyrics animation** — credit to [binimum](https://github.com/binimum/am-lyrics).
- **Bit-perfect audio** — reference implementation from [Mornye](https://github.com/mornyeapp/Mornye).
- **Artist signatures** — [itsmeadarsh2008/artist-signature](https://github.com/itsmeadarsh2008/artist-signature) API.
- **Audio analysis** — Beat This! (MIT), open-unmix, SCNet (demixr/scnet-executorch).

## BitChord

Vani is based on **BitChord** — <https://github.com/TeamBitChord/BitChord>,
GNU GPL v3, © TeamBitChord and its contributors. Original copyright headers in
the source files are kept verbatim.
