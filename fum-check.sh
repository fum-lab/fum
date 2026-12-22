#!/bin/bash
set -euo pipefail
stage=source
report_exit() {
  local rc=$?
  if (( rc != 0 )); then
    printf "FUM FAIL stage=%s exit=%d\n" "$stage" "$rc" >&2
  fi
  echo "FUM-REPORT.md — report deployment first, then link a draft PR for changes" >&2
  return "$rc"
}
trap report_exit EXIT
umask 077
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
root=$(git -C "$PWD" rev-parse --show-toplevel)
stage=untracked
count=$(git -C "$root" ls-files --others --exclude-standard -z | tr -cd '\000' | wc -c)
if (( count )); then
  printf 'FUM: в рабочем дереве %d неотслеживаемых файлов. Проверьте git status перед сборкой.\n' "$count" >&2
  exit 1
fi
stage=source
oid=$(git -C "$root" rev-parse --verify 'HEAD^{commit}')
unknown_route() {
  echo "FUM UNKNOWN ROUTE: check origin and active branch" >&2
  exit 3
}
branch=$(git -C "$root" symbolic-ref --quiet --short HEAD) || unknown_route
origin=$(git -C "$root" remote get-url --all origin) || unknown_route
github_repo() {
  local repo
  repo=$(printf '%s' "$1" | LC_ALL=C tr '[:upper:]' '[:lower:]')
  case "$repo" in
    https://github.com/*|ssh://git@github.com/*) repo=${repo#*github.com/} ;;
    git@github.com:*) repo=${repo#*:} ;;
    *) return 1 ;;
  esac
  repo=${repo%/}
  repo=${repo%.git}
  [[ $repo =~ ^[a-z0-9-]+/[a-z0-9_.-]+$ ]] || return 1
  printf '%s' "$repo"
}
repo=$(github_repo "$origin") || unknown_route
name=$(printf '%s' "$branch" | LC_ALL=C tr '[:upper:]' '[:lower:]')
if [[ $repo == fum-lab/fum && ($branch == fum-lab/fum || $branch == fum-lab/fum/master) ]]; then
  route=source
elif [[ $repo != fum-lab/fum && ($branch == fum-lab/fum || $branch == fum-lab/fum/master || $name == "$repo" || $name == "$repo/master" || $branch == main || $branch == master) ]]; then
  route=executor
else
  unknown_route
fi
if (( $# == 1 )) && [[ $1 == --route ]]; then trap - EXIT; echo "$route"; exit 0; fi
if (( $# == 1 )) && [[ $1 == --check-fork || $1 == --plan-fork ]]; then
  trap - EXIT
  incomplete() {
    echo "FUM FORK INCOMPLETE: $1" >&2
    exit 4
  }
  [[ $route == executor ]] || incomplete "expected a fork"
  check_identity() {
    local push
    [[ $(git -C "$root" symbolic-ref -q HEAD) == "refs/heads/$branch" ]] || incomplete "branch changed"
    [[ $(git -C "$root" rev-parse --verify HEAD) == "$oid" ]] || incomplete "commit changed"
    [[ $(git -C "$root" remote get-url --all origin) == "$origin" ]] || incomplete "origin changed"
    push=$(git -C "$root" remote get-url --push --all origin) || incomplete "missing push URL"
    [[ $(github_repo "$push") == "$repo" ]] || incomplete "push destination differs or is ambiguous"
  }
  if [[ $1 == --plan-fork ]]; then
    check_identity
    git -C "$root" check-ref-format "refs/heads/$repo" || incomplete "invalid target"
    refs=$(git -C "$root" ls-remote --symref origin HEAD 'refs/heads/*') || incomplete "remote unavailable"
    check_identity
    default= head= current= select= blocked=0
    while IFS=$'\t' read -r value ref; do
      if [[ $ref == HEAD && $value == "ref: refs/heads/"* ]]; then default=${value#ref: refs/heads/}; fi
      if [[ $ref == HEAD && $value != "ref: "* ]]; then head=$value; fi
    done <<< "$refs"
    [[ -n $default && -n $head ]] || incomplete "missing default branch"
    printf 'FUM FORK origin=%s default=%s target=%s local=%s\n' "$repo" "$default" "$repo" "$oid"
    while IFS=$'\t' read -r value ref; do
      [[ $ref == refs/heads/* ]] || continue
      key=${ref#refs/heads/}
      if [[ $key == "$default" ]]; then current=$value; continue; fi
      case "$key" in
        "$repo"|"$repo/master") select=$key ;;
        "$repo"/*|"${repo%/*}") printf 'BLOCKER %s %s\n' "$key" "$value"; blocked=1 ;;
      esac
    done <<< "$refs"
    [[ $current == "$head" ]] || incomplete "inconsistent default branch"
    if [[ -n $select ]]; then echo "SELECT $select"; exit 4; fi
    if (( blocked )); then exit 4; fi
    if [[ $head != "$oid" ]]; then echo "DIVERGED remote=$head"; exit 4; fi
    case "$default" in
      "$repo")
        if [[ $branch != "$repo" ]]; then
          fetch=$(git -C "$root" config --get-all remote.origin.fetch) || incomplete "missing fetch configuration"
          if [[ $fetch == "+refs/heads/*:refs/remotes/origin/*" ]]; then
            echo "LOCAL_RENAME $branch -> $repo"
          else
            echo "FETCH_REVIEW $branch -> $repo"
          fi
          exit 4
        fi
        echo "READY $repo" ;;
      main|master|fum-lab/fum|fum-lab/fum/master|"$repo/master") echo "RENAME $default -> $repo" ;;
      *) incomplete "unexpected default branch" ;;
    esac
    exit 0
  fi
  [[ $branch == "$repo" ]] || incomplete "expected $repo"
  check_local() {
    local upstream
    check_identity
    upstream=$(git -C "$root" rev-parse --symbolic-full-name '@{upstream}' 2>/dev/null) || incomplete "missing upstream"
    [[ $upstream == "refs/remotes/origin/$branch" ]] || incomplete "expected origin/$branch"
    [[ $(git -C "$root" rev-parse --verify "$upstream") == "$oid" ]] || incomplete "tracking commit differs"
  }
  check_local
  remote=$(git -C "$root" ls-remote --symref origin HEAD) || incomplete "remote unavailable"
  expected=$(printf 'ref: refs/heads/%s\tHEAD\n%s\tHEAD' "$branch" "$oid")
  [[ $remote == "$expected" ]] || incomplete "origin HEAD differs from $branch at $oid"
  check_local
  echo "FUM FORK PASS $branch $oid"
  exit 0
fi
if (( $# > 1 )) || { (( $# == 1 )) && [[ "$1" != "$oid" ]]; }; then
  echo 'FUM SOURCE MISMATCH' >&2
  exit 2
fi
echo "FUM route=$route source=$oid platform=$(uname -s)"
stage=git-version
git --version
stage=swift-version
swiftc --version
stage=extract
dir=Инструменты/fum-dispetcher-processov
tmp=$(mktemp -d)
cd -P "$tmp"
echo "FUM scratch=$PWD"
n=0
for name in блок-управления-процессом назначение история планировщик покрытие-требований процедура решения-диалога шаг-FUMA; do
  n=$((n+1))
  git -C "$root" show "$oid:$dir/Sources/ПланировщикПроцессов/$name.swift" > "core$n.swift"
done
git -C "$root" show "$oid:$dir/приёмка-переноса.swift" > probe.swift
stage=dependencies
flags=(-swift-version 6)
if [[ $(uname -s) == Darwin ]]; then
  git -C "$root" show "$oid:$dir/Sources/ПланировщикПроцессов/хранилище-снимка.swift" > core-storage.swift
else
  flags+=(-D FUM_TRANSFER)
fi
if [[ $(uname -s) != Darwin || ${FUM_EXTERNAL_SHA256:-0} == 1 ]]; then
  FUM_SHA256SUM=$(type -P sha256sum) || { echo "sha256sum required" >&2; exit 2; }
  if command -v cygpath >/dev/null; then FUM_SHA256SUM=$(cygpath -aw "$FUM_SHA256SUM"); fi
  export FUM_SHA256SUM
  flags+=(-D FUM_EXTERNAL_SHA256)
fi
compile_probe() {
  swiftc "$@" -strict-concurrency=complete -warnings-as-errors -package-name FUM -parse-as-library ./*.swift
}
stage=compile
compile_probe "${flags[@]}" -o probe.exe
if [[ $(uname -s) == Darwin && ${FUM_EXTERNAL_SHA256:-0} == 1 ]]; then
  compile_probe -swift-version 6 -o native.exe
fi
stage=start
export GIT_CONFIG_GLOBAL="$PWD/empty.config" GIT_CONFIG_NOSYSTEM=1
: > "$GIT_CONFIG_GLOBAL"
git -C "$PWD" init -q --object-format=sha1 example
save() {
  git -C "$PWD" add -- .gitattributes state.json answer.md calls.jsonl
  git -C "$PWD" -c user.name=Example -c user.email=example@example.invalid -c commit.gpgsign=false commit -qm "$1"
}
cd example
# Сохраняем байты входов повтора даже при автоматической замене LF в клоне.
printf "%s\n" "/.gitattributes text eol=lf" "/state.json -text" "/answer.md -text" "/calls.jsonl -text" > .gitattributes
original=$(../probe.exe start | tr -d '\r')
test "${#original}" = 36
cat > answer.md <<'END'
# Ответ
Проверяем перенос.
## Решения по обращениям
1 demo@1 Проверить перенос.
## Граф задач
Пунктов 1
- [ ] demo@1 Продолжить.
END
save start
cd ..
stage=restore
git -C "$PWD" clone -q -c core.autocrlf=true --no-local example restored
cd restored
for file in state.json answer.md calls.jsonl; do cmp "../example/$file" "$file"; done
commit=$(git -C "$PWD" rev-parse HEAD)
answer=$(git -C "$PWD" rev-parse HEAD:answer.md)
wrong=00000000-0000-4000-8000-000000000001
if ../probe.exe resume "$commit" "$answer" "$wrong" > ../refusal; then exit 1; else code=$?; fi
test "$code" = 1
test "$(tr -d '\r' < ../refusal)" = "FUM UUID MISMATCH"
git -C "$PWD" diff --exit-code HEAD -- state.json answer.md calls.jsonl
../probe.exe resume "$commit" "$answer" "$original" > ../resumed || { cat ../resumed >&2; exit 1; }
key=$(cat ../resumed | tr -d '\r')
test "$key" = "$original"
test "${#key}" = 36
save resume
cd ..
stage=replay
git -C "$PWD" clone -q --no-local restored verified
cd verified
parent=$(git -C "$PWD" rev-parse HEAD^)
blob=$(git -C "$PWD" rev-parse HEAD^:answer.md)
test "$parent" = "$commit"
test "$blob" = "$answer"
test "$(git -C "$PWD" rev-parse HEAD:answer.md)" = "$blob"
git -C "$PWD" show HEAD^:calls.jsonl > ../prefix
test "$(wc -l < ../prefix)" -eq 7
test "$(wc -l < calls.jsonl)" -eq 9
head -n 7 calls.jsonl | cmp - ../prefix
# Проверяем старую историю с новым снимком в отдельном каталоге.
mkdir ../stale
cp state.json answer.md ../stale/
reject_replay() {
  cp "$1" ../stale/calls.jsonl
  (
    cd ../stale
    code=0
    ../probe.exe verify "$original" "$parent" "$blob" > ../refusal || code=$?
    test "$code" = 1
    test "$(tr -d '\r' < ../refusal)" = "FUM REPLAY MISMATCH"
    cmp calls.jsonl "$1"
    cmp state.json ../verified/state.json
  )
}
reject_replay ../prefix
sed 's/Возврат подтверждён/Другой результат/g' calls.jsonl > ../changed
test "$(wc -l < ../changed)" -eq 9
reject_replay ../changed
sed '1s/^{/{"extra":1,/' calls.jsonl > ../extra
reject_replay ../extra
reject_answer() {
  local code=0
  ../probe.exe verify "$original" "$1" "$2" > ../refusal || code=$?
  test "$code" = 1
  test "$(tr -d '\r' < ../refusal)" = "FUM ANSWER MISMATCH"
  git -C "$PWD" diff --exit-code HEAD -- state.json answer.md calls.jsonl
}
reject_answer "$(git -C "$PWD" rev-parse HEAD)" "$blob"
reject_answer "$parent" "$(git -C "$PWD" rev-parse HEAD^:state.json)"
../probe.exe verify "$original" "$parent" "$blob"
if [[ -x ../native.exe ]]; then
  ../native.exe verify "$original" "$parent" "$blob"
  echo "FUM CROSSCHECK sha256sum=CryptoKit"
fi
test -z "$(git -C "$PWD" status --porcelain)"
if [[ $(uname -s) == Darwin ]]; then
  stage=disk
  mkdir ../disk
  cp calls.jsonl ../disk/переходы.jsonl
  (
    cd -P ../disk
    test -f ../core-storage.swift || { echo FUM_DISK_UNAVAILABLE; exit 1; }
    ../probe.exe disk-start "$PWD"
    ../probe.exe disk-write "$PWD" first > first.log &
    first=$!
    ../probe.exe disk-write "$PWD" second > second.log &
    second=$!
    a=0; b=0
    wait "$first" || a=$?
    wait "$second" || b=$?
    case "$a:$b" in
      0:3) winner=first; loser=second ;;
      3:0) winner=second; loser=first ;;
      *) exit 1 ;;
    esac
    grep -Exq 'BUSY|STALE' "$loser.log"
    test "$(wc -l < переходы.jsonl)" -eq 10
    head -n 9 переходы.jsonl | cmp - ../verified/calls.jsonl
    cp переходы.jsonl before
    code=0
    ../probe.exe disk-write "$PWD" "$loser" > retry.log || code=$?
    test "$code" = 3
    grep -Fxq STALE retry.log
    ../probe.exe disk-read "$PWD" "$winner"
    cmp before переходы.jsonl
    echo "FUM DISK PASS writers=2 committed=1 generation=10 stale=rejected"
  )
fi
stage=readback
if [[ $route == executor ]]; then
  test "$(git -C "$root" rev-parse HEAD)" = "$oid"
  test "$(git -C "$root" symbolic-ref --short HEAD)" = "$branch"
  test "$(git -C "$root" remote get-url --all origin)" = "$origin"
  echo "FUM EXECUTOR unchanged=verified"
fi
echo "FUM CORE PASS source=$oid clones=2 generation=9 duplicate=rejected uuid=matched answer=matched replay=9 chain=verified"
