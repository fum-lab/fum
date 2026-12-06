# Читает каталог --формы. Аргументы: --arg word СЛОВО или --slurpfile words ФАЙЛ.
include "кодировка-a64" {search:"./"};
$ARGS.named as $args
| if ($args | has("words")) then
    if ($args | has("path") or has("word")) or ($args.words | length) != 1
    then error("Нужен один JSON-массив слов без аргументов word и path")
    else matchA64Words($args.words[0]) end
  elif ($args | has("path")) then decodeA64Word($args.path; $args.word)
  else matchA64Word($args.word) end
