# Номер окна зависит от запуска. Проверяем равенство внутри запуска
# перед исключением из сравнения между процессами.
. as $rows |
if map(.id) != ($commands|map(.id)) then error("Порядок ответов") else . end |
INDEX(.id) | map_values(.value|fromjson) |
if (if $hidden then has("number1") or has("number2") or .visible1 != false or .visible2 != false
    else (.number1|type) != "number" or .number1 <= 0 or .number2 != .number1
         or .visible1 != true or .visible2 != true end)
   or .closed != false
   or .first != "@button" or .second != "@added"
   or .button1 != "Шрифт" or .button2 != "Оформление"
   or .items1 != ["NSToolbarShowFontsItem"]
   or .items2 != ["NSToolbarShowFontsItem", "NSToolbarShowColorsItem"]
   or (.rgba|map(.*255|round)) != [184,240,219,255]
   or .text2 != ($commands[]|select(.id=="update")|."аргументы"."2"|fromjson)
then error("Изменение окна не подтверждено") else del(.number1,.number2) end
