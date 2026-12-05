def relative_path:
  type == "string" and
  (test("[[:cntrl:]]") | not) and
  (split("/") | all(.[]; length > 0 and . != "." and . != ".." and (startswith("-") | not)));
def filename:
  relative_path and (contains("/") | not);
def distinct:
  length == (unique | length);
def release:
  type == "object" and
  (del(.["выборка"]) | keys) == (["имя", "надпись", "каталог", "определение", "исходники", "проверка", "файлы", "дополнительно"] | sort) and
  (."имя" | filename) and
  (."надпись" | type == "string" and length > 0 and (test("[[:cntrl:]]") | not)) and
  (."каталог" | relative_path) and
  (."проверка" | filename and endswith(".sh")) and
  (."дополнительно" | type == "array" and distinct and all(.[]; relative_path)) and
  (."файлы" | type == "array" and all(.[]; filename)) and
  (."исходники" | type == "array" and all(.[]; filename and endswith(".swift"))) and
  ((."исходники" + ."файлы" + [."проверка"]) | distinct) and
  (if has("выборка") then
    . as $release | .["выборка"] |
    type == "object" and (del(.["пространствоКлючей"]) | keys) == ["ключи", "модуль", "подключение", "файл"] and
    (.["ключи"] | filename and endswith(".json")) and
    (.["модуль"] | type == "string" and test("\\A[A-Za-z_][A-Za-z0-9_]*\\z")) and
    ((.["пространствоКлючей"] // .["модуль"]) | type == "string" and test("\\A[A-Za-z_][A-Za-z0-9_]*\\z")) and
    (.["подключение"] | filename) and
    (.["файл"] as $file | ($release["исходники"] | index($file)) != null) and
    (.["ключи"] as $keys | ($release["файлы"] | index($keys)) != null)
  else true end) and
  (if ."исходники" == [] then ."определение" == null
   else (."определение" | type == "string" and test("\\AFUMA_(LINUX_)?CHECKED_[A-Z][A-Z_]*\\z"))
     and (."файлы" | index("SHA256SUMS")) != null
   end);
if type == "array" and length > 0 and all(.[]; release) and
   (map(."имя") | distinct) and (map(."каталог") | distinct) and
   ([.[] | .["исходники"][]] | distinct) and
   ([.[]."определение" | strings] | distinct)
then . else error("Некорректный список выпусков Linux") end
