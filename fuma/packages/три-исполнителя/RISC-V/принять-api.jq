# Вход — запросы штатного потока API, $catalog — ответ каталога без конверта.
# Выход — определение графа и вход ABI либо отказ до трансляции.
def ref($name): ["переменная", $name];

def bounded($name; $index):
    {"имя": $name, "значение":
        ["потребовать-диапазон", ["путь", ref("вход"), $index], -1000000, 1000000]};

# Общий транслятор проверяет всё определение, включая идентификатор «арифметика».
def minimum_graph:
    {"схема": "fum.определение-оператора.1", "идентификатор": "арифметика",
     "версия": 1, "правила": [], "шаги": [
        {"идентификатор": "расчёт", "оператор": "вычислить-JSON", "аргументы": {
            "граф": {
                "схема": "fuma.граф-JSON.1", "числа": "целые64-без-дробей",
                "переменные": [
                    bounded("а"; 0), bounded("б"; 1), bounded("в"; 2),
                    {"имя": "узел", "значение": ["сложить", ref("а"), ref("б")]}
                ],
                "результат": ["если", ["меньше", ref("узел"), ref("в")], ref("узел"), ref("в")]
            }
        }}
     ]};

def integer:
    if test("^-?(0|[1-9][0-9]{0,6})$") then tonumber else null end
    | if . != null and -1000000 <= . and . <= 1000000 then . else null end;

def refusal($id; $code): {"id": $id, "ошибка": $code};

if type != "object" or (.id | type != "string" or length == 0) or
   (."операция" | type != "string") or (."аргументы" | type != "object")
then refusal(null; "неверный-запрос")
else
    .id as $id | ."операция" as $key | ."аргументы" as $args
    | if $key != "Swift.min<Int>(Int,Int)" or
         ([$catalog[]."функции"[] | select(."операция" == $key and ."возвращает" == "Int")] | length != 1)
      then refusal($id; "неизвестная-операция")
      elif ($args | keys) != ["1", "2"] or ($args | any(.[]; type != "string"))
      then refusal($id; "неверные-аргументы")
      elif ($args | any(.[]; startswith("@")))
      then refusal($id; "неизвестная-ссылка")
      else [$args."1", $args."2"] | map(integer)
           | if any(.[]; . == null) then refusal($id; "неверные-аргументы")
             else {"id": $id, "определение": minimum_graph, "вход": [.[0], 0, .[1]]}
             end
      end
end
