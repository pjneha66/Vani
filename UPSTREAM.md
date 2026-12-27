# Upstream relationship

Vani is a fork of **BitChord** by TeamBitChord and its contributors, ported and
maintained by **Team Flocks**.

| | |
| --- | --- |
| Upstream project | https://github.com/TeamBitChord/BitChord |
| Upstream commit Vani 1.0.0 is based on | `7709344e7a1210945693155a7d61649e04b7bb0e` (v1.12, 2026-12-24) |
| Vani repository | https://github.com/pjneha66/Vani |
| Licence | GNU GPL v3 (both projects) |

## What Vani changes, and what it does not

Vani is **not** a rewrite. The whole application — architecture, playback
engine, UI, animations, navigation, settings, database, native code — is
upstream's. Vani changes only:

- **Identity**: application id (`com.teamflocks.vani` / `com.teamflocks.vani.dev`,
  TV `com.teamflocks.vani.tv`, watch matches the phone), label, icons, theme
  `Vani*` style names, Android Auto accent, download folder, backup name, custom
  URL scheme (`vani://party`).
- **Branding text**: every user-facing string, across all 22 translations;
  user agents, Discord button and project link, ListenBrainz client name,
  update channel (GitHub `pjneha66/Vani`), About block in Settings.
- **Release infrastructure**: Vani signing key, Vani GitHub Actions, Vani
  version numbers, `Vani-` / `VaniTV-` asset names, `VaniWear.apk`.
- **Two verified bug fixes** (see `docs/UPSTREAM_AUDIT.md` §7, U1/U2).

Everything else is deliberately bit-for-bit upstream, including the internal
Kotlin package `com.music.bitchord` (JNI symbol names, ProGuard rules and the
addon protocol depend on it — `docs/REBRANDING.md` explains the boundaries).

## Git layout

```
origin    https://github.com/pjneha66/Vani.git       (Vani — push here)
upstream  https://github.com/TeamBitChord/BitChord.git (read-only reference)
```

Vani's release branch is `main`; development for this release happened on
`feature/vani-v1.0.0`. Vani commits sit on top of upstream's history, so
upstream commits remain in `git log` with their original authors.

## Pulling upstream improvements

1. Fetch and inspect — never merge blind:

   ```sh
   git fetch upstream
   git log --oneline HEAD..upstream/main        # what is new
   git diff --stat HEAD...upstream/main         # how large it is
   ```

2. Run `tools/sync-upstream.sh` (safe: it only fetches, creates a preview
   branch and reports; it never force-pushes, deletes or publishes anything).
3. Merge on a scratch branch, resolve conflicts keeping Vani's branding (the
   conflict hot-spots are listed in `docs/REBRANDING.md` §7), then run:

   ```sh
   ./gradlew testDevDebugUnitTest :shared:jvmTest :sharedUi:jvmTest :tv:testDevDebugUnitTest
   ./gradlew :app:assembleDevDebug
   ```

   `VaniBrandingTest` fails if an upstream merge turns the application id,
   version or `Vani-` asset prefix back into BitChord's.
4. Never merge an upstream **release workflow** without checking that it still
   signs with Vani's key and uploads `Vani-*` assets — an update published under
   the BitChord name would not install over Vani (`com.music.bitchord` ≠
   `com.teamflocks.vani`), and Vani's updater would offer it if the asset names
   matched.
5. Keep the signing key: `keystore.properties` and `vani-release.keystore` live
   outside the repository (`~/vani-signing/`). Losing them means no future build
   can update an existing install.
6. Databases are preserved: Vani keeps upstream's storage names
   (`bitchord_*` SharedPreferences/databases) on purpose, so updates within
   Vani never lose data, and a future upstream database migration applies
   unchanged.

## Reporting upstream bugs

Bugs that exist in upstream should be reported to BitChord; bugs introduced by
the fork to Vani. `docs/KNOWN_ISSUES.md` lists what is inherited.
