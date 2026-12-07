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
fork_branch=refs/heads/fork-node/fum-laptop/codex/platform/riscv64
git init -q "$repo"
git init -q --bare "$fork"
git -C "$repo" -c user.name=FUM -c user.email=fixture@example.invalid commit --quiet --allow-empty -m base
base=$(git -C "$repo" rev-parse HEAD)
initial_ref=$(git -C "$repo" symbolic-ref HEAD)
git -C "$repo" remote add origin https://github.com/fum-lab/fum.git
git -C "$repo" config protocol.https.allow never

"$tool" локально "$repo" riscv64 "$base" | jq -e --arg base "$base" '
    ."ветка" == "fum-lab/fum/codex/riscv64" and ."названиеЧата" == "fum-lab/fum/codex/riscv64" and ."ссылка" == "refs/heads/fum-lab/fum/codex/riscv64" and ."коммит" == $base
' >/dev/null
"$tool" локально "$repo" riscv64 "$base" >/dev/null
git -C "$repo" -c user.name=FUM -c user.email=fixture@example.invalid commit --quiet --allow-empty -m next
next=$(git -C "$repo" rev-parse HEAD)
if "$tool" локально "$repo" riscv64 "$next" >/dev/null; then exit 1; fi
[[ "$(git -C "$repo" rev-parse "$branch")" == "$base" ]]
[[ "$(git -C "$repo" symbolic-ref HEAD)" == "$initial_ref" ]]

# Ветка карточки сохраняет собственную вершину после движения основной ветки.
"$tool" карточка "$repo" "$branch" "$next" | jq -e --arg base "$base" --arg branch "$branch" '
    ."маршрут" == "карточка" and ."коммит" == $base and ."ссылка" == $branch
' >/dev/null
new_card=refs/heads/fum-lab/fum/codex/new-card
"$tool" карточка "$repo" "$new_card" "$next" | jq -e --arg next "$next" '."коммит" == $next' >/dev/null
[[ "$(git -C "$repo" rev-parse "$new_card")" == "$next" ]]
remote_card=refs/heads/fum-lab/fum/codex/remote-card
git -C "$repo" update-ref refs/remotes/origin/fum-lab/fum/codex/remote-card "$base"
"$tool" карточка "$repo" "$remote_card" "$next" | jq -e --arg base "$base" '."коммит" == $base' >/dev/null
if "$tool" карточка "$repo" refs/heads/another/fum/codex/riscv64 "$base" >/dev/null; then exit 1; fi
git -C "$repo" worktree add -q "$scratch/занято" fum-lab/fum/codex/riscv64
if "$tool" карточка "$repo" "$branch" "$next" >/dev/null; then exit 1; fi
[[ "$(git -C "$scratch/занято" rev-parse HEAD)" == "$base" ]]

# Полный путь от журнала до рабочего дерева и обратно.
dispatcher="$(dirname "$tool")/fum-dispetcher-processov"
swift build --package-path "$root" --product fum-dispetcher-processov --jobs 3 >&2
journal="$scratch/журнал"
mkdir "$journal"
printf '%s\n' '{"схема":1,"политика":"очередь","поколение":0,"стекПрерываний":[],"процессы":[]}' > "$journal/начало.json"
: > "$journal/переходы.jsonl"
schedule() { "$dispatcher" --история "$journal" "$@"; }
generation() { schedule показать | jq -er '."поколение"'; }
for card in one two three; do
    dependencies='[]'
    [[ $card != three ]] || dependencies='["one"]'
    jq -nc --arg card "$card" --argjson deps "$dependencies" '
        {"блок":{"схема":1,"номерПроцесса":$card,"ревизия":1,"вид":"задача",
          "цель":"Проверить поставку","критерийПриёмки":"Результат воспроизводим",
          "команды":[{"исполнитель":"агент","инструкция":"Выполнить проверку"}]},
          "зависимости":$deps}
    ' | schedule "$(generation)" создать >/dev/null
done
printf '%s\n' '{"префиксВеток":"refs/heads/fum-lab/fum/codex/","исполнители":["first","second","relief"]}' |
    schedule "$(generation)" распределить > "$scratch/назначения.json"
jq -e '."процессы"[2]."состояние" == "ожидает"' "$scratch/назначения.json" >/dev/null
for index in 0 1; do
    ref=$(jq -er --argjson i "$index" '."процессы"[$i]."назначение"."исполнитель"."ветка"' "$scratch/назначения.json")
    worker=$(jq -er --argjson i "$index" '."процессы"[$i]."назначение"."исполнитель"."имя"' "$scratch/назначения.json")
    pid=$(jq -er --argjson i "$index" '."процессы"[$i]."блок"."номерПроцесса"' "$scratch/назначения.json")
    tree="$scratch/$worker"
    prepared=$("$tool" карточка "$repo" "$ref" "$next" | jq -er '."ветка"')
    git -C "$repo" worktree add -q "$tree" "$prepared"
    (cd "$tree" && schedule работа "$worker") |
        jq -e --arg pid "$pid" '."карточка"."номер" == $pid and ."карточка"."этап" == "готоваКоманда"' >/dev/null
done
if (cd "$scratch/second" && schedule работа first) >/dev/null; then exit 1; fi
assignment=$(jq -er '."процессы"[0]."назначение"."поколение"' "$scratch/назначения.json")
run=00000000-0000-4000-8000-000000000001
schedule "$(generation)" начать-назначенную-команду one "$assignment" first "$run" >/dev/null
(cd "$scratch/first" && schedule работа first) |
    jq -e --arg run "$run" '."карточка"."этап" == "проверитьИсход" and ."карточка"."запуск" == $run' >/dev/null
if schedule "$(generation)" передать-назначение one "$assignment" relief >/dev/null; then exit 1; fi
printf '%s\n' 'Проверка завершена' |
    schedule "$(generation)" завершить-назначенную-команду one "$assignment" first "$run" >/dev/null
schedule "$(generation)" передать-назначение one "$assignment" relief >/dev/null
(cd "$scratch/first" && schedule работа relief) |
    jq -e '."карточка"."номер" == "one" and ."карточка"."этап" == "готоваКСдаче"' >/dev/null
(cd "$scratch/first" && schedule работа first) | jq -e 'has("карточка") | not' >/dev/null
version=$(schedule показать | jq -er '."процессы"[0]."назначение"."поколение"')
printf '%s\n' 'Передан результат проверки' |
    schedule "$(generation)" сдать-назначение one "$version" relief >/dev/null
schedule показать | jq -e '."процессы"[2]."состояние" == "ожидает"' >/dev/null
printf '%s\n' '# Проверить результат карточки' > "$repo/приёмка.md"
git -C "$repo" add -- приёмка.md
git -C "$repo" -c user.name=FUM -c user.email=fixture@example.invalid commit --quiet -m accept
printf '%s\n' 'встроено диспетчер' 'Проверен результат' |
    (cd "$repo" && schedule "$(generation)" завершить-процесс one приёмка.md 'Подтверждена проверка') |
    jq -e '."процессы"[0]."состояние" == "завершён" and
      ."процессы"[2]."назначение"."исполнитель"."ветка" == "refs/heads/fum-lab/fum/codex/three"' >/dev/null
printf '%s\n' 'Назначения, ветки, восстановление и приёмка подтверждены сквозным прогоном.'

mkdir "$scratch/bin"
cat > "$scratch/bin/gh" <<'GH'
#!/bin/sh
set -eu
case "$2" in
    view)
        test "$*" = "repo view fork-node/fum-laptop --json isFork,nameWithOwner,parent"
        test -f "$FUM_AGENT_FIXTURE_FORK" || exit 1
        cat "$FUM_AGENT_FIXTURE_FORK"
        ;;
    fork)
        test "$*" = "repo fork fum-lab/fum --org fork-node --fork-name fum-laptop --clone=false --remote=false"
        test ! -f "$FUM_AGENT_FIXTURE_FORK"
        printf '%s\n' '{"isFork":true,"nameWithOwner":"fork-node/fum-laptop","parent":{"nameWithOwner":"fum-lab/fum"}}' > "$FUM_AGENT_FIXTURE_FORK"
        ;;
    *) exit 2 ;;
esac
GH
chmod +x "$scratch/bin/gh"
export FUM_AGENT_FIXTURE_FORK="$scratch/fork.json"
export PATH="$scratch/bin:$PATH"
git -C "$repo" config "url.file://$fork.insteadOf" https://github.com/fork-node/fum-laptop.git
"$tool" другой-узел "$repo" platform/riscv64 "$base" fork-node fum-laptop | jq -e --arg base "$base" '
    ."репозиторий" == "https://github.com/fork-node/fum-laptop.git" and
    ."ветка" == "fork-node/fum-laptop/codex/platform/riscv64" and ."названиеЧата" == ."ветка" and
    ."ссылка" == "refs/heads/fork-node/fum-laptop/codex/platform/riscv64" and ."коммит" == $base
' >/dev/null
"$tool" другой-узел "$repo" platform/riscv64 "$base" fork-node fum-laptop >/dev/null
if "$tool" другой-узел "$repo" platform/riscv64 "$next" fork-node fum-laptop >/dev/null; then exit 1; fi
printf '%s\n' '{"isFork":true,"nameWithOwner":"fork-node/fum-laptop","parent":{"nameWithOwner":"other/fum"}}' > "$FUM_AGENT_FIXTURE_FORK"
if "$tool" другой-узел "$repo" platform/riscv64 "$base" fork-node fum-laptop >/dev/null; then exit 1; fi
[[ "$(git -C "$fork" rev-parse "$fork_branch")" == "$base" ]]
[[ "$(git -C "$repo" remote get-url origin)" == https://github.com/fum-lab/fum.git ]]
[[ -z $(git -C "$fork" for-each-ref --format='%(refname)' "$branch") ]]
git -C "$repo" remote set-url origin https://github.com/local-node/fum-renamed.git
"$tool" локально "$repo" core/parse "$base" | jq -e --arg base "$base" '
    ."ветка" == "local-node/fum-renamed/codex/core/parse" and ."названиеЧата" == ."ветка" and
    ."ссылка" == "refs/heads/local-node/fum-renamed/codex/core/parse" and ."коммит" == $base
' >/dev/null
if "$tool" локально "$repo" 'core/../parse' "$base" >/dev/null; then exit 1; fi
[[ -z $(git -C "$repo" status --porcelain) ]]
printf 'Маршруты ветки и форка подтверждены на локальных фикстурах.\n'
