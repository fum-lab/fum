# jq -s -f итог-sil-linux-sdk.jq Glibc-Clang.json Glibc-Swift.json Swift.json Foundation.json
def statuses:
  group_by(.["исход"]["статус"]) |
  map({key:.[0]["исход"]["статус"],value:length}) | from_entries;

def totals:
  if any(.[]; (.["исход"]["статус"] as $s |
     ["проверено","отклонено","неизвестно"] | index($s) | not))
  then error("Неизвестный статус проверки") else . end |
  group_by(.["ключ"]) as $groups |
  {
    "строк":length,
    "статусы":statuses,
    "различныхКлючей":($groups|length),
    "ключейСНеизвестнымИсходом":([$groups[] |
      select(any(.[]; .["исход"]["статус"] == "неизвестно"))] | length),
    "ключейСОднимВыражением":([$groups[] |
      select(all(.[]; .["исход"]["статус"] != "неизвестно")) |
      map(select(.["исход"]["статус"] == "проверено") | .["выражение"]) |
      unique | select(length == 1)] | length),
    "ключейСНесколькимиВыражениями":([$groups[] |
      map(select(.["исход"]["статус"] == "проверено") | .["выражение"]) |
      unique | select(length > 1)] | length)
  };

if length != 4 or any(.[]; type != "array" or length == 0)
then error("Нужны четыре непустых отчёта SIL Linux") else . end |
. as $reports |
{
  "схема":"fum.итог-sil-linux-sdk.1",
  "области": [
    range(4) as $i |
    ($reports[$i] | totals) + {"область":(["Glibc-Clang","Glibc-Swift","Swift","Foundation"][$i])}
  ],
  "сводно":(add | totals)
}
