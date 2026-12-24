# Общий порядок графов для проверки создания и отчёта о переносе.
p=fuma/packages/типизация/тип-ветвей.json
t=${p%.json}.fuma
b=fuma/packages/типизация/тип-бинарной-операции
r=fuma/packages/типизация/диапазон-индекса
u=fuma/packages/типизация/добавить-тип
x=fuma/packages/типизация/типы-префиксов
gph=fuma/packages/типизация/защищённый-индекс
opt=fuma/packages/типизация/пустая-замена
pr=fuma/packages/типизация/общий-префикс
pa=fuma/packages/типизация/продлить-пути
un=fuma/packages/типизация/объединить-пути
fi=fuma/packages/типизация/первые-вхождения
dm=fuma/packages/типизация/требования-аргументов
ar=fuma/packages/типизация/арность-целочисленной-операции
len=fuma/packages/типизация/минимальная-длина
uni=fuma/packages/типизация/однородность-типов
fix=fuma/packages/типизация/фиксированная-форма
origins=fuma/packages/типизация/совместимость-источников
refine=fuma/packages/типизация/уточнять-вызов
length_rule=fuma/packages/типизация/допуск-длины
select_rule=fuma/packages/типизация/выбрать-типы
variants_rule=fuma/packages/типизация/допуск-вариантов
string_rule=fuma/packages/типизация/сигнатура-строки
index_rule=fuma/packages/типизация/индексы-префиксов
vector_rule=fuma/packages/типизация/скалярный-вектор
read_rule=fuma/packages/типизация/чтение-по-длине
emit_rules() { jq -rsf fuma/выпустить-правила-типов.jq "$t" "$b.fuma" "$r.fuma" "$1" "$x.fuma" "$gph.fuma" "$opt.fuma" "$pr.fuma" "$pa.fuma" "$un.fuma" "$fi.fuma" "$dm.fuma" "$ar.fuma" "$len.fuma" "${2:-$uni.fuma}" "${3:-$fix.fuma}" "${4:-$origins.fuma}" "${5:-$refine.fuma}" "${6:-$length_rule.fuma}" "${7:-$select_rule.fuma}" "${8:-$variants_rule.fuma}" "${9:-$string_rule.fuma}" "${10:-$index_rule.fuma}" "${11:-$vector_rule.fuma}" "${12:-$read_rule.fuma}"; }
