#!/bin/bash
set -euo pipefail
umask 077
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
root=$(git -C "$PWD" rev-parse --show-toplevel)
oid=$(git -C "$root" rev-parse --verify 'HEAD^{commit}')
echo "FUM source=$oid platform=$(uname -s)"
git --version
swiftc --version
dir=Инструменты/fum-dispetcher-processov
tmp=$(mktemp -d)
cd -P "$tmp"
echo "FUM scratch=$PWD"
n=0
for name in блок-управления-процессом назначение планировщик покрытие-требований процедура решения-диалога шаг-FUMA; do
  n=$((n+1))
  git -C "$root" show "$oid:$dir/Sources/ПланировщикПроцессов/$name.swift" > "core$n.swift"
done
git -C "$root" show "$oid:$dir/приёмка-переноса.swift" > probe.swift
swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -package-name FUM -parse-as-library ./*.swift -o probe.exe
export GIT_CONFIG_GLOBAL="$PWD/empty.config" GIT_CONFIG_NOSYSTEM=1
: > "$GIT_CONFIG_GLOBAL"
git -C "$PWD" init -q --object-format=sha1 example
save() {
  git -C "$PWD" add -- state.json answer.md
  git -C "$PWD" -c user.name=Example -c user.email=example@example.invalid -c commit.gpgsign=false commit -qm "$1"
}
cd example
../probe.exe start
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
git -C "$PWD" clone -q --no-local example restored
cd restored
key=$(../probe.exe resume "$(git -C "$PWD" rev-parse HEAD)" "$(git -C "$PWD" rev-parse HEAD:answer.md)" | tr -d '\r')
test "${#key}" = 36
save resume
cd ..
git -C "$PWD" clone -q --no-local restored verified
cd verified
../probe.exe verify "$key"
test -z "$(git -C "$PWD" status --porcelain)"
echo "FUM CORE PASS source=$oid clones=2 generation=9 duplicate=rejected"
