# Выведено из графов FUMA. Команда выпуска в проверить-создание.sh.
def fuma_branch($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if ($v0 == "логическое") then (if ($v1 == $v2) then $v1 else "разные-типы" end) else "ошибка-условия" end);
def fuma_binary($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if ([$v1, $v2] == ["целое", "целое"]) then (if ($v0 == "меньше") then "логическое" else "целое" end) else "ошибка-аргумента" end);
def fuma_index($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if ($v0 < 0) then false else (if ($v1 < $v0) then false else ($v1 < $v2) end) end);
