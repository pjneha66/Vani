# Vani v1.0.0 — Final completion report

## Identity

| Field | Value |
| --- | --- |
| Vani repository | https://github.com/pjneha66/Vani (remote `origin`; **not yet published** — see "What is left for you") |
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

**Prepared, not published.** Source is committed and tagged locally on
`feature/vani-v1.0.0`; all signed artifacts, checksums, notes, reports and
workflows exist. Publishing needs the Vani GitHub repository to exist.

## What is left for you (2 minutes)

1. Create `pjneha66/Vani` on GitHub (or connect GitHub in FreeMilk and ask me).
2. Push: `git push -u origin main feature/vani-v1.0.0 --tags` (or push the
   branch and open a PR; then merge to `main`).
3. Add repository secrets for signed CI releases: `KEYSTORE_BASE64`
   (`base64 -w0 ~/vani-signing/vani-release.keystore`), `KEYSTORE_PASSWORD`,
   `KEY_ALIAS=vani`, `KEY_PASSWORD` — see `docs/BUILD.md` §4.
4. The `v1.0.0` tag triggers `.github/workflows/android.yml`, which builds,
   signs, verifies and attaches the artifacts to a **draft** release
   "Vani v1.0.0 — Initial Release". Publish it when ready.
5. Optional: attach `model_beat_this_final0_q8.onnx`, `vocals_umxhq_int8.onnx`,
   `stems_scnet_q8.onnx` from `app/src/main/assets` as `model_<file>` assets on
   the release so Automix/Karaoke need no upstream mirror.

## Install

Pick `Vani-v1.0.0-arm64-v8a.apk` (modern phones) — or `universal` if unsure —
open it on the phone and allow "Install unknown apps". Vani installs beside
BitChord; the watch app can be installed from Settings → Vani for Wear OS.
