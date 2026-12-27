# Vani v1.0.0 — Final completion report

## Identity

| Field | Value |
| --- | --- |
| Vani repository | https://github.com/pjneha66/Vani — **published** (public), default branch `main`, `origin` |
| Upstream repository | https://github.com/TeamBitChord/BitChord (remote `upstream`) |
| Upstream commit | `7709344e7a1210945693155a7d61649e04b7bb0e` (BitChord v1.12, 2026-12-24) |
| Vani commit | the `v1.0.0` tag on `feature/vani-v1.0.0` — `git rev-parse v1.0.0` (release work was first committed as `383e8eb5…`, then amended to carry this report) |
| Tag | `v1.0.0` (`4efe598382238cbb43ebb6e4d0cc4fc5ac659d1d`, annotated) |
| Branch | `feature/vani-v1.0.0` (branched from `main` @ upstream HEAD) |
| Version name / code | `1.0.0` / `1` |
| Android application id | `com.teamflocks.vani` |
| Dev application id | `com.teamflocks.vani.dev` |
| TV application id | `com.teamflocks.vani.tv` (dev `.tv.dev`) |
| Wear application id | `com.teamflocks.vani` / `.dev` (matches the phone, as Wear Data Layer requires) |
| Minimum SDK | 26 |
| Target SDK | 36 |
| Compile SDK | 37 |
| Licence | GPL-3.0 (unchanged upstream LICENSE) |
| Developer | Team Flocks |

## Artifacts — `dist/v1.0.0/` (local; `dist/` is git-ignored)

| File | Size | SHA-256 |
| --- | --- | --- |
| `Vani-v1.0.0-arm64-v8a.apk` | 48,986,659 B | `50af85088433dd27633825f5c11c43067f54c3036353871d3d18e5e1c1f8b7cb` |
| `Vani-v1.0.0-armeabi-v7a.apk` | 42,401,011 B | `84d6610730960cf8a1fce2e4bfc444db96dc2b1b15ec09dc8d105b7f2025bb6a` |
| `Vani-v1.0.0-x86_64.apk` | 51,451,159 B | `21bce39789cb4a1ed745f4a434101deadebba6f98d01aea3558d0f3f011002ca` |
| `Vani-v1.0.0-universal.apk` | 89,054,647 B | `8b0ee025a9fc43adc6955722dea66558dbd667e1bfec7ff3ae1a122a42a15e7a` |
| `Vani-v1.0.0.aab` | 71,382,239 B | `8930aa55aa3ebae53febb077f29c2fb6940160218a03b28ad78048e56ae244d9` |
| `Vani-v1.0.0-source.zip` | git archive of the `v1.0.0` tag | listed in `SHA256SUMS.txt` |
| `extras/VaniTV-v1.0.0-universal.apk` | 73,675,506 B | `e2091658acbe6fcba54afd21295448c40ff8642d749e5dce3c370603b6503cc8` |
| `extras/VaniWear-v1.0.0.apk` | 4,558,232 B | `bed1da9fd42e992bc4f67ca29f1406fb973ba3e284c701f52124495c0e0191d6` |

`SHA256SUMS.txt`, `RELEASE_NOTES.md`, `TEST_REPORT.md`, `FEATURE_PARITY.md`
sit beside them.

## Signing verification

- `apksigner verify --verbose --print-certs`: **Verifies** (APK Signature
  Scheme v2; minSdk 26 requires no v1), 1 signer.
- Certificate: `CN=Vani, OU=Team Flocks, O=Team Flocks, L=Pune, ST=Maharashtra, C=IN`,
  RSA 4096, SHA-256 `35:59:27:58:29:94:D8:4A:EF:31:44:26:39:10:6A:99:D6:FF:E5:85:70:14:BA:E3:06:37:2A:8A:56:B5:9C:15`.
- AAB: `jarsigner -verify` → signed by the same certificate.
- Keystore (outside the repo): `~/vani-signing/vani-release.keystore`, alias
  `vani`, password in `~/vani-signing/.pw` (chmod 700 dir).
- `aapt2 dump badging`: package `com.teamflocks.vani`, 1 / 1.0.0, min 26,
  target 36, compile 37, label `Vani`, not debuggable, permissions identical to
  upstream, native ABIs as expected per split.
- TV: `com.teamflocks.vani.tv`, label `Vani TV`. Watch: `com.teamflocks.vani`,
  label `Vani`, min 30. Phone APK embeds `assets/wear/VaniWear.apk`.

## Screenshots (Android 15 / API 35 emulator, arm64, 1080×2400)

In the chat scratchpad `screenshots/`:

- `vani-01-first-launch.png` — onboarding, Vani mark, "stream on Vani"
- `vani-02-onboarding-next.png` — "Connect your YouTube account"
- `vani-03-after-onboarding.png` — Home feed (live YouTube Music content)
- `vani-04-launcher.png` — app drawer, Vani adaptive icon
- `vani-05-both-installed.png` — "Vani" + "Vani Dev" installed side by side
- `vani-06-account-menu.png` — Settings
- `vani-07-settings-about.png` — Settings bottom, About attribution block
- `vani-08-search-airplane.png` — Search tab in airplane mode
- `vani-09-relaunch-home.png` — Home after force-stop + relaunch

Original-vs-Vani visual comparison: `docs/VISUAL_COMPARISON.md`. The upstream
baseline was built, but its APK output was overwritten by the rebrand build, so
no BitChord screenshot is claimed — the comparison is source-diff based plus
Vani runtime captures.

## Verification summary

| Metric | Result |
| --- | --- |
| Upstream files present & compiled | 100 % (all 928 `.kt` files, 5 modules, native libs, Go backend) |
| Unit tests | **2,210 total · 2,209 passed · 0 failed · 1 skipped** (upstream live-network test behind `LIVE_TESTS=1`) |
| Lint | 313 errors — all pre-existing upstream findings; **0 in Vani-changed files** |
| Builds | baseline upstream dev APK ✔, Vani dev APK ✔, signed prod APKs ✔, AAB ✔, TV APKs ✔, wear APK ✔ |
| On-device scenario matrix (40) | **10 PASS · 0 FAIL · 0 BLOCKED · 30 NOT TESTED** |
| Feature parity (verified) | code parity 100 % of upstream v1.12; verified runtime checks 10/40 scenarios + 2,209 tests, 0 failures. **Not** claiming "100 % verified on device" — see `docs/TEST_REPORT.md` |

## Missing credentials / backend dependencies

- **GitHub**: the app has no GitHub connection, and `https://github.com/pjneha66/Vani`
  does not exist yet (remote reports "Repository not found"). Nothing was pushed
  and no GitHub release was published.
- **Last.fm**: prebuilt APKs ship without `LASTFM_API_KEY`/`LASTFM_SECRET`.
- **Addon attestation**: `ADDON_AUTH_SERVER` empty (upstream's service only
  trusts BitChord-signed tokens).
- **Listen Together**: points at upstream's public party server by default;
  Vani runs no server (`backend/` can be deployed, `LISTEN_TOGETHER_SERVER`
  overrides).
- **Automix/Karaoke weights**: Vani release carries none yet → falls back to
  the upstream release asset (same files/SHA-256).
- **Google / Spotify / Discord accounts**: not available in this environment;
  sign-in flows not exercised.

## Known limitations (full list in `docs/KNOWN_ISSUES.md`)

Update checker has no Vani release to find yet; model weights via mirror;
Last.fm/attestation need build-time config; internal package stays
`com.music.bitchord`; download folder changed to `Music/Vani`; device-only
features (audio output, USB DAC, Cast, Android Auto, Wear pairing, TV launch)
not exercised here.

## Release status

**Pushed and CI-verified; release is a draft awaiting your Publish click.**

- `main`, `feature/vani-v1.0.0` and tag `v1.0.0` are on GitHub
  (https://github.com/pjneha66/Vani).
- GitHub Actions **Check** runs passed (unit tests, lint report, dev APK build).
- The tag-triggered **Android Release** run (`52119307817`) succeeded: unit
  tests, signed prod APKs (arm64-v8a, armeabi-v7a, x86_64, universal), AAB,
  TV APK, watch APK, `apksigner`/`aapt2` verification, `SHA256SUMS.txt`, and a
  **draft** release named **"Vani v1.0.0"** with 8 assets
  (https://github.com/pjneha66/Vani/releases — draft link
  `.../releases/tag/untagged-2d2003e3dbbab54092ac`).
- Repository secrets `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`,
  `KEY_PASSWORD` are configured from `~/vani-signing/` so future tags sign
  automatically.
- The CI-built artifacts are a separate (reproducible) build from the local
  `dist/v1.0.0/` set — same key, same version, byte sizes within a few dozen
  bytes; each set has its own SHA-256 list (the release carries CI's).

## What is left for you

1. Open https://github.com/pjneha66/Vani/releases, review the draft **Vani
   v1.0.0**, and press **Publish** when you are ready (the update checker and
   the README download links go live with it).
2. Optional: attach `model_beat_this_final0_q8.onnx`, `vocals_umxhq_int8.onnx`,
   `stems_scnet_q8.onnx` from `app/src/main/assets` as `model_<file>` assets on
   the release so Automix/Karaoke need no upstream mirror.
3. Optional: `git branch -f main 59bec021` locally is not needed — `main` is at
   the release commit `141acfe8`; the feature branch has one empty CI-trigger
   commit on top.

## Install

Pick `Vani-v1.0.0-arm64-v8a.apk` (modern phones) — or `universal` if unsure —
open it on the phone and allow "Install unknown apps". Vani installs beside
BitChord; the watch app can be installed from Settings → Vani for Wear OS.
