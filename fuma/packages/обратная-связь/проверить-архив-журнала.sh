#!/bin/bash
# Запуск из корня FUM после сборки интерпретатора. Архивы не изменяются.
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
here=fuma/packages/обратная-связь
probe="$PWD/Прототипы/память-структурирующих-операторов/.build/debug/FUMStructuringOperatorMemoryProbe"
[[ $# == 0 || $# == 5 ]] || exit 2
out=$(mktemp -d)
echo "$out"
first=
while read -r rev hash; do
    base="$out/$hash"
    mkdir -p "$base/исходники"
    for name in продолжить-журнал развить-журнал; do
        git -C "$PWD" show "$rev:$here/$name.json" > "$base/source"
        key=$(shasum -a 256 < "$base/source" | cut -d' ' -f1)
        mv "$base/source" "$base/исходники/$key.json"
        if [[ $name == продолжить-журнал ]]; then source_id=$key; else rule=$key; fi
    done
    candidate=49b92e221a4421fb8679c519cb35c38fa1915c3b870046f380883f2fc6f4d768
    assembly='"сборка":"FUMA",'
    if [[ $rev == 6b4b2cec* ]]; then
        candidate=acf89cf34e25244ed43e0c94eb6bc3160b6c92e202bada9db500b9bd94eae65a
        assembly=
    fi
    answers=0,19,-1,-2,-1,-2,7,-2,-2,-2,-2,-2
    profile=
    if [[ $rev == bed8f94d* ]]; then
        answers=$answers,-2,-2,1,4095,4096,4294967297,0,23
        profile='"проверки":"адреса-2",'
    fi
    # Публичные синтетические данные стенда. Порядок полей входит в отпечаток.
    cat > "$base/ссылки.json" <<RECEIPT
{"программа":"$source_id","кандидат":"$candidate","правилоОтбора":"$rule","рецепт":{${assembly}"вход":{"состояние":-3,"ввод":false,"результат":false,"адрес":19},"наблюдение":-3,"ожидание":-2,"граница":-2},${profile}"отбор":true,"наблюдение":[$answers],"ожидание":[$answers],"клон":[[1,2],0,1,[10,10,1,100]],"снимок":[0,"$source_id"],"ревизия":0,"отпечаток":"$source_id"}
RECEIPT
    [[ $(shasum -a 256 < "$base/ссылки.json" | cut -d' ' -f1) == "$hash" ]] || exit 3
    if (($#)); then
        cmp "$1/ссылки.json" "$base/ссылки.json"
    fi
    [[ ! -e "$base/исходники/$candidate.json" ]] || exit 4
    id=$(bash "$here/проверить.sh" "$probe" --повтор "$base/повтор" "$base" "$hash" </dev/null)
    file="$base/повтор/исходники/$candidate.json"
    [[ $id == "$candidate" && $(shasum -a 256 < "$file" | cut -d' ' -f1) == "$candidate" ]] || exit 5
    if (($#)); then
        cmp "$file" "$1/исходники/$candidate.json"
        shift
    fi
    if [[ -z $first ]]; then
        first=$file
        jq -eS . "$first" > "$out/дерево"
    else
        if cmp -s "$first" "$file"; then exit 6; fi
        jq -eS . "$file" | cmp "$out/дерево" -
    fi
    echo "$rev $id"
done <<'RECORDS'
6b4b2cec0bafb421940e7dc8b622d6793c7d379a 9baefa2503ceaabf195d232db98fff562efb3cd2d79345b70afcae964d90e4bd
f4a5a47dbafba467f426bed52b743ae050645dfd 0de00c84d7618483a1dc6819863bf3f6fa122939accc28d7e4bf8b5352be3fea
9874e2cf7b523cdb0186557624281622e81b2337 ce49d1e1113a164a9d365469e676a0c3c8aa4eff4bad4d85ec5e55ab39a5550d
94e84eaef5e305e90e4445406b8723d551ac94d1 6f022a98dc8ea66e66ed013ae44caf9962f95d4c0f93e170efc9a348de14d5a0
bed8f94d66d223e2e42c4a445177bd2430b01a55 bb6bc0db89c28382bc9da1dd204d022bcc93fa827bb1302e2479d98aaa9424bc
RECORDS

# Один вход, два исторических решения. Кандидат не активируется.
source fuma/packages/горизонты/сверить-шаг.sh.inc
modules=${probe%/*}
while read -r rev digest changed; do
    graph="$out/$rev.json"
    git -C "$PWD" show "$rev:$here/развить-журнал.json" > "$graph"
    [[ $(shasum -a 256 < "$graph" | cut -d' ' -f1) == "$digest" ]] || exit 7
    bash Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh \
        "$modules" "$out/$rev" "$graph" "$PWD/Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift"
    for program in 10 11; do
        input='{"отбор":true,"программа":'"$program"',"кандидат":12,"наблюдение":[1],"ожидание":[1],"снимок":[0,10],"ревизия":0,"отпечаток":10,"клон":[[1,2],0,1,[10,10,1,100]]}'
        result=$(step "$input" "$probe" "$out/$rev/граф")
        expected=12
        if [[ $program == 11 ]]; then expected=$changed; fi
        printf '%s %s -> %s\n' "$rev" "$program" "$result"
        [[ $result == "$expected" ]] || exit 8
    done
done <<'VERSIONS'
8dbfbb5220fb79e846a48820cf158218b7a546f0 1f72acf47f12d2ae2df5f5a570c26c06bef27e510a7ff513b93492cbcb7eeaf8 12
3c3b138fc2e7f43d7ab3da22e7604886c7084b1e c9e53c6e243257f5daf4ca14ad473804d8097039eefce4c341c2142ce096b06f 11
VERSIONS
