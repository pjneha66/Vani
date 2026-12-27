# Known issues

Split into **inherited from upstream** (present in BitChord v1.12 too — report
those upstream) and **Vani-specific** (limitations of the fork, mostly around
credentials and hosting). Nothing here is hidden: where a feature depends on
something Vani cannot ship, it says so.

## Inherited from upstream (not caused by the port)

| # | Issue | Impact |
| --- | --- | --- |
| K1 | **Addon attestation** (`ADDON_AUTH_SERVER`) only verifies against BitChord's own key. A Vani build carries no service configured by default, so addons whose manifest declares `bitchordAuth` show "This build of Vani has no addon verification service configured". | Addons that need attestation refuse to stream |
| K2 | **Last.fm** needs `LASTFM_API_KEY` / `LASTFM_SECRET` at build time; the shipped build has empty keys, so Last.fm sign-in cannot complete until someone builds with keys. | Last.fm scrobbling unavailable in prebuilt APKs |
| K3 | Build prints `android.suppressUnsupportedCompileSdk` warning for `37.0`; R8 prints a Kotlin-metadata warning for Kotlin 2.4 classes. Both harmless (build succeeds). | Noise only |
| K4 | `app/src/test/.../GeniusTest` has one `assumeTrue` live-network test skipped unless `LIVE_TESTS=1`. | 1 skipped test |
| K5 | Presence counter endpoint is constructed but disabled on Android (`enabled = false`). | None |
| K6 | The upstream `deploy-backend.yml` workflow targets the maintainers' own Oracle VM; Vani keeps the backend deploy optional. | Requires your own server/secrets |
| K7 | Google/YouTube sign-in, Spotify, Discord use each provider's public web endpoints via WebView; changes on the provider's side can break sign-in without a code change (as in any client of this kind). | Transient sign-in failures |
| K8 | `shared/build.gradle.kts` still compiles against SDK 36 while the apps use 37. | None observed |

## Vani-specific

| # | Issue | Impact / workaround |
| --- | --- | --- |
| V1 | **Update checking has nothing to find yet**: `AppUpdateChecker` asks `pjneha66/Vani` for releases. Until a Vani release is published, ``check()`` returns quietly with no update (this is the intended graceful state). | Publish `v1.0.0` (see `dist/v1.0.0/RELEASE_NOTES.md`) |
| V2 | **Automix / karaoke model weights** are downloaded on demand. Vani's own release does not attach `model_*.onnx` assets yet, so the app falls back to the upstream BitChord release asset (same files, same SHA-256). To make Vani self-contained, attach the three `model_*` files to a Vani release. | Automix/Karaoke still work (via mirror); update when weights change |
| V3 | **Listen Together** defaults to the upstream public party server (`bitchord-listen-together.onrender.com`) and invite links point at `bitchord.kushagrasingh.in`. Vani does not operate its own server; override with `LISTEN_TOGETHER_SERVER` at build time or the in-app server field. | The public server is upstream's free instance and may sleep |
| V4 | **No release signing key in the repository** (by design). The key used for `dist/v1.0.0` lives at `~/vani-signing/vani-release.keystore` on the build machine, alias `vani`; CI signing needs the `KEYSTORE_BASE64` / `KEYSTORE_PASSWORD` / `KEY_ALIAS` / `KEY_PASSWORD` secrets. | Keep the key — without it updates cannot install over an existing Vani install |
| V5 | **Archive download folder changed** to `Music/Vani`, so songs a *BitChord* install had downloaded into `Music/BitChord` are not picked up automatically by Vani (they remain on disk and can be added via Local music). | Expected of a fork with its own identity |
| V6 | **Internal package stays `com.music.bitchord`** (JNI, ProGuard, addon protocol, wear protocol). Developer-visible only. | Documented in `REBRANDING.md` §2 |
| V7 | **Wear OS pairing**: the watch app shares the phone's application id and must be signed with the same key as the phone build. A watch APK from `dist/` (or bundled in the phone APK) works; mixing a debug watch with a release phone will not pair. | Install the bundled watch APK via Settings → Vani for Wear OS |
| V8 | **Google Drive backup** creates its files in the user's own Drive `appDataFolder`; no Vani backend is involved. Data written by a BitChord install can be read (same format and legacy file name). | None |
| V9 | **In-app logo shape changed** from a wide wordmark to the Vani mark (same 730×484 viewport). The seasonal Santa cap easter egg still anchors to the old wordmark geometry and now sits slightly higher over the V. | Cosmetic easter egg |
| V10 | **Android Auto accent is now violet/blue**; the in-app Apple-Music-style red rank badges (`AccentRed`) are kept unchanged for visual parity. | Intended |
| V11 | Prebuilt release APKs produced here are **debug-signed-by-nothing / release-signed locally** — the official Play/Store distribution does not exist; sideloading needs "install unknown apps" as upstream. | As upstream |
| V12 | Tests that need an Android device/emulator were not run on real hardware in this build environment (no device attached). See `docs/TEST_REPORT.md` for the list marked NOT TESTED. | Run the checklist on a device before announcing |

## Fixed relative to upstream

These were upstream defects found during the audit and fixed in Vani (details in
`docs/UPSTREAM_AUDIT.md` §7):

- Instrumented package assertion used the prod id on dev builds.
- TV beta suffix ignored the shared pre-release marker.
- `JamInviteLink.schemeUrl` hard-coded the old scheme instead of the scheme
  constant, so a scheme rename would have desynchronised URL building from
  parsing (surfaced by the Vani scheme change).
