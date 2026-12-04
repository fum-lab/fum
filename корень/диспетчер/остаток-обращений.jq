# Вход — массив метаданных снимка. $decisions — массив принятых решений.
def key: [."номер", ."комментарий"];
def first_duplicate:
  group_by(key) | map(select(length > 1) | .[0] | key) | first // null;
def valid:
  type == "object" and (."номер" | type == "number") and
  (."обновлено" | type == "string") and
  (."комментарий" == null or (."комментарий" | type == "number"));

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
    elif $decision."обновлено" != ."обновлено" then . + {"остаток": "изменено"}
    else empty end)
