#!/bin/bash
# Независимое ожидание по исходным регистрациям. Генерируемые пакеты не читаем.
set -euo pipefail
export LC_ALL=C
base=Приложения/FUMA/Привязки
target=arm64-apple-macos27.3
[[ $# == 1 ]] || { echo 'Укажите исполняемый Probe всего профиля или --ожидание' >&2; exit 2; }

list() {
  jq -er 'keys[] | "исключить " + .' "$base/недоступные-символы-macOS.json" || return 1
  jq -er 'keys[] | select(contains("/") | not) | "модуль " + .' "$base/штатные-модули-macOS.json" || return 1
  awk -v b="$base/Библиотеки/" 'NR>2 {print "часть " b $0}' "$base/Библиотеки/цели/$target.txt" || return 1
  jq -er --arg t "$target" '.[$t] | sort[]' "$base/дополнения-sdk.json" |
    while IFS= read -r name; do
      dir="$base/$name/$target"
      n=0
      while [[ -f $dir/модуль-$n.swift ]]; do
        echo "дополнение $dir/модуль-$n.swift"
        n=$((n+1))
      done
      (( n > 0 )) || exit 1
    done
}
expected() {
  list | awk '
    function fail(x) {print "Ошибка сверки " x > "/dev/stderr"; bad=1; exit 1}
    $1=="исключить" {skip[substr($0,index($0," ")+1)]=1; next}
    $1=="модуль" {modules[$2]=1; next}
    {
      file=$2
      if ($1=="часть") {
        n=split(file,path,"/")
        name=path[n-1]
        if (!(name in modules)) next
        modules[name]=2
      } else if ($1!="дополнение") fail($0)
      while ((rc=getline line < file)>0) {
        if (line !~ /^        добавить/) continue
        if (split(line,a,"\"")<3 || !length(a[2]) || seen[a[2]]++) fail(file)
        if (a[2] in skip) {delete skip[a[2]]; continue}
        print a[2]
        count++
      }
      close(file)
      if (rc<0) fail(file)
    }
    END {
      if (bad) exit 1
      for (i in modules) if (modules[i]!=2) fail(i)
      for (i in skip) fail(i)
      if (!count) fail("нет регистраций")
      print "Ожидается ключей",count > "/dev/stderr"
    }'
}
digest=$(expected | shasum -a 256)
echo "Ожидание $digest"
if [[ $1 != --ожидание ]]; then
  actual=$("$1" | shasum -a 256)
  echo "Исполнение $actual"
  [[ $actual == "$digest" ]] || exit 1
fi
