def ind: map(.[0]);
def increasing: . as $a | all(range(1; length); $a[.][1] > $a[.-1][1]);
length == 10 and
(map(.id) == [range(0;10)|tostring]) and
(.[6:] | all(.[]; .["ошибка"] == "ошибка-api" and .["сбой"] == {"домен":"FUMA.CTLine","код":1})) and
(.[0:6] | map(.["результат"] | fromjson) |
  all(.[][]; length == 3 and all(.[]; type=="number" and isfinite)) and
  (.[0] | ind == [0,1,2,3,4] and increasing and all(.[]; .[1] == .[2])) and
  (.[1] | ind == [0,2,7,8] and increasing) and
  (.[2] | ind == [0,1,2,3] and (reverse | increasing)) and
  (.[3] | ind == [0,1,2,3,4] and any(.[]; .[1] != .[2])) and
  .[4] == [[0,0,0]] and
  (.[5] | ind == [0,1,2,3,4] and increasing) and
  .[5][-1][1] > .[0][-1][1])
