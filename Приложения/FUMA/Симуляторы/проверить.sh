#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
b=Приложения/FUMA/Симуляторы
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
сверитьОхватFoundation(){
  local d=Приложения/FUMA/Привязки/Foundation/Portable exclusions
  local manifest=(--slurpfile manifest "$d/ключи.json")
  if [[ ${1:-} == --ключи ]]; then manifest=(--argjson manifest '[]'); fi
  exclusions=$(jq -cs '.' "$d"/отказы-{linux,ios}.json "$d/Время/отказы-linux.json" "$d/отложено.json" \
    "$d"/{Ошибки-URL,Наборы-символов,Компоненты-даты}/отложено.json) || return
  jq -ne "${manifest[@]}" --argjson exclusions "$exclusions" \
    -f "$d/сверить-охват.jq" "$d/проверка.jsonl" \
    "$d"/{Время,Индексы,Ошибки-URL,Наборы-символов,Компоненты-даты,Десятичные,Пути-индексов,Запись,Ресурс}/проверка.jsonl
}
подготовитьFoundation(){
  local base=Приложения/FUMA/Привязки
  local keys="$base/Foundation/Portable/ключи.json"
  local sha out code
  сверитьОхватFoundation >&2 || return
  sha=$(jq -er '.sha256 | select(test("^[0-9a-f]{64}$"))' "$keys") || return
  # Подстановка команды может отключить errexit. Передаём отказ явно и сохраняем конечные LF.
  code=$(swift run --scratch-path .fum-sdk/dispatch-build фум-привязки \
    --восстановить-типы-foundation "$base/Библиотеки" "$keys" && printf '.') || return
  code=${code%.}
  swift run --scratch-path .fum-sdk/dispatch-build фум-привязки \
    --словари-foundation "$base/Библиотеки" "$keys" |
    cmp "$src/СловариFoundation.swift" - >&2 || return
  swift run --scratch-path .fum-sdk/dispatch-build фум-привязки \
    --множества-foundation "$base/Библиотеки" "$keys" |
    cmp "$src/МножестваFoundation.swift" - >&2 || return
  [[ $(printf '%s' "$code" | shasum -a 256) == "$sha  -" ]] || return 1
  out=".fum-sdk/portable/$sha"
  mkdir -p "$out" || return
  local file="$out/ПереносимыеТипы.swift"
  if [[ -e "$file" ]]; then
    printf '%s' "$code" | cmp "$file" - || return
  else
    (set -C; printf '%s' "$code" > "$file") || return
  fi
  printf '%s\n' "$out"
}
# Один проверенный исходник регистраций на профиль. Не меняем совпадающий файл.
values(){ bash "$b/значения.sh" "$1" Приложения/FUMA/Привязки "$profile" "${@:2}"; }
saveSource(){
  local file=$1 code
  shift
  code=$("$@" && printf '.') || return 1
  code=${code%.}
  if [[ -e "$file" ]]; then
    printf '%s' "$code" | cmp "$file" -
  else
    (set -C; printf '%s' "$code" > "$file")
  fi
}
registrations(){
  values регистрации .fum-sdk/dispatch-build/debug/фум-привязки
}
prepareValues(){
  local sha
  swift build --scratch-path .fum-sdk/dispatch-build --jobs 3 --product фум-привязки >&2
  sha=$(jq -er --arg p "$profile" '.[$p]."регистрации" | select(test("^[0-9a-f]{64}$"))' "$b/значения.json")
  out=".fum-sdk/portable/$sha"
  mkdir -p "$out"
  saveSource "$out/Значения.swift" registrations
  values сверить - регистрации < "$out/Значения.swift"
  files=("$src"/{КаталогAPI,ПотокНативныхВызовов}.swift "$b"/{ПривязкиAPI,main}.swift "$out/Значения.swift")
}
translateValues(){
  values поток "$1" проверка | "$out/fum" --перевести-вызовы-в-swift |
    if [[ $profile == linux ]]; then
      # Различие импортов этих двух переводов проверяется суммами реальной сборки Linux.
      sed -e '2d' -e '3s/^import Foundation$/import Foundation\
import Glibc/'
    else
      cat
    fi
}
case "${1:-}" in
  --сверить-переводы|--сверить-переводы-watchos|--сверить-переводы-macos)
    reference=ios
    архитектуры(){
      local os arch path
      for os in macos-arm64 rosetta; do
        arch=arm64
        if [[ $os == rosetta ]]; then arch=x86_64; fi
        path="$root/sim-$os/$1"
        if [[ ! -x $path || $(xcrun lipo -archs "$path") != "$arch" ]]; then
          echo "Ожидается $arch у $path" >&2
          exit 65
        fi
      done
    }
    platforms=(xros tvos)
    names='iOS, visionOS, tvOS'
    if [[ $1 == --сверить-переводы-watchos ]]; then
      platforms+=(watchos)
      names+=', watchOS'
    fi
    [[ $# == 1 || $# == 2 ]] || exit 2
    root=${2:-.fum-sdk}
    values=Приложения/FUMA/Привязки/Foundation/Portable
    if [[ $1 == --сверить-переводы-macos ]]; then
      reference=macos-arm64
      platforms=(rosetta)
      names='macOS ARM64, Rosetta x86-64'
      архитектуры fum
      effects="$root/sim-$reference/эффекты.jsonl"
      jq -se --slurpfile m "$values/ключи.json" 'map(.[0])==$m[0]."ключи" and all(.[]; length==2 and .[1]!=null)' "$effects" >/dev/null || exit 65
      cmp "$effects" "$root/sim-rosetta/эффекты.jsonl" || exit 65
    fi
    failures="$root/sim-$reference/отказы.jsonl"
    bash "$values/проверить-эффекты-множеств.sh" "$failures" --сверить-отказы
    for os in "${platforms[@]}"; do
      other="$root/sim-$os/отказы.jsonl"
      if [[ ! -f $other ]] || ! cmp -s "$failures" "$other"; then
        echo "Не совпали описания отказов: $other" >&2
        exit 65
      fi
    done
    bytes=0
    for pair in .:типов Время:времени Индексы:индексов Наборы-символов:наборов-символов \
      Компоненты-даты:компонентов-даты Пути-индексов:путей-индексов Десятичные:десятичных \
      Ошибки-URL:ошибок-URL Запись:записи Ресурс:ресурса; do
      file="перевод-${pair#*:}.swift"
      source="$root/sim-$reference/$file"
      if [[ $reference == macos-arm64 ]]; then архитектуры "${file%.swift}"; fi
      sha=$(jq -er .Simulator "$values/${pair%:*}/переводы.json")
      actual=$(shasum -a 256 < "$source")
      if [[ ${actual%% *} != "$sha" ]]; then
        echo "Не совпал SHA-256: $source" >&2
        exit 65
      fi
      for os in "${platforms[@]}"; do
        cmp "$source" "$root/sim-$os/$file" || exit 65
      done
      bytes=$((bytes + $(wc -c < "$source")))
    done
    echo "$names: $bytes байт на платформу"
    exit ;;
  --охват-foundation) test "$#" = 1; сверитьОхватFoundation; exit ;;
  --ключи-foundation)
    test "$#" = 1
    сверитьОхватFoundation --ключи | swift run --scratch-path .fum-sdk/dispatch-build фум-привязки \
      --ключи-выпуска-foundation Приложения/FUMA/Привязки/Библиотеки
    exit ;;
  --подготовить-foundation) подготовитьFoundation; exit ;;
  --восстановить-значения)
    test "$#" = 2
    profile=$2
    prepareValues
    xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization \
      -module-name fum -module-cache-path "$out/cache" "${files[@]}" -o "$out/fum"
    modules=$(values модули)
    for m in $modules; do
      values поток "$m" ожидание > /dev/null
      values поток "$m" проверка | "$out/fum" --поток-нативных-вызовов |
        jq -cS 'del(."процесс")' | values сверить "$m" ожидание
      saveSource "$out/$m.swift" translateValues "$m"
      values сверить "$m" перевод < "$out/$m.swift"
    done
    printf '%s\n' "$out"
    exit ;;
  --исходники-значений-linux)
    test "$#" = 1
    base=Приложения/FUMA/Привязки
    profile=linux
    prepareValues
    COPYFILE_DISABLE=1 tar -cf - -C "$PWD/$out" Значения.swift \
      -C "$PWD/$b" main.swift ПривязкиAPI.swift значения.sh значения.json init.S гость.sh \
      -C "$PWD/$src" КаталогAPI.swift ПотокНативныхВызовов.swift \
      -C "$PWD/$b/Ubuntu-x86_64" проверить.sh \
      -C "$PWD/$base" {Swift,Foundation}/Values/{проверка.jsonl,ожидание.jsonl,отказы-linux.json} Swift/Values/различие-linux.json
    exit ;;
  --исходники-перегрузок-linux)
    [[ $# == 1 || ( $# == 2 && $2 == --весь-swift ) ]] || exit 2
    base=Приложения/FUMA/Привязки
    calls=$base/Swift/Overloads
    if [[ ${2:-} == --весь-swift ]]; then
      code=$(swift run --scratch-path .fum-sdk/dispatch-build фум-привязки \
        --регистрации-выпуска-swift "$base/Библиотеки" "$base/Swift/отказы-выпуска-linux.json" && printf '.') || exit 1
    else
      code=$(swift run --scratch-path .fum-sdk/dispatch-build фум-привязки \
        --регистрации-потока-sdk "$base/Библиотеки" --недоступные "$calls/отказы-linux.json" \
        < "$calls/проверка.jsonl" && printf '.') || exit 1
    fi
    code=${code%.}
    sha=$(printf %s "$code" | shasum -a 256 | cut -d' ' -f1)
    out=".fum-sdk/portable/$sha"
    mkdir -p "$out"
    saveSource "$out/Перегрузки.swift" printf %s "$code"
    COPYFILE_DISABLE=1 tar -cf - -C "$PWD/$out" Перегрузки.swift \
      -C "$PWD/$b" main.swift ПривязкиAPI.swift init.S гость.sh \
      -C "$PWD/$src" КаталогAPI.swift ПотокНативныхВызовов.swift \
      -C "$PWD/$b/Ubuntu-x86_64" проверить.sh \
      -C "$PWD/$base" Swift/Linux.diff Swift/Overloads/{проверка.jsonl,ожидание.jsonl,перевод.swift,отказы-linux.json,сверить-linux.sh}
    exit ;;
  --исходники-linux)
    test "$#" = 1
    portable=$(подготовитьFoundation)
    COPYFILE_DISABLE=1 tar -cf - -C "$PWD/$portable" ПереносимыеТипы.swift \
      -C "$PWD/$b" init.S гость.sh main.swift ПривязкиAPI.swift Минимум.swift ЯдроAPI.swift linux-перевод.swift \
      -C "$PWD/$src" КаталогAPI.swift КортежиSwift.swift Последовательности.swift Правки.swift ДиапазоныТекста.swift ВыделениеТекста.swift ПотокНативныхВызовов.swift ФайлыAPI.swift ДанныеBase64.swift КодировкиСтрок.swift СловариFoundation.swift МножестваFoundation.swift \
      -C "$PWD/$b/Ubuntu-x86_64" установить.sh проверить.sh данные/вход.jsonl ожидание.jsonl \
      -C "$PWD/Приложения/FUMA/Привязки" UniformTypeIdentifiers/{проверка.jsonl,ожидание-linux.jsonl,перевод.swift,Доступность.diff} \
      Foundation/Base64/{проверка.jsonl,ожидание.jsonl,перевод.swift,Доступность.diff} \
      Foundation/Encoding/{проверка.jsonl,ожидание.jsonl,перевод.swift,Доступность.diff} \
      Foundation/Portable/{ключи.json,проверка.jsonl,ожидание.jsonl,переводы.json,проверить-файл.sh} \
      Foundation/Portable/Запись/{проверка.jsonl,ожидание.jsonl,переводы.json,проверить.sh,проверить-возврат.sh} \
      Foundation/Portable/Наборы-символов/{проверка.jsonl,ожидание.jsonl,переводы.json} \
      Foundation/Portable/Пути-индексов/{проверка.jsonl,ожидание.jsonl,переводы.json} \
      Foundation/Portable/Десятичные/{проверка.jsonl,ожидание.jsonl,переводы.json} \
      Foundation/Portable/Компоненты-даты/{проверка.jsonl,ожидание.jsonl,переводы.json,проверить-эффекты.sh} \
      Foundation/Portable/Ошибки-URL/{проверка.jsonl,ожидание.jsonl,переводы.json} \
      Foundation/Portable/{сверить-хеши.jq,проверить-эффекты-множеств.sh} \
      Foundation/Portable/Индексы/{проверка.jsonl,ожидание.jsonl,переводы.json} \
      Foundation/Portable/Время/{проверка.jsonl,ожидание.jsonl,переводы.json,константы.txt} \
      Foundation/Portable/Ресурс/{проверка.jsonl,ожидание.jsonl,переводы.json,проверить.sh,FUMA-resource-419c.txt} \
      Swift/Linux.diff Swift/{проверка.jsonl,ожидание.jsonl,перевод.swift} \
      Swift/{FullWidth,Text,UTF16,Sequence,Collection,Edits,Dictionary,Optional,Mutation,Set}/{проверка.jsonl,ожидание.jsonl,перевод.swift}
    exit ;;
  linux|qemu) exec bash "$b/linux.sh" "$@";;
  ios) sdk=iphonesimulator; runtime=iOS; os=ios;;
  tvos) sdk=appletvsimulator; runtime=tvOS; os=tvos;;
  visionos) sdk=xrsimulator; runtime=xrOS; os=xros;;
  watchos) sdk=watchsimulator; runtime=watchOS; os=watchos;;
  rosetta|macos-arm64)
    [[ $# == 2 && ( $2 == --переносимые-типы || $2 == --эффекты-foundation ) ]] || exit 2
    sdk=macosx; os=$1; runtime=Rosetta
    if [[ $os == macos-arm64 ]]; then runtime=macOS; fi ;;
  *) echo "linux | qemu | ios | tvos | visionos | watchos | macos-arm64 | rosetta" >&2; exit 2;;
esac
v=$(xcrun --sdk "$sdk" --show-sdk-version)
if [[ $os == ios && $v != 27.* ]]; then echo 'Для выпуска FUMA нужен SDK iOS 27.x' >&2; exit 2; fi
if [[ $os == rosetta ]]; then
  launcher=(/usr/bin/arch -x86_64)
  test "$("${launcher[@]}" /usr/sbin/sysctl -n sysctl.proc_translated)" = 1
  target=x86_64-apple-macos27.3
elif [[ $os == macos-arm64 ]]; then
  launcher=(/usr/bin/arch -arm64)
  target=arm64-apple-macos27.3
else
  id=$(xcrun simctl list devices available -j | jq -er --arg r "com.apple.CoreSimulator.SimRuntime.$runtime-${v//./-}" '.devices[$r][0].udid')
  launcher=(xcrun simctl spawn -s "$id")
  target="arm64-apple-${os}${v}-simulator"
fi
dir="$PWD/.fum-sdk/sim-$os"
mkdir -p "$dir"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -target "$target" -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -module-cache-path "$dir/cache")
ui=Приложения/FUMA/Привязки/UIKit/Selection
extra=(-D FUMA_EDITS "$src/Правки.swift" -D FUMA_SELECTION -D FUMA_SEQUENCE "$src/Последовательности.swift"
       -D FUMA_DATA "$src/ДанныеBase64.swift" "$src/КодировкиСтрок.swift")
if [[ $os != watchos && $sdk != macosx ]]; then extra+=(-D FUMA_UIKIT_SELECTION "$ui/привязки.swift"); fi
program=fum
spawn(){ "${launcher[@]}" "$dir/$1" "${@:2}" < "$input"; }
check(){
  local input=$1 expected=$2 code=$3 binary=$4 count=$5
  test "$(wc -l <"$input")" -eq "$count"
  local normalize_rows=(jq -cS 'del(.["процесс"])')
  if [[ $code == */переводы.json && $# == 6 ]]; then normalize_rows=(jq -cSe -s -f "$6"); fi
  local rows
  # Метка сохраняет конечные LF при однократном чтении файла или канала.
  rows=$(cat "$expected" && printf '.')
  rows=${rows%.}
  test "$(printf '%s' "$rows" | wc -l)" -eq "$count"
  spawn "$program" --поток-нативных-вызовов | "${normalize_rows[@]}" | cmp <(printf '%s' "$rows") -
  if [[ $code == */переводы.json ]]; then
    local source="$dir/$binary.swift" sha
    sha=$(jq -er '.Simulator' "$code")
    spawn "$program" --перевести-вызовы-в-swift > "$source"
    test "$(shasum -a 256 < "$source" | cut -d' ' -f1)" = "$sha"
    xcrun --sdk "$sdk" swiftc "${flags[@]}" "$source" -o "$dir/$binary"
    echo "$runtime $v $sha"
  elif [[ $# -ge 6 ]]; then
    local diff actual reference
    diff=$(cat "$6")
    if [[ $# == 7 ]]; then diff+=$'\n'$(tail -n +3 "$7"); fi
    reference=$(patch -s -F0 -o - "$code" <<< "$diff" | shasum -a 256)
    actual=$(spawn "$program" --перевести-вызовы-в-swift | shasum -a 256)
    test "$reference" = "$actual"
    patch -s -F0 -o - "$code" <<< "$diff" | xcrun --sdk "$sdk" swiftc "${flags[@]}" - -o "$dir/$binary"
    echo "$runtime $v $actual"
  else
    spawn "$program" --перевести-вызовы-в-swift | cmp "$code" -
    xcrun --sdk "$sdk" swiftc "${flags[@]}" "$code" -o "$dir/$binary"
  fi
  spawn "$binary" | "${normalize_rows[@]}" | cmp <(printf '%s' "$rows") -
  echo "$runtime $v $count OK"
}
if [[ ${2:-} == --значения ]]; then
  test "$#" = 2 && test "$v" = 27.3 || exit 2
  case "$os" in
    ios) device=iphoneos ;; tvos) device=appletvos ;; xros) device=xros ;; watchos) device=watchos ;;
  esac
  profile=apple
  if [[ $os == watchos ]]; then profile=watchos; fi
  prepareValues
  dir="$dir/values"
  mkdir -p "$dir"
  flags+=(-whole-module-optimization)
  dev=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization
       -target "arm64-apple-$os$v" -sdk "$(xcrun --sdk "$device" --show-sdk-path)"
       -module-cache-path "$dir/../device-cache" -emit-sil -o /dev/null)
  xcrun --sdk "$sdk" swiftc "${flags[@]}" -module-name fum "${files[@]}" -o "$dir/fum"
  xcrun --sdk "$device" swiftc "${dev[@]}" -module-name fum "${files[@]}"
  modules=$(values модули)
  for m in $modules; do
    values поток "$m" ожидание > /dev/null
    values поток "$m" проверка | "${launcher[@]}" "$dir/fum" --поток-нативных-вызовов |
      jq -cS 'del(."процесс")' | values сверить "$m" ожидание
    values поток "$m" проверка | "${launcher[@]}" "$dir/fum" --перевести-вызовы-в-swift > "$dir/$m.swift"
    values сверить "$m" перевод < "$dir/$m.swift"
    xcrun --sdk "$sdk" swiftc "${flags[@]}" -module-name translated "$dir/$m.swift" -o "$dir/$m"
    values поток "$m" проверка | "${launcher[@]}" "$dir/$m" |
      jq -cS 'del(."процесс")' | values сверить "$m" ожидание
    xcrun --sdk "$device" swiftc "${dev[@]}" -module-name translated "$dir/$m.swift"
    echo "$runtime $v $m OK"
  done
  exit
fi
if [[ "${2:-}" == --длинные-имена ]]; then
  case "$os" in ios) device=iphoneos;; tvos) device=appletvos;; xros) device=xros;; *) exit 2;; esac
  d=Приложения/FUMA/Привязки/Darwin/LongNames
  lib=Приложения/FUMA/Привязки/Библиотеки
  f=Darwin/б6f66b0e7c7c6e83a9649bd5a.swift
  for suffix in '' -simulator; do grep -Fxq "$f" "$lib/цели/arm64-apple-$os$v$suffix.txt"; done
  # Передаём конструктор и 220 функций чтения полей прямо из общей библиотеки.
  subset(){
      awk -F'"' '
        BEGIN{print "import Darwin\nextension КаталогAPI { mutating func модуль1() {"}
        /^        добавить\("Darwin\.tcpstat\./ && ($2 ~ /\(tcpstat\)$/ || length($2)>4096) {print; n++}
        END{ print "}}"; if(n!=221)exit 1 }' "$lib/$f"
  }
  files=("$src"/{КаталогAPI,ПотокНативныхВызовов}.swift "$b"/{ПривязкиAPI,main}.swift)
  program=fum-tcpstat
  subset | xcrun --sdk "$sdk" swiftc "${flags[@]}" -whole-module-optimization "${files[@]}" - -o "$dir/$program"
  check "$d/проверка.jsonl" "$d/ожидание.jsonl" "$d/перевод-симуляторы.swift" перевод-tcpstat 222
  deviceFlags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors
               -target "arm64-apple-$os$v" -sdk "$(xcrun --sdk "$device" --show-sdk-path)"
               -module-cache-path "$dir/cache" -whole-module-optimization -emit-sil -o /dev/null)
  subset | xcrun --sdk "$device" swiftc "${deviceFlags[@]}" "${files[@]}" -
  xcrun --sdk "$device" swiftc "${deviceFlags[@]}" "$d/перевод-симуляторы.swift"
  echo "$os SIL OK"
  exit
fi
portable=$(подготовитьFoundation)
extra+=(-D FUMA_PORTABLE "$portable/ПереносимыеТипы.swift" "$src/СловариFoundation.swift" "$src/МножестваFoundation.swift")
xcrun --sdk "$sdk" swiftc "${flags[@]}" -D FUMA_TUPLES "${extra[@]}" "$src"/{КаталогAPI,КортежиSwift,ДиапазоныТекста,ВыделениеТекста,ПотокНативныхВызовов}.swift "$b"/{ПривязкиAPI,Минимум,main}.swift -o "$dir/fum"
if [[ -z ${2:-} || ${2:-} == --переносимые-типы || ${2:-} == --эффекты-foundation ]]; then
  values=Приложения/FUMA/Привязки/Foundation/Portable
  bash "$values/проверить-эффекты-множеств.sh" "$dir/$program" --все --сохранить-отказы "$dir/отказы.jsonl" "${launcher[@]}"
  bash "$values/проверить-эффекты-множеств.sh" "$dir/отказы.jsonl" --сверить-отказы
  if [[ $sdk == macosx ]]; then
    jq -c '."ключи"[]|{id: .,"операция":"каталог-функций","аргументы":{"префикс":.,"начало":"0","эффекты":"да"}}' "$values/ключи.json"|"${launcher[@]}" "$dir/$program" --поток-нативных-вызовов|
      jq -ceS -s --slurpfile m "$values/ключи.json" 'map(.id as $k|."результат"|fromjson|."функции"[]|select(."операция"==$k)|[."операция",."эффекты"])|select(map(.[0])==$m[0]."ключи")|.[]' > "$dir/эффекты.jsonl"
  fi
  if [[ ${2:-} == --эффекты-foundation ]]; then exit 0; fi
fi
if [[ -z ${2:-} || ${2:-} == --переносимые-типы ]]; then
  check "$values/проверка.jsonl" "$values/ожидание.jsonl" "$values/переводы.json" перевод-типов 412
  bash "$values/проверить-файл.sh" "$dir/$program" "$dir/перевод-типов" "${launcher[@]}"
  check "$values/Время/проверка.jsonl" "$values/Время/ожидание.jsonl" "$values/Время/переводы.json" перевод-времени 707
  bash "$values/проверить-эффекты-множеств.sh" "$dir/$program" --границы-url "$dir/перевод-типов" "${launcher[@]}"
  bash "$values/проверить-эффекты-множеств.sh" "$dir/$program" --интервалы "$dir/перевод-времени" "${launcher[@]}"
  indices="$values/Индексы"
  check "$indices/проверка.jsonl" "$indices/ожидание.jsonl" "$indices/переводы.json" перевод-индексов 138 "$values/сверить-хеши.jq"
  bash "$values/проверить-эффекты-множеств.sh" "$dir/$program" --чужие-курсоры "$dir/перевод-индексов" "${launcher[@]}"
  symbols="$values/Наборы-символов"
  check "$symbols/проверка.jsonl" "$symbols/ожидание.jsonl" "$symbols/переводы.json" перевод-наборов-символов 73
  components="$values/Компоненты-даты"
  check "$components/проверка.jsonl" "$components/ожидание.jsonl" "$components/переводы.json" перевод-компонентов-даты 271
  paths="$values/Пути-индексов"
  check "$paths/проверка.jsonl" "$paths/ожидание.jsonl" "$paths/переводы.json" перевод-путей-индексов 47 "$values/сверить-хеши.jq"
  decimals="$values/Десятичные"
  check "$decimals/проверка.jsonl" "$decimals/ожидание.jsonl" "$decimals/переводы.json" перевод-десятичных 60
  urlErrors="$values/Ошибки-URL"
  check "$urlErrors/проверка.jsonl" "$urlErrors/ожидание.jsonl" "$urlErrors/переводы.json" перевод-ошибок-URL 202 "$values/сверить-хеши.jq"

  for pair in Запись:записи Ресурс:ресурса; do
    folder="$values/${pair%:*}"
    label=${pair#*:}
    input="$folder/проверка.jsonl"
    source="$dir/перевод-$label.swift"
    spawn "$program" --перевести-вызовы-в-swift > "$source"
    test "$(shasum -a 256 < "$source" | cut -d' ' -f1)" = "$(jq -er .Simulator "$folder/переводы.json")"
    xcrun --sdk "$sdk" swiftc "${flags[@]}" "$source" -o "$dir/перевод-$label"
    bash "$folder/проверить.sh" "$dir/$program" "$dir/перевод-$label" "$dir/проверка-$label-$$-$RANDOM" "${launcher[@]}"
  done
  if [[ ${2:-} == --переносимые-типы ]]; then exit; fi
fi
if [[ -z ${2:-} || ${2:-} == --base64 ]]; then
  base64=Приложения/FUMA/Привязки/Foundation/Base64
  check "$base64/проверка.jsonl" "$base64/ожидание.jsonl" "$base64/перевод.swift" перевод-base64 44 Приложения/FUMA/Привязки/Swift/Simulator.diff "$base64/Доступность.diff"
  if [[ ${2:-} == --base64 ]]; then exit; fi
fi
if [[ -z ${2:-} || ${2:-} == --кодировки ]]; then
  encoding=Приложения/FUMA/Привязки/Foundation/Encoding
  check "$encoding/проверка.jsonl" "$encoding/ожидание.jsonl" "$encoding/перевод.swift" перевод-кодировок 48 Приложения/FUMA/Привязки/Swift/Simulator.diff "$encoding/Доступность.diff"
  if [[ ${2:-} == --кодировки ]]; then exit; fi
fi
mime=Приложения/FUMA/Привязки/UniformTypeIdentifiers
if [[ ${2:-} == --тип-содержимого || $# == 1 ]]; then
  # Отдельный процесс напрямую опрашивает реестр типов этого симулятора.
  xcrun --sdk "$sdk" swiftc "${flags[@]}" "$mime/проверка-справочника.swift" -o "$dir/справочник-mime"
  registry=$(jq -c --slurpfile expected "$mime/ожидание.jsonl" '
      select(."операция" == "тип-содержимого") | .id as $id |
      select(any($expected[]; .id == $id and ."ошибка" != "неверные-аргументы"))
    ' "$mime/проверка.jsonl" | "${launcher[@]}" "$dir/справочник-mime")
  expected_mime() {
    jq -cS --argjson types "$registry" '
      if .id == "min" or ."ошибка" == "неверные-аргументы" then .
      else .id as $id | if ($types | has($id) | not) then error("Нет ответа справочника")
        elif $types[$id] == "" then {id:$id,"ошибка":"тип-неизвестен"}
        else {id:$id,"результат":$types[$id]} end
      end' "$mime/ожидание.jsonl"
  }
  mime_rows=$(expected_mime)
  check "$mime/проверка.jsonl" <(printf '%s\n' "$mime_rows") "$mime/перевод.swift" перевод-mime 14 Приложения/FUMA/Привязки/Swift/Simulator.diff "$mime/Доступность.diff"
  if [[ ${2:-} == --тип-содержимого ]]; then exit; fi
fi
editor=Приложения/FUMA/Привязки/UIKit/Editor
if [[ "${2:-}" == --перевод-редактора ]]; then
  test "$os" != watchos
  input="$editor/проверка.jsonl"
  spawn fum --перевести-вызовы-в-swift
  exit
fi
if [[ "${2:-}" == --перевод-выделения ]]; then
  test "$os" != watchos
  input="$ui/проверка.jsonl"
  spawn fum --перевести-вызовы-в-swift
  exit
fi
if [[ "$os" != watchos ]]; then
  check "$ui/проверка.jsonl" "$ui/ожидание.jsonl" "$ui/перевод.swift" перевод-выделения 30
  check "$editor/проверка.jsonl" "$editor/ожидание.jsonl" "$editor/перевод.swift" перевод-редактора 51
fi
check "$b/вход" "$b/эталон" "$b/apple-перевод.swift" перевод 2
api=Приложения/FUMA/Привязки/Swift
check "$api/проверка.jsonl" "$api/ожидание.jsonl" "$api/перевод.swift" перевод-кортежей 362 "$api/Simulator.diff"
wide="$api/FullWidth"
check "$wide/проверка.jsonl" "$wide/ожидание.jsonl" "$wide/перевод.swift" перевод-полной-разрядности 324 "$api/Simulator.diff"
text="$api/Text"
check "$text/проверка.jsonl" "$text/ожидание.jsonl" "$text/перевод.swift" перевод-текста 58 "$api/Simulator.diff"
utf="$api/UTF16"
check "$utf/проверка.jsonl" "$utf/ожидание.jsonl" "$utf/перевод.swift" перевод-utf16 42 "$api/Simulator.diff"
seq="$api/Sequence"
check "$seq/проверка.jsonl" "$seq/ожидание.jsonl" "$seq/перевод.swift" перевод-sequence 864 "$api/Simulator.diff"
collection="$api/Collection"
check "$collection/проверка.jsonl" "$collection/ожидание.jsonl" "$collection/перевод.swift" перевод-collection 354 "$api/Simulator.diff"
edits="$api/Edits"
check "$edits/проверка.jsonl" "$edits/ожидание.jsonl" "$edits/перевод.swift" перевод-edits 192 "$api/Simulator.diff"
dictionary="$api/Dictionary"
check "$dictionary/проверка.jsonl" "$dictionary/ожидание.jsonl" "$dictionary/перевод.swift" перевод-dictionary 260 "$api/Simulator.diff"
optional="$api/Optional"
check "$optional/проверка.jsonl" "$optional/ожидание.jsonl" "$optional/перевод.swift" перевод-optional 447 "$api/Simulator.diff"
mutation="$api/Mutation"
check "$mutation/проверка.jsonl" "$mutation/ожидание.jsonl" "$mutation/перевод.swift" перевод-mutation 705 "$api/Simulator.diff"
set="$api/Set"
check "$set/проверка.jsonl" "$set/ожидание.jsonl" "$set/перевод.swift" перевод-set 644 "$api/Simulator.diff"
