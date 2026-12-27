#!/usr/bin/env bash
# Vani — safe upstream synchronisation helper.
#
# Pulls new commits from BitChord (the `upstream` remote), reports what
# arrived, and (with --preview) stages a merge attempt on a throwaway branch so
# conflicts can be reviewed before anything lands.
#
# It NEVER:
#   * pushes anything (no local or remote push),
#   * force-updates, resets or deletes any branch or file,
#   * touches keystore.properties, the signing keystore, dist/ or releases,
#   * publishes a release.
#
# Usage:
#   tools/sync-upstream.sh              # fetch + report only
#   tools/sync-upstream.sh --preview    # fetch + try a merge on a preview branch
#   tools/sync-upstream.sh --apply      # fetch + merge upstream/main into the current branch (fast-forward or merge commit; no push)
#
# After --apply (or doing the merge by hand), read docs/REBRANDING.md §7 for the
# branding conflict hot-spots and run:
#   ./gradlew testDevDebugUnitTest :shared:jvmTest :sharedUi:jvmTest :tv:testDevDebugUnitTest
#   ./gradlew :app:assembleDevDebug

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
MODE="${1:-report}"
UPSTREAM_REMOTE="${UPSTREAM_REMOTE:-upstream}"
UPSTREAM_BRANCH="${UPSTREAM_BRANCH:-main}"

if ! git remote get-url "$UPSTREAM_REMOTE" >/dev/null 2>&1; then
  echo "No '$UPSTREAM_REMOTE' remote. Add it first:"
  echo "  git remote add upstream https://github.com/TeamBitChord/BitChord.git"
  exit 1
fi

echo "== Fetching $UPSTREAM_REMOTE ($(git remote get-url "$UPSTREAM_REMOTE"))"
git fetch --prune "$UPSTREAM_REMOTE"

TARGET="$UPSTREAM_REMOTE/$UPSTREAM_BRANCH"
if ! git rev-parse --verify --quiet "$TARGET" >/dev/null; then
  echo "Remote branch $TARGET does not exist." >&2
  exit 1
fi

CURRENT=$(git rev-parse --abbrev-ref HEAD)
AHEAD=$(git rev-list --count "$TARGET..HEAD")
BEHIND=$(git rev-list --count "HEAD..$TARGET")

echo
echo "Current branch : $CURRENT"
echo "Upstream tip   : $(git rev-parse --short "$TARGET")  $(git log -1 --format=%s "$TARGET")"
echo "Vani-only      : $AHEAD commit(s) not upstream"
echo "New upstream   : $BEHIND commit(s) not in HEAD"
echo

if [ "$BEHIND" -eq 0 ]; then
  echo "Nothing new upstream."
  exit 0
fi

echo "== New upstream commits (oldest first)"
git --no-pager log --oneline --reverse "HEAD..$TARGET" | sed 's/^/  /'
echo
echo "== Files touched upstream"
git --no-pager diff --stat "HEAD...$TARGET" | tail -25
echo
echo "== Files both sides changed (likely conflicts)"
COMMON=$(comm -12 \
  <(git diff --name-only "$(git merge-base HEAD "$TARGET")" HEAD | sort) \
  <(git diff --name-only "$(git merge-base HEAD "$TARGET")" "$TARGET" | sort))
if [ -n "$COMMON" ]; then
  echo "$COMMON" | sed 's/^/  /'
else
  echo "  (none)"
fi
echo

case "$MODE" in
  report|--report)
    echo "Report only. To try a merge safely:"
    echo "  tools/sync-upstream.sh --preview"
    echo "To merge into the current branch (nothing is pushed):"
    echo "  tools/sync-upstream.sh --apply"
    ;;
  --preview)
    STAMP=$(date +%Y%m%d-%H%M%S)
    BRANCH="upstream-preview/$STAMP"
    echo "== Creating preview branch $BRANCH (current branch is untouched)"
    git switch -c "$BRANCH"
    if git merge --no-commit --no-ff "$TARGET"; then
      echo
      echo "Clean merge. Review the staged result with 'git diff --cached', then:"
      echo "  git commit -m 'merge upstream'      # if you want to keep it"
      echo "  git switch $CURRENT                 # to leave it behind"
    else
      echo
      echo "Merge stopped with conflicts (expected in branding files — see docs/REBRANDING.md §7)."
      echo "Resolve, commit, run the tests, or abort with:  git merge --abort"
      echo "Your original branch '$CURRENT' was not modified."
    fi
    ;;
  --apply)
    echo "== Merging $TARGET into $CURRENT (nothing is pushed)"
    git merge --no-edit "$TARGET" || {
      echo
      echo "Merge stopped with conflicts. Resolve them (docs/REBRANDING.md §7 lists the"
      echo "branding hot-spots), then 'git commit'. Or abandon with 'git merge --abort'."
      exit 1
    }
    echo
    echo "Merged. Now run:"
    echo "  ./gradlew testDevDebugUnitTest :shared:jvmTest :sharedUi:jvmTest :tv:testDevDebugUnitTest"
    echo "  ./gradlew :app:assembleDevDebug"
    ;;
  *)
    echo "Unknown option: $MODE" >&2
    echo "Use: --report (default), --preview, --apply" >&2
    exit 2
    ;;
esac
