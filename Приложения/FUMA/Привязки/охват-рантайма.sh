#!/bin/bash
set -euo pipefail
export LC_ALL=C
fum=${1:?Укажите путь к собранному fum}
dir=Приложения/FUMA/Привязки/Библиотеки
target=arm64-apple-macos27.3
missing=''
check=0
case "${2:-}" in
  '') ;;
  --проверить-остаток)
    check=1
    missing=$(jq -er 'keys | join("\n")' "$dir/../недоступные-символы-macOS.json") ;;
  *) exit 2 ;;
esac
(cd "$dir" && shasum -a256 -c SHA256SUMS >/dev/null)
total=$(echo '{"id":"0","операция":"каталог-функций","аргументы":{}}' |
  "$fum" --поток-нативных-вызовов | jq -er '."результат"|fromjson|."всего"')
test "$total" -gt 0
sources=()
while read -r file; do
  case "$file" in Основа.swift|цели/*) ;; *) sources+=("$dir/$file");; esac
done < "$dir/цели/$target.txt"
test "${#sources[@]}" -gt 0
expected=$(awk -F'\t' 'NR>1{s+=$2}END{print s}' "$dir/../$target/охват.tsv")
echo $'модуль\tвыпуск\tрантайм\tсовпало\tнеподключено\tвне-выпуска'
jq -nc --argjson n "$total" 'range(0;$n;32)|{id:tostring,"операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$fum" --поток-нативных-вызовов |
  jq -er --argjson n "$total" '."результат"|fromjson|if ."всего"!=$n then error("охват") else ."функции"[] ."операция" end' |
  awk -F'"' -v check="$check" -v want="$total" -v expected="$expected" '
    FILENAME==ARGV[1] {if(length($0))skip[$0]=1;next}
    function module(key, p) { p=index(key,"."); if(!p) {bad=1; exit 1}; return substr(key,1,p-1) }
    FILENAME=="-" {m=module($0); if(active[$0]++){bad=1;exit 1}; live[m]++; all[m]=1; a++; next}
    /^        добавить/ {m=module($2); if(seen[$2]++){bad=1;exit 1}; sdk[m]++; all[m]=1; b++; if($2 in active) matches[m]++}
    END {
      if(bad || a!=want || b!=expected) exit 1
      if(check) {
        for(key in seen) if((key in active)==(key in skip)) {print "Несовпадение " key > "/dev/stderr"; exit 1}
        for(key in skip) if(!(key in seen)) exit 1
      }
      for(m in all) printf "%s\t%d\t%d\t%d\t%d\t%d\n",m,sdk[m],live[m],matches[m],sdk[m]-matches[m],live[m]-matches[m]
    }' <(printf '%s\n' "$missing") - "${sources[@]}" | sort
