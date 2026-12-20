#!/bin/bash
set -euo pipefail
script=$PWD/fum-check.sh
root=$PWD
tmp=$(mktemp -d)
cd -P "$tmp"
git -C "$PWD" init -q -b fum-lab/fum/master
# Git с autocrlf=true должен сохранить исполнимый Bash-сценарий в клоне.
cp "$script" .
if test -f "$root/.gitattributes"; then cp "$root/.gitattributes" .; fi
git -C "$PWD" add -- fum-check.sh
if test -f .gitattributes; then git -C "$PWD" add -- .gitattributes; fi
git -C "$PWD" -c user.name=Example -c user.email=example@example.invalid -c commit.gpgsign=false commit -qm script
git -C "$PWD" clone -q --no-local --no-checkout . recipient
(
  cd recipient
  git -C "$PWD" config core.autocrlf true
  git -C "$PWD" sparse-checkout set --no-cone '/.gitattributes' '/fum-check.sh'
  git -C "$PWD" checkout -q
  git -C "$PWD" remote set-url origin https://github.com/fum-lab/fum.git
  test "$(bash fum-check.sh --route)" = source
  cmp "$script" fum-check.sh
)
route() {
  local result
  result=$(bash "$script" --route)
  test "$result" = "$1"
}
reject() {
  local code=0
  bash "$script" --route >/dev/null 2>&1 || code=$?
  test "$code" = 3
}
reject
git -C "$PWD" remote add origin https://github.com/fum-lab/fum.git
route source
# Диагностика отказа сохраняет исходный код и не печатает пути.
swiftc() { return 73; }
export -f swiftc
code=0
bash "$script" >result 2>diagnostics || code=$?
test "$code" = 73
grep -Fxq "FUM FAIL stage=swift-version exit=73" diagnostics
unset -f swiftc
# Запрос маршрута не должен молча отбрасывать предъявленный SHA.
for args in "--route BAD_SHA" "BAD_SHA --route" "BAD_SHA"; do
  code=0
  bash "$script" $args >result 2>diagnostics || code=$?
  test "$code" = 2
  test ! -s result
  grep -q "FUM SOURCE MISMATCH" diagnostics
  grep -Fxq "FUM FAIL stage=source exit=2" diagnostics
done
git -C "$PWD" branch -m transition
git -C "$PWD" branch -m fum-lab/fum
route source
git -C "$PWD" remote set-url origin git@github.com:example/FUM.git
route executor
git -C "$PWD" branch -m transition
git -C "$PWD" branch -m fum-lab/fum/master
route executor
git -C "$PWD" branch -m example/fum/master
code=0
bash "$script" --check-fork >result 2>diagnostics || code=$?
test "$code" = 4
grep -Fxq "FUM FORK INCOMPLETE: expected example/fum" diagnostics
route executor
git -C "$PWD" branch -m transition
git -C "$PWD" branch -m example/fum
# Сверяем настоящий upstream с изолированным ответом сервера.
git -C "$PWD" update-ref refs/remotes/origin/example/fum HEAD
export sample_oid=$(git -C "$PWD" rev-parse HEAD)
export sample_branch=example/fum
git() {
  if [[ $3 == ls-remote ]]; then
    if [[ $* == *"refs/heads/*"* ]]; then
      printf "ref: refs/heads/%s\tHEAD\n%s\tHEAD\n%s\trefs/heads/%s\n" "$sample_branch" "$sample_oid" "$sample_oid" "$sample_branch"
      if [[ -n ${extra_ref:-} ]]; then printf "%s\trefs/heads/%s\n" "$sample_oid" "$extra_ref"; fi
      return 0
    fi
    if [[ ${move_head:-no} == yes ]]; then
      command git -C "$PWD" checkout -q --detach
    fi
    printf 'ref: refs/heads/%s\tHEAD\n%s\tHEAD\n' "$sample_branch" "$sample_oid"
  else
    command git "$@"
  fi
}
export -f git
plan_fork() {
  local code=0
  bash "$script" --plan-fork >result 2>diagnostics || code=$?
  test "$code" = "$1"
  grep -Fq "$2" result
}
# Сервер уже переименован, а клон ещё привязан к унаследованной ветке.
git -C "$PWD" branch -m fum-lab/fum
plan_fork 4 "LOCAL_RENAME fum-lab/fum -> example/fum"
git -C "$PWD" config remote.origin.fetch "+refs/heads/fum-lab/fum:refs/remotes/origin/fum-lab/fum"
plan_fork 4 "FETCH_REVIEW fum-lab/fum -> example/fum"
sample_oid=0000000000000000000000000000000000000000 plan_fork 4 "DIVERGED"
test "$(git -C "$PWD" symbolic-ref --short HEAD)" = fum-lab/fum
test "$(git -C "$PWD" config remote.origin.fetch)" = "+refs/heads/fum-lab/fum:refs/remotes/origin/fum-lab/fum"
git -C "$PWD" config remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"
git -C "$PWD" branch -m example/fum
plan_fork 0 "READY example/fum"
sample_branch=fum-lab/fum/master plan_fork 0 "RENAME fum-lab/fum/master -> example/fum"
sample_branch=example/fum/master plan_fork 0 "RENAME example/fum/master -> example/fum"
sample_branch=main extra_ref=example/fum/master plan_fork 4 "SELECT example/fum/master"
sample_branch=main extra_ref=example/fum/codex/work plan_fork 4 "BLOCKER example/fum/codex/work"
sample_branch=main extra_ref=example/fum plan_fork 4 "SELECT example/fum"
sample_oid=0000000000000000000000000000000000000000 plan_fork 4 "DIVERGED"
check_fork() {
  local code=0
  bash "$script" --check-fork >result 2>diagnostics || code=$?
  test "$code" = "$1"
}
check_fork 4
git -C "$PWD" branch -u origin/example/fum >/dev/null
sample_branch=fum-lab/fum/master check_fork 4
sample_oid=0000000000000000000000000000000000000000 check_fork 4
check_fork 0
git -C "$PWD" remote set-url --push origin https://github.com/other/fum.git
check_fork 4
git -C "$PWD" remote set-url --push origin https://github.com/example/fum.git
check_fork 0
git -C "$PWD" remote set-url --add --push origin https://github.com/other/fum.git
check_fork 4
git -C "$PWD" config --unset-all remote.origin.pushurl
move_head=yes check_fork 4
grep -Fxq "FUM FORK INCOMPLETE: branch changed" diagnostics
git -C "$PWD" checkout -q example/fum
unset -f git
route executor
git -C "$PWD" remote set-url origin https://github.com/other/fum.git
reject
git -C "$PWD" remote set-url origin https://github.com/example/other.git
reject
git -C "$PWD" checkout -q --detach
reject
echo 'FUM ROUTES PASS'
