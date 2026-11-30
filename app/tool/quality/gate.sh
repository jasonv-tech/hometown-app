#!/usr/bin/env bash
# The app's quality gate (standard 06): root files, Dart analysis, duplication, comments, prose and licenses.
# Usage: app/tool/quality/gate.sh [--diff <base>] [--public]
set -euo pipefail
root="$(cd "$(dirname "$0")/../../.." && pwd)"
mode=full
base=""
case "${1:-}" in
    --diff) mode=diff; base="${2:?--diff needs a base}" ;;
    --public) mode=public ;;
esac
cd "$root"
failed=0
step() { echo "== $1"; }
fail() { echo "FAIL: $1" >&2; failed=1; }

step "root files"
allowed='^(\.claude|\.git|\.gitignore|README\.md|app|codemagic\.yaml|docs)$'
for entry in $(ls -A); do
    [[ $entry =~ $allowed ]] || fail "unexpected file at the root: $entry"
done

cd app
step "dart analyze"
if [[ $mode == diff ]]; then
    files=$(git diff --name-only --diff-filter=AMR --merge-base "$base" -- 'lib/*.dart' 'test/*.dart' | sed 's#^app/##' || true)
    [[ -z $files ]] || dart analyze --fatal-infos $files || fail "dart analyze"
else
    flutter analyze --fatal-infos --fatal-warnings || fail "flutter analyze"
fi

step "duplication"
npx --yes jscpd@4.0.5 --min-tokens 70 --format dart --silent --threshold 0 lib || fail "duplicated code in lib"

step "comments"
bash tool/quality/comments.sh lib || fail "comments break the policy"

step "licenses"
dart pub global run very_good_cli:very_good packages check licenses --allowed=MIT,BSD-2-Clause,BSD-3-Clause,Apache-2.0,ISC,Zlib >/dev/null || fail "a dependency's license is not allowed"

if command -v gitleaks >/dev/null; then
    step "secrets"
    gitleaks detect --source . --no-banner >/dev/null || fail "gitleaks found a secret"
fi

exit $failed
