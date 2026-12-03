# При дрейфе программы сначала пересмотрите состав операций показа.
["show","display1","display2","number1","number2"] as $skip |
if length != 42 or ([.[] | .id | select(IN($skip[]))] | sort) != ($skip | sort)
then error("Изменился состав программы") else . end |
map(select(.id | IN($skip[]) | not)) |
if any(.[]; ."операция" | test("orderFront|makeKey|display\\(|windowNumber"))
then error("Остался вызов показа или чтения номера") else .[] end
