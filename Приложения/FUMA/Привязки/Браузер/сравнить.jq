def valuesOf:
  map(del(.["процесс"]) | if has("результат") then .["результат"] |= fromjson else . end);
def check:
  "https://www.kernel.org/" as $home |
  ($home + "category/releases.html") as $releases |
  map(.id) == ["1","2","3","4","5","6","7","8"] and
  .[0]["результат"] == "@web" and
  .[1]["результат"]["адрес"] == $home and
  (.[1]["результат"]["ссылки"] | index($releases) != null) and
  .[2]["результат"] == .[1]["результат"] and
  .[3]["результат"]["адрес"] == $releases and
  .[4]["результат"]["адрес"] == $home and
  all(.[1:5][]; (.["результат"]["текст"] | length) > 0 and (.["результат"]["заголовок"] | length) > 0) and
  .[5]["сбой"] == {"домен":"FUMA.Web","код":1} and
  .[6]["результат"] == true and
  .[7]["сбой"] == {"домен":"FUMA.Web","код":2};
($a | valuesOf) as $x | ($b | valuesOf) as $y | ($x == $y) and ($x | check)
