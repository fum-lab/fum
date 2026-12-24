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
def fuma_add_type($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  [(if ($v1 == "логическое") then true else ($v0)[0] end), (if ($v1 == "пусто") then true else ($v0)[1] end), (if ($v1 == "строка") then true else ($v0)[2] end), (if ($v1 == "целое") then true else ($v0)[3] end)];
def fuma_sum_step($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  (if ($v1 == "целое") then "целое" else (if ($v1 == "пусто") then "пусто" else "ошибка-суммы" end) end) as $v2 |
  (if ($v0 == "целое") then $v2 else (if ($v0 == "пусто") then (if ($v2 == "ошибка-суммы") then "ошибка-суммы" else "пусто" end) else "ошибка-суммы" end) end);
