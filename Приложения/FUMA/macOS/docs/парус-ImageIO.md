# Два кадра GIF через файловый API ImageIO

![Парус на закате и ночью](парус.gif)

Для теста нарисованы две сцены размером 480 × 264. FUMA открывает GIF по файловому URL, выбирает кадры 0 и 1 и записывает два PNG. Из тех же сигнатур получена отдельная программа Swift. Оба запуска используют один поток из 15 запросов. Файлы первого запуска перед вторым перемещаются в подкаталог.

На arm64 с SDK macOS 27.3 совпали все ответы без номера процесса и оба файла целиком. Независимое декодирование GIF и PNG через ImageMagick подтвердило совпадение 253 440 пикселей RGBA8. Проверка касается этой пары кадров.

## Повторение

В Bash из корня проекта задайте `tool`, `out` и `probe` по [примеру записи PNG](запись-PNG.md). Для проверки пикселей нужна команда `magick` из ImageMagick.

```bash
set -eu
set -o pipefail
dir=$(mktemp -d /private/tmp/fuma-png.XXXXXXXX)
input="$dir/вход"
cp Приложения/FUMA/macOS/docs/парус.gif "$dir/sail.gif"
jq -c --arg dir "$dir" 'if (."операция"|startswith("CoreFoundation.CFURLCreateWithFileSystemPath(")) then ."аргументы"."2" |= (($dir + "/" + fromjson)|tojson) else . end' > "$input" <<'REQUESTS'
{"id":"0","операция":"CoreFoundation.kCFAllocatorSystemDefault() get","аргументы":{"сохранить":"a"}}
{"id":"1","операция":"CoreFoundation.CFURLPathStyle.cfurlposixPathStyle()","аргументы":{"сохранить":"p"}}
{"id":"2","операция":"CoreFoundation.CFURLCreateWithFileSystemPath(CFAllocator,CFString,CFURLPathStyle,Bool)","аргументы":{"1":"@!a","2":"\"sail.gif\"","3":"@p","4":"false","сохранить":"g"}}
{"id":"3","операция":"ImageIO.CGImageSourceCreateWithURL(CoreFoundation.CFURL,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!g","2":"null","сохранить":"src"}}
{"id":"4","операция":"ImageIO.CGImageSourceGetCount(CGImageSource)","аргументы":{"1":"@!src"}}
{"id":"5","операция":"CoreFoundation.CFURLCreateWithFileSystemPath(CFAllocator,CFString,CFURLPathStyle,Bool)","аргументы":{"1":"@!a","2":"\"frame0.png\"","3":"@p","4":"false","сохранить":"u0"}}
{"id":"6","операция":"ImageIO.CGImageSourceCreateImageAtIndex(CGImageSource,Int,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!src","2":"0","3":"null","сохранить":"c0"}}
{"id":"7","операция":"ImageIO.CGImageDestinationCreateWithURL(CoreFoundation.CFURL,CoreFoundation.CFString,Int,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!u0","2":"\"public.png\"","3":"1","4":"null","сохранить":"w0"}}
{"id":"8","операция":"ImageIO.CGImageDestinationAddImage(CGImageDestination,CoreGraphics.CGImage,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!w0","2":"@!c0","3":"null"}}
{"id":"9","операция":"ImageIO.CGImageDestinationFinalize(CGImageDestination)","аргументы":{"1":"@!w0"}}
{"id":"10","операция":"CoreFoundation.CFURLCreateWithFileSystemPath(CFAllocator,CFString,CFURLPathStyle,Bool)","аргументы":{"1":"@!a","2":"\"frame1.png\"","3":"@p","4":"false","сохранить":"u1"}}
{"id":"11","операция":"ImageIO.CGImageSourceCreateImageAtIndex(CGImageSource,Int,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!src","2":"1","3":"null","сохранить":"c1"}}
{"id":"12","операция":"ImageIO.CGImageDestinationCreateWithURL(CoreFoundation.CFURL,CoreFoundation.CFString,Int,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!u1","2":"\"public.png\"","3":"1","4":"null","сохранить":"w1"}}
{"id":"13","операция":"ImageIO.CGImageDestinationAddImage(CGImageDestination,CoreGraphics.CGImage,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!w1","2":"@!c1","3":"null"}}
{"id":"14","операция":"ImageIO.CGImageDestinationFinalize(CGImageDestination)","аргументы":{"1":"@!w1"}}
REQUESTS
sdk=$(xcrun --show-sdk-path)
target=$(jq -er '."цель"' "$out/реестр.json")
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
jq -s '[.[]."операция" | select(. != "освободить-значение")] | unique' "$input" > "$dir/ключи.json"
"$tool" --собрать-sdk "$out" "$probe" "$dir/код" "$dir/ключи.json"
sed -n '/^public enum ОшибкаКомандногоИсполнения:/,/^}/p' "$src/КомандноеИсполнение.swift" > "$dir/main.swift"
echo 'try await ПотокНативныхВызовов.обслужить(аргументы: Array(CommandLine.arguments.dropFirst()))' >> "$dir/main.swift"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -sdk "$sdk" -target "$target" -module-cache-path "$probe/.cache")
xcrun swiftc "${flags[@]}" "$src/КаталогAPI.swift" "$src/ПотокНативныхВызовов.swift" "$dir"/код/*.swift "$dir/main.swift" -o "$dir/fum"
n=$(jq length "$dir/ключи.json")
jq -cn --argjson n "$n" 'range(0;$n;32) | {id:tostring,"операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$dir/fum" --поток-нативных-вызовов |
  jq -es --slurpfile keys "$dir/ключи.json" '([.[] | ."результат" | fromjson | ."функции"[]."операция"]|sort) == $keys[0]'
"$dir/fum" --перевести-вызовы-в-swift < "$input" > "$dir/перевод.swift"
xcrun swiftc "${flags[@]}" "$dir/перевод.swift" -o "$dir/перевод"
"$dir/fum" --поток-нативных-вызовов < "$input" | jq -cS 'del(."процесс")' > "$dir/ответ"
cd "$dir"
jq -se 'length==15 and all(.[];has("результат")) and .[4]."результат"=="2" and .[9]."результат"=="true" and .[14]."результат"=="true"' ответ
mkdir FUMA
mv frame0.png frame1.png FUMA/
./перевод <вход | jq -cS 'del(."процесс")' | cmp ответ -
for i in 0 1; do
  cmp "FUMA/frame$i.png" "frame$i.png"
  magick "sail.gif[$i]" -depth 8 RGBA:"$i.rgba"
  test "$(wc -c < "$i.rgba")" -eq 506880
  magick "frame$i.png" -depth 8 RGBA:- | cmp "$i.rgba" -
done
printf 'PNG из FUMA в %s/FUMA\n' "$dir"
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 12:10:14 MSK -->
<!-- content-sha256: sha256:554857504a5843dee3f7b33f63c33f0080c6a58cbd61731e85ce329686a5d9cb -->
<!-- FUM-MD-RECENCY:END -->
