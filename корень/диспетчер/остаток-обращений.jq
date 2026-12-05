# Вход — массив метаданных снимка. Решения передаются через --slurpfile register или --argjson decisions.
def key: [."номер", ."комментарий"];
def first_duplicate:
  group_by(key) | map(select(length > 1) | .[0] | key) | first // null;
def valid:
  type == "object" and (."номер" | type == "number") and
  (."обновлено" | type == "string") and
  (."комментарий" == null or (."комментарий" | type == "number")) and
  (if has("sha256") then
     (.sha256 | if type == "string" then test("^[0-9a-f]{64}$") else false end)
   else true end);

(if $ARGS.named | has("register") then
   if ($ARGS.named.register | length) == 1 then $ARGS.named.register[0]
   else error("Ожидался один реестр решений") end
 else $ARGS.named.decisions end) as $decisions |
if type != "array" or any(.[]; valid | not)
then error("Неверные метаданные обсуждений") else . end
| if ($decisions | type != "array") or any($decisions[]; (valid | not) or (."основание" | type != "string" or length == 0))
  then error("Неверный реестр решений") else . end
| first_duplicate as $archive_duplicate
| ($decisions | first_duplicate) as $decision_duplicate
| if $archive_duplicate != null then error("Повтор идентификатора в архиве: \($archive_duplicate | tojson)")
  elif $decision_duplicate != null then error("Повтор идентификатора в реестре решений: \($decision_duplicate | tojson)")
  else . end
| INDEX($decisions[]; key | tojson) as $index
| map(. as $entry | $index[($entry|key|tojson)] as $decision |
    if $decision == null then . + {"остаток": "без-решения"}
    elif $decision."обновлено" != ."обновлено" or
         (has("sha256") and ($decision | has("sha256")) and .sha256 != $decision.sha256)
    then . + {"остаток": "изменено"}
    else empty end)
