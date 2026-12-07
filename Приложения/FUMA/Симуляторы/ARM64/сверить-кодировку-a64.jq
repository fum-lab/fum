# Читает каталог --формы. Поиск по слову или сборка по пути и значениям полей.
include "кодировка-a64" {search:"./"};
$ARGS.named as $args
| if ($args | has("names")) and (($args | has("words")) | not)
  then error("Имена форм требуют пакет слов")
  elif ($args | has("fields")) then
    if (($args | has("path")) and ($args | has("word") or has("words") or has("names") | not))
    then encodeA64Word($args.path; $args.fields)
    else error("Для сборки нужны поля и путь без word и words") end
  elif ($args | has("words")) then
    if ($args | has("path") or has("word")) or ($args.words | length) != 1
    then error("Нужен один JSON-массив слов без аргументов word и path")
    elif ($args | has("names")) then
      $args.names as $names
      | if ($names | type) != "array" or ($args.words[0] | type) != "array"
           or ($names | length) != ($args.words[0] | length)
           or any($names[]; type != "string" or length == 0)
        then error("Каждому слову нужно одно имя формы")
        else matchA64Words($args.words[0])
          | {"кодировки": (to_entries | map(
               $names[.key] as $name | .value as $match
               | [$match."совпадения"[] | select(."путь"[-1] == $name)]
               | if length != 1 then error("Неоднозначная форма " + $name)
                 else .[0] + {"слово":$match."слово","источник":$match."источник"} end))}
        end
    else matchA64Words($args.words[0]) end
  elif ($args | has("path")) then decodeA64Word($args.path; $args.word)
  else matchA64Word($args.word) end
