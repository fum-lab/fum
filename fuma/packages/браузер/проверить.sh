#!/bin/bash
set -euo pipefail
probe=${1:?Нужен FUMStructuringOperatorMemoryProbe}
graph="$(dirname "$0")/ответ.fuma"
run() {
    printf '%s' "$1" | "$probe" исполнить --определение "$graph" --вход текст |
        jq -ce '."результат"."значение"|fromjson'
}
check() {
    local actual
    actual=$(run "$1")
    [[ "$actual" == "$2" ]] || { echo "$actual != $2" >&2; exit 1; }
}
check '[[3,8],[3,7],200,1,0,["old"]]' '[0,[]]'
check '[[3,8],[2,8],200,1,0,["other"]]' '[0,[]]'
check '[[3,8],[3,8],200,0,99,["off"]]' '[1,[]]'
check '[[3,8],[3,8],200,1,1,["a","б"]]' '[1,[3,8,200,1,"б"]]'
check '[[3,8],[3,8],200,1,2,["a","б"]]' '[1,[]]'
check '[[3,8],[3,8],302,1,0,["hidden"]]' '[2,[]]'
check '[[3,8],[3,8],404,1,0,["hidden"]]' '[3,[]]'
check '[[3,8],[3,8],304,1,0,[]]' '[3,[]]'
echo 'Сеть FUMA 8/8'

graph="$(dirname "$0")/запрос.fuma"
check '["example.com","/"]' '"GET / HTTP/1.0\r\nHost: example.com\r\nAccept-Encoding: identity\r\nConnection: close\r\n\r\n"'
check '["example.com","/\r\nExtra: x"]' '""'
check '["localhost","/"]' '""'
graph="$(dirname "$0")/статус.fuma"
jq -ec '.[]' "$(dirname "$0")/статус.json" | while IFS= read -r row; do
    input=$(jq -c '."вход"' <<< "$row")
    if jq -e 'has("отказ")' <<< "$row" >/dev/null; then
        if run "$input" >/dev/null 2>&1; then echo "Принят $input" >&2; exit 1; fi
    else
        check "$input" "$(jq -ce '."ожидание"' <<< "$row")"
    fi
done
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

check_title() {
    local actual
    actual=$(printf '%s' "$1" | bash "$(dirname "$0")/заголовок.sh" "$probe")
    [[ "$actual" == "$2" ]] || { echo "$actual != $2" >&2; exit 1; }
}
check_title '["<title>Example Domain</title><p>secret"]' '["Example Domain"]'
check_title '["😀<title>ё","abc</title>"]' '["ё\nabc"]'
check_title '["<title></title>"]' '[""]'
check_title '["<title>a</title><title>b</title>"]' '["a"]'
check_title '["<title>broken"]' '[]'
check_title '["<title>bad<title>b</title>"]' '[]'
check_title '["</title>"]' '[]'
check_title '[]' '[]'
echo 'Заголовок HTML 8/8'

for prefix in '<!--<title>fake</title>-->' '<script>let s="<title>fake</title>"</script>' '<meta content="><title>fake</title>">' '<style><title>fake</title></style>' '<!--<script>--><SCRIPT defer><!--</script>'; do
    check_title "$(jq -cn --arg p "$prefix" '[$p+"<TiTle lang=\"en\">real</TITLE>"]')" '["real"]'
done
check_title '["<!--<title>fake</title>"]' '[]'
check_title '["<script>","<title>fake</title>"]' '[]'
echo 'Контекст HTML 7/7'

check_title "$(jq -cn '["<meta>"*63+"<title>edge</title>"]')" '["edge"]'
check_title "$(jq -cn '["<meta>"*64+"<title>late</title>"]')" '["late"]'
for pair in '<!-- -->' '<script> </script>' '<style> </style>'; do
    check_title "$(jq -cn --arg a "${pair% *}" --arg b "${pair#* }" '["<meta>"*63+$a+"<title>fake</title>"*40+$b+"<title>real</title>"]')" '["real"]'
done
check_title "$(jq -cn '["<meta>"*63+"<title>first</title><title>later</title>"]')" '["first"]'
check_title "$(jq -cn '["<meta>"*63+"<title>bad<title>later</title>"]')" '[]'
check_title "$(jq -cn '["<meta>"*128]')" '[]'
echo 'Граница обзора HTML 8/8'

blocks() {
    "$probe" исполнить-блоки "$(dirname "$0")/заголовок.fuma" 0 4
}
[[ $(printf '%s\n' '[["script",""]]' '[["/script",""],["title","ok"],["/title",""]]' | blocks) == '[4,["ok"]]' ]] || exit 1
for bad in '[]' $'\n' $'[["a"]]\n' $'[["title","ok"],["/title",""]]\ninvalid\n'; do
    code=0
    output=$(printf '%s' "$bad" | blocks 2>/dev/null) || code=$?
    [[ $code != 0 && -z $output ]] || exit 1
done
echo 'Исполнение блоков 5/5'

check_title '["<title>A &amp; B</title>"]' '["A & B"]'
check_title '["<title>&amp;lt;&amp;amp;</title>"]' '["&lt;&amp;"]'
check_title '["<title>&lt;&gt;&quot;&apos;&amp;&amp;</title>"]' '["<>\"'\''&&"]'
check_title '["<title>&unknown; &bogus&amp; ё &</title>"]' '["&unknown; &bogus& ё &"]'
check_title '["<title>😀&nbsp;ё&copy; &AMP;</title>"]' '["😀 ё© &"]'
check_title '["<title>&lt;script&gt;&lt;/title&gt;</title>"]' '["<script></title>"]'
echo 'Сущности HTML 6/6'

check_title '["<title>&#65;&#x451;&#X1F600;</title>"]' '["Aё😀"]'
check_title '["<title>&#0;&#xD800;&#1114112;&#99999999999999999999999;</title>"]' '["����"]'
check_title '["<title>&#x80;&#147;&#x94;</title>"]' '["€“”"]'
check_title '["<title>&#x;&#-1;&#;&#xg; &#x000041;</title>"]' '["&#x;&#-1;&#;&#xg; A"]'
check_title '["<title>&#38;lt;&amp;#65;</title>"]' '["&lt;&#65;"]'
check_title '["<title>&#65z &#x42! &#67</title>"]' '["Az B! C"]'
echo 'Числовые ссылки HTML 6/6'

series() {
    bash "$(dirname "$0")/заголовок.sh" "$probe" --серия
}
pages=$(jq -cn '[["<script>"],["<title>one</title>"],[],["<!--"],["<meta>"*64+"<title>&#65;</title>"],["<title></title>"]]')
actual=$(printf '%s' "$pages" | series)
[[ $actual == $'[]\n["one"]\n[]\n[]\n["A"]\n[""]' ]] || { echo "$actual" >&2; exit 1; }
for bad in '[["<title>one</title>"],42]' '[]' '[["a"],[null]]'; do
    code=0
    output=$(printf '%s' "$bad" | series 2>/dev/null) || code=$?
    [[ $code != 0 && -z $output ]] || exit 1
done
echo 'Серия HTML 4/4'

for bad in $'2\nnull\n' $'1\nnull\nnull\n' $'2\nnull\ninvalid\nnull\n' $'1\nnull'; do
    code=0
    output=$(printf '%s' "$bad" | "$probe" исполнить-серию "$(dirname "$0")/заголовок.fuma" 0 4 2>/dev/null) || code=$?
    [[ $code != 0 && -z $output ]] || exit 1
done
echo 'Границы серии 4/4'

session() {
    bash "$(dirname "$0")/заголовок.sh" "$probe" --сеанс
}
actual=$(printf '%s\n' '[["<script>"]]' '[["<title>A</title>"],["<!--"]]' '[["<title>B</title>"]]' | session)
[[ $actual == $'[]\n["A"]\n[]\n["B"]' ]] || exit 1
code=0
output=$(printf '1\nnull\ntrue\n1\nnull\n' | "$probe" исполнить-сеанс "$(dirname "$0")/заголовок.fuma" 0 4 2>/dev/null) || code=$?
[[ $code != 0 && $output == '[0,[]]' ]] || exit 1
echo 'Сеанс HTML 2/2'
