# Вход — массив метаданных снимка. $decisions — массив принятых решений.
def key: [."номер", ."комментарий"];
def valid:
  type == "object" and (."номер" | type == "number") and
  (."обновлено" | type == "string") and
  (."комментарий" == null or (."комментарий" | type == "number"));

if type != "array" or any(.[]; valid | not)
then error("Неверные метаданные обсуждений") else . end
| if ($decisions | type != "array") or any($decisions[]; (valid | not) or (."основание" | type != "string" or length == 0))
  then error("Неверный реестр решений") else . end
| if (map(key)|unique|length) != length or
     ($decisions|map(key)|unique|length) != ($decisions|length)
  then error("Повтор идентификатора") else . end
| INDEX($decisions[]; key | tojson) as $index
| map(. as $entry | $index[($entry|key|tojson)] as $decision |
    if $decision == null then . + {"остаток": "без-решения"}
    elif $decision."обновлено" != ."обновлено" then . + {"остаток": "изменено"}
    else empty end)
