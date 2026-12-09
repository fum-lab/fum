# ABI: x0 — индекс, x1 — число листов, x2 — видимость, x3 — клавиша,
# x4 — событие нажатия (0 или 1). Результат в x0–x2.
def input($path): ["путь", ["переменная", "вход"]] + $path;
def variable($name): ["переменная", $name];
def key: type == "number" and . == floor and . >= 0 and . <= 255;
def visibility: . == ["истина"] or . == ["ложь"];

."шаги"[0]."аргументы"."граф" as $graph
| $graph."переменные"[1]."значение"[2] as $create
| $graph."результат"."текст"[3][1][2] as $hide
| $graph."результат"."текст"[2] as $createVisibility
| $graph."результат"."текст"[3][2] as $hideVisibility
| if ($create | key) and ($hide | key) and $create != $hide then . else
    error("Некорректные коды перехода листа")
  end
| {
    "схема": "fuma.граф-JSON.2",
    "числа": "целые64-без-дробей",
    "переменные": [
      {"имя": "клавиша", "значение": ["если", ["равно", input(["событие", "фаза"]), "вниз"],
        input(["событие", "клавиша"]), ["null"]]},
      {"имя": "новый", "значение": ["равно", variable("клавиша"), $create]},
      {"имя": "листы", "значение": input(["листы"])}
    ],
    "результат": {
      "лист": ["если", variable("новый"), ["длина", variable("листы")], input(["лист"])],
      "листы": ["если", variable("новый"), ["соединить-массивы", variable("листы"), ["массив", ""]], variable("листы")],
      "текст": ["если", variable("новый"), $createVisibility,
        ["если", ["равно", variable("клавиша"), $hide], $hideVisibility, input(["текст"])]]
    }
  } as $supported
| if ($createVisibility | visibility) and ($hideVisibility | visibility)
     and $graph == $supported and (."шаги" | length) == 1
     and ."шаги"[0]."оператор" == "вычислить-JSON"
     and ."определения" == [] and ."правила" == []
  then
    ".LsheetTransition:",
    "    cbz x4, .LsheetReturn",
    "    cmp x3, #\($create)",
    "    b.ne .LsheetCheckHide",
    "    mov x0, x1",
    "    add x1, x1, #1",
    "    mov x2, #\(if $createVisibility == ["истина"] then 1 else 0 end)",
    "    ret",
    ".LsheetCheckHide:",
    "    cmp x3, #\($hide)",
    (if $hideVisibility == ["истина"] then "    csinc x2, x2, xzr, ne"
     else "    csel x2, xzr, x2, eq" end),
    ".LsheetReturn:",
    "    ret"
  else error("Прямой выпуск поддерживает только проверенную форму графа листов")
  end
