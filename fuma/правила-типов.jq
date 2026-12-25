# Выведено из графов FUMA. Команда выпуска в проверить-создание.sh.
include "запись";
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
  (if ([$v0,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else (if ([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else ([$v1,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) end);
def fuma_add_type($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  [(if ($v1 == "логическое") then true else ($v0)[0] end), (if ($v1 == "пусто") then true else ($v0)[1] end), (if ($v1 == "строка") then true else ($v0)[2] end), (if ($v1 == "целое") then true else ($v0)[3] end)];
def fuma_scalar_names: ["логическое","пусто","строка","целое"];
def fuma_sum_scan($arg):
  (reduce (($arg | map(. as $item1 | (if ($item1)[0] then 1 else (if ($item1)[2] then 1 else (if ($item1)[1] then 0 else (if ($item1)[3] then 0 else 1 end) end) end) end))))[] as $bit ([0]; if ($bit|exact_safe_integer) and ($bit==0 or $bit==1) then .+[.[-1]+$bit] else error("Нужен признак 0 или 1") end)) as $v0 |
  (reduce (($arg | map(. as $item2 | (if ($item2)[1] then 1 else 0 end))))[] as $bit ([0]; if ($bit|exact_safe_integer) and ($bit==0 or $bit==1) then .+[.[-1]+$bit] else error("Нужен признак 0 или 1") end)) as $v1 |
  (reduce (($arg | map(. as $item3 | (if ($item3)[3] then 0 else 1 end))))[] as $bit ([0]; if ($bit|exact_safe_integer) and ($bit==0 or $bit==1) then .+[.[-1]+$bit] else error("Нужен признак 0 или 1") end)) as $v2 |
  [($v0 | map(. as $item4 | ($item4 == 0))), ($v1 | map(. as $item4 | ([0,$item4] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end))), ($v2 | map(. as $item4 | ($item4 == 0)))];
def fuma_guard($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ["переменная", $v1] as $v3 |
  (if ([0,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then ($v0 == ["если", ["меньше", $v3, 0], -1, ["если", ["меньше", $v3, $v2], $v3, -1]]) else false end);
def fuma_optional($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  (if $v0 then 0 else (if $v1 then (if $v2 then (if $v3 then 1 else -1 end) else -1 end) else -1 end) end);
def fuma_prefix($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  (if ([$v0,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then $v0 else $v1 end) as $v4 |
  [$v4, (if ([$v2,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else (if ([$v2,$v4] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then $v3 else false end) end)];
def fuma_paths($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($v0 | map(. as $item3 | ([$item3, [$v1]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)));
def fuma_union($arg):
  ([($arg)[0], ($arg)[1]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v0 |
  [$v0, ($v0 | if type=="array" then to_entries | group_by(.value) | map((map(.key)|min) as $first | .[] | .value=$first) | sort_by(.key) | map(.value) else error("Нужен массив") end)];
def fuma_first($arg):
  ($arg | map(. as $item1 | (if (($item1)[0] == ($item1)[1]) then [($item1)[2]] else [] end)));
def fuma_demand($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if ($v0 == "если") then ["логическое", $v2] else (if $v1 then ["целое", "целое"] else ["любое", "любое"] end) end);
def fuma_integer_arity($arg):
  (if ($arg == "потребовать-диапазон") then 3 else (if ($arg == "побитовое-исключающее-или") then 2 else (if ($arg == "побитовое-или") then 2 else (if ($arg == "побитовое-и") then 2 else (if ($arg == "разделить-неотрицательные-вниз") then 2 else (if ($arg == "разделить-точно") then 2 else (if ($arg == "умножить") then 2 else (if ($arg == "вычесть") then 2 else (if ($arg == "сложить") then 2 else (if ($arg == "меньше") then 2 else 0 end) end) end) end) end) end) end) end) end) end);
def fuma_min_length($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  (if ([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then -1 else (if ($v0 == "префиксные-суммы") then ($v1 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else (if ($v0 == "отобразить") then $v1 else (if ($v0 == "индекс-равных") then $v1 else -1 end) end) end) end);
def fuma_uniform($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($v1 | if type=="array" then all(.[]; .==$v0) else error("Нужен массив") end);
def fuma_fixed($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  true as $v3 |
  (if $v0 then $v3 else (if ($v1 == "массив") then ($v2 | if type=="array" then all(.[]; .==$v3) else error("Нужен массив") end) else false end) end);
def fuma_sources($arg):
  "путь" as $v0 |
  "сборка" as $v1 |
  (if ($arg == []) then false else (if ($arg | if type=="array" then all(.[]; .==$v0) else error("Нужен массив") end) then true else ($arg | if type=="array" then all(.[]; .==$v1) else error("Нужен массив") end) end) end);
def fuma_refine($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if $v0 then true else (if $v1 then true else $v2 end) end);
def fuma_length_kind($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if ($v0 == "с-длиной") then true else (if ($v0 == "строка") then true else (if ($v0 == "массив") then true else (if ($v0 == "объект") then true else (if ($v1 == "массив") then true else (if ($v1 == "варианты-массива") then true else (if ($v1 == "объект") then true else $v2 end) end) end) end) end) end) end);
def fuma_select_types($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  [(if ($v0)[0] then ($v1)[0] else "" end), (if ($v0)[1] then ($v1)[1] else "" end), (if ($v0)[2] then ($v1)[2] else "" end), (if ($v0)[3] then ($v1)[3] else "" end)];
def fuma_accept_variants($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  (if ($v1 == [false, false, false, false]) then false else ([(if ($v1)[0] then ($v0)[0] else false end), (if ($v1)[1] then ($v0)[1] else false end), (if ($v1)[2] then ($v0)[2] else false end), (if ($v1)[3] then ($v0)[3] else false end)] == $v1) end);
def fuma_string_signature($arg):
  (if ($arg == "скаляры-строки") then ["строка", "массив", "целое", "", 1, 1] else (if ($arg == "число-графем") then ["строка", "целое", "", "", 1, 1] else (if ($arg == "в-строку") then ["целое", "строка", "", "", 1, 1] else (if ($arg == "соединить-строки") then ["строка", "строка", "", "строка", 2, 2] else (if ($arg == "разбить-перед-и-после") then ["строка", "массив", "строка", "пара-ASCII", 3, 3] else (if ($arg == "соединить") then ["строка", "строка", "", "повтор", 1, 64] else ["", "", "", "", 0, 0] end) end) end) end) end) end);
def fuma_prefix_indices($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  (if ($v0 == $v1) then (if ($v2 == 1) then ([0,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else false end) else false end);
def fuma_scalar_vector($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  ($arg)[4] as $v4 |
  (if $v0 then (if $v2 then (if $v3 then (if $v4 then ($v1 == 0) else (if ([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else true end) end) else false end) else false end) else false end);
def fuma_guarded_read($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  ($arg)[4] as $v4 |
  (if ($v0 == ["равно", ["длина", ["переменная", $v1]], $v2]) then (if ([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then "" else (if ([$v3,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then $v4 else "" end) end) else "" end);
def fuma_length_condition($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if ([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then "неизвестно" else (if ([$v2,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then "невозможно" else (if ([$v1,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then "невозможно" else (if ($v0 == $v1) then "точно" else "неизвестно" end) end) end) end);
def fuma_exclude_tag($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  (if ($v0 == ["равно", ["переменная", $v1], $v2]) then (if ($v2 == $v3) then false else true end) else false end);
def fuma_input_branch($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if ($v0 == ["равно", ["длина", ["переменная", "вход"]], $v1]) then (if ([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then "оставить" else (if ($v1 == $v2) then "да" else "нет" end) end) else "оставить" end);
def fuma_branch_requirement($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  ($arg)[4] as $v4 |
  (if $v4 then "отказ" else (if $v1 then (if ($v2 == "с-длиной") then "учтено" else (if ($v2 == "массив") then (if ([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then "отказ" else (if ([$v0,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then "отказ" else "учтено" end) end) else "отказ" end) end) else (if ([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then "отказ" else (if ([$v3,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then "вложить" else "отказ" end) end) end) end);
def fuma_type_match($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  ($arg)[4] as $v4 |
  ($v3)[0] as $v5 |
  ($v3)[1] as $v6 |
  ($v3)[2] as $v7 |
  (if $v4 then (if ($v0 == "массив") then (if ($v1 == "массив") then (if ($v2 == "варианты-массива") then true else ($v2 == "массив") end) else (if ($v1 == "объект") then $v6 else false end) end) else (if ($v1 == "строка") then ($v0 == $v2) else false end) end) else (if ($v0 == "JSON") then true else (if ($v1 == "массив") then (if ($v0 == "массив") then (if ($v2 == "варианты-массива") then true else ($v2 == "массив") end) else ($v0 == $v2) end) else (if ($v1 == "объект") then (if $v5 then ($v0 == "объект") else (if ($v0 == "массив") then (if $v6 then true else $v7 end) else false end) end) else (if ($v1 == "строка") then ($v0 == $v2) else false end) end) end) end) end);
def fuma_length_bound($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  (if $v0 then (if ([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then "оставить" else (if ([$v2,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then "оставить" else (if $v3 then "целые" else "позиции" end) end) end) else "оставить" end);
def fuma_mask_class($arg):
  (if ($arg)[0] then "один" else "нет" end) as $v0 |
  (if ($arg)[1] then (if ($v0 == "нет") then "один" else "несколько" end) else $v0 end) as $v1 |
  (if ($arg)[2] then (if ($v1 == "нет") then "один" else "несколько" end) else $v1 end) as $v2 |
  (if ($arg)[3] then (if ($v2 == "нет") then "один" else "несколько" end) else $v2 end) as $v3 |
  $v3;
def fuma_implication($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if $v0 then "ложь" else "истина" end) as $v3 |
  (if ($v1 == $v3) then (if ($v2 == $v3) then "?" else "нет" end) else (if ($v2 == $v3) then "да" else "?" end) end);
def fuma_length_order($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if ($v0 == "равно") then (if ($v1 == "длина") then (if ($v2 == "число") then "прямой" else "нет" end) else (if ($v2 == "длина") then (if ($v1 == "число") then "обратный" else "нет" end) else "нет" end) end) else "нет" end);
def fuma_result_walk($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if ($v0 == "если") then (if $v1 then [1, -1] else [2, 2] end) else (if ($v0 == "массив") then (if $v2 then [1, -1] else [0, 0] end) else [0, 0] end) end);
def fuma_and_bound($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  (if ([$v0,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then -1 else (if ([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then -1 else $v1 end) end) as $v4 |
  (if ([$v2,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then -1 else (if ([$v3,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then -1 else $v3 end) end) as $v5 |
  (if ([$v4,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then $v5 else (if ([$v5,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then $v4 else (if ([$v4,$v5] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then $v4 else $v5 end) end) end);
def fuma_paired_differences($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  ([$v0,$v1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) as $v4 |
  ([$v2,$v3] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) as $v5 |
  (if ([$v4,$v5] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then [$v4, $v5] else [$v5, $v4] end);
def fuma_successor_bounds($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  [($v0 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($v1 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)];
def fuma_mask_indices($arg):
  ($arg)[0] as $v0 |
  ([($arg)[3],$v0] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) as $v1 |
  ([$v1,($arg)[1]] | if all(.[]; exact_safe_integer and .>=0 and .<=65535) then . as $ab | reduce range(16) as $bit (0; pow(2;$bit) as $p | . + $p*(($ab[0]/$p|floor)%2)*(($ab[1]/$p|floor)%2)) else error("Нужны две беззнаковые 16-битные маски") end) as $v2 |
  ([$v0,($arg)[2]] | if all(.[]; exact_safe_integer and .>=0 and .<=65535) then . as $ab | reduce range(16) as $bit (0; pow(2;$bit) as $p | . + $p*(($ab[0]/$p|floor)%2)*(($ab[1]/$p|floor)%2)) else error("Нужны две беззнаковые 16-битные маски") end) as $v3 |
  [([$v1,$v2] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), $v2, ([$v0,$v3] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), $v3];
def fuma_value_result($arg):
  (if ($arg == "байтов-JSON") then "целое" else (if ($arg == "не-null") then "логическое" else (if ($arg == "допустимый-граф-JSON") then "логическое" else "" end) end) end);
def fuma_length_operand($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  (if ($v0 == "равно") then (if ($v1 == $v2) then 0 else (if $v1 then 2 else 1 end) end) else 0 end);
def fuma_prefix_boundary($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  ($arg)[4] as $v4 |
  ($v0)[0] as $v5 |
  ($v0)[1] as $v6 |
  ($v0)[2] as $v7 |
  ($v0)[3] as $v8 |
  (if $v7 then true else (if ([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then true else ([$v8,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) end) as $v9 |
  (if $v9 then $v8 else ([$v8,$v1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) end) as $v10 |
  (if $v7 then $v5 else ($v5 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) end) as $v11 |
  [$v11, $v6, true, $v10] as $v12 |
  [$v11, $v6, false, $v10] as $v13 |
  (if $v7 then $v0 else (if $v9 then $v12 else (if ([$v2,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then $v13 else (if ($v2 == $v3) then (if $v4 then (if ($v1 == $v8) then [$v11, $v11, false, $v10] else $v13 end) else $v12 end) else $v12 end) end) end) end);
def fuma_equal_length_terms($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ([$v0, $v1] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v2 |
  ([$v2,$v0] | if all(.[]; type=="array" and all(.[];type=="string")) then (reduce .[1][] as $key ({}; .[$key]+=1)) as $counts | .[0] | map($counts[.] // 0) else error("Нужны массивы имён") end) as $v3 |
  ([$v2,$v1] | if all(.[]; type=="array" and all(.[];type=="string")) then (reduce .[1][] as $key ({}; .[$key]+=1)) as $counts | .[0] | map($counts[.] // 0) else error("Нужны массивы имён") end) as $v4 |
  ($v3 == $v4);
def fuma_can_increment($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  (if ([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else (if ([$v0,-9007199254740990] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else ([$v1,9007199254740990] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) end);
def fuma_length_group($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  true as $v2 |
  (if ($v0 == []) then false else (if ($v0 == $v1) then ($v0 | if type=="array" then all(.[]; .==$v2) else error("Нужен массив") end) else false end) end);
def fuma_partial_lengths($arg):
  $arg as $v0 |
  true as $v1 |
  false as $v2 |
  ($v0 | map(. as $item4 | (($item4)[0] == ($item4)[1]))) as $v3 |
  ($v0 | map(. as $item5 | (if ([($item5)[0],0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else (if (($item5)[0] == ($item5)[1]) then false else true end) end))) as $v4 |
  (if ($v4 | if type=="array" then all(.[]; .==$v2) else error("Нужен массив") end) then (if ($v3 | if type=="array" then all(.[]; .==$v1) else error("Нужен массив") end) then "да" else "?" end) else "нет" end);
def fuma_length_witness($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($v2 | map(. as $item4 | ($item4 == $v1))) as $v3 |
  true as $v4 |
  false as $v5 |
  (if ([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then $v0 else (if ($v2 == []) then -1 else (if ($v3 | if type=="array" then all(.[]; .==$v4) else error("Нужен массив") end) then $v1 else (if ($v3 | if type=="array" then all(.[]; .==$v5) else error("Нужен массив") end) then $v0 else -1 end) end) end) end);
def fuma_shape_step($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  (if ([$v0,1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then 0 else (if ([$v1,1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then 0 else (if ([64,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then 0 else (if ([64,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then 0 else (if ([64,([$v0,$v1] | if all(.[]; exact_safe_integer) and ((.[0]*.[1])|fabs<=9007199254740991) then .[0]*.[1] else error("Нужно точное целое произведение") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then 0 else ([$v0,$v1] | if all(.[]; exact_safe_integer) and ((.[0]*.[1])|fabs<=9007199254740991) then .[0]*.[1] else error("Нужно точное целое произведение") end) end) end) end) end) end);
def fuma_shape_extensions($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($v0 | map(. as $item3 | ($v1 | map(. as $item4 | ([$item3, [$item4]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)))));
def fuma_vector_bounds($arg):
  $arg as $v0 |
  ($v0 | map(. as $item2 | (if ([($item2)[0],($item2)[1]] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then ($item2)[0] else ($item2)[1] end)));
def fuma_vector_fits($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  true as $v2 |
  ($v1 | map(. as $item4 | (if ([($item4)[1],0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else (if ([($item4)[0],($item4)[1]] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else true end) end))) as $v3 |
  (if $v0 then (if ($v1 == []) then false else ($v3 | if type=="array" then all(.[]; .==$v2) else error("Нужен массив") end) end) else false end);
def fuma_choose_arm($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($v1 | map(. as $item3 | (if ($item3 == []) then true else ($item3 == $v0) end))) as $v2 |
  (([$v2, [true]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) | if type=="array" then to_entries | group_by(.value) | map((map(.key)|min) as $first | .[] | .value=$first) | sort_by(.key) | map(.value) else error("Нужен массив") end);
def fuma_possible_arms($arg):
  ($arg | map(. as $item1 | (if (($item1)[1] == "нет") then -1 else ($item1)[0] end)));
def fuma_length_mask($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($v2 | map(. as $item4 | (($item4 == $v0) == $v1)));
def fuma_object_modes($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  [$v2, $v3] as $v4 |
  (if $v0 then (if ($v1 == "равно") then (if ($v4 == ["вход", "пустой объект"]) then true else ($v4 == ["пустой объект", "вход"]) end) else false end) else false end);
def fuma_translation_status($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  (if ($v0 == $v1) then (if ($v2 == "checked") then (if ($v3 == "none") then "checked" else (if ($v3 == "proved") then "checked" else "dynamic" end) end) else "dynamic" end) else "dynamic" end);
def fuma_root_status($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  (if $v0 then (if $v1 then "checked" else "conditional" end) else "dynamic" end);
def fuma_range_contains($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  (if ([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else (if ([$v0,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else (if ([$v3,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else true end) end) end);
def fuma_valid_bounds($arg):
  ($arg)[0] as $v0 |
  [($arg)[1], ($arg)[2]] as $v1 |
  ($arg)[3] as $v2 |
  ($arg)[4] as $v3 |
  (if ($v1 == ["нет", "нет"]) then true else (if $v0 then (if ($v1 == ["целое", "целое"]) then (if ([$v3,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then false else true end) else false end) else false end) end);
def fuma_intersect_bounds($arg):
  ($arg)[0] as $v0 |
  ($arg)[1] as $v1 |
  ($arg)[2] as $v2 |
  ($arg)[3] as $v3 |
  (if ([$v0,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then $v2 else $v0 end) as $v4 |
  (if ([$v1,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) then $v1 else $v3 end) as $v5 |
  [$v4, $v5, ([$v5,$v4] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)];
def fuma_fixed_stream: true;
