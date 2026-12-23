#!/bin/bash
set -euo pipefail
dir=$(dirname "$0")
pages=$(printf '%s\n' '[["<script>"]]' '[["<title>A</title>"],["<!--"]]' '[["<title>B</title>"]]')
if [[ ${1-} == --страницы ]]; then printf '%s\n' "$pages"; exit; fi
printf '%s\n' "$pages" | jq -c --argjson series '"session"' -f "$dir/метки.jq" |
jq -s '
    def session($chunks; $ok; $answers):
        {"сеанс":true,"вход":[0,4,$chunks],"ожидание":[$ok,$answers]};
    [["title","first"],["/title",""]] as $first |
    [1,$first,null,true] as $good |
    [[4,["first"]]] as $answer |
    [[2,[]],[4,["A"]],[1,[]],[4,["B"]]] as $pages |
    [session([.];true;$pages),
     session(map([.]);true;$pages),
     session([.[:2],[],.[2:5],.[5:]];true;$pages),
     session([];true;[]),
     session([[1,null,true,1,null]];false;[[0,[]]]),
     session([$good,[2,$first,null,[["bad"]],null,true],$good];false;$answer),
     session([$good,[1,null,true,true]];false;($answer+[[0,[]]])),
     session([[1,$first,null]];false;[]),
     session([[1,null,false]];false;[]),
     session([[1,null],[],[true,1],[null,true]];true;[[0,[]],[0,[]]]),
     session([$good,[0,true]];false;$answer),
     session([[2,$first,null,true]];false;[])]'
