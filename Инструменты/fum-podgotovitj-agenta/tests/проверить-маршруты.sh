#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/../../.." && pwd -P)
tool=$(swift build --package-path "$root" --show-bin-path)/fum-podgotovitj-agenta
swift build --package-path "$root" --product fum-podgotovitj-agenta --jobs 3 >&2

scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
repo="$scratch/узел"
fork="$scratch/fork.git"
branch=refs/heads/fum-lab/fum/codex/riscv64
git init -q "$repo"
git init -q --bare "$fork"
git -C "$repo" -c user.name=FUM -c user.email=fixture@example.invalid commit --quiet --allow-empty -m base
base=$(git -C "$repo" rev-parse HEAD)
initial_ref=$(git -C "$repo" symbolic-ref HEAD)
git -C "$repo" remote add origin https://github.com/fum-lab/fum.git
git -C "$repo" config protocol.https.allow never

"$tool" локально "$repo" riscv64 "$base" | jq -e --arg base "$base" '
    ."ветка" == "fum-lab/fum/codex/riscv64" and ."названиеЧата" == "codex/riscv64" and ."коммит" == $base
' >/dev/null
"$tool" локально "$repo" riscv64 "$base" >/dev/null
git -C "$repo" -c user.name=FUM -c user.email=fixture@example.invalid commit --quiet --allow-empty -m next
next=$(git -C "$repo" rev-parse HEAD)
if "$tool" локально "$repo" riscv64 "$next" >/dev/null; then exit 1; fi
[[ "$(git -C "$repo" rev-parse "$branch")" == "$base" ]]
[[ "$(git -C "$repo" symbolic-ref HEAD)" == "$initial_ref" ]]

mkdir "$scratch/bin"
cat > "$scratch/bin/gh" <<'GH'
#!/bin/sh
set -eu
case "$2" in
    view)
        test "$*" = "repo view fork-node/fum --json isFork,nameWithOwner,parent"
        test -f "$FUM_AGENT_FIXTURE_FORK" || exit 1
        cat "$FUM_AGENT_FIXTURE_FORK"
        ;;
    fork)
        test "$*" = "repo fork fum-lab/fum --org fork-node --fork-name fum --clone=false --remote=false"
        test ! -f "$FUM_AGENT_FIXTURE_FORK"
        printf '%s\n' '{"isFork":true,"nameWithOwner":"fork-node/fum","parent":{"nameWithOwner":"fum-lab/fum"}}' > "$FUM_AGENT_FIXTURE_FORK"
        ;;
    *) exit 2 ;;
esac
GH
chmod +x "$scratch/bin/gh"
export FUM_AGENT_FIXTURE_FORK="$scratch/fork.json"
export PATH="$scratch/bin:$PATH"
git -C "$repo" config "url.file://$fork.insteadOf" https://github.com/fork-node/fum.git
"$tool" другой-узел "$repo" riscv64 "$base" fork-node fum | jq -e --arg base "$base" '
    ."репозиторий" == "https://github.com/fork-node/fum.git" and ."коммит" == $base
' >/dev/null
"$tool" другой-узел "$repo" riscv64 "$base" fork-node fum >/dev/null
if "$tool" другой-узел "$repo" riscv64 "$next" fork-node fum >/dev/null; then exit 1; fi
printf '%s\n' '{"isFork":true,"nameWithOwner":"fork-node/fum","parent":{"nameWithOwner":"other/fum"}}' > "$FUM_AGENT_FIXTURE_FORK"
if "$tool" другой-узел "$repo" riscv64 "$base" fork-node fum >/dev/null; then exit 1; fi
[[ "$(git -C "$fork" rev-parse "$branch")" == "$base" ]]
[[ "$(git -C "$repo" remote get-url origin)" == https://github.com/fum-lab/fum.git ]]
[[ -z $(git -C "$repo" status --porcelain) ]]
printf 'Маршруты ветки и форка подтверждены на локальных фикстурах.\n'
