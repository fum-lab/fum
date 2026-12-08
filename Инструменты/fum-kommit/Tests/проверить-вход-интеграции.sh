#!/bin/bash
set -euo pipefail

tool=$(cd "$(dirname "$0")/.." && pwd -P)/проверить-интеграцию.sh
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
repo="$scratch/root"
git init -q "$repo"
(
    cd "$repo"
    printf 'committed\n' > input
    cat > verify.sh <<'CHECK'
set -eu
test "$(cat input)" = committed
test ! -e untracked
test ! -e ignored
test ! -e .git
test -z "${FUM_INTEGRATION_TEST_OVERRIDE:-}"
CHECK
    printf '/ignored\n' > .gitignore
    git add -- input verify.sh .gitignore
    git -c user.name=FUM -c user.email=fixture@example.invalid commit -qm fixture
    commit=$(git rev-parse HEAD)
    printf 'changed\n' > input
    touch untracked ignored
    FUM_INTEGRATION_TEST_OVERRIDE=unexpected /bin/bash "$tool" "$commit" verify.sh
    test "$(cat input)" = changed
    test -f untracked
    test -f ignored
    if /bin/bash "$tool" "$commit" ../verify.sh; then exit 1; fi
    git worktree add -q --detach "$scratch/linked" "$commit"
    if (cd "$scratch/linked" && /bin/bash "$tool" "$commit" verify.sh); then exit 1; fi
)
printf 'Интеграционная проверка использовала только отслеживаемый снимок\n'
