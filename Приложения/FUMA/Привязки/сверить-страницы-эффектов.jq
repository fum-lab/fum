# Для каждой пары страниц храним обычный ответ до получения расширенного.
def nonempty_string:
  type == "string" and length > 0;

def valid_page($offset; $end):
  ."всего" == $n
  and (."функции" | type == "array" and length == ($end - $offset))
  and ."далее" == (if $end == $n then null else $end end)
  and all(."функции"[]; (."операция" | nonempty_string) and (."возвращает" | nonempty_string));

def valid_effect:
  type == "object"
  and keys == (["чистота", "вводВывод", "состояние", "основание"] | sort)
  and all(.[]; nonempty_string)
  and (."чистота" as $kind | ["чистая", "нечистая", "неизвестно"] | index($kind) != null)
  and (."чистота" != "чистая" or (."вводВывод" == "нет" and ."состояние" == "нет"));

def counts:
  {"всего":length, "полные":map(select(. == "полные"))|length,
   "частичные":map(select(. == "частичные"))|length,
   "неизвестные":map(select(. == "неизвестные"))|length};
def coverage($wanted):
  if length != ($wanted|length) then error("отсутствуют операции: " + ((($wanted|keys) - keys)|join(", ")))
  else {"итог": (map(.) | counts),
        "семейства": (to_entries | group_by(.key|split(".")[1]) |
          map({key:(.[0].key|split(".")[1]),value:(map(.value)|counts)}) | from_entries)}
  end;

(if $ARGS.named | has("manifest") then
   $ARGS.named.manifest |
   if length == 1 and (.[0]."ключи" | type == "array" and length > 0 and
      all(.[]; type == "string" and test("^Foundation[.][^.]+[.].+")) and length == (unique|length))
   then .[0]."ключи" | INDEX(.)
   else error("нужен один манифест с непустыми уникальными ключами Foundation") end
 else {} end) as $wanted |
($ARGS.named.basis // "") as $basis |
reduce inputs as $line (
  {offset: 0, page: null, pages: 0, groups: {}, names: {}, selected: {}};
  (($line."результат" // error("нет ответа каталога")) | fromjson) as $page |
  ([.offset + 32, $n] | min) as $end |
  .offset as $offset |
  if .offset >= $n or ($page | valid_page($offset; $end) | not) then
    error("нарушены границы страницы или состав записи")
  elif .page == null then
    if $line.id != (($offset | tostring) + "-") or any($page."функции"[]; has("эффекты")) then
      error("неверная обычная страница")
    else .page = $page end
  elif $line.id != (($offset | tostring) + "+") or ($page | del(."функции"[]."эффекты")) != .page then
    error("изменились порядок или прежние поля")
  else
    reduce $page."функции"[] as $entry (.;
      $entry."эффекты" as $effect |
      if ($effect | valid_effect) then
        ($effect | to_entries | sort_by(.key) | from_entries | tojson) as $key |
        .groups[$key] += 1 |
        $entry."операция" as $name |
        if $wanted[$name] then
          if .selected[$name] then error("повтор операции " + $name)
          else .selected[$name] = (
            if $effect."чистота" == "неизвестно" then "неизвестные"
            elif ($effect | any(.[]; . == "неизвестно")) then "частичные"
            else "полные" end)
          end
        else . end |
        if $basis != "" and $effect."основание" == $basis then
          $entry."операция" as $name |
          if .names[$name] then error("повтор операции " + $name) else .names[$name] = true end
        else . end
      else error("неполное или противоречивое описание") end)
    | .page = null | .pages += 1 | .offset = $end
  end)
| if .offset != $n or .page != null or ([.groups[]] | add) != $n then
    error("неполный обход")
  else
    {"всего": $n, "свереноПарСтраниц": .pages,
     "группы": (.groups | to_entries | map((.key | fromjson) + {"количество": .value}) | sort_by(."основание"))}
    + (if ($wanted|length) > 0 then {"охват":(.selected|coverage($wanted))} else {} end)
    + (if $basis == "" then {} else {"операции": (.names | keys)} end)
  end
