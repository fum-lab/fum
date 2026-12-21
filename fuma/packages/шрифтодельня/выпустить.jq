.[0] | fromjson
| if map(.[0]) != ["↵","⇧","⌄","⌥","⌫","␣","⋅","∗"] or
     any(.[]; .[1] != 5 or (.[2]|length)==0 or
       any(.[2][]; length<2 or any(.[]; length!=2 or any(.[]; .<0 or .>64))))
  then error("Неверный выпуск клавиш") else . end
| "// Сгенерировано из шрифтодельня/клавиши.fuma для сетки 64 × 64.\n"
  + "let рисункиКлавиш: [String: (Int, [[[Int]]])] = [\n"
  + (map("    " + (.[0]|tojson) + ": (" + (.[1]|tostring) + ", " + (.[2]|tojson) + "),")|join("\n"))
  + "\n]"
