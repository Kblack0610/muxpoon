#!/usr/bin/env bash
# The checks CI runs (.github/workflows/ci.yml) and .githooks/pre-push runs before a push, so the
# two cannot drift: shellcheck, then the bats suite. Outside CI a missing tool skips its step with
# a note; in CI ($CI set) it is a red.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
need() {
    command -v "$1" >/dev/null && return 0
    if [ -n "${CI:-}" ]; then echo "ci/check.sh: $1 is missing" >&2; exit 1; fi
    echo "ci/check.sh: skipped $2, no $1 here (CI runs it)" >&2
    return 1
}
rc=0
if need shellcheck shellcheck; then
    shellcheck muxpoon muxpoon.tmux test/stub/tmux ci/check.sh .githooks/pre-push || rc=1
fi
if need bats "the bats suite"; then bats test || rc=1; fi
exit "$rc"
