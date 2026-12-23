#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../../.." && pwd -P)
kernel_dir=$here

llvm=/opt/homebrew/opt/llvm/bin
link=("$llvm/ld.lld")
if [[ ! -x ${link[0]} ]]; then link=("${ANDROID_HOME:-$HOME/Library/Android/sdk}/build-tools/36.0.0/lld" -flavor gnu); fi
profile=()
source "$here/граф-vz.sh.inc"
d=$(mktemp -d "$root/.build/simulation.XXXXXXXX")
trap 'rm -rf -- "$d"' EXIT
cd "$d"
vz="$d/vz"
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$here/../VZ/Машина.swift" -o "$vz"
codesign --force --sign - --entitlements "$here/../vz.plist" "$vz"

# Обе версии получают бит последнего ответа. Кандидат меняет правило реакции.
jq '."идентификатор"="реакция" | ."шаги"[0]."аргументы"."граф" |= (
  ."переменные"=[{"имя":"ответ","значение":["побитовое-и",["переменная","вход"],1]},
    {"имя":"выбор","значение":["переменная","ответ"]}] |
  ."результат"=["массив",["переменная","выбор"]])' \
  "$root/fuma/packages/внимание/обновить-окно.fuma" > live.fuma
jq -e -L "$root/fuma" 'include "вызовы";
  binding_edit(["выбор",["вычесть",1,["переменная","ответ"]]];true)' live.fuma > trial.fuma

compile_rule() {
    local name=$1
    printf '[{"вход":%s,"ожидание":[%s]}]\n' "${3:-1}" "$2" > cases.json
    printf '#define FUMA_GRAPH_CELL_LIMIT 64\n#define fuma_check_graph check_%s\n' "$name" > graph.c
    node "$here/выпустить-граф-json-a64.mjs" "$name.fuma" cases.json >> graph.c
    if [[ $# == 3 ]]; then echo '#define RECEIVE_SIGNAL' >> graph.c; fi
    cat >> graph.c <<END

#ifdef RECEIVE_SIGNAL
int64_t run_$name(int64_t seq, int64_t last, int64_t bit, int64_t total) {
    failed = 0;
    cursor = 4;
    cells[0]=(Value){seq,0,INT};
    cells[1]=(Value){last,0,INT};
    cells[2]=(Value){bit,0,INT};
    cells[3]=(Value){total,0,INT};
    Value result = graph_main((Value){0,4,ARRAY});
#else
int64_t run_$name(int64_t snapshot) {
    cursor = failed = 0;
    Value result = graph_main((Value){snapshot,0,INT});
#endif
    if (failed || result.kind != ARRAY || result.count != 1 ||
        result.data < 0 || result.data >= cursor) return -1;
    Value answer = cells[result.data];
    return answer.kind == INT ? answer.data : -1;
}
END
    compile_graph
    mv graph.o "$name.o"
}
jq '."идентификатор"="согласование" |
  ."шаги"[0]."аргументы"."граф"."переменные"[1]."значение"=
  ["если",["равно",["переменная","вход"],1],0,
    ["если",["равно",["переменная","вход"],2],1,-1]]' live.fuma > merge.fuma
compile_rule merge 0
compile_rule live 1
compile_rule trial 0

# Один граф, две независимые области памяти. Номер сигнала монотонен в каждой.
jq 'def field($i): ["путь",["переменная","вход"],$i];
  ."идентификатор"="приём-сигнала" |
  ."шаги"[0]."аргументы"."граф" |= (
    ."переменные"=[] |
    ."результат"=["массив",["если",["равно",field(0),field(1)],field(3),
      ["если",["равно",field(0),["сложить",field(1),1]],
        ["сложить",field(3),["сложить",1,field(2)]],-1]]])' live.fuma > model.fuma
jq -e -L "$root/fuma" 'include "вызовы"; inferred_signature' model.fuma > signature.json
cp model.fuma actual.fuma
compile_rule model 2 '[1,0,1,0]'
compile_rule actual 2 '[1,0,1,0]'

"$llvm/clang" --target=aarch64-none-elf -DFUMA_VZ_STREAM -DFUMA_VZ_WRITE -DFUMA_VZ_STREAM_PAGES=1 \
    -c "$here/загрузка-графа-json-a64.S" -o disk.o
simulate() {
    "$llvm/clang" --target=aarch64-none-elf "$@" -c "$here/узел-дерева.S" -o boot.o
    "$llvm/llvm-nm" boot.o | grep -q ' U run_live$' || { echo 'Нет вызова действующей версии' >&2; exit 1; }
    for receiver in model actual; do
        "$llvm/llvm-nm" boot.o | grep -q " U run_$receiver$" || { echo "Нет получателя $receiver" >&2; exit 1; }
    done
    "${link[@]}" -m aarch64elf -T "$here/размещение-интерпретатора-vz.ld" disk.o boot.o live.o trial.o merge.o model.o actual.o -o graph.elf
    "$llvm/llvm-objcopy" -O binary graph.elf graph.Image
    truncate -s "$(od -An -tu8 -j16 -N8 graph.Image | tr -d '[:space:]')" graph.Image
    rm -f report
    truncate -s 4096 report
    "$vz" --проверить-arm64 "$d/graph.Image" "$d/report" --запись-три-vcpu
}
awk 'BEGIN {for(i=0;i<2048;i++)printf "10"}' > expected
# Одно применение на запуск опыта. Рабочий файл не подключён к VM.
apply_report() {
    cmp -s expected report || return 1
    # Временный файл целиком подготовлен до публикации. Не заменяем принятое.
    local staged
    staged=$(mktemp "$d/pending.XXXXXXXX") || return 2
    cp report "$staged" && cmp -s expected "$staged" || return 2
    if [[ -e applied ]]; then return 3; fi
    ln "$staged" applied || return 2
}
simulate -DFUMA_BAD_REPORT > result
printf 'FUMA:VZ:PSCI:OFF\n' | cmp - result
printf '11' | cmp - <(head -c 2 report)
status=0
apply_report || status=$?
[[ $status == 1 && ! -e applied ]]
echo 'PASS rejected report'
simulate > result
printf 'FUMA:VZ:PSCI:OFF\n' | cmp - result
apply_report
cmp expected applied
status=0
apply_report || status=$?
[[ $status == 3 ]]
echo 'PASS simulation'
simulate -DFUMA_BRANCH > result
printf 'FUMA:VZ:PSCI:OFF\n' | cmp - result
cmp expected report
echo 'PASS branch'
truncate -s 4096 blank
for fault in FUMA_DROP_FEEDBACK FUMA_SHARED_RECEIPT; do
    status=0
    simulate "-D$fault" > result 2> error || status=$?
    [[ $status == 4 && ! -s result ]]
    printf 'FUMA:VZ:TIMEOUT\n' | cmp - error
    cmp blank report
    cmp expected applied
    echo "PASS negative $fault"
done
