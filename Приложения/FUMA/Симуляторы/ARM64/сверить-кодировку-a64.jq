# Читает каталог --формы. Аргумент word — восьмиразрядное шестнадцатеричное слово.
include "кодировка-a64" {search:"./"};
if ($ARGS.named | has("path")) then decodeA64Word($ARGS.named.path; $word) else matchA64Word($word) end
