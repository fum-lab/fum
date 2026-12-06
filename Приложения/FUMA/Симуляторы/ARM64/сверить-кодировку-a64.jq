# Читает каталог --формы. Поиск по слову или сборка по пути и значениям полей.
include "кодировка-a64" {search:"./"};
$ARGS.named as $args
| if ($args | has("fields")) then
    if (($args | has("path")) and ($args | has("word") or has("words") | not))
    then encodeA64Word($args.path; $args.fields)
    else error("Для сборки нужны поля и путь без word и words") end
  elif ($args | has("words")) then
    if ($args | has("path") or has("word")) or ($args.words | length) != 1
    then error("Нужен один JSON-массив слов без аргументов word и path")
    else matchA64Words($args.words[0]) end
  elif ($args | has("path")) then decodeA64Word($args.path; $args.word)
  else matchA64Word($args.word) end
