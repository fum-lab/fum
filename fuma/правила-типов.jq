# Выведено из графов FUMA. Команда выпуска в проверить-создание.sh.
include "запись";
def checked_array: if type=="array" then . else error("Нужен массив") end;
def checked_prefixes:
  reduce .[] as $x ({sum:0,unknown:false,items:[0]};
    (if $x==null then .unknown=true
     elif ($x|exact_safe_integer) and ((.sum+$x)|fabs)<=9007199254740991 then .sum+=$x
     else error("Неточная префиксная сумма") end) |
    .items+=[if .unknown then null else .sum end]) | .items;
def checked_item($i): if type=="array" and $i>=0 and $i<length then .[$i] else error("Индекс вне массива правила типов") end;
def checked_condition: if type=="boolean" then . else error("Условие графа должно быть логическим") end;
def fuma_empty_accumulator($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v1,""] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | $item3) else error("Свёртка требует массив") end) as $v2 |
  ([$v1,false] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | true) else error("Свёртка требует массив") end) as $v3 |
  ([$v1,$v3] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | (if (($item5 == $v2) | checked_condition) then $state5 else false end)) else error("Свёртка требует массив") end) as $v4 |
  (if ($v0 | checked_condition) then $v4 else false end) as $v5 |
  [$v5, (if ($v5 | checked_condition) then $v2 else "" end)];
def fuma_branch($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (($v0 == "логическое") | checked_condition) then (if (($v1 == $v2) | checked_condition) then $v1 else "разные-типы" end) else "ошибка-условия" end);
def fuma_binary($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (([$v1, $v2] == ["целое", "целое"]) | checked_condition) then (if (($v0 == "меньше") | checked_condition) then "логическое" else "целое" end) else "ошибка-аргумента" end);
def fuma_index($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (([$v0,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else ([$v1,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) end);
def fuma_add_type($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  [(if (($v1 == "логическое") | checked_condition) then true else ($v0 | checked_item(0)) end), (if (($v1 == "пусто") | checked_condition) then true else ($v0 | checked_item(1)) end), (if (($v1 == "строка") | checked_condition) then true else ($v0 | checked_item(2)) end), (if (($v1 == "целое") | checked_condition) then true else ($v0 | checked_item(3)) end)];
def fuma_scalar_names: ["логическое","пусто","строка","целое"];
def fuma_sum_scan($arg):
  (($arg | checked_array | map(. as $item1 | (if (($item1 | checked_item(0)) | checked_condition) then 1 else (if (($item1 | checked_item(2)) | checked_condition) then 1 else (if (($item1 | checked_item(1)) | checked_condition) then 0 else (if (($item1 | checked_item(3)) | checked_condition) then 0 else 1 end) end) end) end))) | checked_array | checked_prefixes) as $v0 |
  (($arg | checked_array | map(. as $item2 | (if (($item2 | checked_item(1)) | checked_condition) then 1 else 0 end))) | checked_array | checked_prefixes) as $v1 |
  (($arg | checked_array | map(. as $item3 | (if (($item3 | checked_item(3)) | checked_condition) then 0 else 1 end))) | checked_array | checked_prefixes) as $v2 |
  [($v0 | checked_array | map(. as $item4 | ($item4 == 0))), ($v1 | checked_array | map(. as $item4 | ([0,$item4] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end))), ($v2 | checked_array | map(. as $item4 | ($item4 == 0)))];
def fuma_guard($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ["переменная", $v1] as $v3 |
  (if (([0,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ($v0 == ["если", ["меньше", $v3, 0], -1, ["если", ["меньше", $v3, $v2], $v3, -1]]) else false end);
def fuma_optional($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if ($v0 | checked_condition) then 0 else (if ($v1 | checked_condition) then (if ($v2 | checked_condition) then (if ($v3 | checked_condition) then 1 else -1 end) else -1 end) else -1 end) end);
def fuma_prefix($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if (([$v0,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v0 else $v1 end) as $v4 |
  [$v4, (if (([$v2,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (([$v2,$v4] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v3 else false end) end)];
def fuma_paths($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v0 | checked_array | map(. as $item3 | ([$item3, [$v1]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)));
def fuma_union($arg):
  ([($arg | checked_item(0)), ($arg | checked_item(1))] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v0 |
  [$v0, ($v0 | if type=="array" then to_entries | group_by(.value) | map((map(.key)|min) as $first | .[] | .value=$first) | sort_by(.key) | map(.value) else error("Нужен массив") end)];
def fuma_first($arg):
  ($arg | checked_array | map(. as $item1 | (if ((($item1 | checked_item(0)) == ($item1 | checked_item(1))) | checked_condition) then [($item1 | checked_item(2))] else [] end)));
def fuma_demand($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (($v0 == "если") | checked_condition) then ["логическое", $v2] else (if ($v1 | checked_condition) then ["целое", "целое"] else ["любое", "любое"] end) end);
def fuma_integer_arity($arg):
  (if (($arg == "разделить-точно") | checked_condition) then 2 else (if (($arg == "умножить") | checked_condition) then 2 else (if (($arg == "вычесть") | checked_condition) then 2 else (if (($arg == "сложить") | checked_condition) then 2 else (if (($arg == "меньше") | checked_condition) then 2 else 0 end) end) end) end) end) as $v0 |
  (if (($arg == "потребовать-диапазон") | checked_condition) then 3 else (if (($arg == "побитовое-исключающее-или") | checked_condition) then 2 else (if (($arg == "побитовое-или") | checked_condition) then 2 else (if (($arg == "побитовое-и") | checked_condition) then 2 else (if (($arg == "разделить-неотрицательные-вниз") | checked_condition) then 2 else $v0 end) end) end) end) end);
def fuma_min_length($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (if (([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else (if (($v0 == "префиксные-суммы") | checked_condition) then ($v1 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else (if (($v0 == "отобразить") | checked_condition) then $v1 else (if (($v0 == "индекс-равных") | checked_condition) then $v1 else -1 end) end) end) end);
def fuma_uniform($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v1 | if type=="array" then all(.[]; .==$v0) else error("Нужен массив") end);
def fuma_fixed($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  true as $v3 |
  (if ($v0 | checked_condition) then $v3 else (if (($v1 == "массив") | checked_condition) then ($v2 | if type=="array" then all(.[]; .==$v3) else error("Нужен массив") end) else false end) end);
def fuma_sources($arg):
  "путь" as $v0 |
  "сборка" as $v1 |
  (if (($arg == []) | checked_condition) then false else (if (($arg | if type=="array" then all(.[]; .==$v0) else error("Нужен массив") end) | checked_condition) then true else ($arg | if type=="array" then all(.[]; .==$v1) else error("Нужен массив") end) end) end);
def fuma_refine($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if ($v0 | checked_condition) then true else (if ($v1 | checked_condition) then true else $v2 end) end);
def fuma_length_kind($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (($v0 == "с-длиной") | checked_condition) then true else (if (($v0 == "строка") | checked_condition) then true else (if (($v0 == "массив") | checked_condition) then true else (if (($v0 == "объект") | checked_condition) then true else (if (($v1 == "массив") | checked_condition) then true else (if (($v1 == "варианты-массива") | checked_condition) then true else (if (($v1 == "объект") | checked_condition) then true else $v2 end) end) end) end) end) end) end);
def fuma_select_types($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  [(if (($v0 | checked_item(0)) | checked_condition) then ($v1 | checked_item(0)) else "" end), (if (($v0 | checked_item(1)) | checked_condition) then ($v1 | checked_item(1)) else "" end), (if (($v0 | checked_item(2)) | checked_condition) then ($v1 | checked_item(2)) else "" end), (if (($v0 | checked_item(3)) | checked_condition) then ($v1 | checked_item(3)) else "" end)];
def fuma_accept_variants($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (if (($v1 == [false, false, false, false]) | checked_condition) then false else ([(if (($v1 | checked_item(0)) | checked_condition) then ($v0 | checked_item(0)) else false end), (if (($v1 | checked_item(1)) | checked_condition) then ($v0 | checked_item(1)) else false end), (if (($v1 | checked_item(2)) | checked_condition) then ($v0 | checked_item(2)) else false end), (if (($v1 | checked_item(3)) | checked_condition) then ($v0 | checked_item(3)) else false end)] == $v1) end);
def fuma_string_signature($arg):
  (if (($arg == "скаляры-строки") | checked_condition) then ["строка", "массив", "целое", "", 1, 1] else (if (($arg == "число-графем") | checked_condition) then ["строка", "целое", "", "", 1, 1] else (if (($arg == "в-строку") | checked_condition) then ["целое", "строка", "", "", 1, 1] else (if (($arg == "соединить-строки") | checked_condition) then ["строка", "строка", "", "строка", 2, 2] else (if (($arg == "разбить-перед-и-после") | checked_condition) then ["строка", "массив", "строка", "пара-ASCII", 3, 3] else (if (($arg == "соединить") | checked_condition) then ["строка", "строка", "", "повтор", 1, 64] else ["", "", "", "", 0, 0] end) end) end) end) end) end);
def fuma_prefix_indices($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if (($v0 == $v1) | checked_condition) then (if (($v2 == 1) | checked_condition) then ([0,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else false end) else false end);
def fuma_scalar_vector($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  (if ($v0 | checked_condition) then (if ($v2 | checked_condition) then (if ($v3 | checked_condition) then (if ($v4 | checked_condition) then ($v1 == 0) else (if (([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else true end) end) else false end) else false end) else false end);
def fuma_redundant_positions($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v1,(if (([$v0,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else true end)] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if ($state3 | checked_condition) then (if (($item3 | checked_item(1)) | checked_condition) then (if (([($item3 | checked_item(0)),0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else ([($item3 | checked_item(0)),$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) else false end) else false end)) else error("Свёртка требует массив") end);
def fuma_guarded_read($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  (if (($v0 == ["равно", ["длина", ["переменная", $v1]], $v2]) | checked_condition) then (if (([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "" else (if (([$v3,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v4 else "" end) end) else "" end);
def fuma_length_condition($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "неизвестно" else (if (([$v2,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "невозможно" else (if (([$v1,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "невозможно" else (if (($v0 == $v1) | checked_condition) then "точно" else "неизвестно" end) end) end) end);
def fuma_exclude_tag($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if (($v0 == ["равно", ["переменная", $v1], $v2]) | checked_condition) then (if (($v2 == $v3) | checked_condition) then false else true end) else false end);
def fuma_input_branch($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (($v0 == ["равно", ["длина", ["переменная", "вход"]], $v1]) | checked_condition) then (if (([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "оставить" else (if (($v1 == $v2) | checked_condition) then "да" else "нет" end) end) else "оставить" end);
def fuma_branch_requirement($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  (if ($v4 | checked_condition) then "отказ" else (if ($v1 | checked_condition) then (if (($v2 == "с-длиной") | checked_condition) then "учтено" else (if (($v2 == "массив") | checked_condition) then (if (([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "отказ" else (if (([$v0,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "отказ" else "учтено" end) end) else "отказ" end) end) else (if (([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "отказ" else (if (([$v3,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "вложить" else "отказ" end) end) end) end);
def fuma_type_match($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($v3 | checked_item(0)) as $v5 |
  ($v3 | checked_item(1)) as $v6 |
  ($v3 | checked_item(2)) as $v7 |
  (if ($v4 | checked_condition) then (if (($v0 == "массив") | checked_condition) then (if (($v1 == "массив") | checked_condition) then (if (($v2 == "варианты-массива") | checked_condition) then true else ($v2 == "массив") end) else (if (($v1 == "объект") | checked_condition) then $v6 else false end) end) else (if (($v1 == "строка") | checked_condition) then ($v0 == $v2) else false end) end) else (if (($v0 == "JSON") | checked_condition) then true else (if (($v1 == "массив") | checked_condition) then (if (($v0 == "массив") | checked_condition) then (if (($v2 == "варианты-массива") | checked_condition) then true else ($v2 == "массив") end) else ($v0 == $v2) end) else (if (($v1 == "объект") | checked_condition) then (if ($v5 | checked_condition) then ($v0 == "объект") else (if (($v0 == "массив") | checked_condition) then (if ($v6 | checked_condition) then true else $v7 end) else false end) end) else (if (($v1 == "строка") | checked_condition) then ($v0 == $v2) else false end) end) end) end) end);
def fuma_length_bound($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if ($v0 | checked_condition) then (if (([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "оставить" else (if (([$v2,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "оставить" else (if ($v3 | checked_condition) then "целые" else "позиции" end) end) end) else "оставить" end);
def fuma_mask_class($arg):
  (if (($arg | checked_item(0)) | checked_condition) then "один" else "нет" end) as $v0 |
  (if (($arg | checked_item(1)) | checked_condition) then (if (($v0 == "нет") | checked_condition) then "один" else "несколько" end) else $v0 end) as $v1 |
  (if (($arg | checked_item(2)) | checked_condition) then (if (($v1 == "нет") | checked_condition) then "один" else "несколько" end) else $v1 end) as $v2 |
  (if (($arg | checked_item(3)) | checked_condition) then (if (($v2 == "нет") | checked_condition) then "один" else "несколько" end) else $v2 end) as $v3 |
  $v3;
def fuma_implication($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if ($v0 | checked_condition) then "ложь" else "истина" end) as $v3 |
  (if (($v1 == $v3) | checked_condition) then (if (($v2 == $v3) | checked_condition) then "?" else "нет" end) else (if (($v2 == $v3) | checked_condition) then "да" else "?" end) end);
def fuma_length_order($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (($v1 == "длина-поля") | checked_condition) then 3 else (if (($v1 == "длина") | checked_condition) then 2 else (if (($v1 == "переменная") | checked_condition) then 2 else (if (($v1 == "число") | checked_condition) then 1 else 0 end) end) end) end) as $v3 |
  (if (($v2 == "длина-поля") | checked_condition) then 3 else (if (($v2 == "длина") | checked_condition) then 2 else (if (($v2 == "переменная") | checked_condition) then 2 else (if (($v2 == "число") | checked_condition) then 1 else 0 end) end) end) end) as $v4 |
  (if (($v0 == "равно") | checked_condition) then (if (($v3 == 0) | checked_condition) then "нет" else (if (($v4 == 0) | checked_condition) then "нет" else (if (([$v4,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "прямой" else (if (([$v3,$v4] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "обратный" else "нет" end) end) end) end) else "нет" end);
def fuma_result_walk($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (($v0 == "если") | checked_condition) then (if ($v1 | checked_condition) then [1, -1] else [2, 2] end) else (if (($v0 == "массив") | checked_condition) then (if ($v2 | checked_condition) then [1, -1] else [0, 0] end) else (if (($v0 == "равно") | checked_condition) then (if ($v1 | checked_condition) then [1, 2] else [0, 0] end) else [0, 0] end) end) end);
def fuma_and_bound($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if (([$v0,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else (if (([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else $v1 end) end) as $v4 |
  (if (([$v2,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else (if (([$v3,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else $v3 end) end) as $v5 |
  (if (([$v4,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v5 else (if (([$v5,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v4 else (if (([$v4,$v5] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v4 else $v5 end) end) end);
def fuma_paired_differences($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ([$v0,$v1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) as $v4 |
  ([$v2,$v3] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) as $v5 |
  (if (([$v4,$v5] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then [$v4, $v5] else [$v5, $v4] end);
def fuma_mask_indices($arg):
  ($arg | checked_item(0)) as $v0 |
  ([($arg | checked_item(3)),$v0] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) as $v1 |
  ([$v1,($arg | checked_item(1))] | if all(.[]; exact_safe_integer and .>=0 and .<=65535) then . as $ab | reduce range(16) as $bit (0; pow(2;$bit) as $p | . + $p*(($ab[0]/$p|floor)%2)*(($ab[1]/$p|floor)%2)) else error("Нужны две беззнаковые 16-битные маски") end) as $v2 |
  ([$v0,($arg | checked_item(2))] | if all(.[]; exact_safe_integer and .>=0 and .<=65535) then . as $ab | reduce range(16) as $bit (0; pow(2;$bit) as $p | . + $p*(($ab[0]/$p|floor)%2)*(($ab[1]/$p|floor)%2)) else error("Нужны две беззнаковые 16-битные маски") end) as $v3 |
  [([$v1,$v2] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), $v2, ([$v0,$v3] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), $v3];
def fuma_value_result($arg):
  (if (($arg == "байтов-JSON") | checked_condition) then "целое" else (if (($arg == "не-null") | checked_condition) then "логическое" else (if (($arg == "допустимый-граф-JSON") | checked_condition) then "логическое" else (if (($arg == "это-целое") | checked_condition) then "логическое" else (if (($arg == "код-вида") | checked_condition) then "целое" else "" end) end) end) end) end);
def fuma_length_operand($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (($v0 == "равно") | checked_condition) then (if (($v1 == $v2) | checked_condition) then 0 else (if ($v1 | checked_condition) then 2 else 1 end) end) else 0 end);
def fuma_prefix_boundary($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($v0 | checked_item(0)) as $v5 |
  ($v0 | checked_item(1)) as $v6 |
  ($v0 | checked_item(2)) as $v7 |
  ($v0 | checked_item(3)) as $v8 |
  (if ($v7 | checked_condition) then true else (if (([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then true else ([$v8,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) end) as $v9 |
  (if ($v9 | checked_condition) then $v8 else ([$v8,$v1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) end) as $v10 |
  (if ($v7 | checked_condition) then $v5 else ($v5 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) end) as $v11 |
  [$v11, $v6, true, $v10] as $v12 |
  [$v11, $v6, false, $v10] as $v13 |
  (if ($v7 | checked_condition) then $v0 else (if ($v9 | checked_condition) then $v12 else (if (([$v2,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v13 else (if (($v2 == $v3) | checked_condition) then (if ($v4 | checked_condition) then (if (($v1 == $v8) | checked_condition) then [$v11, $v11, false, $v10] else $v13 end) else $v12 end) else $v12 end) end) end) end);
def fuma_equal_length_terms($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v0, $v1] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v2 |
  ([$v2,$v0] | if all(.[]; type=="array" and all(.[];type=="string")) then (reduce .[1][] as $key ({}; .[$key]+=1)) as $counts | .[0] | map($counts[.] // 0) else error("Нужны массивы имён") end) as $v3 |
  ([$v2,$v1] | if all(.[]; type=="array" and all(.[];type=="string")) then (reduce .[1][] as $key ({}; .[$key]+=1)) as $counts | .[0] | map($counts[.] // 0) else error("Нужны массивы имён") end) as $v4 |
  ($v3 == $v4);
def fuma_can_increment($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (if (([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (([$v0,-9007199254740990] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else ([$v1,9007199254740990] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) end);
def fuma_length_group($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  true as $v2 |
  (if (($v0 == []) | checked_condition) then false else (if (($v0 == $v1) | checked_condition) then ($v0 | if type=="array" then all(.[]; .==$v2) else error("Нужен массив") end) else false end) end);
def fuma_partial_lengths($arg):
  $arg as $v0 |
  true as $v1 |
  false as $v2 |
  ($v0 | checked_array | map(. as $item4 | (($item4 | checked_item(0)) == ($item4 | checked_item(1))))) as $v3 |
  ($v0 | checked_array | map(. as $item5 | (if (([($item5 | checked_item(0)),0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if ((($item5 | checked_item(0)) == ($item5 | checked_item(1))) | checked_condition) then false else true end) end))) as $v4 |
  (if (($v4 | if type=="array" then all(.[]; .==$v2) else error("Нужен массив") end) | checked_condition) then (if (($v3 | if type=="array" then all(.[]; .==$v1) else error("Нужен массив") end) | checked_condition) then "да" else "?" end) else "нет" end);
def fuma_length_witness($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($v2 | checked_array | map(. as $item4 | ($item4 == $v1))) as $v3 |
  true as $v4 |
  false as $v5 |
  (if (([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v0 else (if (($v2 == []) | checked_condition) then -1 else (if (($v3 | if type=="array" then all(.[]; .==$v4) else error("Нужен массив") end) | checked_condition) then $v1 else (if (($v3 | if type=="array" then all(.[]; .==$v5) else error("Нужен массив") end) | checked_condition) then $v0 else -1 end) end) end) end);
def fuma_shape_step($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (if (([$v0,1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then 0 else (if (([$v1,1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then 0 else (if (([64,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then 0 else (if (([64,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then 0 else (if (([64,([$v0,$v1] | if all(.[]; exact_safe_integer) and ((.[0]*.[1])|fabs<=9007199254740991) then .[0]*.[1] else error("Нужно точное целое произведение") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then 0 else ([$v0,$v1] | if all(.[]; exact_safe_integer) and ((.[0]*.[1])|fabs<=9007199254740991) then .[0]*.[1] else error("Нужно точное целое произведение") end) end) end) end) end) end);
def fuma_shape_extensions($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v0 | checked_array | map(. as $item3 | ($v1 | checked_array | map(. as $item4 | ([$item3, [$item4]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)))));
def fuma_vector_leaf($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($v3 == $v4) as $v5 |
  ([$v3,true] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if (($item7 == -2) | checked_condition) then false else $state7 end)) else error("Свёртка требует массив") end) as $v6 |
  (if ($v0 | checked_condition) then (if ($v1 | checked_condition) then 0 else (if ($v2 | checked_condition) then 1 else (if ($v5 | checked_condition) then (if ($v6 | checked_condition) then 2 else -1 end) else -1 end) end) end) else -1 end);
def fuma_join_leaves($arg):
  $arg as $v0 |
  ($v0 | checked_array | map(. as $item2 | [($item2 | checked_item(0)), ([($item2 | checked_item(1)), ($item2 | checked_item(2))] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)])) as $v1 |
  [$v1, (($v1 | checked_array | map(. as $item3 | ($item3 | checked_item(1)))) | if type=="array" then to_entries | group_by(.value) | map((map(.key)|min) as $first | .[] | .value=$first) | sort_by(.key) | map(.value) else error("Нужен массив") end)];
def fuma_source_alias($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ([$v2,(if (($v0 == $v1) | checked_condition) then false else (if (($v0 == "вход") | checked_condition) then false else true end) end)] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | (if (($v0 == $item4) | checked_condition) then false else (if (($v1 == $item4) | checked_condition) then false else $state4 end) end)) else error("Свёртка требует массив") end);
def fuma_removal_coordinates($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if ($v0 | checked_condition) then [true, ([0,$v2] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), ([0,$v1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)] else $arg end);
def fuma_removal_minimum($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if ($v1 | checked_condition) then (if (([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ([-1,$v3] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else -1 end) else $v2 end) as $v4 |
  (if ($v1 | checked_condition) then (if (([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ([-1,$v2] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else -1 end) else $v3 end) as $v5 |
  $v0 as $v6 |
  (if (([$v4,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (([$v5,$v4] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else ([$v5,$v6] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) end) as $v7 |
  (if ($v7 | checked_condition) then ([$v0,1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else -1 end);
def fuma_vector_bounds($arg):
  $arg as $v0 |
  ($v0 | checked_array | map(. as $item2 | (if (([($item2 | checked_item(0)),($item2 | checked_item(1))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ($item2 | checked_item(0)) else ($item2 | checked_item(1)) end)));
def fuma_vector_fits($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  true as $v2 |
  ($v1 | checked_array | map(. as $item4 | (if (([($item4 | checked_item(1)),0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (([($item4 | checked_item(0)),($item4 | checked_item(1))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else true end) end))) as $v3 |
  (if ($v0 | checked_condition) then (if (($v1 == []) | checked_condition) then false else ($v3 | if type=="array" then all(.[]; .==$v2) else error("Нужен массив") end) end) else false end);
def fuma_choose_arm($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v1 | checked_array | map(. as $item3 | (if (($item3 == []) | checked_condition) then true else ($item3 == $v0) end))) as $v2 |
  (([$v2, [true]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) | if type=="array" then to_entries | group_by(.value) | map((map(.key)|min) as $first | .[] | .value=$first) | sort_by(.key) | map(.value) else error("Нужен массив") end);
def fuma_possible_arms($arg):
  ($arg | checked_array | map(. as $item1 | (if ((($item1 | checked_item(1)) == "нет") | checked_condition) then -1 else ($item1 | checked_item(0)) end)));
def fuma_length_mask($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($v2 | checked_array | map(. as $item4 | (($item4 == $v0) == $v1)));
def fuma_object_modes($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  [$v2, $v3] as $v4 |
  (if ($v0 | checked_condition) then (if (($v1 == "равно") | checked_condition) then (if (($v4 == ["вход", "пустой объект"]) | checked_condition) then true else ($v4 == ["пустой объект", "вход"]) end) else false end) else false end);
def fuma_translation_status($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if (($v0 == $v1) | checked_condition) then (if (($v2 == "checked") | checked_condition) then (if (($v3 == "none") | checked_condition) then "checked" else (if (($v3 == "proved") | checked_condition) then "checked" else "dynamic" end) end) else "dynamic" end) else "dynamic" end);
def fuma_root_status($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (if ($v0 | checked_condition) then (if ($v1 | checked_condition) then "checked" else "conditional" end) else "dynamic" end);
def fuma_range_contains($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if (([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (([$v0,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (([$v3,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else true end) end) end);
def fuma_valid_bounds($arg):
  ($arg | checked_item(0)) as $v0 |
  [($arg | checked_item(1)), ($arg | checked_item(2))] as $v1 |
  ($arg | checked_item(3)) as $v2 |
  ($arg | checked_item(4)) as $v3 |
  (if (($v1 == ["нет", "нет"]) | checked_condition) then true else (if ($v0 | checked_condition) then (if (($v1 == ["целое", "целое"]) | checked_condition) then (if (([$v3,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else true end) else false end) else false end) end);
def fuma_intersect_bounds($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v1,$v0] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | [(if (([($state3 | checked_item(0)),($item3 | checked_item(0))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ($item3 | checked_item(0)) else ($state3 | checked_item(0)) end), (if (([($state3 | checked_item(1)),($item3 | checked_item(1))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ($state3 | checked_item(1)) else ($item3 | checked_item(1)) end)]) else error("Свёртка требует массив") end) as $v2 |
  ($v2 | checked_item(0)) as $v3 |
  ($v2 | checked_item(1)) as $v4 |
  [$v3, $v4, ([$v4,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)];
def fuma_fold_shape($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (([$v0,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (([$v0,2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then true else ($v1 == $v2) end) end);
def fuma_subtract_bounds($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  [([$v0,$v2] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), ([$v1,$v2] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)];
def fuma_int64_literal($arg):
  ([$arg,[0, false, 0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item1 (.[1]; . as $state1 | (if ((if (([($state1 | checked_item(0)),19] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (if (([$item1,48] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else ([$item1,58] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) else false end) | checked_condition) then (if (([($state1 | checked_item(0)),10] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then [(($state1 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state1 | checked_item(1)), ([([($state1 | checked_item(2)),10] | if all(.[]; exact_safe_integer) and ((.[0]*.[1])|fabs<=9007199254740991) then .[0]*.[1] else error("Нужно точное целое произведение") end),([48,$item1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), ($state1 | checked_item(3))] else [(($state1 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state1 | checked_item(1)), ($state1 | checked_item(2)), ([([($state1 | checked_item(3)),10] | if all(.[]; exact_safe_integer) and ((.[0]*.[1])|fabs<=9007199254740991) then .[0]*.[1] else error("Нужно точное целое произведение") end),([48,$item1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)] end) else (if (($item1 == 45) | checked_condition) then (if ((($state1 | checked_item(0)) == 0) | checked_condition) then (if (($state1 | checked_item(1)) | checked_condition) then [20, false, 0, 0] else [0, true, 0, 0] end) else [20, false, 0, 0] end) else [20, false, 0, 0] end) end)) else error("Свёртка требует массив") end) as $v0 |
  ($v0 | checked_item(0)) as $v1 |
  ($v0 | checked_item(1)) as $v2 |
  ($v0 | checked_item(2)) as $v3 |
  ($v0 | checked_item(3)) as $v4 |
  (if ($v2 | checked_condition) then 854775809 else 854775808 end) as $v5 |
  (if (($v1 == 0) | checked_condition) then false else (if (([$v1,19] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then true else (if (($v1 == 19) | checked_condition) then (if (([$v3,9223372036] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ([$v4,1000000000] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else (if (($v3 == 9223372036) | checked_condition) then ([$v4,$v5] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else false end) end) else false end) end) end) as $v6 |
  (if (($v3 == 0) | checked_condition) then 1 else (if ($v2 | checked_condition) then -1 else 1 end) end) as $v7 |
  [$v6, (if ($v6 | checked_condition) then [([$v7,$v1] | if all(.[]; exact_safe_integer) and ((.[0]*.[1])|fabs<=9007199254740991) then .[0]*.[1] else error("Нужно точное целое произведение") end), ([$v7,$v3] | if all(.[]; exact_safe_integer) and ((.[0]*.[1])|fabs<=9007199254740991) then .[0]*.[1] else error("Нужно точное целое произведение") end), ([$v7,$v4] | if all(.[]; exact_safe_integer) and ((.[0]*.[1])|fabs<=9007199254740991) then .[0]*.[1] else error("Нужно точное целое произведение") end)] else [0, 0, 0] end)];
def fuma_compare_int64_bounds($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($v0 | checked_item(0)) as $v4 |
  ($v1 | checked_item(0)) as $v5 |
  ($v2 | checked_item(0)) as $v6 |
  ($v3 | checked_item(0)) as $v7 |
  [(if (($v5 == $v6) | checked_condition) then (if ((($v1 | checked_item(1)) == ($v2 | checked_item(1))) | checked_condition) then ([($v1 | checked_item(2)),($v2 | checked_item(2))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else ([($v1 | checked_item(1)),($v2 | checked_item(1))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) else ([$v5,$v6] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end), (if ((if (($v4 == $v7) | checked_condition) then (if ((($v0 | checked_item(1)) == ($v3 | checked_item(1))) | checked_condition) then ([($v0 | checked_item(2)),($v3 | checked_item(2))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else ([($v0 | checked_item(1)),($v3 | checked_item(1))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) else ([$v4,$v7] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) | checked_condition) then false else true end)];
def fuma_definition_input($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if ($v3 | checked_condition) then "диапазон" else "допуск" end) as $v4 |
  (if (($v0 == "JSON") | checked_condition) then $v4 else (if (($v1 == "") | checked_condition) then $v4 else (if (($v0 == $v1) | checked_condition) then $v4 else (if (($v1 == "с-длиной") | checked_condition) then (if ($v2 | checked_condition) then $v4 else "конфликт" end) else "конфликт" end) end) end) end);
def fuma_literal_failure($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  {"reason": ("В выражении нужен явный оператор литерала"), "form": ((if ($v0 | checked_condition) then "null" else "boolean" end)), "operation": (null), "suggestion": ([(if ($v0 | checked_condition) then "null" else (if ($v1 | checked_condition) then "истина" else "ложь" end) end)])};
def fuma_strict_index_bound($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  (if (($v0 == $v2) | checked_condition) then $v1 else $v0 end) as $v5 |
  (if ((if (($v0 == $v2) | checked_condition) then true else ($v1 == $v2) end) | checked_condition) then (if (($v5 == $v3) | checked_condition) then true else ($v5 == $v4) end) else false end);
def fuma_code_refinement($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($arg | checked_item(5)) as $v5 |
  ($arg | checked_item(6)) as $v6 |
  ($arg | checked_item(7)) as $v7 |
  (if ((if ($v0 | checked_condition) then false else true end) | checked_condition) then (if (($v1 == -1) | checked_condition) then (if ($v2 | checked_condition) then (if (($v3 == -1) | checked_condition) then (if (([$v4,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else true end) else false end) else false end) else false end) else false end) as $v8 |
  (if ($v5 | checked_condition) then (if (($v6 == $v0) | checked_condition) then false else true end) else false end) as $v9 |
  (if ((if ($v0 | checked_condition) then false else true end) | checked_condition) then (if (($v1 == 0) | checked_condition) then $v7 else false end) else false end) as $v10 |
  (if ($v8 | checked_condition) then "диапазон" else (if ($v9 | checked_condition) then "метка" else (if ($v10 | checked_condition) then "непустой" else "оставить" end) end) end);
def fuma_result_origin($arg):
  ([$arg,0] | if (.[0]|type)=="array" then reduce .[0][] as $item1 (.[1]; . as $state1 | (if (([$state1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else (if (($item1 | checked_item(1)) | checked_condition) then (if (($item1 | checked_item(2)) | checked_condition) then 1 else (if (($item1 | checked_item(3)) | checked_condition) then 1 else (if (($item1 | checked_item(0)) | checked_condition) then $state1 else -1 end) end) end) else (if (($item1 | checked_item(3)) | checked_condition) then (if (($item1 | checked_item(4)) | checked_condition) then 1 else (if (($item1 | checked_item(0)) | checked_condition) then $state1 else -1 end) end) else (if (($item1 | checked_item(0)) | checked_condition) then $state1 else -1 end) end) end) end)) else error("Свёртка требует массив") end) as $v0 |
  ($v0 == 1);
def fuma_refinement_flags($arg):
  ([$arg,[false, false, true]] | if (.[0]|type)=="array" then reduce .[0][] as $item1 (.[1]; . as $state1 | [(if (($item1 | checked_item(0)) | checked_condition) then true else (if (($item1 | checked_item(1)) | checked_condition) then true else ($state1 | checked_item(0)) end) end), (if (($item1 | checked_item(2)) | checked_condition) then (if (($item1 | checked_item(3)) | checked_condition) then true else (if (($item1 | checked_item(4)) | checked_condition) then true else ($state1 | checked_item(1)) end) end) else ($state1 | checked_item(1)) end), false]) else error("Свёртка требует массив") end) as $v0 |
  $v0;
def fuma_valid_array_variants($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if ($v0 | checked_condition) then (if ($v1 | checked_condition) then (if ($v2 | checked_condition) then (if ($v3 | checked_condition) then true else false end) else false end) else false end) else false end);
def fuma_shape_traversal($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  (if ($v1 | checked_condition) then (if (($v0 == "объект") | checked_condition) then (if ($v3 | checked_condition) then "поля" else "отказ" end) else (if ($v2 | checked_condition) then (if (($v0 == "массив") | checked_condition) then "позиции" else (if (($v0 == "варианты-массива") | checked_condition) then (if ($v4 | checked_condition) then "варианты" else "отказ" end) else "отказ" end) end) else "отказ" end) end) else "отказ" end);
def fuma_position_number($arg):
  ([$arg,-2] | if (.[0]|type)=="array" then reduce .[0][] as $item1 (.[1]; . as $state1 | (if ((if (([$item1,48] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else ([$item1,58] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) | checked_condition) then (if (($state1 == -2) | checked_condition) then ([$item1,48] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else (if ((if (([$state1,1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else ([$state1,(if (([$item1,50] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then 900719925474100 else 900719925474099 end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end) | checked_condition) then ([([$state1,10] | if all(.[]; exact_safe_integer) and ((.[0]*.[1])|fabs<=9007199254740991) then .[0]*.[1] else error("Нужно точное целое произведение") end),([48,$item1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else -1 end) end) else -1 end)) else error("Свёртка требует массив") end) as $v0 |
  (if (([$v0,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else $v0 end);
def fuma_position_demand($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if (([$v3,$v0] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | (if (($item5 == $v1) | checked_condition) then true else $state5 end)) else error("Свёртка требует массив") end) | checked_condition) then $v2 else "любое" end);
def fuma_scalar_alternatives($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v1 | checked_array | map(. as $item3 | (([$v0,[0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | [(($state4 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if (($item4 == $item3) | checked_condition) then (($state4 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else ($state4 | checked_item(1)) end)]) else error("Свёртка требует массив") end) | checked_item(1)))) as $v2 |
  ([$v2,0] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | (if (([$state4,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else (if (([$state4,$item4] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $item4 else -1 end) end)) else error("Свёртка требует массив") end) as $v3 |
  (if (([1,($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ([0,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else false end);
def fuma_scalar_membership($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v0 | checked_array | map(. as $item3 | ([$v1,false] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | (if (($item4 == $item3) | checked_condition) then true else $state4 end)) else error("Свёртка требует массив") end)));
def fuma_mask_result($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v1,""] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if (($state3 == "") | checked_condition) then $item3 else $state3 end)) else error("Свёртка требует массив") end) as $v2 |
  (if (($v0 == "один") | checked_condition) then (if ((($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 1) | checked_condition) then [$v2] else [] end) else (if (($v0 == "несколько") | checked_condition) then (if (([1,($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then [$v2, {"одинИз": ($v1)}] else [] end) else [] end) end);
def fuma_prefix_masks($arg):
  ([$arg,true] | if (.[0]|type)=="array" then reduce .[0][] as $item1 (.[1]; . as $state1 | (if (($item1 | checked_item(0)) | checked_condition) then (if (($item1 | checked_item(1)) | checked_condition) then $state1 else (if (($item1 | checked_item(2)) | checked_condition) then $state1 else false end) end) else false end)) else error("Свёртка требует массив") end) as $v0 |
  (if ($v0 | checked_condition) then ($arg | checked_array | map(. as $item2 | [false, ($item2 | checked_item(1)), false, ($item2 | checked_item(2))])) else [] end);
def fuma_tree_mode($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (([$v1,($v0 == "")] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | (if (($v0 == $item4) | checked_condition) then true else $state4 end)) else error("Свёртка требует массив") end) | checked_condition) then "отказ" else (if ($v2 | checked_condition) then "источник" else "шаг" end) end);
def fuma_join_top($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if ($v3 | checked_condition) then (if ($v0 | checked_condition) then (if ($v1 | checked_condition) then true else $v2 end) else false end) else false end);
def fuma_source_minimum($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (if (([$v0,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else ([$v1,$v0] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if (([$item3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else (if (([$state3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else (if (([$state3,$item3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then 0 else ([$state3,$item3] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) end) end) end)) else error("Свёртка требует массив") end) end);
def fuma_read_minimum($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  (if (($v3 == ["путь", ["переменная", $v4], $v0]) | checked_condition) then (if (($v2 == ["переменная", "вход"]) | checked_condition) then (if (([$v0,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then [] else (if (([$v0,9007199254740991] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (if (([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then [] else [{"path": ([]), "kind": ("массив"), "minimum": ($v1)}] end) else [] end) end) else [] end) else [] end);
def fuma_result_demand($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (if (($v0 == "если") | checked_condition) then (if (($v1 == "целое") | checked_condition) then "целое" else (if (($v1 == "строка") | checked_condition) then "строка" else (if (($v1 == "логическое") | checked_condition) then "логическое" else (if (($v1 == "пусто") | checked_condition) then "пусто" else "любое" end) end) end) end) else "любое" end);
def fuma_verify_leaf_shape($arg):
  ["переменная", ($arg | checked_item(0))] as $v0 |
  ["массив", ($arg | checked_item(1))] as $v1 |
  ["массив", ($arg | checked_item(2))] as $v2 |
  ["если", ["равно", $v0, ["истина"]], $v1, ["если", ["равно", $v0, ["ложь"]], $v2, $v0]] as $v3 |
  (($arg | checked_item(4)) | walk(. as $node5 | (if (($node5 == "логическое") | checked_condition) then ["массив", ["строка"]] else $node5 end))) as $v4 |
  (if (($v3 == ($arg | checked_item(3))) | checked_condition) then ($v4 == ($arg | checked_item(5))) else false end);
def fuma_position_mode($arg):
  ($arg | checked_item(0)) as $v0 |
  (if (($v0 == ($v0 | checked_array | map(. as $item2 | "скаляр"))) | checked_condition) then "маска" else (if (($v0 == ($v0 | checked_array | map(. as $item2 | "массив"))) | checked_condition) then "варианты" else "истоки" end) end);
def fuma_tail_offset($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if ((($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 2) | checked_condition) then ($v1 | checked_item(0)) else "" end) as $v3 |
  (if ((($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 2) | checked_condition) then ($v1 | checked_item(1)) else "" end) as $v4 |
  (if ((($arg | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 3) | checked_condition) then (if (($v0 == "вычесть") | checked_condition) then (if (($v3 == "переменная") | checked_condition) then (if (($v4 == "") | checked_condition) then false else (if (([$v2,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else true end) end) else false end) else false end) else false end);
def fuma_conditional_position($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($arg | checked_item(5)) as $v5 |
  (if (([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (($v2 == "") | checked_condition) then false else (if (([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (([$v1,$v0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (if ((if ($v5 | checked_condition) then ([$v0,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else (if (($v0 == $v3) | checked_condition) then false else true end) end) | checked_condition) then true else ($v2 == $v4) end) else false end) end) end) end);
def fuma_position_agreement($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v1 | checked_array | map(. as $item3 | ($item3 | checked_item(2)))) as $v2 |
  ($v1 | checked_array | map(. as $item4 | [($item4 | checked_item(2)), ($item4 | checked_item(1))])) as $v3 |
  ([$v1,true] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | (if ($state5 | checked_condition) then (if ((($item5 | checked_item(0)) == "любое") | checked_condition) then true else (if ((($item5 | checked_item(0)) == "с-длиной") | checked_condition) then (if ((($item5 | checked_item(1)) == "строка") | checked_condition) then true else (($item5 | checked_item(1)) == "массив") end) else (($item5 | checked_item(1)) == ($item5 | checked_item(0))) end) end) else false end)) else error("Свёртка требует массив") end) as $v4 |
  ($arg | checked_item(2)) as $v5 |
  ($arg | checked_item(3)) as $v6 |
  ($arg | checked_item(4)) as $v7 |
  (if (($v5 == 0) | checked_condition) then true else (if (($v6 == "любое") | checked_condition) then true else ($v6 == "целое") end) end) as $v8 |
  ([$v7,$v8] | if (.[0]|type)=="array" then reduce .[0][] as $item10 (.[1]; . as $state10 | (if ($state10 | checked_condition) then (if (([($item10 | checked_item(1)),$v5] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (if ((($item10 | checked_item(0)) == "любое") | checked_condition) then true else (($item10 | checked_item(0)) == "целое") end) else true end) else false end)) else error("Свёртка требует массив") end) as $v9 |
  (if (($v0 == "оставить") | checked_condition) then "оставить" else (if ($v4 | checked_condition) then (if (($v0 == "позиции") | checked_condition) then (if ((($v2 | if type=="array" then to_entries | group_by(.value) | map((map(.key)|min) as $first | .[] | .value=$first) | sort_by(.key) | map(.value) else error("Нужен массив") end) == ($v3 | if type=="array" then to_entries | group_by(.value) | map((map(.key)|min) as $first | .[] | .value=$first) | sort_by(.key) | map(.value) else error("Нужен массив") end)) | checked_condition) then "позиции" else "конфликт" end) else (if (($v0 == "целые") | checked_condition) then (if ($v9 | checked_condition) then (if (($v3 == ($v2 | checked_array | map(. as $item11 | [$item11, "целое"]))) | checked_condition) then "целые" else "конфликт" end) else "конфликт" end) else "конфликт" end) end) else "конфликт" end) end);
def fuma_nested_length($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($arg | checked_item(5)) as $v5 |
  (if ($v4 | checked_condition) then (($arg | checked_item(6)) == ($arg | checked_item(7))) else false end) as $v6 |
  ([($arg | checked_item(9)),true] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | (if ($state8 | checked_condition) then (if (($item8 | checked_item(0)) | checked_condition) then true else (if (($item8 | checked_item(1)) | checked_condition) then (if (($item8 | checked_item(2)) | checked_condition) then (if (([($item8 | checked_item(4)),($item8 | checked_item(3))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else true end) else false end) else false end) end) else false end)) else error("Свёртка требует массив") end) as $v7 |
  (if ($v4 | checked_condition) then (if (($arg | checked_item(8)) | checked_condition) then $v7 else false end) else false end) as $v8 |
  (if ($v5 | checked_condition) then "сохранить" else (if (($v0 == "нет") | checked_condition) then "принять" else (if ($v3 | checked_condition) then (if (([$v1,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (if (($v0 == "вектор") | checked_condition) then "увеличить" else "отказ" end) else "сохранить" end) else (if ($v6 | checked_condition) then (if (([$v2,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "поднять" else "принять" end) else (if ($v8 | checked_condition) then (if (([$v2,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "дополнить-с-подъёмом" else "дополнить" end) else "отказ" end) end) end) end) end);
def fuma_position_minimum($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if ($v0 | checked_condition) then (if ($v1 | checked_condition) then (if (([$v3,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v2 else $v3 end) else -1 end) else -1 end);
def fuma_single_call($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v1,0] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if (($item3 == $v0) | checked_condition) then ($state3 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else $state3 end)) else error("Свёртка требует массив") end) as $v2 |
  ($v2 == 1);
def fuma_type_evidence($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($arg | checked_item(5)) as $v5 |
  (if (($v4 == "none") | checked_condition) then true else ($v4 == "proved") end) as $v6 |
  (if (($v0 == "conflict") | checked_condition) then ["противоречие", "reason"] else (if (($v2 == $v3) | checked_condition) then (if ($v6 | checked_condition) then (if (($v1 == "conditional") | checked_condition) then (if (($v0 == "dynamic") | checked_condition) then (if (([0,$v5] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ["условно", "signature.requirements"] else ["неизвестно", "signature.requirements"] end) else ["неизвестно", "status"] end) else (if (($v1 == "checked") | checked_condition) then (if (($v0 == "checked") | checked_condition) then (if (($v5 == 0) | checked_condition) then ["доказано", "signature.result"] else ["неизвестно", "signature.requirements"] end) else ["неизвестно", "status"] end) else ["неизвестно", "reason"] end) end) else ["неизвестно", "dependentFailure"] end) else ["неизвестно", "definitions"] end) end);
def fuma_requirement_scope($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($arg | checked_item(5)) as $v5 |
  (if (([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (($v3 == 0) | checked_condition) then $v2 else $v5 end) end) as $v6 |
  (if (($v0 == "если") | checked_condition) then (if ($v4 | checked_condition) then (if ($v6 | checked_condition) then (if (($v1 == 2) | checked_condition) then "да" else (if (($v1 == 3) | checked_condition) then "нет" else "вход" end) end) else "вход" end) else "вход" end) else "вход" end);
def fuma_branch_reachability($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  (if (($v1 == "равно") | checked_condition) then (if (([$v2,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "никогда" else (if (([$v4,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "никогда" else (if (($v3 == $v4) | checked_condition) then "всегда" else "иногда" end) end) end) else (if (($v1 == "меньше") | checked_condition) then (if (([$v4,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "всегда" else (if (([$v3,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "иногда" else "никогда" end) end) else "неизвестно" end) end) as $v5 |
  (if (([$v4,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "ошибка диапазона" else (if (($v0 == "да") | checked_condition) then $v5 else (if (($v0 == "нет") | checked_condition) then (if (($v5 == "всегда") | checked_condition) then "никогда" else (if (($v5 == "никогда") | checked_condition) then "всегда" else $v5 end) end) else "неизвестно" end) end) end);
def fuma_branch_obligation($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (if (($v0 == "структура") | checked_condition) then "проверить" else (if (($v0 == "исполнение") | checked_condition) then (if (($v1 == "никогда") | checked_condition) then "снять" else (if (($v1 == "всегда") | checked_condition) then "проверить" else (if (($v1 == "иногда") | checked_condition) then "сохранить условие" else (if (($v1 == "неизвестно") | checked_condition) then "сохранить условие" else "отказ" end) end) end) end) else "отказ" end) end);
def fuma_path_access($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if ($v0 | checked_condition) then "читать" else (if ($v1 | checked_condition) then (if ($v2 | checked_condition) then "пропуск-пути" else "отказ" end) else "отказ" end) end);
def fuma_path_length($arg):
  (if (([0,$arg] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ([$arg,10] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else false end);
def fuma_source_member($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v1,false] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if (($item3 == $v0) | checked_condition) then true else $state3 end)) else error("Свёртка требует массив") end);
def fuma_verified_branch($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if ($v2 | checked_condition) then (if (($v0 == "проверить") | checked_condition) then (if (($v1 == "снять") | checked_condition) then 2 else 0 end) else (if (($v0 == "снять") | checked_condition) then (if (($v1 == "проверить") | checked_condition) then 3 else 0 end) else 0 end) end) else 0 end);
def fuma_verify_mask_class($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($v1 | checked_array | map(. as $item4 | (([(if (($item4 | checked_item(0)) | checked_condition) then 1 else 0 end), (if (($item4 | checked_item(1)) | checked_condition) then 2 else 0 end), (if (($item4 | checked_item(2)) | checked_condition) then 4 else 0 end), (if (($item4 | checked_item(3)) | checked_condition) then 8 else 0 end)] | checked_array | checked_prefixes) | checked_item(4)))) as $v3 |
  ($v1 | checked_array | map(. as $item5 | (([(if (($item5 | checked_item(0)) | checked_condition) then 1 else 0 end), (if (($item5 | checked_item(1)) | checked_condition) then 1 else 0 end), (if (($item5 | checked_item(2)) | checked_condition) then 1 else 0 end), (if (($item5 | checked_item(3)) | checked_condition) then 1 else 0 end)] | checked_array | checked_prefixes) | checked_item(4)))) as $v4 |
  ($v4 | checked_array | map(. as $item6 | (if (($item6 == 0) | checked_condition) then "нет" else (if (($item6 == 1) | checked_condition) then "один" else "несколько" end) end))) as $v5 |
  ([$v0, $v3, $v2] == [["логическое", "пусто", "строка", "целое"], [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15], $v5]);
def fuma_pack_mask_names($arg):
  ($arg | checked_item(1)) as $v0 |
  ($v0 | checked_array | map(. as $item2 | (if (($item2 == "") | checked_condition) then false else true end))) as $v1 |
  ([$v0,($arg | checked_item(0))] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if (($item3 == "") | checked_condition) then $state3 else ([$state3, [$item3]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end)) else error("Свёртка требует массив") end) as $v2 |
  [$v1, $v2];
def fuma_check_rule_address($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v1,[0, -1]] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | [(($state3 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if (($v0 == $item3) | checked_condition) then (if ((($state3 | checked_item(1)) == -1) | checked_condition) then ($state3 | checked_item(0)) else -2 end) else ($state3 | checked_item(1)) end)]) else error("Свёртка требует массив") end) as $v2 |
  ($v2 | checked_item(1)) as $v3 |
  (if (([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else ([$v3, ($arg | checked_item(3))] == [($arg | checked_item(2)), ($arg | checked_item(4))]) end);
def fuma_is_scalar($arg):
  fuma_add_type([[false, false, false, false], $arg]) as $v0 |
  fuma_mask_class($v0) as $v1 |
  (if (($v1 == "нет") | checked_condition) then false else true end);
def fuma_restore_mask($arg):
  fuma_select_types([($arg | checked_item(0)), ($arg | checked_item(1))]) as $v0 |
  fuma_pack_mask_names([($arg | checked_item(2)), $v0]) as $v1 |
  fuma_mask_class(($v1 | checked_item(0))) as $v2 |
  fuma_mask_result([$v2, ($v1 | checked_item(1))]);
def fuma_sum_masks($arg):
  fuma_sum_scan($arg) as $v0 |
  (($arg | checked_array | map(. as $item2 | 1)) | checked_array | checked_prefixes) as $v1 |
  ($v1 | checked_array | map(. as $item3 | [(((($v0 | checked_item(0)) | checked_array) as $array | ($item3) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true), (((($v0 | checked_item(1)) | checked_array) as $array | ($item3) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true), (((($v0 | checked_item(2)) | checked_array) as $array | ($item3) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true)])) as $v2 |
  fuma_prefix_masks($v2);
def fuma_free_name($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v1,true] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if (($item3 == $v0) | checked_condition) then false else $state3 end)) else error("Свёртка требует массив") end);
def fuma_scan_target($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v0 | checked_item(3)) as $v2 |
  (if ($v2 | checked_condition) then ($v0 | checked_item(4)) else ($v0 | checked_item(0)) end) as $v3 |
  (if ($v2 | checked_condition) then 1 else ($v0 | checked_item(1)) end) as $v4 |
  fuma_free_name([($v1 | checked_item(0)), [($v0 | checked_item(2))]]) as $v5 |
  fuma_prefix_indices([$v3, ($v1 | checked_item(2)), $v4, ($v1 | checked_item(3))]) as $v6 |
  fuma_prefix_indices([$v3, ($v1 | checked_item(4)), $v4, ($v1 | checked_item(5))]) as $v7 |
  (if ($v5 | checked_condition) then (if (($v1 | checked_item(1)) | checked_condition) then (if ($v6 | checked_condition) then true else $v7 end) else false end) else false end);
def fuma_exact_delta($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v1 == 1) as $v2 |
  (if (($v0 == "отобразить") | checked_condition) then ($v1 == 3) else (if (($v0 == "индекс-равных") | checked_condition) then $v2 else false end) end) as $v3 |
  (if ($v3 | checked_condition) then 0 else (if (($v0 == "префиксные-суммы") | checked_condition) then (if ($v2 | checked_condition) then 1 else -1 end) else -1 end) end);
def fuma_call_delta($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (if (($v0 == ["вход"]) | checked_condition) then (if (([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else $v1 end) else -1 end);
def fuma_fold_demand($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($v4 | checked_item(2)) as $v5 |
  ([$v0, $v4] == ["свернуть-массив", ["путь", ["переменная", $v2], $v5]]) as $v6 |
  (if (($v1 == "строка") | checked_condition) then true else (if (($v1 == "целое") | checked_condition) then true else (if (($v1 == "логическое") | checked_condition) then true else ($v1 == "пусто") end) end) end) as $v7 |
  (if ((if ($v6 | checked_condition) then (if (($v2 == $v3) | checked_condition) then false else (if (([$v5,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (([$v5,9007199254740991] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v7 else false end) end) end) else false end) | checked_condition) then [$v5, $v1] else [] end);
def fuma_kind_branches($arg):
  ($arg | checked_item(0)) as $v0 |
  ([$arg, 1, "условие"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ([$arg, 1, "ссылка"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v4 |
  (if (($v4 == null) | checked_condition) then ([[["переменная", $v0]], 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) else $v4 end) as $v5 |
  ["код-вида", $v5] as $v6 |
  [0, 1, 2, 3, 4, 5] as $v7 |
  ["код-вида", ["массив"]] as $v8 |
  (if (($v1 == ["равно", $v6, $v8]) | checked_condition) then true else ($v1 == ["равно", $v8, $v6]) end) as $v9 |
  ($v7 | checked_array | map(. as $item11 | (if ($v9 | checked_condition) then ($item11 == ([[]] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind))) else (if (($v1 == ["это-целое", $v5]) | checked_condition) then ($item11 == ([0] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind))) else (if (($v1 == ["равно", $v6, $item11]) | checked_condition) then true else ($v1 == ["равно", $item11, $v6]) end) end) end))) as $v10 |
  ([$v10,false] | if (.[0]|type)=="array" then reduce .[0][] as $item12 (.[1]; . as $state12 | (if ($item12 | checked_condition) then true else $state12 end)) else error("Свёртка требует массив") end) as $v11 |
  (if ($v11 | checked_condition) then ($v7 | checked_array | map(. as $item13 | (if (((($v10 | checked_array) as $array | ($item13) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == $v2) | checked_condition) then (($v3 | checked_array) as $array | ($item13) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) else false end))) else $v3 end);
def fuma_single_kind($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v1,0] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if ($item3 | checked_condition) then ($state3 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else $state3 end)) else error("Свёртка требует массив") end) as $v2 |
  [["пусто", ($v1 | checked_item(0))], ["логическое", ($v1 | checked_item(1))], ["целое", ($v1 | checked_item(2))], ["строка", ($v1 | checked_item(3))], ["массив", ($v1 | checked_item(4))], ["объект", ($v1 | checked_item(5))]] as $v3 |
  (if (($v0 == "любое") | checked_condition) then (if (($v2 == 1) | checked_condition) then ([$v3,$v0] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | (if (($item5 | checked_item(1)) | checked_condition) then ($item5 | checked_item(0)) else $state5 end)) else error("Свёртка требует массив") end) else $v0 end) else $v0 end);
def fuma_open_array_read($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (($v0 == "массив") | checked_condition) then (if ($v1 | checked_condition) then (if ($v2 | checked_condition) then "любое" else "" end) else "" end) else "" end);
def fuma_join_open_array($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  (if ($v0 | checked_condition) then (if (($v1 == "массив") | checked_condition) then $v4 else (if (($v3 == "массив") | checked_condition) then $v2 else false end) end) else false end);
def fuma_iteration_source($arg):
  (if (($arg == "массив") | checked_condition) then [{"minimum": (0), "positions": ({})}] else [] end);
def fuma_iteration_check_path($arg):
  (if (($arg == "отобразить") | checked_condition) then [3] else (if ((if (($arg == "свернуть-массив") | checked_condition) then true else ($arg == "свернуть-массивы-дерева") end) | checked_condition) then [5] else [] end) end);
def fuma_call_check_paths($arg):
  (if (($arg == "вызвать") | checked_condition) then [[], [4]] else (if (($arg == "если") | checked_condition) then [[1], [2], [3]] else [(if (($arg == "путь") | checked_condition) then [1] else (if (($arg == "путь-или-null") | checked_condition) then [1] else fuma_iteration_check_path($arg) end) end)] end) end);
def fuma_checks_all_operands($arg):
  ($arg == "массив");
def fuma_specialization_chain($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v1 | checked_array | map(. as $item3 | ($item3 | checked_item(0)))) as $v2 |
  ([$v0,$v0] | if all(.[]; type=="array" and all(.[];type=="string")) then (reduce .[1][] as $key ({}; .[$key]+=1)) as $counts | .[0] | map($counts[.] // 0) else error("Нужны массивы имён") end) as $v3 |
  ([$v0,$v2] | if all(.[]; type=="array" and all(.[];type=="string")) then (reduce .[1][] as $key ({}; .[$key]+=1)) as $counts | .[0] | map($counts[.] // 0) else error("Нужны массивы имён") end) as $v4 |
  ([($v0 | checked_array | map(. as $item6 | 1)), ($v0 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end), ($v0 | checked_array | map(. as $item6 | 1)), true] == [$v3, ($v2 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end), $v4, ([0,($v0 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)]) as $v5 |
  ($v1 | checked_array | map(. as $item7 | [($item7 | checked_item(0)), (($item7 | checked_item(1)) | checked_array | map(. as $item8 | ($item8 | checked_item(0)))), ([($item7 | checked_item(1)),([0,(($item7 | checked_item(0)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | (if ($state8 | checked_condition) then ($item8 | checked_item(1)) else false end)) else error("Свёртка требует массив") end)])) as $v6 |
  ([$v6,$v5] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | ([($item8 | checked_item(1)),(if ($state8 | checked_condition) then (if (($item8 | checked_item(2)) | checked_condition) then ([0,(($item8 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else false end) else false end)] | if (.[0]|type)=="array" then reduce .[0][] as $item10 (.[1]; . as $state10 | (if ($state10 | checked_condition) then (2 == ([([[""], $v2] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end),0] | if (.[0]|type)=="array" then reduce .[0][] as $item12 (.[1]; . as $state12 | (if (($state12 == 0) | checked_condition) then (if (($item12 == $item10) | checked_condition) then 1 else 0 end) else (if (($item12 == ($item8 | checked_item(0))) | checked_condition) then 2 else $state12 end) end)) else error("Свёртка требует массив") end)) else false end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end);
def fuma_specialization_sites($arg):
  ($arg | checked_item(2)) as $v0 |
  ($arg | checked_item(3)) as $v1 |
  ($arg | checked_item(4)) as $v2 |
  ($arg | checked_item(5)) as $v3 |
  ($v1 | checked_array | map(. as $item5 | [$item5, ($v2 | checked_array | map(. as $item6 | [($item6 | checked_item(0)), ([($item6 | checked_item(1)),0] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if (($item7 == $item5) | checked_condition) then ($state7 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else $state7 end)) else error("Свёртка требует массив") end), ([($item6 | checked_item(2)),0] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if (($item7 == $item5) | checked_condition) then ($state7 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else $state7 end)) else error("Свёртка требует массив") end)]))])) as $v4 |
  ($v4 | checked_array | map(. as $item6 | [($item6 | checked_item(0)), (($item6 | checked_item(1)) | checked_array | map(. as $item7 | [([($item7 | checked_item(1)), ($item7 | checked_item(2))] == [0, 0]), [($item7 | checked_item(0)), (($item7 | checked_item(1)) == ($item7 | checked_item(2)))]]))])) as $v5 |
  ($v5 | checked_array | map(. as $item7 | [($item7 | checked_item(0)), ([($item7 | checked_item(1)),$v3] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | (if (($item8 | checked_item(0)) | checked_condition) then $state8 else ([$state8, [($item8 | checked_item(1))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end)) else error("Свёртка требует массив") end)])) as $v6 |
  fuma_specialization_chain([$v0, $v6]) as $v7 |
  ([($arg | checked_item(0)), 0, false] == [($arg | checked_item(1)), ($v3 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end), ([($arg | checked_item(0)),($v0 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)]) as $v8 |
  (if ($v8 | checked_condition) then $v7 else false end);
def fuma_position_bounds($arg):
  $arg as $v0 |
  [] as $v1 |
  ($v0 | checked_array | map(. as $item3 | [($item3 | checked_item(0)), fuma_vector_bounds(($item3 | checked_item(2)))])) as $v2 |
  ([$v0,true] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | ([$state4, (($item4 | checked_item(0)) == ($item4 | checked_item(1))), (($item4 | checked_item(0)) == "")] == [true, true, false])) else error("Свёртка требует массив") end) as $v3 |
  ([$v2,true] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | (if (((($item5 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 0) | checked_condition) then false else ([($item5 | checked_item(1)),$state5] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if (([$item7,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else $state7 end)) else error("Свёртка требует массив") end) end)) else error("Свёртка требует массив") end) as $v4 |
  ([$v3, $v4] == [true, true]) as $v5 |
  [$v5, (if ($v5 | checked_condition) then $v2 else $v1 end)];
def fuma_integer_set_kind($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($v1 == ($v1 | checked_array | map(. as $item4 | "целое"))) as $v3 |
  (if (($v0 == "множество-целых") | checked_condition) then (if (($v2 == "") | checked_condition) then (if ($v3 | checked_condition) then "множество-целых" else "ошибка-аргумента" end) else "ошибка-порядка" end) else (if (($v0 == "упорядочить-множество-целых") | checked_condition) then (if (($v1 == ["множество-целых"]) | checked_condition) then (if (($v2 == "модуль-целого-затем-целое@1") | checked_condition) then "вектор-целых" else "ошибка-порядка" end) else "ошибка-аргумента" end) else "неизвестно" end) end);
def fuma_tree_description($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([($v0 | checked_array | map(. as $item3 | ($item3 | checked_item(0)))), ($v1 | checked_array | map(. as $item3 | ($item3 | checked_item(2))))] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v2 |
  ([$v1,["готово", 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | (if ((($state4 | checked_item(0)) == "готово") | checked_condition) then [(if ((($item4 | checked_item(2)) == "") | checked_condition) then "имя-листа" else (if ((($item4 | checked_item(0)) == "литерал") | checked_condition) then "готово" else (if (([["целое", "строка", "непустая"],false] | if (.[0]|type)=="array" then reduce .[0][] as $item6 (.[1]; . as $state6 | (if ((($item4 | checked_item(0)) == $item6) | checked_condition) then true else $state6 end)) else error("Свёртка требует массив") end) | checked_condition) then (if ((($item4 | checked_item(1)) == "") | checked_condition) then "готово" else "параметр-листа" end) else "вид-листа" end) end) end), (($state4 | checked_item(1)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)] else $state4 end)) else error("Свёртка требует массив") end) as $v3 |
  ([$v0,["готово", 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | (if ((($state5 | checked_item(0)) == "готово") | checked_condition) then [(if ((($item5 | checked_item(0)) == "") | checked_condition) then "имя-массива" else ([([($item5 | checked_item(1)), (if ((($item5 | checked_item(2)) == "") | checked_condition) then [] else [($item5 | checked_item(2))] end)] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end),"готово"] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if (($item7 == "") | checked_condition) then "ссылка-формы" else (if (([$v2,false] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | (if (($item9 == $item7) | checked_condition) then true else $state9 end)) else error("Свёртка требует массив") end) | checked_condition) then $state7 else "ссылка-формы" end) end)) else error("Свёртка требует массив") end) end), (($state5 | checked_item(1)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)] else $state5 end)) else error("Свёртка требует массив") end) as $v4 |
  (if ((($v3 | checked_item(0)) == "готово") | checked_condition) then (if ((($v4 | checked_item(0)) == "готово") | checked_condition) then ["готово", 0] else $v4 end) else $v3 end);
def fuma_tree_inhabited($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  fuma_tree_description([$v0, $v1]) as $v3 |
  ($v3 | checked_item(0)) as $v4 |
  ($v1 | checked_array | map(. as $item6 | ($item6 | checked_item(2)))) as $v5 |
  ([([$v5, ($v0 | checked_array | map(. as $item7 | ($item7 | checked_item(0))))] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end),false] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if ($state7 | checked_condition) then true else ($item7 == $v2) end)) else error("Свёртка требует массив") end) as $v6 |
  ($v5 | checked_array | map(. as $item8 | [$item8, false])) as $v7 |
  ([$v0,$v7] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | ([$v0,$v7] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | (if (([($item11 | checked_item(1)),true] | if (.[0]|type)=="array" then reduce .[0][] as $item13 (.[1]; . as $state13 | (if ($state13 | checked_condition) then ([$state9,false] | if (.[0]|type)=="array" then reduce .[0][] as $item15 (.[1]; . as $state15 | (if ($state15 | checked_condition) then true else (($item15 | checked_item(0)) == $item13) end)) else error("Свёртка требует массив") end) else false end)) else error("Свёртка требует массив") end) | checked_condition) then ([$state11, [[($item11 | checked_item(0)), true]]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) else $state11 end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end) as $v8 |
  ([$v8,false] | if (.[0]|type)=="array" then reduce .[0][] as $item10 (.[1]; . as $state10 | (if ($state10 | checked_condition) then true else ($item10 == [$v2, true]) end)) else error("Свёртка требует массив") end) as $v9 |
  ([true, false] | checked_array | map(. as $item11 | ([$v1,false] | if (.[0]|type)=="array" then reduce .[0][] as $item12 (.[1]; . as $state12 | (if ($state12 | checked_condition) then true else (if ((($item12 | checked_item(2)) == $v2) | checked_condition) then ((($item12 | checked_item(0)) == "целое") == $item11) else false end) end)) else error("Свёртка требует массив") end))) as $v10 |
  ($v10 | checked_item(0)) as $v11 |
  ($v10 | checked_item(1)) as $v12 |
  (if ($v6 | checked_condition) then (if ((if ($v11 | checked_condition) then true else (if ($v12 | checked_condition) then true else $v9 end) end) | checked_condition) then "обитаема" else "пуста" end) else "нет-цели" end) as $v13 |
  (if (($v4 == "готово") | checked_condition) then [$v13, $v11, $v12, $v9] else [$v4, false, false, false] end);
def fuma_tree_root($arg):
  ($arg | checked_item(1)) as $v0 |
  ($arg | checked_item(2)) as $v1 |
  ($arg | checked_item(3)) as $v2 |
  (if ((($arg | checked_item(0)) == "обитаема") | checked_condition) then (if ($v0 | checked_condition) then (if ((if ($v1 | checked_condition) then true else $v2 end) | checked_condition) then "любое" else "целое" end) else (if ($v1 | checked_condition) then (if ($v2 | checked_condition) then "с-длиной" else "строка" end) else (if ($v2 | checked_condition) then "массив" else "отказ" end) end) end) else "отказ" end);
def fuma_tree_positions($arg):
  $arg as $v0 |
  ["целое", "строка", "массив", "с-длиной", "любое"] as $v1 |
  ([$v0,true] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | ([$item3,$state3] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | (if ($state5 | checked_condition) then ([$v1,($item5 == "отказ")] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if ($state7 | checked_condition) then true else ($item5 == $item7) end)) else error("Свёртка требует массив") end) else false end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end) as $v2 |
  ([$v0,[false, ($v0 | checked_item(0))]] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | (if (([$item4,true] | if (.[0]|type)=="array" then reduce .[0][] as $item6 (.[1]; . as $state6 | (if (($item6 == "отказ") | checked_condition) then false else $state6 end)) else error("Свёртка требует массив") end) | checked_condition) then (if ((if (($state4 | checked_item(0)) | checked_condition) then ([($item4 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),(($state4 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else true end) | checked_condition) then [true, $item4] else $state4 end) else $state4 end)) else error("Свёртка требует массив") end) as $v3 |
  (if ($v2 | checked_condition) then ($v3 | checked_item(0)) else false end) as $v4 |
  ($v3 | checked_item(1)) as $v5 |
  (if ($v4 | checked_condition) then ($v5 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) else 0 end) as $v6 |
  (($v5 | checked_array | map(. as $item8 | 1)) | checked_array | checked_prefixes) as $v7 |
  ($v7 | checked_array | map(. as $item9 | (if (([$item9,$v6] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ([$v0,"начало"] | if (.[0]|type)=="array" then reduce .[0][] as $item10 (.[1]; . as $state10 | (if (([$item10,false] | if (.[0]|type)=="array" then reduce .[0][] as $item12 (.[1]; . as $state12 | (if (($item12 == "отказ") | checked_condition) then true else $state12 end)) else error("Свёртка требует массив") end) | checked_condition) then $state10 else ([$v1,$state10] | if (.[0]|type)=="array" then reduce .[0][] as $item12 (.[1]; . as $state12 | (if (((($item10 | checked_array) as $array | ($item9) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == $item12) | checked_condition) then (if (($state10 == "начало") | checked_condition) then $item12 else (if (($state10 == $item12) | checked_condition) then $item12 else (if (([[$item12, $state10],true] | if (.[0]|type)=="array" then reduce .[0][] as $item14 (.[1]; . as $state14 | (if (($item14 == "целое") | checked_condition) then false else (if (($item14 == "любое") | checked_condition) then false else $state14 end) end)) else error("Свёртка требует массив") end) | checked_condition) then "с-длиной" else "любое" end) end) end) else $state12 end)) else error("Свёртка требует массив") end) end)) else error("Свёртка требует массив") end) else "граница" end))) as $v8 |
  [$v4, $v6, $v8];
def fuma_tree_path($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($v0 | checked_array | map(. as $item4 | [$item4, ([($item4 | checked_item(2)),((($item4 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == (($item4 | checked_item(2)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end))] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | (if (($item5 == "отказ") | checked_condition) then false else $state5 end)) else error("Свёртка требует массив") end)])) as $v3 |
  ($v3 | checked_array | map(. as $item5 | [($item5 | checked_item(0)), (if ((if (($item5 | checked_item(1)) | checked_condition) then (($item5 | checked_item(0)) | checked_item(3)) else false end) | checked_condition) then ((($item5 | checked_item(0)) | checked_item(0)) == $v1) else false end)])) as $v4 |
  ([$v2,$v4] | if (.[0]|type)=="array" then reduce .[0][] as $item6 (.[1]; . as $state6 | ($v3 | checked_array | map(. as $item8 | [($item8 | checked_item(0)), (if (($item8 | checked_item(1)) | checked_condition) then (if (([$state6,true] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | (if (($item9 | checked_item(1)) | checked_condition) then (if (((((($item9 | checked_item(0)) | checked_item(2)) | checked_array) as $array | ($item6) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == "массив") | checked_condition) then $state9 else false end) else $state9 end)) else error("Свёртка требует массив") end) | checked_condition) then ([$state6,false] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | (if ($state9 | checked_condition) then true else (if (($item9 | checked_item(1)) | checked_condition) then ((((($item9 | checked_item(0)) | checked_item(1)) | checked_array) as $array | ($item6) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == (($item8 | checked_item(0)) | checked_item(0))) else false end) end)) else error("Свёртка требует массив") end) else false end) else false end)]))) else error("Свёртка требует массив") end) as $v5 |
  ($v5 | checked_array | map(. as $item7 | ($item7 | checked_item(1))));
def fuma_tree_label_outcomes($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($v1 | checked_array | map(. as $item6 | [($item6 | checked_item(2)), (if ((($item6 | checked_item(0)) == "литерал") | checked_condition) then (($item6 | checked_item(1)) == $v4) else (if ((($item6 | checked_item(0)) == "целое") | checked_condition) then false else (if ((($item6 | checked_item(0)) == "непустая") | checked_condition) then (if (($v4 == "") | checked_condition) then false else true end) else true end) end) end), (if ((($item6 | checked_item(0)) == "литерал") | checked_condition) then (if ((($item6 | checked_item(1)) == $v4) | checked_condition) then false else true end) else true end)])) as $v5 |
  ([$v5, ($v2 | checked_array | map(. as $item7 | [$item7, false, true]))] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v6 |
  ($v0 | checked_array | map(. as $item8 | (if (((($item8 | checked_array) as $array | ($v3) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == null) | checked_condition) then [true, true] else ([$v6,[false, false]] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | (if ((($item9 | checked_item(0)) == (($item8 | checked_array) as $array | ($v3) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end)) | checked_condition) then [(if (($item9 | checked_item(1)) | checked_condition) then true else ($state9 | checked_item(0)) end), (if (($item9 | checked_item(2)) | checked_condition) then true else ($state9 | checked_item(1)) end)] else $state9 end)) else error("Свёртка требует массив") end) end)));
def fuma_single_source_path($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (($v1 | if type=="array" then to_entries | group_by(.value) | map((map(.key)|min) as $first | .[] | .value=$first) | sort_by(.key) | map(.value) else error("Нужен массив") end) == ($v1 | checked_array | map(. as $item3 | 0))) as $v2 |
  ([$v1,([0,($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | (if ($state4 | checked_condition) then (if ((($item4 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == $v0) | checked_condition) then (if ($v2 | checked_condition) then ([$item4,true] | if (.[0]|type)=="array" then reduce .[0][] as $item6 (.[1]; . as $state6 | (if (([$item6,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else $state6 end)) else error("Свёртка требует массив") end) else false end) else false end) else false end)) else error("Свёртка требует массив") end);
def fuma_binding_source($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v1,[$v0, false, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if (($state3 | checked_item(1)) | checked_condition) then $state3 else (if ((($item3 | checked_item(0)) == ($state3 | checked_item(0))) | checked_condition) then (if (($item3 | checked_item(1)) | checked_condition) then [($item3 | checked_item(2)), false, (($state3 | checked_item(2)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)] else [($state3 | checked_item(0)), true, ($state3 | checked_item(2))] end) else [($state3 | checked_item(0)), false, (($state3 | checked_item(2)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)] end) end)) else error("Свёртка требует массив") end) as $v2 |
  [($v2 | checked_item(1)), ($v2 | checked_item(2))];
def fuma_tree_side_name($arg):
  (if ((($arg | checked_item(1)) == "") | checked_condition) then "" else (["", $arg] | if (.[0]|type)=="string" and (.[1]|type)=="array" and all(.[1][];type=="string") then .[0] as $sep | .[1] | join($sep) else error("Нужны разделитель и строки") end) end);
def fuma_tree_rename($arg):
  [["0", ($arg | checked_item(0))], ["1", ($arg | checked_item(1))]] as $v0 |
  ($v0 | checked_array | map(. as $item2 | [((($item2 | checked_item(1)) | checked_item(0)) | checked_array | map(. as $item3 | [fuma_tree_side_name([($item2 | checked_item(0)), ($item3 | checked_item(0))]), (($item3 | checked_item(1)) | checked_array | map(. as $item4 | fuma_tree_side_name([($item2 | checked_item(0)), $item4]))), fuma_tree_side_name([($item2 | checked_item(0)), ($item3 | checked_item(2))])])), ((($item2 | checked_item(1)) | checked_item(1)) | checked_array | map(. as $item3 | [($item3 | checked_item(0)), ($item3 | checked_item(1)), fuma_tree_side_name([($item2 | checked_item(0)), ($item3 | checked_item(2))])])), fuma_tree_side_name([($item2 | checked_item(0)), (($item2 | checked_item(1)) | checked_item(2))])])) as $v1 |
  ($v1 | checked_item(0)) as $v2 |
  ($v1 | checked_item(1)) as $v3 |
  [([($v2 | checked_item(0)), ($v3 | checked_item(0))] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), ([($v2 | checked_item(1)), ($v3 | checked_item(1))] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), ($v2 | checked_item(2)), ($v3 | checked_item(2))];
def fuma_tree_states($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  fuma_tree_description([$v0, $v1]) as $v2 |
  ([($v0 | checked_array | map(. as $item4 | ($item4 | checked_item(0)))), ($v1 | checked_array | map(. as $item4 | ($item4 | checked_item(2))))] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v3 |
  ([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) as $v4 |
  ($v4 | checked_array | map(. as $item6 | "")) as $v5 |
  ([$v1,$v5] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if ((($item7 | checked_item(0)) == "литерал") | checked_condition) then (if (([$state7,(($item7 | checked_item(1)) == "")] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | (if ($state9 | checked_condition) then true else (($item7 | checked_item(1)) == $item9) end)) else error("Свёртка требует массив") end) | checked_condition) then $state7 else ([$state7, [($item7 | checked_item(1))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end) else $state7 end)) else error("Свёртка требует массив") end) as $v6 |
  ([$v6,""] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | (if (([(([$state8] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),(([$item8] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $item8 else $state8 end)) else error("Свёртка требует массив") end) as $v7 |
  (["", [$v7, "а"]] | if (.[0]|type)=="string" and (.[1]|type)=="array" and all(.[1][];type=="string") then .[0] as $sep | .[1] | join($sep) else error("Нужны разделитель и строки") end) as $v8 |
  ([[""], $v6, [$v8]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v9 |
  ($v9 | checked_array | map(. as $item11 | ["строка", $item11])) as $v10 |
  ([[["целое", ""]], $v10] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v11 |
  ($v11 | checked_array | map(. as $item13 | [($item13 | checked_item(0)), ([[0, ($item13 | checked_item(1))], ([(if ((($item13 | checked_item(0)) == "целое") | checked_condition) then 0 else 1 end), 0, 1] | if all(.[]; exact_safe_integer) and .[1]<=.[0] and .[0]<=.[2] then .[0] else error("Целое вне объявленного диапазона") end)] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end)), $v4])) as $v12 |
  ($v12 | checked_array | map(. as $item14 | ([$v1,$v5] | if (.[0]|type)=="array" then reduce .[0][] as $item15 (.[1]; . as $state15 | (if ((if ((($item15 | checked_item(0)) == "литерал") | checked_condition) then (($item15 | checked_item(1)) == ($item14 | checked_item(1))) else (if ((($item15 | checked_item(0)) == "непустая") | checked_condition) then (if ((($item14 | checked_item(0)) == "строка") | checked_condition) then (if ((($item14 | checked_item(1)) == "") | checked_condition) then false else true end) else false end) else (($item15 | checked_item(0)) == ($item14 | checked_item(0))) end) end) | checked_condition) then (if (([$state15,false] | if (.[0]|type)=="array" then reduce .[0][] as $item17 (.[1]; . as $state17 | (if ($state17 | checked_condition) then true else ($item17 == ($item15 | checked_item(2))) end)) else error("Свёртка требует массив") end) | checked_condition) then $state15 else ([$state15, [($item15 | checked_item(2))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end) else $state15 end)) else error("Свёртка требует массив") end))) as $v13 |
  (([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item15 | $v5)) as $v14 |
  ($v0 | checked_array | map(. as $item16 | [($item16 | checked_item(1)), ($item16 | checked_item(2)), true, 0, ($item16 | checked_item(0))])) as $v15 |
  [$v14, $v15] as $v16 |
  (([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item18 | $v16)) as $v17 |
  ([$v17, [$v16]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v18 |
  ([$v0,true] | if (.[0]|type)=="array" then reduce .[0][] as $item20 (.[1]; . as $state20 | (if ($state20 | checked_condition) then (if ((($item20 | checked_item(2)) == "") | checked_condition) then ([(($item20 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else false end) else false end)) else error("Свёртка требует массив") end) as $v19 |
  ([$v0,$v5] | if (.[0]|type)=="array" then reduce .[0][] as $item21 (.[1]; . as $state21 | ([$state21, ($item21 | checked_item(1)), [($item21 | checked_item(0))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)) else error("Свёртка требует массив") end) as $v20 |
  ([[""], ($v0 | checked_array | map(. as $item22 | ($item22 | checked_item(0))))] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v21 |
  ([$v21,[[false, $v13, 0], (([".."] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item23 | ""))]] | if (.[0]|type)=="array" then reduce .[0][] as $item23 (.[1]; . as $state23 | (if ((($state23 | checked_item(0)) | checked_item(0)) | checked_condition) then $state23 else ([[([($state23 | checked_item(1)),($state23 | checked_item(0))] | if (.[0]|type)=="array" then reduce .[0][] as $item25 (.[1]; . as $state25 | (if (($state25 | checked_item(0)) | checked_condition) then $state25 else ([[(([($state25 | checked_item(1)),[0, $v14]] | if (.[0]|type)=="array" then reduce .[0][] as $item27 (.[1]; . as $state27 | [(($state27 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if (([($state27 | checked_item(0)),($state25 | checked_item(2))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ($state27 | checked_item(1)) else ([($state27 | checked_item(1)), [$item27]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end)]) else error("Свёртка требует массив") end) | checked_item(1))],$state25] | if (.[0]|type)=="array" then reduce .[0][] as $item27 (.[1]; . as $state27 | ([[([(([$v20,[$v18, ([$v18,$v17] | if (.[0]|type)=="array" then reduce .[0][] as $item29 (.[1]; . as $state29 | ([$state29, [$item29]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)) else error("Свёртка требует массив") end)]] | if (.[0]|type)=="array" then reduce .[0][] as $item29 (.[1]; . as $state29 | ([($state29 | checked_item(1)),[($state29 | checked_item(0)), $v17]] | if (.[0]|type)=="array" then reduce .[0][] as $item31 (.[1]; . as $state31 | ([(if (([($item31 | checked_item(1)),false] | if (.[0]|type)=="array" then reduce .[0][] as $item33 (.[1]; . as $state33 | (if ($state33 | checked_condition) then true else (if (($item33 | checked_item(2)) | checked_condition) then (if (([($item33 | checked_item(3)),(($item33 | checked_item(0)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then true else (if ((($item33 | checked_item(1)) == "") | checked_condition) then false else true end) end) else false end) end)) else error("Свёртка требует массив") end) | checked_condition) then $item27 else ((["."] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item33 | $v5)) end),$state31] | if (.[0]|type)=="array" then reduce .[0][] as $item33 (.[1]; . as $state33 | ([[($item31 | checked_item(1))],$state33] | if (.[0]|type)=="array" then reduce .[0][] as $item35 (.[1]; . as $state35 | ([[($item35 | checked_array | map(. as $item37 | (if (($item37 | checked_item(2)) | checked_condition) then (if (([$item33,false] | if (.[0]|type)=="array" then reduce .[0][] as $item38 (.[1]; . as $state38 | (if ($state38 | checked_condition) then true else (if (([($item37 | checked_item(3)),(($item37 | checked_item(0)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ($item38 == ((($item37 | checked_item(0)) | checked_array) as $array | (($item37 | checked_item(3))) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end)) else (if ((($item37 | checked_item(1)) == "") | checked_condition) then false else ($item38 == ($item37 | checked_item(1))) end) end) end)) else error("Свёртка требует массив") end) | checked_condition) then (if (([($item37 | checked_item(3)),(($item37 | checked_item(0)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then [($item37 | checked_item(0)), ($item37 | checked_item(1)), true, (($item37 | checked_item(3)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($item37 | checked_item(4))] else $item37 end) else [($item37 | checked_item(0)), ($item37 | checked_item(1)), false, 0, ($item37 | checked_item(4))] end) else $item37 end)))],$state35] | if (.[0]|type)=="array" then reduce .[0][] as $item37 (.[1]; . as $state37 | (if (([($state37 | checked_item(0)),false] | if (.[0]|type)=="array" then reduce .[0][] as $item39 (.[1]; . as $state39 | (if ($state39 | checked_condition) then true else (($item39 | checked_item(1)) == $item37) end)) else error("Свёртка требует массив") end) | checked_condition) then $state37 else ([[[([[$item33],($item31 | checked_item(0))] | if (.[0]|type)=="array" then reduce .[0][] as $item39 (.[1]; . as $state39 | ([$state39, [$item39]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)) else error("Свёртка требует массив") end), $item37]],$state37] | if (.[0]|type)=="array" then reduce .[0][] as $item39 (.[1]; . as $state39 | [([($state39 | checked_item(0)), [$item39]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), ([($state39 | checked_item(1)), [$item39]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)]) else error("Свёртка требует массив") end) end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end) | checked_item(0)),($state25 | checked_item(1))] | if (.[0]|type)=="array" then reduce .[0][] as $item29 (.[1]; . as $state29 | ([[([($item29 | checked_item(1)),$v5] | if (.[0]|type)=="array" then reduce .[0][] as $item31 (.[1]; . as $state31 | (if ((if (($item31 | checked_item(2)) | checked_condition) then (($item31 | checked_item(3)) == (($item31 | checked_item(0)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)) else false end) | checked_condition) then (if (([$state31,false] | if (.[0]|type)=="array" then reduce .[0][] as $item33 (.[1]; . as $state33 | (if ($state33 | checked_condition) then true else ($item33 == ($item31 | checked_item(4))) end)) else error("Свёртка требует массив") end) | checked_condition) then $state31 else ([$state31, [($item31 | checked_item(4))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end) else $state31 end)) else error("Свёртка требует массив") end)],$state29] | if (.[0]|type)=="array" then reduce .[0][] as $item31 (.[1]; . as $state31 | (if (([$state31,false] | if (.[0]|type)=="array" then reduce .[0][] as $item33 (.[1]; . as $state33 | (if ($state33 | checked_condition) then true else ([$item31,(($item31 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == ($item33 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end))] | if (.[0]|type)=="array" then reduce .[0][] as $item35 (.[1]; . as $state35 | (if ($state35 | checked_condition) then ([$item33,false] | if (.[0]|type)=="array" then reduce .[0][] as $item37 (.[1]; . as $state37 | (if ($state37 | checked_condition) then true else ($item37 == $item35) end)) else error("Свёртка требует массив") end) else false end)) else error("Свёртка требует массив") end) end)) else error("Свёртка требует массив") end) | checked_condition) then $state31 else ([$state31, [$item31]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end)],$state27] | if (.[0]|type)=="array" then reduce .[0][] as $item29 (.[1]; . as $state29 | [((($state25 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == ($item29 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)), $item29, (if ($v19 | checked_condition) then (($state25 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) else 0 end)]) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end) end)) else error("Свёртка требует массив") end)],$state23] | if (.[0]|type)=="array" then reduce .[0][] as $item25 (.[1]; . as $state25 | [$item25, (if (($item25 | checked_item(0)) | checked_condition) then $v5 else ([[($state25 | checked_item(1))],($state25 | checked_item(1))] | if (.[0]|type)=="array" then reduce .[0][] as $item27 (.[1]; . as $state27 | ([$state27, $item27] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)) else error("Свёртка требует массив") end) end)]) else error("Свёртка требует массив") end) end)) else error("Свёртка требует массив") end) as $v22 |
  ($v22 | checked_item(0)) as $v23 |
  ($v23 | checked_item(1)) as $v24 |
  (if (($v23 | checked_item(0)) | checked_condition) then ([0,($v24 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else false end) as $v25 |
  [(($v2 | checked_item(0)) == "готово"), $v3, $v25, $v24];
def fuma_tree_composite_step($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v0 | checked_item(0)) as $v2 |
  ($v0 | checked_item(1)) as $v3 |
  ($v0 | checked_item(2)) as $v4 |
  ($v1 | checked_item(0)) as $v5 |
  ($v1 | checked_item(1)) as $v6 |
  ([$v3, $v4] | checked_array | map(. as $item8 | ($v1 | checked_array | map(. as $item9 | ([$item8,false] | if (.[0]|type)=="array" then reduce .[0][] as $item10 (.[1]; . as $state10 | (if ($state10 | checked_condition) then true else ($item10 == $item9) end)) else error("Свёртка требует массив") end))))) as $v7 |
  ($v7 | checked_item(0)) as $v8 |
  ($v7 | checked_item(1)) as $v9 |
  ($v9 | checked_item(2)) as $v10 |
  ($v9 | checked_item(3)) as $v11 |
  ($v6 == "объединение") as $v12 |
  ($v6 == "пересечение") as $v13 |
  (if ($v12 | checked_condition) then (if ($v10 | checked_condition) then true else $v11 end) else (if ($v10 | checked_condition) then ($v11 == $v13) else false end) end) as $v14 |
  (if (($v2 == "готово") | checked_condition) then (if (($v5 == "") | checked_condition) then "пустое-имя" else (if (($v8 | checked_item(0)) | checked_condition) then "повтор-имени" else (if (($v8 | checked_item(2)) | checked_condition) then (if (($v8 | checked_item(3)) | checked_condition) then (if ($v12 | checked_condition) then "готово" else (if ($v13 | checked_condition) then "готово" else (if (($v6 == "разность") | checked_condition) then "готово" else "операция" end) end) end) else "ссылка-формы" end) else "ссылка-формы" end) end) end) else $v2 end) as $v15 |
  (if (($v15 == "готово") | checked_condition) then [$v15, ([$v3, [$v5]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), (if ($v14 | checked_condition) then ([$v4, [$v5]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) else $v4 end)] else [$v15, $v3, $v4] end);
def fuma_tree_composite_emptiness($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  fuma_tree_states([$v0, $v1]) as $v4 |
  ($v4 | checked_item(1)) as $v5 |
  ($v4 | checked_item(2)) as $v6 |
  ($v4 | checked_item(3)) as $v7 |
  ($v7 | checked_array | map(. as $item9 | ([$v2,["готово", $v5, $item9]] | if (.[0]|type)=="array" then reduce .[0][] as $item10 (.[1]; . as $state10 | fuma_tree_composite_step([$state10, $item10])) else error("Свёртка требует массив") end))) as $v8 |
  ($v8 | checked_array | map(. as $item10 | ([($item10 | checked_item(1)), ($item10 | checked_item(2))] | checked_array | map(. as $item11 | ([$item11,false] | if (.[0]|type)=="array" then reduce .[0][] as $item12 (.[1]; . as $state12 | (if ($state12 | checked_condition) then true else ($item12 == $v3) end)) else error("Свёртка требует массив") end))))) as $v9 |
  ([$v8,($v4 | checked_item(0))] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | (if ($state11 | checked_condition) then (($item11 | checked_item(0)) == "готово") else false end)) else error("Свёртка требует массив") end) as $v10 |
  ([$v9,(if ($v10 | checked_condition) then (if ($v6 | checked_condition) then "пусто" else "неизвестно" end) else "отказ" end)] | if (.[0]|type)=="array" then reduce .[0][] as $item12 (.[1]; . as $state12 | (if (($state12 == "отказ") | checked_condition) then "отказ" else (if (($item12 | checked_item(0)) | checked_condition) then (if (($item12 | checked_item(1)) | checked_condition) then "непусто" else $state12 end) else "отказ" end) end)) else error("Свёртка требует массив") end);
def fuma_tree_composite_inclusion($arg):
  fuma_tree_rename([($arg | checked_item(0)), ($arg | checked_item(1))]) as $v0 |
  (($arg | checked_item(2)) | checked_array | map(. as $item2 | [fuma_tree_side_name(["1", ($item2 | checked_item(0))]), ($item2 | checked_item(1)), fuma_tree_side_name(["1", ($item2 | checked_item(2))]), fuma_tree_side_name(["1", ($item2 | checked_item(3))])])) as $v1 |
  ["2", "разность", ($v0 | checked_item(2)), ($v0 | checked_item(3))] as $v2 |
  fuma_tree_composite_emptiness([($v0 | checked_item(0)), ($v0 | checked_item(1)), ([$v1, [$v2]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), "2"]) as $v3 |
  (if (($v3 == "пусто") | checked_condition) then "доказано" else (if (($v3 == "непусто") | checked_condition) then "опровергнуто" else $v3 end) end);
def fuma_tree_array_alternative($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  (if (([($v2 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),($v0 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (($v2 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == ([$v2,0] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | (if (([$state4,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then -1 else (if (([$item4,false] | if (.[0]|type)=="array" then reduce .[0][] as $item6 (.[1]; . as $state6 | (if ($state6 | checked_condition) then true else (if (([$state4,($v0 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ($item6 == (($v0 | checked_array) as $array | ($state4) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end)) else (if (($v1 == "") | checked_condition) then false else ($item6 == $v1) end) end) end)) else error("Свёртка требует массив") end) | checked_condition) then ($state4 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else -1 end) end)) else error("Свёртка требует массив") end)) end);
def fuma_tree_matching_names($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($v0 | checked_array | map(. as $item3 | fuma_tree_array_alternative([($item3 | checked_item(1)), ($item3 | checked_item(2)), $v1]))) as $v2 |
  (([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item4 | "")) as $v3 |
  ([$v0,[0, $v3]] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | [(($state5 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((true == (($v2 | checked_array) as $array | (($state5 | checked_item(0))) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end)) | checked_condition) then (if (([($state5 | checked_item(1)),false] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if ($state7 | checked_condition) then true else ($item7 == ($item5 | checked_item(0))) end)) else error("Свёртка требует массив") end) | checked_condition) then ($state5 | checked_item(1)) else ([($state5 | checked_item(1)), [($item5 | checked_item(0))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end) else ($state5 | checked_item(1)) end)]) else error("Свёртка требует массив") end) as $v4 |
  ($v4 | checked_item(1));
def fuma_tree_composite_diagonal($arg):
  fuma_tree_rename([($arg | checked_item(0)), ($arg | checked_item(1))]) as $v0 |
  (($arg | checked_item(2)) | checked_array | map(. as $item2 | [fuma_tree_side_name(["1", ($item2 | checked_item(0))]), ($item2 | checked_item(1)), fuma_tree_side_name(["1", ($item2 | checked_item(2))]), fuma_tree_side_name(["1", ($item2 | checked_item(3))])])) as $v1 |
  ($arg | checked_item(3)) as $v2 |
  fuma_tree_states([($v0 | checked_item(0)), ($v0 | checked_item(1))]) as $v3 |
  ($v3 | checked_item(3)) as $v4 |
  ($v4 | checked_array | map(. as $item6 | fuma_tree_matching_names([($v0 | checked_item(0)), ($v2 | checked_array | map(. as $item7 | $item6))]))) as $v5 |
  ($v5 | checked_array | map(. as $item7 | ([$v1,["готово", ($v3 | checked_item(1)), $item7]] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | fuma_tree_composite_step([$state8, $item8])) else error("Свёртка требует массив") end))) as $v6 |
  ($v6 | checked_item(0)) as $v7 |
  ([[($v0 | checked_item(2)), ($v0 | checked_item(3))],(if (($v3 | checked_item(0)) | checked_condition) then (($v7 | checked_item(0)) == "готово") else false end)] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | (if ($state9 | checked_condition) then ([($v7 | checked_item(1)),false] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | (if ($state11 | checked_condition) then true else ($item11 == $item9) end)) else error("Свёртка требует массив") end) else false end)) else error("Свёртка требует массив") end) as $v8 |
  ($v6 | checked_array | map(. as $item10 | ([($item10 | checked_item(2)),false] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | (if ($state11 | checked_condition) then true else ($item11 == ($v0 | checked_item(3))) end)) else error("Свёртка требует массив") end))) as $v9 |
  ([$v4,[0, true]] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | [(($state11 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if (($state11 | checked_item(1)) | checked_condition) then (if (([$item11,false] | if (.[0]|type)=="array" then reduce .[0][] as $item13 (.[1]; . as $state13 | (if ($state13 | checked_condition) then true else ($item13 == ($v0 | checked_item(2))) end)) else error("Свёртка требует массив") end) | checked_condition) then (true == (($v9 | checked_array) as $array | (($state11 | checked_item(0))) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end)) else true end) else false end)]) else error("Свёртка требует массив") end) as $v10 |
  (if ($v8 | checked_condition) then (if (($v10 | checked_item(1)) | checked_condition) then (if (($v3 | checked_item(2)) | checked_condition) then "доказано" else "неизвестно" end) else "опровергнуто" end) else "отказ" end);
def fuma_tree_algebra($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  fuma_tree_states([$v0, $v1]) as $v4 |
  ($v4 | checked_item(1)) as $v5 |
  ($v4 | checked_item(2)) as $v6 |
  ($v4 | checked_item(3)) as $v7 |
  ([[$v2, $v3],($v4 | checked_item(0))] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | (if ($state9 | checked_condition) then ([$v5,false] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | (if ($state11 | checked_condition) then true else ($item11 == $item9) end)) else error("Свёртка требует массив") end) else false end)) else error("Свёртка требует массив") end) as $v8 |
  ($v7 | checked_array | map(. as $item10 | ([$v2, $v3] | checked_array | map(. as $item11 | ([$item10,false] | if (.[0]|type)=="array" then reduce .[0][] as $item12 (.[1]; . as $state12 | (if ($state12 | checked_condition) then true else ($item12 == $item11) end)) else error("Свёртка требует массив") end))))) as $v9 |
  ($v9 | checked_array | map(. as $item11 | [(if (($item11 | checked_item(0)) | checked_condition) then true else ($item11 | checked_item(1)) end), (if (($item11 | checked_item(0)) | checked_condition) then ($item11 | checked_item(1)) else false end), (if (($item11 | checked_item(1)) | checked_condition) then false else ($item11 | checked_item(0)) end)])) as $v10 |
  ([0, 1, 2] | checked_array | map(. as $item12 | (if ($v8 | checked_condition) then (if (([$v10,false] | if (.[0]|type)=="array" then reduce .[0][] as $item13 (.[1]; . as $state13 | (if ($state13 | checked_condition) then true else ([$item13, ([$item12, 0, 2] | if all(.[]; exact_safe_integer) and .[1]<=.[0] and .[0]<=.[2] then .[0] else error("Целое вне объявленного диапазона") end)] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end)) end)) else error("Свёртка требует массив") end) | checked_condition) then "непусто" else (if ($v6 | checked_condition) then "пусто" else "неизвестно" end) end) else "отказ" end)));
def fuma_tree_compare($arg):
  fuma_tree_algebra($arg) as $v0 |
  (if ((($v0 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 3) | checked_condition) then ($v0 | checked_item(2)) else "отказ" end) as $v1 |
  (if (($v1 == "пусто") | checked_condition) then "доказано" else (if (($v1 == "непусто") | checked_condition) then "опровергнуто" else $v1 end) end);
def fuma_tree_inclusion($arg):
  fuma_tree_compare(fuma_tree_rename($arg));
def fuma_tree_return($arg):
  ([($arg | checked_item(0)),[true, ((["."] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item1 | "вход"))]] | if (.[0]|type)=="array" then reduce .[0][] as $item1 (.[1]; . as $state1 | [(if ((if ((($item1 | checked_item(0)) == "") | checked_condition) then false else ($state1 | checked_item(0)) end) | checked_condition) then ([false, true] == ($item1 | checked_array | map(. as $item3 | ([($state1 | checked_item(1)),false] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | (if (($item3 == $item4) | checked_condition) then true else $state4 end)) else error("Свёртка требует массив") end)))) else false end), ([($state1 | checked_item(1)), [($item1 | checked_item(0))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)]) else error("Свёртка требует массив") end) as $v0 |
  ([($v0 | checked_item(1)),false] | if (.[0]|type)=="array" then reduce .[0][] as $item2 (.[1]; . as $state2 | (if (($item2 == ($arg | checked_item(1))) | checked_condition) then true else $state2 end)) else error("Свёртка требует массив") end) as $v1 |
  ([true, true, "доказано", true] == [($v0 | checked_item(0)), $v1, ($arg | checked_item(2)), ($arg | checked_item(3))]);
def fuma_tree_wrap($arg):
  ($arg | checked_item(0)) as $v0 |
  ($v0 | checked_item(0)) as $v1 |
  ($v0 | checked_item(1)) as $v2 |
  ($v0 | checked_item(2)) as $v3 |
  ([$v1,($v2 | checked_array | map(. as $item5 | ($item5 | checked_item(2))))] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | ([$state5, ($item5 | checked_item(1)), [($item5 | checked_item(0)), ($item5 | checked_item(2))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)) else error("Свёртка требует массив") end) as $v4 |
  ([$v4,$v3] | if (.[0]|type)=="array" then reduce .[0][] as $item6 (.[1]; . as $state6 | (if (([(([$state6] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),(([$item6] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $item6 else $state6 end)) else error("Свёртка требует массив") end) as $v5 |
  (["", [$v5, "+"]] | if (.[0]|type)=="string" and (.[1]|type)=="array" and all(.[1][];type=="string") then .[0] as $sep | .[1] | join($sep) else error("Нужны разделитель и строки") end) as $v6 |
  (($arg | checked_item(1)) | checked_array | map(. as $item8 | $v3)) as $v7 |
  [([$v1, [[$v6, $v7, ""]]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), $v2, $v6];
def fuma_tree_diagonal($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (($arg | checked_item(2)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) as $v2 |
  (([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item4 | "")) as $v3 |
  (([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item5 | $v3)) as $v4 |
  ([$v0,$v4] | if (.[0]|type)=="array" then reduce .[0][] as $item6 (.[1]; . as $state6 | (if ((($item6 | checked_item(0)) == $v1) | checked_condition) then (if (([$v2,(($item6 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $state6 else (if (($v2 == (($item6 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)) | checked_condition) then ([$state6, [($item6 | checked_item(1))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) else (if ((($item6 | checked_item(2)) == "") | checked_condition) then $state6 else ([$state6, [([($item6 | checked_item(1)), [($item6 | checked_item(2))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end) end) end) else $state6 end)) else error("Свёртка требует массив") end) as $v5 |
  ($v5 | checked_array | map(. as $item7 | ([$item7,$v3] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | (if (([$state8,false] | if (.[0]|type)=="array" then reduce .[0][] as $item10 (.[1]; . as $state10 | (if (($item10 == $item8) | checked_condition) then true else $state10 end)) else error("Свёртка требует массив") end) | checked_condition) then $state8 else ([$state8, [$item8]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end)) else error("Свёртка требует массив") end))) as $v6 |
  ([$v6,((["."] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item8 | $v3))] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | ([[([$state8,[$v4, $v4]] | if (.[0]|type)=="array" then reduce .[0][] as $item10 (.[1]; . as $state10 | (if (([$item10,false] | if (.[0]|type)=="array" then reduce .[0][] as $item12 (.[1]; . as $state12 | (if ($state12 | checked_condition) then true else ([$item8,false] | if (.[0]|type)=="array" then reduce .[0][] as $item14 (.[1]; . as $state14 | (if (($item14 == $item12) | checked_condition) then true else $state14 end)) else error("Свёртка требует массив") end) end)) else error("Свёртка требует массив") end) | checked_condition) then [([($state10 | checked_item(0)), [$item10]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), ($state10 | checked_item(1))] else [($state10 | checked_item(0)), ([($state10 | checked_item(1)), [$item10]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)] end)) else error("Свёртка требует массив") end)],$v4] | if (.[0]|type)=="array" then reduce .[0][] as $item10 (.[1]; . as $state10 | ([$item8,($item10 | checked_item(0))] | if (.[0]|type)=="array" then reduce .[0][] as $item12 (.[1]; . as $state12 | ([($item10 | checked_item(1)),$state12] | if (.[0]|type)=="array" then reduce .[0][] as $item14 (.[1]; . as $state14 | (if (([($item10 | checked_item(0)),false] | if (.[0]|type)=="array" then reduce .[0][] as $item16 (.[1]; . as $state16 | (if ($state16 | checked_condition) then true else ([$item16,true] | if (.[0]|type)=="array" then reduce .[0][] as $item18 (.[1]; . as $state18 | (if ($state18 | checked_condition) then (if (($item12 == $item18) | checked_condition) then true else ([$item14,false] | if (.[0]|type)=="array" then reduce .[0][] as $item20 (.[1]; . as $state20 | (if (($item20 == $item18) | checked_condition) then true else $state20 end)) else error("Свёртка требует массив") end) end) else false end)) else error("Свёртка требует массив") end) end)) else error("Свёртка требует массив") end) | checked_condition) then $state14 else ([$state14, [([$item14, [$item12]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end);
def fuma_tree_union_goals($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ["2", ((["."] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item3 | ($v0 | checked_item(2)))), ""] as $v2 |
  ($v1 | checked_array | map(. as $item4 | ["3", ((["."] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item5 | $item4)), ""])) as $v3 |
  [([($v0 | checked_item(0)), [$v2], $v3] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), ($v0 | checked_item(1)), "2", "3"];
def fuma_branch_expectation($arg):
  (if ((($arg | checked_item(0)) == "") | checked_condition) then false else (($arg | checked_item(0)) == ($arg | checked_item(1))) end) as $v0 |
  ($arg | checked_item(2)) as $v1 |
  ($arg | checked_item(3)) as $v2 |
  ($arg | checked_item(4)) as $v3 |
  (($arg | checked_item(5)) | checked_array | map(. as $item5 | ([[($item5 | checked_item(0)), ($item5 | checked_item(1))], [(if ($v1 | checked_condition) then (($item5 | checked_item(0)) == false) else true end), ($item5 | checked_item(2))]] | checked_array | map(. as $item6 | [($item6 | checked_item(0)), (if (($item6 | checked_item(0)) | checked_condition) then (if ($v2 | checked_condition) then ([$v3,true] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if (($item7 == ($item6 | checked_item(1))) | checked_condition) then false else $state7 end)) else error("Свёртка требует массив") end) else false end) else false end)])))) as $v4 |
  ([$v4,$v0] | if (.[0]|type)=="array" then reduce .[0][] as $item6 (.[1]; . as $state6 | ([$item6,$state6] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | (if (($item8 | checked_item(1)) | checked_condition) then false else $state8 end)) else error("Свёртка требует массив") end)) else error("Свёртка требует массив") end) as $v5 |
  [$v0, $v5, $v4];
def fuma_tagged_expression($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (((($v0 | checked_item(1)) | checked_item(1)) | checked_item(1)) | checked_item(1)) as $v2 |
  (($v0 | checked_item(1)) | checked_item(2)) as $v3 |
  [($v0 | checked_item(2)), ($v0 | checked_item(3))] as $v4 |
  ($v0 == ["если", ["равно", ["путь", ["переменная", "вход"], 0], $v3], ["массив", (($v0 | checked_item(2)) | checked_item(1)), ["путь", ["переменная", "вход"], ((($v0 | checked_item(2)) | checked_item(2)) | checked_item(2))]], ["массив", (($v0 | checked_item(3)) | checked_item(1)), ["путь", ["переменная", "вход"], ((($v0 | checked_item(3)) | checked_item(2)) | checked_item(2))]]]) as $v5 |
  ($v1 | checked_array | map(. as $item7 | [(($item7 | checked_item(0)) == $v3), ($v4 | checked_array | map(. as $item8 | ([($item7 | checked_item(1)),[1, false, ""]] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | [(($state9 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((($state9 | checked_item(0)) == (($item8 | checked_item(2)) | checked_item(2))) | checked_condition) then true else ($state9 | checked_item(1)) end), (if ((($state9 | checked_item(0)) == (($item8 | checked_item(2)) | checked_item(2))) | checked_condition) then $item9 else ($state9 | checked_item(2)) end)]) else error("Свёртка требует массив") end)))])) as $v6 |
  ($v6 | checked_array | map(. as $item8 | [($item8 | checked_item(0)), [(($v4 | checked_item(0)) | checked_item(1)), [((($item8 | checked_item(1)) | checked_item(0)) | checked_item(2))]], [(($v4 | checked_item(1)) | checked_item(1)), [((($item8 | checked_item(1)) | checked_item(1)) | checked_item(2))]]])) as $v7 |
  fuma_branch_expectation(["вход", $v2, true, ($arg | checked_item(2)), ($arg | checked_item(3)), $v7]) as $v8 |
  ($v6 | checked_array | map(. as $item10 | (if (($item10 | checked_item(0)) | checked_condition) then [((($item10 | checked_item(1)) | checked_item(0)) | checked_item(1)), (($v4 | checked_item(0)) | checked_item(1)), ((($item10 | checked_item(1)) | checked_item(0)) | checked_item(2))] else [((($item10 | checked_item(1)) | checked_item(1)) | checked_item(1)), (($v4 | checked_item(1)) | checked_item(1)), ((($item10 | checked_item(1)) | checked_item(1)) | checked_item(2))] end))) as $v9 |
  ([$v9,$v5] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | (if (($item11 | checked_item(0)) | checked_condition) then $state11 else false end)) else error("Свёртка требует массив") end) as $v10 |
  [(if ($v10 | checked_condition) then ($v8 | checked_item(1)) else false end), $v5, $v9, ($v8 | checked_item(2))];
def fuma_tagged_rows($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) as $v3 |
  ($v3 | checked_array | map(. as $item5 | "")) as $v4 |
  ($v3 | checked_array | map(. as $item6 | ["", $v4])) as $v5 |
  ([$v1,(if (($v2 == "") | checked_condition) then false else ([0,($v0 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) end)] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if ((($item7 | checked_item(2)) == $v2) | checked_condition) then false else $state7 end)) else error("Свёртка требует массив") end) as $v6 |
  ($v0 | checked_array | map(. as $item8 | (($item8 | checked_item(1)) | checked_array | map(. as $item9 | ([$v1,[0, "", ""]] | if (.[0]|type)=="array" then reduce .[0][] as $item10 (.[1]; . as $state10 | (if (($item9 == ($item10 | checked_item(2))) | checked_condition) then [(($state10 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($item10 | checked_item(0)), ($item10 | checked_item(1))] else $state10 end)) else error("Свёртка требует массив") end))))) as $v7 |
  ([$v0,$v6] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | (if (($item9 == [$v2, ($item9 | checked_item(1)), ""]) | checked_condition) then (if (([0,(($item9 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $state9 else false end) else false end)) else error("Свёртка требует массив") end) as $v8 |
  ($v7 | checked_array | map(. as $item10 | ([$item10,[true, true, "", $v4]] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | [false, (if (($state11 | checked_item(1)) | checked_condition) then (if ((($item11 | checked_item(0)) == 1) | checked_condition) then (if (($state11 | checked_item(0)) | checked_condition) then (($item11 | checked_item(1)) == "литерал") else (if (($item11 == [1, "строка", ""]) | checked_condition) then true else ($item11 == [1, "целое", ""]) end) end) else false end) else false end), (if (($state11 | checked_item(0)) | checked_condition) then ($item11 | checked_item(2)) else ($state11 | checked_item(2)) end), (if (($state11 | checked_item(0)) | checked_condition) then $v4 else ([($state11 | checked_item(3)), [($item11 | checked_item(1))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end)]) else error("Свёртка требует массив") end))) as $v9 |
  ([$v9,$v8] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | (if (($item11 | checked_item(1)) | checked_condition) then $state11 else false end)) else error("Свёртка требует массив") end) as $v10 |
  [$v10, (if ($v10 | checked_condition) then ($v9 | checked_array | map(. as $item12 | [($item12 | checked_item(2)), ($item12 | checked_item(3))])) else $v5 end)];
def fuma_tagged_path($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) as $v2 |
  ($v2 | checked_array | map(. as $item4 | "")) as $v3 |
  ($v2 | checked_array | map(. as $item5 | ["", $v3])) as $v4 |
  ([$v0,$v4] | if (.[0]|type)=="array" then reduce .[0][] as $item6 (.[1]; . as $state6 | (if (([$v1,true] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | (if ($state8 | checked_condition) then ((($item6 | checked_item(0)) == ($item8 | checked_item(0))) == ($item8 | checked_item(1))) else false end)) else error("Свёртка требует массив") end) | checked_condition) then ([$state6, [$item6]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) else $state6 end)) else error("Свёртка требует массив") end);
def fuma_branch_edges($arg):
  ($arg | checked_array | map(. as $item1 | [(($item1 | checked_item(1)) | checked_item(2)), (($item1 | checked_item(2)) == 2)])) as $v0 |
  ($arg == ($v0 | checked_array | map(. as $item2 | ["если", ["равно", ["путь", ["переменная", "вход"], 0], ($item2 | checked_item(0))], (if (($item2 | checked_item(1)) | checked_condition) then 2 else 3 end)]))) as $v1 |
  [$v1, (if ($v1 | checked_condition) then $v0 else (([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item3 | ["", false])) end)];
def fuma_fork_widths($arg):
  (([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item1 | [false, 0])) as $v0 |
  0 as $v1 |
  ((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($arg | visit) as $item3 ([0, false, $v0]; . as $state3 | (if (([0,($state3 | checked_item(0))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then [([($state3 | checked_item(0)),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), false, ($state3 | checked_item(2))] else (if ((if (($state3 | checked_item(1)) | checked_condition) then false else (((($item3 | checked_array | map(. as $item5 | ($item5 == "если"))) | checked_array) as $array | ($v1) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true) end) | checked_condition) then [0, true, ([($state3 | checked_item(2)), [[true, ([($item3 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)]]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)] else [([(def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($item3 | visit) as $item5 (0; . as $state5 | ($state5 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end))),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), false, (if (($state3 | checked_item(1)) | checked_condition) then ($state3 | checked_item(2)) else (if ((((($item3 | checked_array | map(. as $item5 | ($item5 == "массив"))) | checked_array) as $array | ($v1) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true) | checked_condition) then ([($state3 | checked_item(2)), [[false, ([($item3 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)]]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) else ($state3 | checked_item(2)) end) end)] end) end))) | checked_item(2));
def fuma_expression_forks($arg):
  fuma_fork_widths($arg) as $v0 |
  ($v0 | checked_array | map(. as $item2 | ($item2 | checked_item(0))));
def fuma_fork_addresses($arg):
  ([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) as $v0 |
  ($v0 | checked_array | map(. as $item2 | $v0)) as $v1 |
  ([$arg,[true, $v0, $v1, true]] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if (($state3 | checked_item(0)) | checked_condition) then (if ($item3 | checked_condition) then [true, ([($state3 | checked_item(1)), [2]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), ($state3 | checked_item(2)), true] else [([($state3 | checked_item(1)),false] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | (if (($item5 == 2) | checked_condition) then true else $state5 end)) else error("Свёртка требует массив") end), (([($state3 | checked_item(1)),[$v0, $v0]] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | [([($state5 | checked_item(0)), [$item5]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), (if (($item5 == 2) | checked_condition) then ([($state5 | checked_item(0)), [3]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) else ($state5 | checked_item(1)) end)]) else error("Свёртка требует массив") end) | checked_item(1)), ([($state3 | checked_item(2)), [($state3 | checked_item(1))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), true] end) else [false, $v0, $v1, false] end)) else error("Свёртка требует массив") end) as $v2 |
  (if (($v2 | checked_item(0)) | checked_condition) then false else ($v2 | checked_item(3)) end) as $v3 |
  [$v3, (if ($v3 | checked_condition) then ($v2 | checked_item(2)) else $v1 end)];
def fuma_open_object($arg):
  (if (($arg == "объект") | checked_condition) then [{"fields": ([]), "positions": ({})}] else [] end);
def fuma_step_field_addresses($arg):
  fuma_fork_addresses(($arg | checked_item(1))) as $v0 |
  ([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) as $v1 |
  ($v1 | checked_array | map(. as $item3 | $v1)) as $v2 |
  0 as $v3 |
  (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce (($arg | checked_item(0)) | visit) as $item5 ([true, false, $v1]; . as $state5 | (if (($state5 | checked_item(0)) | checked_condition) then [false, (((($item5 | checked_array | map(. as $item7 | ($item7 == "массив"))) | checked_array) as $array | ($v3) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true), (([$item5,[0, $v1]] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | [(($state7 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((($state7 | checked_item(0)) == 0) | checked_condition) then $v1 else ([($state7 | checked_item(1)), [($state7 | checked_item(0))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) end)]) else error("Свёртка требует массив") end) | checked_item(1))] else $state5 end))) as $v4 |
  (if (($v4 | checked_item(1)) | checked_condition) then ($v0 | checked_item(0)) else false end) as $v5 |
  [$v5, (if ($v5 | checked_condition) then ([($v0 | checked_item(1)),$v2] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | ([$state7, (($v4 | checked_item(2)) | checked_array | map(. as $item9 | ([$item7, [$item9]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)))] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)) else error("Свёртка требует массив") end) else $v2 end)];
def fuma_step_fields($arg):
  fuma_fork_widths(($arg | checked_item(0))) as $v0 |
  fuma_fork_widths(($arg | checked_item(1))) as $v1 |
  ([$v1,true] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if ($state3 | checked_condition) then (if (($item3 | checked_item(0)) | checked_condition) then (($item3 | checked_item(1)) == 3) else ([$item3] == $v0) end) else false end)) else error("Свёртка требует массив") end) as $v2 |
  (([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item4 | false)) as $v3 |
  (if ($v2 | checked_condition) then ($v1 | checked_array | map(. as $item5 | ($item5 | checked_item(0)))) else $v3 end) as $v4 |
  fuma_step_field_addresses([($arg | checked_item(0)), $v4]);
def fuma_step_leaf_values($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  0 as $v2 |
  (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v0 | visit) as $item4 ([0, false, 0, true]; . as $state4 | (if (([0,($state4 | checked_item(0))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then [([($state4 | checked_item(0)),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), false, ($state4 | checked_item(2)), ($state4 | checked_item(3))] else (if ((if (($state4 | checked_item(1)) | checked_condition) then false else (((($item4 | checked_array | map(. as $item6 | ($item6 == "если"))) | checked_array) as $array | ($v2) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true) end) | checked_condition) then [0, true, ($state4 | checked_item(2)), ($state4 | checked_item(3))] else [([(def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($item4 | visit) as $item6 (0; . as $state6 | ($state6 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end))),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), false, (if (($state4 | checked_item(1)) | checked_condition) then ($state4 | checked_item(2)) else ([($state4 | checked_item(2)), ([($item4 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)] | if all(.[]; exact_safe_integer) and ((.[0]+.[1])|fabs<=9007199254740991) then .[0]+.[1] else error("Нужна точная целая сумма") end) end), (if (($state4 | checked_item(1)) | checked_condition) then ($state4 | checked_item(3)) else (([$v1,[0, ($state4 | checked_item(3))]] | if (.[0]|type)=="array" then reduce .[0][] as $item6 (.[1]; . as $state6 | [(($state6 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if (($state6 | checked_item(1)) | checked_condition) then (if (([($state6 | checked_item(0)),($state4 | checked_item(2))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then true else (if (([([($state6 | checked_item(0)),($state4 | checked_item(2))] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end),([($item4 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($item6 | visit) as $item8 ([true, false]; . as $state8 | [false, (if (($state8 | checked_item(0)) | checked_condition) then (((($item4 | checked_array | map(. as $item10 | ([$item10] == $item8))) | checked_array) as $array | (([1, ([($state6 | checked_item(0)),($state4 | checked_item(2))] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)] | if all(.[]; exact_safe_integer) and ((.[0]+.[1])|fabs<=9007199254740991) then .[0]+.[1] else error("Нужна точная целая сумма") end)) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true) else ($state8 | checked_item(1)) end)])) | checked_item(1)) else true end) end) else false end)]) else error("Свёртка требует массив") end) | checked_item(1)) end)] end) end))) as $v3 |
  ([($v3 | checked_item(2)), ($v3 | checked_item(3))] == [($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end), true]);
def fuma_accumulator_origin($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ["неизвестно", ""] as $v5 |
  ["переменная", $v0] as $v6 |
  ["путь", $v6, $v1] as $v7 |
  ["путь", $v6, $v2] as $v8 |
  ["путь", $v8, $v7] as $v9 |
  ([((([$v0] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 0), ($v1 == $v2), ([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v2,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v3,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)] == [false, false, false, false, false]) as $v10 |
  (if ($v10 | checked_condition) then (if (($v4 == [0]) | checked_condition) then ["нуль", ""] else (if (($v4 == [$v7]) | checked_condition) then ["индекс", $v0] else (if (($v4 == [["длина", $v8]]) | checked_condition) then ["длина", $v0] else (if (($v4 == [["путь", $v9, $v3]]) | checked_condition) then ["ссылка", $v0] else $v5 end) end) end) end) else $v5 end);
def fuma_accumulator_prefix($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  0 as $v4 |
  (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v3 | visit) as $item6 ([true, false]; . as $state6 | (if (($state6 | checked_item(0)) | checked_condition) then [false, (((($item6 | checked_array | map(. as $item8 | ($item8 == "массив"))) | checked_array) as $array | ($v4) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true)] else $state6 end))) as $v5 |
  ["путь", ["переменная", $v0], $v1] as $v6 |
  (if (($v0 == "") | checked_condition) then false else (if (([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (($v2 == $v6) | checked_condition) then ($v3 == ["массив"]) else (if (($v5 | checked_item(1)) | checked_condition) then ($v2 == ["соединить-массивы", $v6, $v3]) else false end) end) end) end);
def fuma_step_growth($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v2 | visit) as $item4 ([0, "неизвестно", false]; . as $state4 | [(($state4 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if (($state4 | checked_item(2)) | checked_condition) then (if (fuma_accumulator_prefix([$v0, $v1, $item4, ["массив"]]) | checked_condition) then "сохранение" else (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($item4 | visit) as $item6 ("неизвестно"; . as $state6 | (if (([1,($item6 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (if (fuma_accumulator_prefix([$v0, $v1, $item4, $item6]) | checked_condition) then "добавление" else $state6 end) else $state6 end))) end) else ($state4 | checked_item(1)) end), (if ((($state4 | checked_item(0)) == 0) | checked_condition) then (($item4 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 1) else false end)])) | checked_item(1));
def fuma_fold_growth($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v0,([0,($v0 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if ($state3 | checked_condition) then ([["длина", "индекс", "ссылка", "нуль"],false] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | (if (($item5 == $item3) | checked_condition) then true else $state5 end)) else error("Свёртка требует массив") end) else false end)) else error("Свёртка требует массив") end) as $v2 |
  ([$v1,[0, (($v0 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == ($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end))]] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | [(($state4 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if (($state4 | checked_item(1)) | checked_condition) then (if (($item4 == "добавление") | checked_condition) then true else (if (($item4 == "сохранение") | checked_condition) then (((($v0 | checked_array) as $array | (($state4 | checked_item(0))) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == "длина") == false) else false end) end) else false end)]) else error("Свёртка требует массив") end) as $v3 |
  (if ($v2 | checked_condition) then ($v3 | checked_item(1)) else false end);
def fuma_initial_record($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  0 as $v4 |
  (if (([$v0,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ($v0 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else 0 end) as $v5 |
  ($v2 | checked_array | map(. as $item7 | true)) as $v6 |
  (if ((($v3 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 1) | checked_condition) then ((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v3 | visit) as $item8 ([0, false]; . as $state8 | [(($state8 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((($state8 | checked_item(0)) == 1) | checked_condition) then ([([$v0,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([($item8 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), ((($item8 | checked_array | map(. as $item10 | ($item10 == "массив"))) | checked_array) as $array | ($v4) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end), ((($item8 | checked_array | map(. as $item10 | (([$v6,[0, false]] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | [(($state11 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if (([0,($state11 | checked_item(0))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (if (($item10 == ([($state11 | checked_item(0)),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)) | checked_condition) then true else ($state11 | checked_item(1)) end) else false end)]) else error("Свёртка требует массив") end) | checked_item(1)))) | checked_array) as $array | ($v5) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end)] == [false, $v1, true, true]) else ($state8 | checked_item(1)) end)])) | checked_item(1)) else false end);
def fuma_record_link($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($arg | checked_item(5)) as $v5 |
  0 as $v6 |
  (if ((($v5 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 1) | checked_condition) then ((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v5 | visit) as $item8 ([0, false]; . as $state8 | [(($state8 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((($state8 | checked_item(0)) == 1) | checked_condition) then ([([($item8 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end), ((($item8 | checked_array | map(. as $item10 | ($item10 == "массив"))) | checked_array) as $array | ($v6) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end), (([$item8,[-1, true]] | if (.[0]|type)=="array" then reduce .[0][] as $item10 (.[1]; . as $state10 | [(($state10 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((($state10 | checked_item(0)) == $v3) | checked_condition) then (if (([($state10 | checked_item(0)),0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then true else (fuma_accumulator_origin([$v0, $v1, $v2, ($state10 | checked_item(0)), [$item10]]) == ["неизвестно", ""]) end) else ($state10 | checked_item(1)) end)]) else error("Свёртка требует массив") end) | checked_item(1))] == [$v4, true, false]) else ($state8 | checked_item(1)) end)])) | checked_item(1)) else false end);
def fuma_verified_base_width($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  [false, 0] as $v4 |
  0 as $v5 |
  ((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v3 | visit) as $item7 ([true, $v4]; . as $state7 | [false, (if (($state7 | checked_item(0)) | checked_condition) then (if (([((($item7 | checked_array | map(. as $item9 | ($item9 == "массив"))) | checked_array) as $array | ($v5) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end), ([$v0,($item7 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v1,($item7 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v0,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)] == [true, true, true, false, false]) | checked_condition) then (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($item7 | visit) as $item9 ($v4; . as $state9 | (if ((((($item7 | checked_array | map(. as $item11 | ($item11 == $item9))) | checked_array) as $array | (($v1 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true) | checked_condition) then (if ((([($item9 | checked_array | map(. as $item11 | true)),[0, false]] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | [(($state11 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if (([0,($state11 | checked_item(0))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (if ((((($item7 | checked_array | map(. as $item13 | ($item13 == ([($state11 | checked_item(0)),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)))) | checked_array) as $array | (($v0 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true) | checked_condition) then true else ($state11 | checked_item(1)) end) else false end)]) else error("Свёртка требует массив") end) | checked_item(1)) | checked_condition) then ([[((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($item9 | visit) as $item11 ([0, 0]; . as $state11 | [(($state11 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((($state11 | checked_item(0)) == 1) | checked_condition) then ([($item11 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else ($state11 | checked_item(1)) end)])) | checked_item(1))],$v4] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | (if (([((($item9 | checked_array | map(. as $item13 | ($item13 == "массив"))) | checked_array) as $array | ($v5) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end), ([($item9 | checked_array | map(. as $item13 | fuma_initial_record([$v2, $item11, $item9, [$item13]]))),[true, true]] | if (.[0]|type)=="array" then reduce .[0][] as $item13 (.[1]; . as $state13 | [false, (if (($state13 | checked_item(0)) | checked_condition) then true else (if ($item13 | checked_condition) then ($state13 | checked_item(1)) else false end) end)]) else error("Свёртка требует массив") end)] == [true, [false, true]]) | checked_condition) then [true, $item11] else $v4 end)) else error("Свёртка требует массив") end) else $v4 end) else $state9 end))) else $v4 end) else ($state7 | checked_item(1)) end)])) | checked_item(1));
def fuma_append_by_width($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($arg | checked_item(5)) as $v5 |
  0 as $v6 |
  ["путь", ["переменная", $v0], $v2] as $v7 |
  ((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v5 | visit) as $item9 ([true, false]; . as $state9 | [false, (if (($state9 | checked_item(0)) | checked_condition) then (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($item9 | visit) as $item11 (false; . as $state11 | (if (($item9 == [["соединить-массивы", $v7, $item11]]) | checked_condition) then ([([1,($item11 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ((($item11 | checked_array | map(. as $item13 | ($item13 == "массив"))) | checked_array) as $array | ($v6) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end), ([($item11 | checked_array | map(. as $item13 | fuma_record_link([$v0, $v1, $v2, $v3, $v4, [$item13]]))),[true, true]] | if (.[0]|type)=="array" then reduce .[0][] as $item13 (.[1]; . as $state13 | [false, (if (($state13 | checked_item(0)) | checked_condition) then true else (if ($item13 | checked_condition) then ($state13 | checked_item(1)) else false end) end)]) else error("Свёртка требует массив") end)] == [true, true, [false, true]]) else $state11 end))) else ($state9 | checked_item(1)) end)])) | checked_item(1));
def fuma_fold_index_roles($arg):
  ($arg | checked_item(0)) as $v0 |
  ([$arg, 1, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  0 as $v3 |
  3 as $v4 |
  4 as $v5 |
  ((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v0 | visit) as $item7 ([true, false]; . as $state7 | [false, (if (($state7 | checked_item(0)) | checked_condition) then ([($item7 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end), (((($item7 | checked_array | map(. as $item9 | ($item9 == "свернуть-массив"))) | checked_array) as $array | ($v3) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true), ($v2 == ""), ((($item7 | checked_array | map(. as $item9 | ([([$item9] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)), ($item9 == ""), ($item9 == $v2)] == [([""] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)), false, false]))) | checked_array) as $array | ($v4) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end), (((($item7 | checked_array | map(. as $item9 | ($item9 == $v2))) | checked_array) as $array | ($v5) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true), ([2, 5] | checked_array | map(. as $item9 | ((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ((if (($item9 == 2) | checked_condition) then ($v1 | checked_item(0)) else ($v1 | checked_item(1)) end) | visit) as $item10 ([true, false]; . as $state10 | [false, (if (($state10 | checked_item(0)) | checked_condition) then (((($item7 | checked_array | map(. as $item12 | ($item12 == $item10))) | checked_array) as $array | ($item9) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true) else ($state10 | checked_item(1)) end)])) | checked_item(1))))] == [6, true, false, true, true, [true, true]]) else ($state7 | checked_item(1)) end)])) | checked_item(1)) as $v6 |
  ($arg | checked_item(3)) as $v7 |
  ($arg | checked_item(4)) as $v8 |
  ($arg | checked_item(5)) as $v9 |
  ([$arg, 1, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end)) as $v10 |
  (([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item12 | "")) as $v11 |
  fuma_step_fields($v1) as $v12 |
  ($v10 | checked_array | map(. as $item14 | ($item14 | checked_item(0)))) as $v13 |
  ((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce (($v1 | checked_item(0)) | visit) as $item15 ([true, 0]; . as $state15 | [false, (if (($state15 | checked_item(0)) | checked_condition) then ([($item15 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else ($state15 | checked_item(1)) end)])) | checked_item(1)) as $v14 |
  fuma_verified_base_width([$v7, $v8, $v9, ($v1 | checked_item(0))]) as $v15 |
  ([$v6, ($v15 | checked_item(0)), fuma_step_leaf_values([($v1 | checked_item(1)), ($v10 | checked_array | map(. as $item17 | ($item17 | checked_item(1))))]), ([$v7,$v14] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v8,$v14] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v7,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), $v12] == [true, true, true, true, true, false, [true, $v13]]) as $v16 |
  ([$v10,[$v16, $v11]] | if (.[0]|type)=="array" then reduce .[0][] as $item18 (.[1]; . as $state18 | (if (($state18 | checked_item(0)) | checked_condition) then [true, (if ((([($item18 | checked_item(0)),0] | if (.[0]|type)=="array" then reduce .[0][] as $item20 (.[1]; . as $state20 | $item20) else error("Свёртка требует массив") end) == ($v7 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)) | checked_condition) then ([($state18 | checked_item(1)), [((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce (($item18 | checked_item(1)) | visit) as $item20 ([true, "неизвестно"]; . as $state20 | [false, (if (($state20 | checked_item(0)) | checked_condition) then (fuma_accumulator_origin([$v2, $v7, $v8, $v9, $item20]) | checked_item(0)) else ($state20 | checked_item(1)) end)])) | checked_item(1))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) else ($state18 | checked_item(1)) end)] else $state18 end)) else error("Свёртка требует массив") end) as $v17 |
  ($v17 | checked_item(1)) as $v18 |
  ([([$arg, 1, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end)),$v11] | if (.[0]|type)=="array" then reduce .[0][] as $item20 (.[1]; . as $state20 | (if ((([($item20 | checked_item(0)),0] | if (.[0]|type)=="array" then reduce .[0][] as $item22 (.[1]; . as $state22 | $item22) else error("Свёртка требует массив") end) == ($v8 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)) | checked_condition) then ([$state20, ([fuma_step_growth([$v2, $v8, ($item20 | checked_item(1))])] | checked_array | map(. as $item22 | (if (($item22 == "добавление") | checked_condition) then (if (fuma_append_by_width([$v2, $v7, $v8, $v9, ($v15 | checked_item(1)), ($item20 | checked_item(1))]) | checked_condition) then "добавление" else "неизвестно" end) else $item22 end)))] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) else $state20 end)) else error("Свёртка требует массив") end) as $v19 |
  (if (($v17 | checked_item(0)) | checked_condition) then (if (fuma_fold_growth([$v18, $v19]) | checked_condition) then $v18 else $v11 end) else $v11 end);
def fuma_fold_read_fields($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ($arg | checked_item(4)) as $v4 |
  ($v4 | checked_item(1)) as $v5 |
  (($v5 | checked_item(2)) | checked_item(2)) as $v6 |
  (($v5 | checked_item(1)) | checked_item(2)) as $v7 |
  ($v4 | checked_item(2)) as $v8 |
  [$v0, $v6, $v7, $v8] as $v9 |
  fuma_accumulator_origin([$v0, $v6, $v7, $v8, [$v4]]) as $v10 |
  (([(if (([$v10, $v3, ([$v6,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v7,$v1] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v8,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)] == [["ссылка", $v0], $v6, true, true, true]) | checked_condition) then "." else "" end)] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) | checked_array | map(. as $item12 | $v9));
def fuma_index_chain($arg):
  ($arg | checked_array | map(. as $item1 | (if ((($item1 | checked_item(0)) == "массив") | checked_condition) then (if (([($item1 | checked_item(1)),0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "недоказано" else (if (([($item1 | checked_item(3)),0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "пропуск" else (if (([($item1 | checked_item(3)),($item1 | checked_item(1))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then "чтение" else (if (($item1 | checked_item(2)) | checked_condition) then "пропуск" else "возможно" end) end) end) end) else (if ((($item1 | checked_item(0)) == "не массив") | checked_condition) then "ошибка" else "недоказано" end) end))) as $v0 |
  ["безопасно", "да", 0] as $v1 |
  ([$v0,$v1] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if ((($state3 | checked_item(0)) == "безопасно") | checked_condition) then (if ((($state3 | checked_item(1)) == "нет") | checked_condition) then $state3 else (if (($item3 == "пропуск") | checked_condition) then ["безопасно", "нет", ($state3 | checked_item(2))] else (if (($item3 == "чтение") | checked_condition) then ["безопасно", ($state3 | checked_item(1)), (($state3 | checked_item(2)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)] else (if (($item3 == "возможно") | checked_condition) then ["безопасно", "неизвестно", (($state3 | checked_item(2)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)] else [(if (([$item3, ($state3 | checked_item(1))] == ["ошибка", "да"]) | checked_condition) then "отказ" else "неизвестно" end), "неизвестно", ($state3 | checked_item(2))] end) end) end) end) else $state3 end)) else error("Свёртка требует массив") end) as $v2 |
  $v2;
def fuma_match_path_kind($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  (if (($v0 == "путь-при-совпадении") | checked_condition) then (if ($v1 | checked_condition) then "любое" else "ошибка-арности" end) else "неприменимо" end);
def fuma_call_sites($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  0 as $v3 |
  2 as $v4 |
  3 as $v5 |
  (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v2 | visit) as $item7 ([0, ([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end)]; . as $state7 | [(($state7 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((($item7 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 5) | checked_condition) then (if (([(($item7 | checked_array) as $array | ($v3) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end), (($item7 | checked_array) as $array | ($v4) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end), (($item7 | checked_array) as $array | ($v5) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end)] == ["вызвать", $v0, $v1]) | checked_condition) then ([($state7 | checked_item(1)), [($state7 | checked_item(0))]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) else ($state7 | checked_item(1)) end) else ($state7 | checked_item(1)) end)])) as $v6 |
  ($v6 | checked_item(1));
def fuma_source_visible($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ([$v1,0] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | (if (($v0 == $item4) | checked_condition) then ($state4 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else $state4 end)) else error("Свёртка требует массив") end) as $v3 |
  (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v2 | visit) as $item5 (true; . as $state5 | (if ($state5 | checked_condition) then (if (($item5 == ["переменная", $v0]) | checked_condition) then true else ([$item5,true] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if (($item7 == $v0) | checked_condition) then false else $state7 end)) else error("Свёртка требует массив") end) end) else false end))) as $v4 |
  ([$v3, ($v0 == ""), ($v0 == "вход"), $v4] == [1, false, false, true]);
def fuma_field_source($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ["переменная", ($arg | checked_item(2))] as $v2 |
  ($arg | checked_item(3)) as $v3 |
  4 as $v4 |
  (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v0 | visit) as $item6 ([0, 0]; . as $state6 | [(($state6 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((([$v1, ($state6 | checked_item(1))] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == ($state6 | checked_item(0))) | checked_condition) then (if ((if ((([$item6, $v4] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v2) | checked_condition) then true else (([$item6, $v4, $v3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == ["путь", $v2, $v3]) end) | checked_condition) then (($state6 | checked_item(1)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else ($state6 | checked_item(1)) end) else ($state6 | checked_item(1)) end)])) as $v5 |
  (if ((($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == 0) | checked_condition) then false else (($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) == ($v5 | checked_item(1))) end);
def fuma_map_dimensions($arg):
  [false, 0, 0] as $v0 |
  0 as $v1 |
  (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($arg | visit) as $item3 ($v0; . as $state3 | (if (($arg == {"выражение": ($item3)}) | checked_condition) then (if ((($item3 | checked_array | map(. as $item5 | (if ((([$item5] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == ([[]] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind))) | checked_condition) then "ряд" else (if ((([$item5] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == ([""] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind))) | checked_condition) then (if (($item5 == "") | checked_condition) then "нет" else "имя" end) else "нет" end) end))) == ["имя", "ряд", "имя", "ряд"]) | checked_condition) then (if ((((($item3 | checked_array | map(. as $item5 | ($item5 == "отобразить"))) | checked_array) as $array | ($v1) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true) | checked_condition) then ([$item3,[true, 0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item5 (.[1]; . as $state5 | (if (($state5 | checked_item(0)) | checked_condition) then (if ((([$item5] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == ([[]] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind))) | checked_condition) then ((def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($item5 | visit) as $item7 ([true, $v0]; . as $state7 | (if (($state7 | checked_item(0)) | checked_condition) then [false, (if ((((($item7 | checked_array | map(. as $item9 | ($item9 == "массив"))) | checked_array) as $array | ($v1) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error("Нужен целый индекс") end) == true) | checked_condition) then [true, ($state5 | checked_item(2)), ([($item7 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end)] else $v0 end)] else $state7 end))) | checked_item(1)) else $state5 end) else $v0 end)) else error("Свёртка требует массив") end) else $v0 end) else $v0 end) else $state3 end))) as $v2 |
  $v2;
def fuma_common_dimensions($arg):
  [false, 0, 0] as $v0 |
  ([$arg,[true, $v0]] | if (.[0]|type)=="array" then reduce .[0][] as $item2 (.[1]; . as $state2 | [false, (if (($item2 | checked_item(0)) | checked_condition) then (if (([($item2 | checked_item(1)),0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v0 else (if (([($item2 | checked_item(2)),0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v0 else (if (($state2 | checked_item(0)) | checked_condition) then $item2 else (if (([$state2, 1, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end)) | checked_condition) then [true, (if (([($item2 | checked_item(1)),([$state2, 1, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ($item2 | checked_item(1)) else ([$state2, 1, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end)) end), (if (([($item2 | checked_item(2)),([$state2, 1, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ($item2 | checked_item(2)) else ([$state2, 1, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end)) end)] else $v0 end) end) end) end) else $v0 end)]) else error("Свёртка требует массив") end) as $v1 |
  ($v1 | checked_item(1));
def fuma_accumulator_shape($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  (if ($v0 | checked_condition) then true else ([$v1, $v2, $v3] == [true, true, true]) end);
def fuma_binding_branches($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v1,[true, true]] | if (.[0]|type)=="array" then reduce .[0][] as $item3 (.[1]; . as $state3 | (if (($v0 == ($item3 | checked_item(0))) | checked_condition) then (if (($item3 | checked_item(1)) | checked_condition) then [($state3 | checked_item(0)), false] else [false, ($state3 | checked_item(1))] end) else $state3 end)) else error("Свёртка требует массив") end);
def fuma_scoped_condition($arg):
  ($arg | checked_item(3)) as $v0 |
  ($arg | checked_item(4)) as $v1 |
  ([$v1, $v0] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v2 |
  fuma_binding_source([($arg | checked_item(0)), $v0]) as $v3 |
  fuma_binding_source([($arg | checked_item(1)), $v2]) as $v4 |
  ([($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end), ($v3 | checked_item(1))] | if all(.[]; exact_safe_integer) and ((.[0]+.[1])|fabs<=9007199254740991) then .[0]+.[1] else error("Нужна точная целая сумма") end) as $v5 |
  (if (($v3 | checked_item(0)) | checked_condition) then ($v4 | checked_item(0)) else false end) as $v6 |
  (if ($v6 | checked_condition) then fuma_binding_branches([$v5, [[($v4 | checked_item(1)), ($arg | checked_item(2))]]]) else [true, true] end);
def fuma_nonempty_route($arg):
  ([$arg, "результат"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v0 |
  ([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) as $v1 |
  [$v0, false, false, $v1] as $v2 |
  (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($arg | visit) as $item4 ($v2; . as $state4 | (if ((($state4 | checked_item(0)) == null) | checked_condition) then $state4 else (if ((($state4 | checked_item(0)) == ["если", ([($state4 | checked_item(0)), 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([($state4 | checked_item(0)), 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([($state4 | checked_item(0)), 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) | checked_condition) then (if ((([($state4 | checked_item(0)), 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == ["массив"]) | checked_condition) then (if ((([($state4 | checked_item(0)), 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == ["массив"]) | checked_condition) then [([$v1, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), false, false, $v1] else [([($state4 | checked_item(0)), 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), true, true, ([($state4 | checked_item(3)), [2]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)] end) else (if ((([($state4 | checked_item(0)), 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == ["массив"]) | checked_condition) then [([($state4 | checked_item(0)), 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), true, false, ([($state4 | checked_item(3)), [3]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end)] else [([$v1, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ($state4 | checked_item(1)), ($state4 | checked_item(2)), ($state4 | checked_item(3))] end) end) else [([$v1, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ($state4 | checked_item(1)), ($state4 | checked_item(2)), ($state4 | checked_item(3))] end) end))) as $v3 |
  [($v3 | checked_item(1)), ($v3 | checked_item(2)), ($v3 | checked_item(3))];
def fuma_exclude_fallback($arg):
  ([$arg, 0, "выбор"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ([$v0, 1, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v3 |
  ([$v0, 2, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v4 |
  ([$v0, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v5 |
  ["переменная", $v4] as $v6 |
  ($v0 == ["если", ["равно", ["длина", $v6], $v3], $v6, $v5]) as $v7 |
  [false, 0] as $v8 |
  (if ($v7 | checked_condition) then (if ((([$v4] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == ([""] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind))) | checked_condition) then (([$v5, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == "массив") else false end) else false end) as $v9 |
  (if (([$v3] | .[0] | exact_safe_integer) | checked_condition) then (if ((if ((if (([$v1] | .[0] | exact_safe_integer) | checked_condition) then $v9 else false end) | checked_condition) then (if (([0,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (if (([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if (([$v1,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (([$v5, ($v1 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end)] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == ["массив"]) else false end) end) else false end) else false end) | checked_condition) then [true, $v3] else $v8 end) else $v8 end);
def fuma_call_field_length($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ([$arg, 4, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end)) as $v4 |
  ([$arg, 4, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end)) as $v5 |
  [false, "", 0, 0] as $v6 |
  ([$v0, "вызов"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v7 |
  ([$v7, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v8 |
  ([$v7, 4] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v9 |
  ([$v0, "чтение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v10 |
  ([$v10, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v11 |
  ($v7 == ["вызвать", $v8, $v1, $v2, $v9]) as $v12 |
  ($v10 == ["путь", ["переменная", $v3], $v11]) as $v13 |
  (if (([$v11] | .[0] | exact_safe_integer) | checked_condition) then (if (([$v11,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then false else (if ((([$v9] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == ([[]] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind))) | checked_condition) then ([$v11,($v9 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) else false end) end) else false end) as $v14 |
  (if (([$v11] | .[0] | exact_safe_integer) | checked_condition) then (if ($v14 | checked_condition) then ($v11 | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else 0 end) else 0 end) as $v15 |
  ([$v9, $v15] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v16 |
  ([$v16, 1, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v17 |
  ([$v16, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v18 |
  ($v16 == ["путь", ["переменная", $v17], $v18]) as $v19 |
  ([$v4, $v12, $v13, $v19, ([$v9, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([0,$v5] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)] == [true, true, true, true, "массив", true]) as $v20 |
  (if ($v20 | checked_condition) then (if (([$v18] | .[0] | exact_safe_integer) | checked_condition) then (if (([$v18,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v6 else (if ((([$v17] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 3) | checked_condition) then [true, $v17, $v18, $v5] else $v6 end) end) else $v6 end) else $v6 end);
def fuma_read_length_link($arg):
  ([$arg, 0, "вызов"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v0 |
  ($arg | checked_item(3)) as $v1 |
  ($arg | checked_item(4)) as $v2 |
  ([$v1, $v2, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v3 |
  ([$v3, 2, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v4 |
  ([$v1, 0, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v5 |
  ([$v1, 0, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v6 |
  [false, "", 0, 0] as $v7 |
  ([$v1,[0, 0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | [(($state9 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((if (([($state9 | checked_item(0)),$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (([$item9, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v4) else false end) | checked_condition) then ($state9 | checked_item(0)) else ($state9 | checked_item(1)) end), (if ((if ((([$item9, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v6) | checked_condition) then true else (([$item9, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == "вход") end) | checked_condition) then (($state9 | checked_item(2)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else ($state9 | checked_item(2)) end)]) else error("Свёртка требует массив") end) as $v8 |
  ([$v1, ($v8 | checked_item(1)), "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v9 |
  fuma_exclude_fallback([{"выбор": ($v3)}, ($arg | checked_item(5)), ($arg | checked_item(6))]) as $v10 |
  ([$v0, 4] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v11 |
  (if ((([$v11] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == ([[]] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind))) | checked_condition) then ([($v11 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else 0 end) as $v12 |
  ["равно", ["длина", ["переменная", "вход"]], $v12] as $v13 |
  ($v5 == ["если", $v13, ["переменная", "вход"], ([$v5, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) as $v14 |
  ([$v14, ($v8 | checked_item(2)), ([0,($v8 | checked_item(1))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ($v6 == "вход")] == [true, 1, true, false]) as $v15 |
  (if ($v15 | checked_condition) then (if ((([$v6] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 3) | checked_condition) then fuma_call_field_length([{"вызов": ($v0), "чтение": ($v9)}, ($arg | checked_item(1)), ($arg | checked_item(2)), $v6, $v10]) else $v7 end) else $v7 end);
def fuma_required_equality_length($arg):
  ($arg | checked_item(3)) as $v0 |
  ($arg | checked_item(4)) as $v1 |
  ([$v1, "результат"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v2 |
  fuma_nonempty_route($v1) as $v3 |
  [false, "", 0, 0] as $v4 |
  ([($v3 | checked_item(2)),[$v2, $v2]] | if (.[0]|type)=="array" then reduce .[0][] as $item6 (.[1]; . as $state6 | [([($state6 | checked_item(0)), $item6] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([($state6 | checked_item(0)), 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) else error("Свёртка требует массив") end) as $v5 |
  ($v5 | checked_item(1)) as $v6 |
  (([$v6, 1, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == "переменная") as $v7 |
  (if ($v7 | checked_condition) then 1 else 2 end) as $v8 |
  (if ($v7 | checked_condition) then 2 else 1 end) as $v9 |
  ([$v6, $v8, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v10 |
  ([$v6, $v9, 1, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v11 |
  ([$v6, $v9, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v12 |
  ["переменная", $v10] as $v13 |
  ["путь", ["переменная", $v11], $v12] as $v14 |
  (if ($v7 | checked_condition) then ($v6 == ["равно", $v13, $v14]) else ($v6 == ["равно", $v14, $v13]) end) as $v15 |
  ($v0 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end) as $v16 |
  ([$v0,[0, $v16, $v16]] | if (.[0]|type)=="array" then reduce .[0][] as $item18 (.[1]; . as $state18 | [(($state18 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((([$item18, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v10) | checked_condition) then ($state18 | checked_item(0)) else ($state18 | checked_item(1)) end), (if ((([$item18, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v11) | checked_condition) then ($state18 | checked_item(0)) else ($state18 | checked_item(2)) end)]) else error("Свёртка требует массив") end) as $v17 |
  ([$v0, ($v17 | checked_item(1)), "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v18 |
  ([$v18, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v19 |
  (if ((([$v19] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == ([[]] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind))) | checked_condition) then ([($v19 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else 0 end) as $v20 |
  ["переменная", ([$v18, 2, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] as $v21 |
  ($v18 == ["если", ["равно", ["длина", $v21], $v20], $v21, $v19]) as $v22 |
  ([($v3 | checked_item(1)), $v15, $v22, ([$v19, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] == [true, true, true, "массив"]) as $v23 |
  (if ($v23 | checked_condition) then (if (([$v12] | .[0] | exact_safe_integer) | checked_condition) then fuma_read_length_link([($arg | checked_item(0)), ($arg | checked_item(1)), ($arg | checked_item(2)), $v0, ($v17 | checked_item(2)), $v12, $v20]) else $v4 end) else $v4 end);
def fuma_definition_field_length($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  fuma_nonempty_route($v0) as $v2 |
  (([($v2 | checked_item(2)),[([$v0, "результат"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | [([($state4 | checked_item(0)), $item4] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) else error("Свёртка требует массив") end) | checked_item(0)) as $v3 |
  ([$v3, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v4 |
  ([$v3, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v5 |
  [false, "", 0, 0] as $v6 |
  [$v4, $v5] as $v7 |
  ([$v1,[0, 0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | (if (($v7 == [([$item9, "идентификатор"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$item9, "версия"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) | checked_condition) then [(($state9 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (($state9 | checked_item(1)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state9 | checked_item(0))] else [(($state9 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state9 | checked_item(1)), ($state9 | checked_item(2))] end)) else error("Свёртка требует массив") end) as $v8 |
  ([$v1, ($v8 | checked_item(2))] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v9 |
  ([$v9, "граф"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v10 |
  ([$v10, "переменные"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v11 |
  ([$v10, "результат"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v12 |
  ([($v8 | checked_item(1)), ([$v9, "вход"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v9, "выход"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v10, "схема"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v10, "числа"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] == [1, "массив", "массив", "fuma.граф-JSON.2", "целые64-без-дробей"]) as $v13 |
  (if ($v13 | checked_condition) then (if ((([$v4] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 3) | checked_condition) then (if (([$v5] | .[0] | exact_safe_integer) | checked_condition) then (if ((([$v11] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then fuma_required_equality_length([{"вызов": ($v3)}, $v4, $v5, ($v11 | checked_array | map(. as $item15 | {"имя": (([$item15, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))), "значение": (([$item15, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)))})), {"результат": ($v12)}]) else $v6 end) else $v6 end) else $v6 end) else $v6 end);
def fuma_input_length_from_field($arg):
  ($arg | checked_item(2)) as $v0 |
  fuma_definition_field_length([($arg | checked_item(0)), ($arg | checked_item(1))]) as $v1 |
  ($v1 | checked_item(1)) as $v2 |
  ([$v0,[0, 0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | (if ((if ((([$item4, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v2) | checked_condition) then true else (([$item4, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == "вход") end) | checked_condition) then [(($state4 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (($state4 | checked_item(1)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state4 | checked_item(0))] else [(($state4 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state4 | checked_item(1)), ($state4 | checked_item(2))] end)) else error("Свёртка требует массив") end) as $v3 |
  ([$v0, ($v3 | checked_item(2))] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v4 |
  ([$v4, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v5 |
  ([($v1 | checked_item(0)), ($v3 | checked_item(1)), ([$v4, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ($v2 == "вход"), ([$v5, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] == [true, 1, $v2, false, ["переменная", "вход"]]) as $v6 |
  (if ($v6 | checked_condition) then fuma_exclude_fallback([{"выбор": ($v5)}, ($v1 | checked_item(2)), ($v1 | checked_item(3))]) else [false, 0] end);
def fuma_required_forward($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  fuma_nonempty_route($v0) as $v2 |
  (([($v2 | checked_item(2)),[([$v0, "результат"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | [([($state4 | checked_item(0)), $item4] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) else error("Свёртка требует массив") end) | checked_item(0)) as $v3 |
  ([$v3, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v4 |
  ([$v3, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v5 |
  [$v4, $v5] as $v6 |
  ([$v1,[0, 0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | (if (($v6 == [([$item8, "идентификатор"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$item8, "версия"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) | checked_condition) then [(($state8 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (($state8 | checked_item(1)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state8 | checked_item(0))] else [(($state8 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state8 | checked_item(1)), ($state8 | checked_item(2))] end)) else error("Свёртка требует массив") end) as $v7 |
  ([$v1, ($v7 | checked_item(2))] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v8 |
  ([$v8, "граф"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v9 |
  ([$v9, "переменные"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v10 |
  ([$v9, "результат"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v11 |
  ([($v7 | checked_item(1)), ([$v8, "вход"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v8, "выход"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v9, "схема"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v9, "числа"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] == [1, "массив", "массив", "fuma.граф-JSON.2", "целые64-без-дробей"]) as $v12 |
  [false, "", 0] as $v13 |
  ([$v3, 4, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v14 |
  ($v3 == ["вызвать", ([$v3, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), $v4, $v5, ["переменная", $v14]]) as $v15 |
  (if ($v12 | checked_condition) then (if ((([$v10] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then fuma_input_length_from_field([{"результат": ($v11)}, $v1, ($v10 | checked_array | map(. as $item17 | {"имя": (([$item17, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))), "значение": (([$item17, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)))}))]) else [false, 0] end) else [false, 0] end) as $v16 |
  (if ((([$v14] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 3) | checked_condition) then (if (([$v15, ($v16 | checked_item(0)), ([$v5] | .[0] | exact_safe_integer), ([$v4] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind))] == [true, true, true, 3]) | checked_condition) then [true, $v14, ($v16 | checked_item(1))] else $v13 end) else $v13 end);
def fuma_positive_length($arg):
  ([$arg, 0, "условие"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v0 |
  ([$v0, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v1 |
  ([$v0, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v2 |
  ($v0 == ["равно", $v1, $v2]) as $v3 |
  ["длина", ["переменная", ($arg | checked_item(1))]] as $v4 |
  (if ((([$v1] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then (if ((([$v2] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then ([([$v1, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ($v1 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end), ([$v2, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] == ["массив", ($v2 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end), "массив"]) else false end) else false end) as $v5 |
  (if ($v3 | checked_condition) then (([[$v1, $v2],[2, false]] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | [1, (if (($state7 | checked_item(1)) | checked_condition) then true else (if (([$item7] | .[0] | exact_safe_integer) | checked_condition) then (if (([0,$item7] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (([$v0, ($state7 | checked_item(0))] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v4) else false end) else (if ($v5 | checked_condition) then (if ((([$item7] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then (([$item7,[0, false]] | if (.[0]|type)=="array" then reduce .[0][] as $item9 (.[1]; . as $state9 | [(($state9 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if (($state9 | checked_item(1)) | checked_condition) then true else (if (([$item9] | .[0] | exact_safe_integer) | checked_condition) then (if (([0,$item9] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (([$v0, ($state7 | checked_item(0)), ($state9 | checked_item(0))] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v4) else false end) else false end) end)]) else error("Свёртка требует массив") end) | checked_item(1)) else false end) else false end) end) end)]) else error("Свёртка требует массив") end) | checked_item(1)) else false end);
def fuma_nonempty_by_tag($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  ([$v0, "результат"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v4 |
  ([""] | if (.[0]|type)=="string" then .[0]|explode else error("Нужна строка") end) as $v5 |
  ([($v5 | checked_array | map(. as $item7 | [$v5, false])), [[$v5, false]]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end) as $v6 |
  ([$v3, "значение", 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v7 |
  (if (([$v7] | .[0] | exact_safe_integer) | checked_condition) then (if (($v7 == $v2) | checked_condition) then false else (([$v3, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == ["массив", $v7]) end) else false end) as $v8 |
  ["переменная", ([$v3, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] as $v9 |
  (def visit: if type=="array" then ., (.[]|visit) elif type=="object" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce ($v0 | visit) as $item11 ([0, $v6, false, true]; . as $state11 | (if (([($state11 | checked_item(0)),(($state11 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end)] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then (([(([($state11 | checked_item(1)),[0, $v5]] | if (.[0]|type)=="array" then reduce .[0][] as $item13 (.[1]; . as $state13 | [(($state13 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((($state13 | checked_item(0)) == ($state11 | checked_item(0))) | checked_condition) then ($item13 | checked_item(0)) else ($state13 | checked_item(1)) end)]) else error("Свёртка требует массив") end) | checked_item(1))] | checked_array | map(. as $item13 | (([([([$item13,[$v4]] | if (.[0]|type)=="array" then reduce .[0][] as $item14 (.[1]; . as $state14 | [([$state14, 0, $item14] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) else error("Свёртка требует массив") end), 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] | checked_array | map(. as $item14 | (if (($item14 == ["если", ([$item14, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$item14, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$item14, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) | checked_condition) then [(($state11 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ([($state11 | checked_item(1)), [[([$item13, [2]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), (if ((([$state11, 1, ($state11 | checked_item(0)), 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == true) | checked_condition) then true else fuma_positive_length([{"условие": (([$item14, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)))}, $v1]) end)], [([$item13, [3]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), (([$state11, 1, ($state11 | checked_item(0)), 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == true)]]] | if all(.[]; type=="array") then add // [] else error("Нужны массивы") end), ($state11 | checked_item(2)), ($state11 | checked_item(3))] else [(($state11 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state11 | checked_item(1)), (if ((([$item14, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v2) | checked_condition) then true else ($state11 | checked_item(2)) end), (if (($state11 | checked_item(3)) | checked_condition) then (if ((([$item14, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == "массив") | checked_condition) then (if (([([$item14, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] | .[0] | exact_safe_integer) | checked_condition) then (if ((([$item14, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v2) | checked_condition) then (([$state11, 1, ($state11 | checked_item(0)), 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == true) else true end) else false end) else (if ($v8 | checked_condition) then ($item14 == $v9) else false end) end) else false end)] end))) | checked_item(0)))) | checked_item(0)) else $state11 end))) as $v10 |
  ([($v10 | checked_item(0)), ($v10 | checked_item(2)), ($v10 | checked_item(3))] == [(($v10 | checked_item(1)) | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end), true, true]);
def fuma_nested_field_length($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  fuma_nonempty_route($v0) as $v2 |
  (([($v2 | checked_item(2)),[([$v0, "результат"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]] | if (.[0]|type)=="array" then reduce .[0][] as $item4 (.[1]; . as $state4 | [([($state4 | checked_item(0)), $item4] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) else error("Свёртка требует массив") end) | checked_item(0)) as $v3 |
  ([$v3, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v4 |
  ([$v3, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v5 |
  [$v4, $v5] as $v6 |
  ([$v1,[0, 0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | (if (($v6 == [([$item8, "идентификатор"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$item8, "версия"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) | checked_condition) then [(($state8 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (($state8 | checked_item(1)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state8 | checked_item(0))] else [(($state8 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state8 | checked_item(1)), ($state8 | checked_item(2))] end)) else error("Свёртка требует массив") end) as $v7 |
  ([$v1, ($v7 | checked_item(2))] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v8 |
  ([$v8, "граф"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v9 |
  ([$v9, "переменные"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v10 |
  ([$v9, "результат"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v11 |
  ([($v7 | checked_item(1)), ([$v8, "вход"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v8, "выход"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v9, "схема"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v9, "числа"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] == [1, "массив", "массив", "fuma.граф-JSON.2", "целые64-без-дробей"]) as $v12 |
  [false, "", 0, 0] as $v13 |
  ([$v10, 0, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v14 |
  ([$v10, 0, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v15 |
  ([$v3, 4] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v16 |
  (if ((([$v16] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == ([[]] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind))) | checked_condition) then ([($v16 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else 0 end) as $v17 |
  ["равно", ["длина", ["переменная", "вход"]], $v17] as $v18 |
  ($v14 == ["если", $v18, ["переменная", "вход"], ([$v14, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) as $v19 |
  (if ($v12 | checked_condition) then fuma_required_forward([{"результат": ($v11)}, $v1]) else [false, "", 0] end) as $v20 |
  ($v20 | checked_item(1)) as $v21 |
  (if ((([$v10] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then ([$v10,[0, 0, 0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item23 (.[1]; . as $state23 | [(($state23 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((([$item23, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v21) | checked_condition) then ($state23 | checked_item(0)) else ($state23 | checked_item(1)) end), (if ((([$item23, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v21) | checked_condition) then (($state23 | checked_item(2)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else ($state23 | checked_item(2)) end), (if ((if ((([$item23, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v15) | checked_condition) then true else (([$item23, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == "вход") end) | checked_condition) then (($state23 | checked_item(3)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else ($state23 | checked_item(3)) end)]) else error("Свёртка требует массив") end) else [0, 0, 0, 0] end) as $v22 |
  ([$v10, ($v22 | checked_item(1)), "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v23 |
  ([($v20 | checked_item(0)), $v19, ($v22 | checked_item(2)), ($v22 | checked_item(3)), ([0,($v22 | checked_item(1))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ($v15 == "вход"), ([$v4] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)), ([$v5] | .[0] | exact_safe_integer)] == [true, true, 1, 1, true, false, 3, true]) as $v24 |
  (if ($v24 | checked_condition) then (if ((([$v15] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 3) | checked_condition) then fuma_call_field_length([{"вызов": ($v3), "чтение": ($v23)}, $v4, $v5, $v15, [true, ($v20 | checked_item(2))]]) else $v13 end) else $v13 end);
def fuma_field_length_by_tag($arg):
  [false, "", 0, 0] as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(0)) as $v2 |
  ($arg | checked_item(2)) as $v3 |
  ($arg | checked_item(3)) as $v4 |
  ($arg | checked_item(4)) as $v5 |
  ([$v2,[0, 0, 0, 0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | [(($state7 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((([$item7, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v3) | checked_condition) then (($state7 | checked_item(1)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else ($state7 | checked_item(1)) end), (if ((([$item7, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v3) | checked_condition) then ($state7 | checked_item(0)) else ($state7 | checked_item(2)) end), (if ((([$item7, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v5) | checked_condition) then (($state7 | checked_item(3)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else ($state7 | checked_item(3)) end), (if ((([$item7, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v5) | checked_condition) then ($state7 | checked_item(0)) else ($state7 | checked_item(4)) end)]) else error("Свёртка требует массив") end) as $v6 |
  ([$v2, ($v6 | checked_item(2)), "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v7 |
  {"имя": ($v5), "значение": ((if ((($v6 | checked_item(3)) == 1) | checked_condition) then ([$v2, ($v6 | checked_item(4)), "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) else ([[], 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) end))} as $v8 |
  fuma_nonempty_route({"результат": ($v7)}) as $v9 |
  (([($v9 | checked_item(2)),[$v7]] | if (.[0]|type)=="array" then reduce .[0][] as $item11 (.[1]; . as $state11 | [([($state11 | checked_item(0)), $item11] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) else error("Свёртка требует массив") end) | checked_item(0)) as $v10 |
  (if (([([($v6 | checked_item(3)),2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ($v6 | checked_item(1)), ([$v10, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] == [true, 1, "вызвать"]) | checked_condition) then fuma_nonempty_by_tag([$v1, $v3, $v4, $v8]) else false end) as $v11 |
  (if ($v11 | checked_condition) then fuma_nested_field_length([{"результат": ($v10)}, ($arg | checked_item(5))]) else $v0 end);
def fuma_input_by_tags($arg):
  [false, 0, 0, 0] as $v0 |
  ($arg | checked_item(0)) as $v1 |
  ($arg | checked_item(1)) as $v2 |
  ["переменная", "вход"] as $v3 |
  ["длина", $v3] as $v4 |
  ([$v1, 0, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v5 |
  ([$v5, 1, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v6 |
  ([$v5, 3, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v7 |
  ["вызвать", ([$v5, 2, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ($arg | checked_item(2)), ($arg | checked_item(3)), $v3] as $v8 |
  ["переменная", ([$v1, 1, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] as $v9 |
  ([$v1, 2, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v10 |
  ([$v10, 1, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v11 |
  ([$v10, 3, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v12 |
  ([$v1, 3, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v13 |
  ([$v13, 2, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v14 |
  ([$v5, ([$v1, 1, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), $v10, $v13] == [["если", ["равно", $v4, $v6], $v8, ["массив", $v7]], ["путь", ["переменная", ([$v1, 0, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))], 0], ["если", ["равно", $v9, $v11], ["истина"], ["равно", $v9, $v12]], ["если", ["переменная", ([$v1, 2, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))], ["путь", $v3, $v14], ["массив"]]]) as $v15 |
  ([$v2, 1, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v16 |
  ["равно", ["переменная", ([$v2, 0, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))], $v6] as $v17 |
  ([$v16, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v18 |
  ([$v16, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v19 |
  (if (($v18 == $v17) | checked_condition) then true else ($v19 == ["если", $v17, $v3, ([$v19, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) end) as $v20 |
  ([$v20, $v15, ([$v2, 0, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v2, 1, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), $v16, ($v7 == $v11), ($v7 == $v12), ([$v7] | .[0] | exact_safe_integer)] == [true, true, $v4, ($arg | checked_item(4)), ["если", $v18, $v3, $v19], false, false, true]) as $v21 |
  (if ($v21 | checked_condition) then (if (([$v6] | .[0] | exact_safe_integer) | checked_condition) then (if (([$v14] | .[0] | exact_safe_integer) | checked_condition) then (if (([$v11] | .[0] | exact_safe_integer) | checked_condition) then (if (([$v12] | .[0] | exact_safe_integer) | checked_condition) then (if (([$v14,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v0 else (if (([$v14,$v6] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then [true, $v11, $v12, $v14] else $v0 end) end) else $v0 end) else $v0 end) else $v0 end) else $v0 end) else $v0 end);
def fuma_tags_route($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v0, 0, "значение", 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v2 |
  ([$v2, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v3 |
  ([$v2, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v4 |
  [$v3, $v4] as $v5 |
  ([$v1,[0, 0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item7 (.[1]; . as $state7 | (if (($v5 == [([$item7, "идентификатор"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$item7, "версия"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) | checked_condition) then [(($state7 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (($state7 | checked_item(1)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state7 | checked_item(0))] else [(($state7 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state7 | checked_item(1)), ($state7 | checked_item(2))] end)) else error("Свёртка требует массив") end) as $v6 |
  ([$v1, ($v6 | checked_item(2))] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v7 |
  ([$v7, "граф"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v8 |
  ([$v8, "переменные"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v9 |
  ([$v8, "результат"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v10 |
  ([($v6 | checked_item(1)), ([$v7, "вход"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v7, "выход"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v8, "схема"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$v8, "числа"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] == [1, "массив", "массив", "fuma.граф-JSON.2", "целые64-без-дробей"]) as $v11 |
  ([$v9, 1, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v12 |
  [false, 0, 0, 0] as $v13 |
  (if ($v11 | checked_condition) then (if ((([$v3] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 3) | checked_condition) then (if (([$v4] | .[0] | exact_safe_integer) | checked_condition) then (if ((([$v12] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 3) | checked_condition) then (if ((([$v9] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then fuma_input_by_tags([$v0, ($v9 | checked_array | map(. as $item15 | {"имя": (([$item15, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))), "значение": (([$item15, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)))})), $v3, $v4, $v12]) else $v13 end) else $v13 end) else $v13 end) else $v13 end) else $v13 end) as $v14 |
  (if ((([$v9] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then ([$v9,[0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item16 (.[1]; . as $state16 | [(if ((([$item16, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == ($arg | checked_item(2))) | checked_condition) then (($state16 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else ($state16 | checked_item(0)) end), (if ((([$item16, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == ($arg | checked_item(3))) | checked_condition) then (($state16 | checked_item(1)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else ($state16 | checked_item(1)) end)]) else error("Свёртка требует массив") end) else [0, 0] end) as $v15 |
  (if (([($v14 | checked_item(0)), ($v15 | checked_item(0)), ([($v15 | checked_item(1)),2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end)] == [true, 1, true]) | checked_condition) then [true, ($v6 | checked_item(2)), ($v14 | checked_item(1)), ($v14 | checked_item(2)), ($v14 | checked_item(3))] else [false, 0, 0, 0, 0] end);
def fuma_input_field_by_tags($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ([$v0, ($v1 | checked_item(1)), "граф"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v2 |
  ([$v2, "переменные"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v3 |
  ([$v3, 1, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v4 |
  ([$v2, "результат"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v5 |
  [false, "", 0, 0] as $v6 |
  ([($v1 | checked_item(2)), ($v1 | checked_item(3))] | checked_array | map(. as $item8 | (if (($v1 | checked_item(0)) | checked_condition) then (if ((([$v3] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then fuma_field_length_by_tag([($v3 | checked_array | map(. as $item9 | {"имя": (([$item9, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))), "значение": (([$item9, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)))})), {"результат": ($v5)}, ($arg | checked_item(2)), $item8, ($arg | checked_item(3)), $v0]) else $v6 end) else $v6 end))) as $v7 |
  ($v1 | checked_item(4)) as $v8 |
  ([$v7, 0, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error("Нужен целый индекс") end)) as $v9 |
  [true, $v4, $v8, $v9] as $v10 |
  (if (($v7 == [$v10, $v10]) | checked_condition) then [true, "вход", $v8, $v9] else $v6 end);
def fuma_conditional_read_route($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  [[false, 0, 0, 0, 0], "", ""] as $v2 |
  ([$v0, 0, "значение", 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v3 |
  ([$v3, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v4 |
  ([$v3, 3] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v5 |
  [$v4, $v5] as $v6 |
  ([$v1,[0, 0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item8 (.[1]; . as $state8 | (if (($v6 == [([$item8, "идентификатор"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ([$item8, "версия"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) | checked_condition) then [(($state8 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (($state8 | checked_item(1)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state8 | checked_item(0))] else [(($state8 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), ($state8 | checked_item(1)), ($state8 | checked_item(2))] end)) else error("Свёртка требует массив") end) as $v7 |
  ([$v1, ($v7 | checked_item(2))] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v8 |
  ([$v8, "граф"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v9 |
  ([$v9, "переменные"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v10 |
  (([$v0, 3, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == ($arg | checked_item(2))) as $v11 |
  (if ((([$v10] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then ([$v10,[0, 0]] | if (.[0]|type)=="array" then reduce .[0][] as $item13 (.[1]; . as $state13 | [(($state13 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if ((if (([([$item13, "значение", 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] | .[0] | exact_safe_integer) | checked_condition) then (([$item13, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == ["массив", ([$item13, "значение", 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))]) else false end) | checked_condition) then (($state13 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end) else ($state13 | checked_item(1)) end)]) else error("Свёртка требует массив") end) else [0, 0] end) as $v12 |
  ([$v10, (if (([0,($v12 | checked_item(0))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ([($v12 | checked_item(0)),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else ($v12 | checked_item(0)) end), "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v13 |
  ([$v10, (if (([0,($v12 | checked_item(1))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then ([($v12 | checked_item(1)),1] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error("Нужна точная целая разность") end) else ($v12 | checked_item(0)) end), "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v14 |
  [(if ((([$v13] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 3) | checked_condition) then $v13 else "" end), (if ((([$v14] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 3) | checked_condition) then $v14 else "" end)] as $v15 |
  (if ($v11 | checked_condition) then fuma_tags_route([$v0, $v1, ($v15 | checked_item(0)), ($v15 | checked_item(1))]) else ($v2 | checked_item(0)) end) as $v16 |
  (if (($v16 | checked_item(0)) | checked_condition) then [$v16, ($v15 | checked_item(0)), ($v15 | checked_item(1))] else $v2 end);
def fuma_length_by_pair_equality($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  [false, "", 0] as $v4 |
  fuma_nonempty_route($v0) as $v5 |
  ([$v0, "результат", 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v6 |
  ([$v6, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v7 |
  ([$v6, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v8 |
  ($v6 == ["равно", $v7, $v8]) as $v9 |
  (if ((([$v7] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then (if ((([$v8] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then ([([$v7, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), ($v7 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end), ([$v8, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))] == ["массив", ($v8 | if (type|IN("array","object","string")) then length else error("Нет длины у скаляра") end), "массив"]) else false end) else false end) as $v10 |
  ([$v1, $v3, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v11 |
  ["переменная", $v11] as $v12 |
  ([$v1, $v2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v13 |
  ([$v13, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v14 |
  ([$v14, 2, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v15 |
  ([$v1, $v3, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v16 |
  ([$v16, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v17 |
  ([([$v5, 2, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), $v9, $v10, ([$v2,$v3] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v11] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)), $v16] == [2, true, true, true, 3, ["путь", ["переменная", ([$v13, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))], $v17]]) as $v18 |
  (if ($v18 | checked_condition) then (([[$v7, $v8],[2, false]] | if (.[0]|type)=="array" then reduce .[0][] as $item20 (.[1]; . as $state20 | [1, (if (($state20 | checked_item(1)) | checked_condition) then true else (if ((([$item20] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 4) | checked_condition) then (([$item20,[0, false]] | if (.[0]|type)=="array" then reduce .[0][] as $item22 (.[1]; . as $state22 | [(($state22 | checked_item(0)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error("Нужен точный целый аргумент приращения") end), (if (($state22 | checked_item(1)) | checked_condition) then true else (if ((([$item22, 0] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == "массив") | checked_condition) then (if (($item22 == ["массив"]) | checked_condition) then false else (([$v6, ($state20 | checked_item(0)), ($state22 | checked_item(0))] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) == $v12) end) else false end) end)]) else error("Свёртка требует массив") end) | checked_item(1)) else false end) end)]) else error("Свёртка требует массив") end) | checked_item(1)) else false end) as $v19 |
  (if ($v19 | checked_condition) then (if (([$v17] | .[0] | exact_safe_integer) | checked_condition) then fuma_exclude_fallback([{"выбор": ($v14)}, $v17, 1]) else [false, 0] end) else [false, 0] end) as $v20 |
  (if (($v20 | checked_item(0)) | checked_condition) then (if ((([$v15] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 3) | checked_condition) then [true, $v15, ($v20 | checked_item(1))] else $v4 end) else $v4 end);
def fuma_field_length_from_binding($arg):
  ($arg | checked_item(0)) as $v0 |
  ($arg | checked_item(1)) as $v1 |
  ($arg | checked_item(2)) as $v2 |
  ($arg | checked_item(3)) as $v3 |
  [false, "", 0, 0] as $v4 |
  ([$v0, $v1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v5 |
  ([$v5, "значение"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v6 |
  ([$v6, 1, 1] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v7 |
  ([$v6, 2] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)) as $v8 |
  ($v3 | checked_item(2)) as $v9 |
  ([($v3 | checked_item(0)), ($v3 | checked_item(1)), ([$v1,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v1,$v2] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), ([$v9,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end), $v6] == [true, ([$v5, "имя"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type=="object" and ($i|type)=="string" then .[$i] elif type=="array" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end)), false, true, false, ["путь", ["переменная", $v7], $v8]]) as $v10 |
  (if ($v10 | checked_condition) then (if ((([$v7] | .[0] | type as $kind | ["null","boolean","number","string","array","object"] | index($kind)) == 3) | checked_condition) then (if (([$v8] | .[0] | exact_safe_integer) | checked_condition) then (if (([$v8,0] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error("Для сравнения нужны два точных целых числа") end) | checked_condition) then $v4 else [true, $v7, $v8, $v9] end) else $v4 end) else $v4 end) else $v4 end);
def fuma_fixed_stream: true;
