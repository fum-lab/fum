# ABI: x0 — индекс, x1 — число листов, x2 — видимость, x3 — клавиша,
# x4 — событие нажатия (0 или 1). Результат в x0–x2.
def input($path): ["путь", ["переменная", "вход"]] + $path;
def variable($name): ["переменная", $name];
def key: type == "number" and . == floor and . >= 0 and . <= 255;
def visibility: . == ["истина"] or . == ["ложь"];
def instruction($op; $args): {"операция":$op, "операнды":$args};
def instructionLabel($name): {"метка":$name};
def assembly:
    if has("метка") then "." + ."метка" + ":"
    else "    " + ."операция" + (."операнды" |
      if length == 0 then "" else " " + (map(if startswith("Lsheet") then "." + . else . end) | join(", ")) end)
    end;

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
    [instructionLabel("LsheetTransition"),
     instruction("cbz"; ["x4", "LsheetReturn"]),
     instruction("cmp"; ["x3", "#\($create)"]),
     instruction("b.ne"; ["LsheetCheckHide"]),
     instruction("mov"; ["x0", "x1"]),
     instruction("add"; ["x1", "x1", "#1"]),
     instruction("mov"; ["x2", "#\(if $createVisibility == ["истина"] then 1 else 0 end)"]),
     instruction("ret"; []),
     instructionLabel("LsheetCheckHide"),
     instruction("cmp"; ["x3", "#\($hide)"]),
     (if $hideVisibility == ["истина"] then instruction("csinc"; ["x2", "x2", "xzr", "ne"])
      else instruction("csel"; ["x2", "xzr", "x2", "eq"]) end),
     instructionLabel("LsheetReturn"),
     instruction("ret"; [])]
    | if $ARGS.named.instructions == true then . else .[] | assembly end
  else error("Прямой выпуск поддерживает только проверенную форму графа листов")
  end
