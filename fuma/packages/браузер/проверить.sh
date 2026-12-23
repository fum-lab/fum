#!/bin/bash
set -euo pipefail
probe=${1:?Нужен FUMStructuringOperatorMemoryProbe}
run() {
    printf '%s' "$1" | "$probe" исполнить --определение "$graph" --вход текст |
        jq -ce '."результат"."значение"|fromjson'
}
check() {
    local actual
    actual=$(run "$1")
    [[ "$actual" == "$2" ]] || { echo "$actual != $2" >&2; exit 1; }
}
check_cases() {
    local graph="$(dirname "$0")/$1.fuma"
    local cases="$(dirname "$0")/$1.json"
    jq -e --argjson n "$2" --argjson errors "$3" 'length==$n and (map(select(has("отказ")))|length)==$errors' "$cases" >/dev/null
    jq -ec '.[]' "$cases" | while IFS= read -r row; do
        input=$(jq -c '."вход"' <<< "$row")
        if jq -e 'has("отказ")' <<< "$row" >/dev/null; then
            if run "$input" >/dev/null 2>&1; then echo "Принят $input" >&2; exit 1; fi
        else
            check "$input" "$(jq -ce '."ожидание"' <<< "$row")"
        fi
    done
}
check_cases ответ 8 0
echo 'Сеть FUMA 8/8'
check_cases запрос 3 0
check_cases статус 10 7
echo 'HTTP FUMA 13/13'

frame="$(dirname "$0")/границы.jq"
graph="$(dirname "$0")/границы.fuma"
decode() {
    local data
    data=$(printf '%b' "$1" | jq -Rsec -f "$frame") || return 1
    run "$data"
}
[[ $(decode 'HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nё') == '["HTTP/1.1 200 OK",["ё"]]' ]] || exit 1
for bad in 'Content-Length: 3' 'Content-Length: 1' 'Content-Length: 2\r\nContent-Length: 2' 'Content-Length: 2x' 'Transfer-Encoding: chunked' 'CONTENT-encoding: gzip' ' bad'; do
    if decode "HTTP/1.1 200 OK\r\n$bad\r\n\r\nё" >/dev/null 2>&1; then exit 1; fi
done
if decode 'HTTP/1.1 200 OK\r\n' >/dev/null 2>&1; then exit 1; fi
for field in 'Content-Length: 0002' 'X-Test: ok'; do
    [[ $(decode "HTTP/1.0 200 OK\r\n$field\r\n\r\nё") == '["HTTP/1.0 200 OK",["ё"]]' ]] || exit 1
done
if decode 'HTTP/1.0 200 OK\r\nContent-Length: 2\n\r\n\r\nё' >/dev/null 2>&1; then exit 1; fi
prefix='HTTP/1.0 200 OK\r\n\r\n'
printf -v body '%065517d' 0
decode "$prefix$body" >/dev/null || exit 1
if decode "$prefix${body}0" >/dev/null 2>&1; then exit 1; fi
[[ $(decode 'HTTP/1.1 200 OK\r\nCoNtEnT-LeNgTh:\t002 \t\r\nX-Note: Transfer-Encoding: chunked\r\n\r\nё') == '["HTTP/1.1 200 OK",["ё"]]' ]] || exit 1
for field in 'Content-Length: 2\r\ncOnTeNt-Length:\t02' 'Content-length: +2' 'Content-Length : 2' 'X-Test: a\001b' 'Transfer-Encoding:' 'Content-Encoding:'; do
    if decode "HTTP/1.1 200 OK\r\n$field\r\n\r\nё" >/dev/null 2>&1; then exit 1; fi
done
echo 'Границы HTTP 21/21'

graph="$(dirname "$0")/заголовок.fuma"
bash "$(dirname "$0")/примеры-заголовка.sh" | jq -c '.[]' | while IFS= read -r row; do
    check "$(jq -ce '."вход"' <<< "$row")" "$(jq -ce '."ожидание"' <<< "$row")"
done
echo 'Режим и текст заголовка HTML 20/20'

check_title() {
    local actual
    actual=$(printf '%s' "$1" | bash "$(dirname "$0")/заголовок.sh" "$probe")
    [[ "$actual" == "$2" ]] || { echo "$actual != $2" >&2; exit 1; }
}
title_cases() {
    local cases="$(dirname "$0")/заголовок.json"
    jq -e 'length==20' "$cases" >/dev/null
    jq -c --argjson a "$1" --argjson b "$2" '.[$a:$b][]' "$cases" | while IFS= read -r row; do
        check_title "$(jq -ce '."вход"' <<< "$row")" "$(jq -ce '."ожидание"' <<< "$row")"
    done
}
title_cases 0 8
echo 'Заголовок HTML 8/8'

for prefix in '<!--<title>fake</title>-->' '<script>let s="<title>fake</title>"</script>' '<meta content="><title>fake</title>">' '<style><title>fake</title></style>' '<!--<script>--><SCRIPT defer><!--</script>'; do
    check_title "$(jq -cn --arg p "$prefix" '[$p+"<TiTle lang=\"en\">real</TITLE>"]')" '["real"]'
done
check_title '["<!--<title>fake</title>"]' '[]'
check_title '["<script>","<title>fake</title>"]' '[]'
echo 'Контекст HTML 7/7'

examples="$(dirname "$0")/примеры-блоков.sh"
bash "$examples" --страницы | jq -c '.[]' | while IFS= read -r row; do
    check_title "$(jq -ce '."страница"' <<< "$row")" "$(jq -ce '."ожидание"[1]' <<< "$row")"
done
echo 'Граница обзора HTML 8/8'

blocks() {
    "$probe" исполнить-блоки "$(dirname "$0")/заголовок.fuma" 0 4
}
check_records() {
    local script="$1" command="$2" count="$3" row code output expected
    bash "$script" | jq -ce --argjson count "$count" 'if length==$count then .[] else error("Потерян пример") end' |
    while IFS= read -r row; do
        jq -e '."вход"[:2]==[0,4]' <<< "$row" >/dev/null
        code=0
        output=$(jq -c '."вход"[2][]' <<< "$row" |
            "$probe" "$command" "$(dirname "$0")/заголовок.fuma" 0 4 2>/dev/null) || code=$?
        if jq -e 'has("отказ")' <<< "$row" >/dev/null; then
            [[ $code != 0 && -z $output ]] || exit 1
        else
            expected=$(jq -ce 'if ."серия" then ."ожидание"[] else ."ожидание" end' <<< "$row")
            [[ $code == 0 && $output == "$expected" ]] || exit 1
        fi
    done
}
check_records "$examples" исполнить-блоки 14
for bad in '[]' $'\n' $'[["a"]]\n' $'[["title","ok"],["/title",""]]\ninvalid\n'; do
    code=0
    output=$(printf '%s' "$bad" | blocks 2>/dev/null) || code=$?
    [[ $code != 0 && -z $output ]] || exit 1
done
echo 'Исполнение блоков 14/14 и границы ввода 4/4'

title_cases 8 14
echo 'Сущности HTML 6/6'

title_cases 14 20
echo 'Числовые ссылки HTML 6/6'

series() {
    bash "$(dirname "$0")/заголовок.sh" "$probe" --серия
}
series_examples="$(dirname "$0")/примеры-серии.sh"
pages=$(bash "$series_examples" --страницы)
actual=$(printf '%s' "$pages" | series)
[[ $actual == $'[]\n["one"]\n[]\n[]\n["A"]\n[""]' ]] || { echo "$actual" >&2; exit 1; }
for bad in '[["<title>one</title>"],42]' '[]' '[["a"],[null]]'; do
    code=0
    output=$(printf '%s' "$bad" | series 2>/dev/null) || code=$?
    [[ $code != 0 && -z $output ]] || exit 1
done
echo 'Серия HTML 4/4'

check_records "$series_examples" исполнить-серию 14
echo 'Результаты серии HTML 14/14'

for bad in $'2\nnull\n' $'1\nnull\nnull\n' $'2\nnull\ninvalid\nnull\n' $'1\nnull'; do
    code=0
    output=$(printf '%s' "$bad" | "$probe" исполнить-серию "$(dirname "$0")/заголовок.fuma" 0 4 2>/dev/null) || code=$?
    [[ $code != 0 && -z $output ]] || exit 1
done
echo 'Границы серии 4/4'

session() {
    bash "$(dirname "$0")/заголовок.sh" "$probe" --сеанс
}
sessions="$(dirname "$0")/примеры-сеанса.sh"
actual=$(bash "$sessions" --страницы | session)
[[ $actual == $'[]\n["A"]\n[]\n["B"]' ]] || exit 1
code=0
output=$(printf '1\nnull\ntrue\n1\nnull\n' | "$probe" исполнить-сеанс "$(dirname "$0")/заголовок.fuma" 0 4 2>/dev/null) || code=$?
[[ $code != 0 && $output == '[0,[]]' ]] || exit 1
echo 'Сеанс HTML 2/2'
session_input() {
    if jq -e '."байтыСеанса" and (."вход"[2]|all(type=="string"))' <<< "$1" >/dev/null; then
        jq -j '."вход"[2][]' <<< "$1"
    elif jq -e '."байтыСеанса"' <<< "$1" >/dev/null; then
        local escaped
        escaped=$(jq -r '[."вход"[2][][] | "\\0\((./64)|floor)\((./8|floor)%8)\(.%8)"]|join("")' <<< "$1")
        printf '%b' "$escaped"
    else
        jq -c '."вход"[2][][]' <<< "$1"
    fi
}
{ bash "$sessions"; bash "$(dirname "$0")/примеры-байтов.sh"; bash "$(dirname "$0")/пределы-сеанса.sh"; } |
jq -sce 'if map(length)==[12,19,10] then .[][] else error("Потерян пример сеанса") end' |
while IFS= read -r row; do
    jq -e '."вход"[:2]==[0,4]' <<< "$row" >/dev/null
    code=0
    output=$(session_input "$row" |
        "$probe" исполнить-сеанс "$(dirname "$0")/заголовок.fuma" 0 4 2>/dev/null) || code=$?
    actual=$(printf '%s' "$output" | jq -cs --argjson code "$code" '[$code==0,.]')
    expected=$(jq -ce '."ожидание"' <<< "$row")
    [[ $actual == "$expected" ]] || { echo "$actual != $expected" >&2; exit 1; }
done
echo 'Границы сеанса HTML 12/12'
echo 'Байты сеанса HTML 19/19'
echo 'Пределы сеанса HTML 10/10'
