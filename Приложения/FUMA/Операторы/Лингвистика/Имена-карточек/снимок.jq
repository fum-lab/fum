def safe:
  split("/") | all(.[]; length > 0 and . != "." and . != "..");

def parse_row:
  split(" | ") |
  if length != 3 or (.[0] | startswith("| ") | not) or (.[2] | endswith(" |") | not)
  then error("Неверная строка указателя")
  else {pid: .[0][2:], "название": .[1], "ячейка": .[2][0:-2]} end |
  . + (
    if ."ячейка" | startswith("[") then
      (."ячейка" | capture("^\\[(?<name>[^]]+)\\]\\((?<link>[^)]+)\\)")) as $first |
      ($first.link | if startswith("../../") then .[6:] else "корень/диспетчер/" + . end) as $target |
      if ($target | safe) and ($first.link | startswith("/") | not) and ($target | endswith(".json"))
      then {"прежнее-имя": $first.name, "ссылка": $first.link, "путь": $target}
      else error("Небезопасный путь основной JSON-ссылки") end
    else {"прежнее-имя": ."ячейка", "ссылка": null, "путь": null} end
  );

split("<!-- карточки -->") |
if length == 3 then .[1] else error("Неверные границы таблицы") end |
split("\n") | map(select(length > 0)) | .[2:] | map(parse_row) |
if length != 72 or (map(.pid) | unique | length) != 72
then error("Ожидаются 72 разные строки") else . end |
{"коммит": $commit, "blob": $blob, "строки": .}
