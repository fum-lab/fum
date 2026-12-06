def audit($inputs; $results):
  if ($inputs | length) != ($results | length) then error("Потеря строк при исполнении") else
    [range(0; $inputs | length) as $i |
      $inputs[$i] + $results[$i]]
  end;

def collisions:
  . as $all |
  (map(select(has("имя")))) as $named |
  {"совпавшие-имена": [$named | group_by(."имя")[] | select(length > 1) | map(.pid)],
   "чужие-PID": [$named[] as $row | $all[] |
     select(.pid == $row."имя" and .pid != $row.pid) | {pid: $row.pid, "чужой-PID": .pid}]};

audit($snapshot[0]."строки"; $results[0]) |
{
  "коммит": $snapshot[0]."коммит",
  "blob": $snapshot[0].blob,
  "всего": length,
  "имен": (map(select(has("имя"))) | length),
  "основных-JSON-ссылок": (map(select(."путь" != null)) | length),
  "локальных-JSON-ссылок": (map(select(."ссылка" != null and (."ссылка" | startswith("../../") | not))) | length),
  "коллизии": collisions,
  "отказы": [ .[] | select(has("отказ")) | {pid, "название", "отказ"} ],
  "расхождения": [ .[] | select(has("имя") and ."прежнее-имя" != ."имя") | {pid, "прежнее-имя", "имя", "путь"} ],
  "строки": map({pid, "путь"} + (if has("имя") then {"имя", "перевод"} else {"отказ"} end))
}
