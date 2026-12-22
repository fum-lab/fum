#!/bin/bash
set -euo pipefail
dir=$(dirname "$0")
pages=$(jq -cn '[["<script>"],["<title>one</title>"],[],["<!--"],["<meta>"*64+"<title>&#65;</title>"],["<title></title>"]]')
if [[ ${1-} == --страницы ]]; then printf '%s\n' "$pages"; exit; fi
printf '%s\n' "$pages" | jq -c --argjson series true -f "$dir/метки.jq" |
jq -s '
    def ok($records; $answers): {"серия":true,"вход":[0,4,$records],"ожидание":$answers};
    def bad($records): {"серия":true,"вход":[0,4,$records],"отказ":"значение"};
    [["title","first"],["/title",""]] as $first |
    [ok(.; [[2,[]],[4,["one"]],[0,[]],[1,[]],[4,["A"]],[4,[""]]]),
     ok([2,null,null]; [[0,[]],[0,[]]]),
     ok([2,$first,null,[["title","&#x451;"],["/title",""]],null]; [[4,["first"]],[4,["ё"]]]),
     ok([1024,(range(1024)|null)]; [range(1024)|[0,[]]]),
     ok([96,(range(96) as $n | ([["title",("\($n)&#x1F600;")],["/title",""]],null))];
        [range(96)|[4,["\(.)😀"]]]),
     bad([2,null]), bad([1,null,null]), bad([0]), bad([1025]), bad([]),
     bad([2,$first,null,[["bad"]],null]), bad([1,$first,null,[]]),
     bad([1,$first,[["bad"]],null]), bad([2,$first,null,[]])]'
