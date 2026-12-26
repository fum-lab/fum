#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
c=.build/debug/fum-konstruktor
source fuma/выпуск-типизации.sh.inc
p=fuma/packages/типизация/тип-ветвей.fuma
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
v=Приложения/FUMA/Симуляторы/ARM64/проверить-поток-vz.sh
tmp=$(mktemp -d "$PWD/.build/type-test.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
build_interpreter() {
    local package=Прототипы/память-структурирующих-операторов bin
    swift build --package-path "$package" --product FUMStructuringOperatorMemoryProbe >&2
    bin=$(swift build --package-path "$package" --show-bin-path)
    interpreter="$bin/FUMStructuringOperatorMemoryProbe"
}
# Передаём результаты конструктора готовой сверке FUMA одним пакетом.
check_constructor_cases() {
    local module=$1 cases=$2
    jq -sce -L "$module" -L fuma 'include "вызовы";
        select(length>0) | {"ожидание":map(."ожидание"),"наблюдение":map(."план" |
          try (create_source("граница") | ."версия") catch .)}' "$cases" |
        "$interpreter" исполнить --определение fuma/packages/сверка-результата-теста/определение.json --вход текст |
        jq -e '."результат"."значение" == "1"' >/dev/null
}
check_interpreter() {
    local base=$1 arg i=0
    "$c" развернуть-исходник "$base.fuma" > "$tmp/правило.fuma"
    jq -c '.cases[]."вход"' "$base.fuma" |
    while IFS= read -r arg; do
        i=$((i+1))
        printf '%s' "$arg" | "$interpreter" исполнить --определение "$tmp/правило.fuma" --вход текст || {
            echo "Отказ интерпретатора $base, пример $i" >&2
            exit 1
        }
    done | jq -es --slurpfile plan "$base.fuma" --arg base "$base" '
      $plan[0].cases as $cases |
      if length==0 or length!=($cases|length) then error("Число ответов интерпретатора "+$base)
      else . as $rows |
        all(range(length); . as $i |
          if ($rows[$i]."результат"."значение"|fromjson)==$cases[$i]."ожидание" then true
          else error("Расхождение интерпретатора "+$base+", пример "+(($i+1)|tostring)) end)
      end' >/dev/null
}
check_released_rule() {
    local graph=$1 name=$2 module=$3
    local base=fuma/packages/типизация/$graph
    jq -e -L "$module" -L fuma "include \"правила-типов\"; (.cases|length)>0 and all(.cases[]; $name(.\"вход\")==.\"ожидание\")" "$base.fuma" >/dev/null
}
# Быстрый цикл редактирования проверяет свежий выпуск без перезаписи отслеживаемого файла.
if [[ ${1-} == --правило ]]; then
    shift
    [[ $# -gt 0 ]] || exit 64
    rows=$(type_rules)
    # Проверяем весь список до первого запуска гостя.
    names=()
    sources=()
    for requested in "$@"; do
        selected=
        while IFS=$'\t' read -r graph name mode; do
            if [[ $graph == "$requested" ]]; then selected=$name; break; fi
        done <<< "$rows"
        [[ -n $selected ]] || { echo "Неизвестное правило $requested" >&2; exit 64; }
        names+=("$selected")
        sources+=("fuma/packages/типизация/$requested.fuma")
    done
    "$c" выпустить-типизацию > "$tmp/правила-типов.jq"
    build_interpreter
    check_constructor_cases "$tmp" fuma/packages/готовность/границы-снятия.jsonl
    check_constructor_cases "$tmp" fuma/packages/готовность/границы-пути.jsonl
    "$c" проверить-пакет "${sources[@]}"
    index=0
    for requested in "$@"; do
        check_interpreter "fuma/packages/типизация/$requested"
        check_released_rule "$requested" "${names[$index]}" "$tmp"
        echo "Проверены примеры правила $requested"
        index=$((index+1))
    done
    exit 0
fi
# Повторная сборка с именем в NFC обязана дать точные байты исходника.
t="$tmp/тип-ветвей.fuma"
"$c" развернуть-исходник "$p" | jq . > "$t"
cp "$p" "$tmp/до-отказа"
jq -L fuma 'include "вызовы"; create_source("тип-ветвей")' "$p" > "$tmp/expected"
cmp "$tmp/expected" "$t"
if "$c" создать-исходник "$p" "$p" 2>"$tmp/error"; then exit 1; fi
grep -q 'Для создания нужен новый путь' "$tmp/error"
cmp "$tmp/до-отказа" "$p"
# Проверяем отказ до записи и при несогласии результата с примером в VM.
target="fuma/packages/типизация/$(basename "$tmp").fuma"
reject() {
    jq "$1" "$p" > "$tmp/rejected.json"
    if "$c" создать "$target" "$tmp/rejected.json" 2>"$tmp/error"; then exit 1; fi
    [[ ! -e "$target" ]]
    grep -q "$2" "$tmp/error"
}
reject '.create[0][0]="вход"' 'Нельзя переопределять вход'
reject '.result=["переменная","опечатка"]' 'Неизвестные имена в результате.*опечатка'
jq -L fuma -e 'include "вызовы";
  .create=[["итог",1],["итго",2]] | .result=["переменная","итог"] |
  .contract."выход"="целое" | .cases|=map(."ожидание"=1) | create_source("проверка") |
  (binding_impact("итго")."результат"==false) and binding_impact("итог")."результат" and
  (."шаги"[0]."аргументы"."граф"."результат"=["отобразить",["массив",1],"местное",["переменная","местное"]] |
   graph_order==["вход","итог","итго"])' "$p" >/dev/null
jq -L fuma -e 'include "вызовы";
  def bindings: ."шаги"[0]."аргументы"."граф"."переменные";
  def ordered: {answer:binding_catalog}|constructor_order;
  def fails(f; $message): try (f|false) catch .==$message;
  ((bindings[0]."имя"="вход") | fails(binding_catalog;"Нельзя переопределять вход")) and
  ((bindings[1]."имя"="условие") | fails(binding_catalog;"Неоднозначные имена")) and
  ((bindings[0]."значение"=["переменная","условие"]) | fails(ordered;"Нарушен порядок зависимостей")) and
  ((bindings[0]."значение"=["переменная","да"]) | fails(ordered;"Нарушен порядок зависимостей")) and
  ((bindings[1]."значение"=["отобразить",["переменная","условие"],"да",["переменная","да"]]) |
    (binding_catalog[1]."ссылки"==["условие"]) and (ordered==["вход","условие","да","нет"]))' "$t" >/dev/null
reject '.result=1' 'Результат не соответствует контракту'
reject '.cases[0]."ожидание"="строка"' 'Ошибка графа created'
# Сверка производного модуля и двух путей исполнения с независимым эталоном.
jq -L fuma 'include "вызовы"; create_source("диапазон-индекса")' "$r.fuma" > "$tmp/expected"
"$c" развернуть-исходник "$r.fuma" | jq . | cmp - "$tmp/expected"
jq -L fuma 'include "вызовы"; create_source("добавить-тип")' "$u.fuma" > "$tmp/expected"
"$c" развернуть-исходник "$u.fuma" | jq . | cmp - "$tmp/expected"
s=fuma/packages/типизация/тип-суммы
jq -L fuma 'include "вызовы"; create_source("тип-суммы")' "$s.fuma" > "$tmp/expected"
"$c" развернуть-исходник "$s.fuma" | jq . | cmp - "$tmp/expected"
m=fuma/packages/типизация/наборы-типов-суммы
jq -L fuma 'include "вызовы"; create_source("наборы-типов-суммы")' "$m.fuma" > "$tmp/expected"
"$c" развернуть-исходник "$m.fuma" | jq . | cmp - "$tmp/expected"
jq -L fuma 'include "вызовы"; create_source("типы-префиксов")' "$x.fuma" > "$tmp/expected"
"$c" развернуть-исходник "$x.fuma" | jq . | cmp - "$tmp/expected"
jq -L fuma 'include "вызовы"; create_source("защищённый-индекс")' "$gph.fuma" > "$tmp/expected"
"$c" развернуть-исходник "$gph.fuma" | jq . | cmp - "$tmp/expected"
jq -L fuma 'include "вызовы"; create_source("пустая-замена")' "$opt.fuma" > "$tmp/expected"
"$c" развернуть-исходник "$opt.fuma" | jq . | cmp - "$tmp/expected"
(
  d=fuma/packages/vyidelyatj-proceduryi/окупаемость
  # Данные двух последовательно проверяемых графов связаны с планами чтений.
  jq -ne -L fuma 'include "вызовы";
    def plan: {contract:{"вход":"логическое","выход":"логическое"},
      create:[["выбор",["если",["переменная","вход"],["истина"],["ложь"]]]],
      result:["переменная","выбор"],
      cases:[{"вход":true,"ожидание":true},{"вход":false,"ожидание":false}]};
    (plan|create_source("выбор")|type=="object") and
    all([[true,"истина"],[false,"ложь"],[null,"null"]][]; . as [$raw,$op] |
      plan | .create[0][1][2]=$raw |
      try (create_source("выбор")|false) catch
        (.binding=="выбор" and .form==($raw|type) and .suggestion==[$op]))' >/dev/null
  jq -ne -L fuma 'include "вызовы";
    {contract:{"вход":["массив",[]],"выход":"целое"},
     create:[["длины",["массив",["длина",["переменная","вход"]]]]],
     cases:[{"вход":[],"ожидание":1}],
     result:["если",["равно",["переменная","длины"],["массив",0]],1,false]} as $p |
    ($p | .result[3]=["ложь"] | create_source("пример")) as $valid |
    (try ($p | .result=1 |
        .definitions=[{"идентификатор":"локальное","версия":1,"вход":"целое","выход":"целое",
          "граф":($valid."шаги"[0]."аргументы"."граф" | ."переменные"=[] | ."результат"=false)}] |
        create_source("пример") | false)
     catch (.definition==["локальное",1] and .suggestion==["ложь"])) and
    all([[true,"истина"],[false,"ложь"],[null,"null"]][]; . as [$raw,$op] |
      (try ($p | .result[3]=$raw | create_source("пример") | false)
       catch (.suggestion==[$op] and .binding==null)) and
      ($valid | ."шаги"[0]."аргументы"."граф"."результат"[3]=$raw |
       translation_check.status=="conflict"))' >/dev/null
  base=fuma/packages/внимание/пороги-двух-чтений
  b=fuma/packages/типизация/классы-порогов
  # Даже при пустом примере тип элемента должен быть задан и проверен.
  jq -e -L fuma 'include "вызовы";
    def refused: try (create_source("проверка")|false)
      catch .=="Нужны переменные, результат и примеры точного контракта";
    (.cases[0]."вход"[0]=[1,2]|refused) and
    (.cases[0]."вход"[0]=[1,2,"3"]|refused) and
    (.cases[0]."вход"=1|refused) and
    (.cases=[.cases[1]]|.contract."вход".element=null|refused) and
    (.contract."вход".minimum=1|refused) and
    (.contract."вход"=["массив",[]]|refused)' "$base.fuma" >/dev/null
  jq -e -L fuma 'include "вызовы";
    def refused: try (create_source("границы")|false) catch
      (IN("Диапазон индекса выходит за таблицу","Не доказан диапазон индекса"));
    (.create[0][1][1]=["массив",0,9,1]|refused) and
    (.create[0][1][1]=["массив",0,-1,1]|refused) and
    (.create[0][1][1]=["массив",0,["путь",["переменная","вход"],0]]|refused) and
    (["сложить",9007199254740990,1]|integer_range({})==null)' "$b.fuma" >/dev/null
  "$c" проверить-пакет "$d.fuma" "$base.fuma" "$b.fuma"
  jq -es '.[0].cases[0]."ожидание"==.[1].cases[0]."вход"' "$base.fuma" "$b.fuma" >/dev/null
)
echo пустая-замена | bash "$v" --создание "$PWD/$opt.json" | cmp - "$opt.fuma"
jq -e -L fuma 'include "правила-типов"; (.cases|length)==16 and all(.cases[]; fuma_optional(."вход")==."ожидание")' "$opt.json" >/dev/null
jq -L fuma 'include "вызовы"; create_source("общий-префикс")' "$pr.json" | cmp - "$pr.fuma"
echo общий-префикс | bash "$v" --создание "$PWD/$pr.json" | cmp - "$pr.fuma"
jq -e -L fuma 'include "правила-типов"; all(.cases[]; fuma_prefix(."вход")==."ожидание")' "$pr.json" >/dev/null
jq -L fuma 'include "вызовы"; create_source("продлить-пути")' "$pa.json" | cmp - "$pa.fuma"
echo продлить-пути | bash "$v" --создание "$PWD/$pa.json" | cmp - "$pa.fuma"
jq -L fuma 'include "вызовы"; create_source("объединить-пути")' "$un.json" | cmp - "$un.fuma"
echo объединить-пути | bash "$v" --создание "$PWD/$un.json" | cmp - "$un.fuma"
jq -L fuma 'include "вызовы"; create_source("первые-вхождения")' "$fi.json" | cmp - "$fi.fuma"
echo первые-вхождения | bash "$v" --создание "$PWD/$fi.json" | cmp - "$fi.fuma"
jq -L fuma -e 'include "вызовы";
  def refused: try (create_source("первые-вхождения")|false) catch true;
  (.cases[0]."ожидание"[0]=[[1],[2]]|refused) and
  (.cases[0]."ожидание"[0]=[["ошибка"]]|refused) and
  (.contract."выход"[1][0][1]+=[["строка"]]|refused)' "$fi.json" >/dev/null
jq -L fuma 'include "вызовы"; create_source("требования-аргументов")' "$dm.json" | cmp - "$dm.fuma"
echo требования-аргументов | bash "$v" --создание "$PWD/$dm.json" | cmp - "$dm.fuma"
jq -L fuma 'include "вызовы"; create_source("арность-целочисленной-операции")' "$ar.json" | cmp - "$ar.fuma"
jq -L fuma 'include "вызовы"; create_source("минимальная-длина")' "$len.json" | cmp - "$len.fuma"
jq -L fuma 'include "вызовы"; create_source("однородность-типов")' "$uni.json" | cmp - "$uni.fuma"
jq -L fuma 'include "вызовы"; create_source("фиксированная-форма")' "$fix.json" | cmp - "$fix.fuma"
jq -L fuma 'include "вызовы"; create_source("совместимость-источников")' "$origins.json" | cmp - "$origins.fuma"
echo совместимость-источников | bash "$v" --создание "$PWD/$origins.json" | cmp - "$origins.fuma"
# Проверяем на FUMA наборы разной длины. Встроенное правило должно совпасть с исходником.
probe=fuma/packages/типизация/проверить-источники
jq -e --slurpfile source "$origins.fuma" '
  .definitions == [($source[0] | {"идентификатор","версия","вход":"массив",
    "выход":"логическое","граф":."шаги"[0]."аргументы"."граф"})]' "$probe.json" >/dev/null
echo проверить-источники | bash "$v" --создание "$PWD/$probe.json" | cmp - "$probe.fuma"
jq -ne -L fuma 'include "правила-типов";
  (fuma_sources([])|not) and
  all((["путь"],["сборка","сборка"],["путь","путь","путь"]);fuma_sources(.)) and
  all((["путь","сборка"],["сборка","путь"],["нет","нет"],["путь","нет"]);fuma_sources(.)|not)' >/dev/null
echo уточнять-вызов | bash "$v" --создание "$PWD/$refine.json" | cmp - "$refine.fuma"
jq -e -L fuma 'include "правила-типов"; (.cases|length)==8 and
  ([.cases[]."вход"]|unique|length)==8 and all(.cases[]; fuma_refine(."вход")==."ожидание")' "$refine.json" >/dev/null
emit_rules | cmp - fuma/правила-типов.jq
# Обычный выпуск проверяет контракт, точное совпадение плана и примеры без прежнего модуля.
(
  stage="$tmp/самопроверка"
  mkdir -p "$stage/fuma/packages/типизация"
  cp fuma/{выпуск-типизации.sh.inc,выпустить-правила-типов.jq,реестр-типизации.json,вызовы.jq,запись.jq,типы-интерфейса.json} "$stage/fuma/"
  cp fuma/packages/типизация/*.{fuma,json} "$stage/fuma/packages/типизация/"
  cd "$stage"
  source fuma/выпуск-типизации.sh.inc
  emit_rules > original.jq
  base=fuma/packages/типизация/подсказка-литерала
  cp "$base.json" original.json
  reject_plan() {
    jq "$1" original.json > "$base.json"
    if emit_rules > rejected.jq 2> reason; then exit 1; fi
    test ! -s rejected.jq
    grep -Fq "подсказка-литерала: $2" reason
  }
  reject_plan '.contract."выход"="строка" | .cases[]."ожидание"="текст"' 'Результат не соответствует контракту'
  reject_plan '.cases=[]' 'Нужны переменные, результат и примеры точного контракта'
  reject_plan '.cases[0]."ожидание".form="ошибка"' 'Расхождение результата, пример 1'
  reject_plan '.result=["если",["истина"],.result,.result]' 'План конструктора расходится с графом'
)
# Тип результата не отменяет проверку вложенного выражения и арности.
jq -en -L fuma '
  include "вызовы";
  def rejected: try (infer_kind({};true) | false) catch true;
  all([["байтов-JSON","целое"],["не-null","логическое"],["допустимый-граф-JSON","логическое"]][];
    . as [$op,$kind] |
    all([1,"текст",["массив",1,"а"],{"поле":2}][]; ([$op,.]|infer_kind({};true))==$kind) and
    ([$op]|rejected) and ([$op,1,2]|rejected) and
    ([$op,["сложить","текст",1]]|rejected) and
    ([$op,["переменная","нет"]]|rejected))
' >/dev/null
cat > "$tmp/probe.json" <<'EOF'
{
  "contract": {"вход":"строка","выход":["массив",["целое","логическое","логическое"]]},
  "create": [],
  "result": ["массив",["байтов-JSON",["переменная","вход"]],["не-null",["переменная","вход"]],["допустимый-граф-JSON",["переменная","вход"]]],
  "cases":[{"вход":"я","ожидание":[4,true,false]},{"вход":"","ожидание":[2,true,false]}]
}
EOF
echo проверка-значения | bash "$v" --создание "$tmp/probe.json" >/dev/null
cat > "$tmp/bytes.json" <<'EOF'
{
  "contract": {"вход":"строка","выход":"целое"},
  "create": [],
  "result": ["байтов-JSON",{"k":["массив",["переменная","вход"],-12,["истина"],["ложь"],["null"]]}],
  "cases":[{"вход":"я","ожидание":32},{"вход":"\n","ожидание":32}]
}
EOF
echo размер-значения | bash "$v" --создание "$tmp/bytes.json" >/dev/null
# Подмена результата выявляет независимое распознавание имён в анализаторе.
sed '/^def fuma_add_type(/,/;$/c\
def fuma_add_type($arg): if ($arg[1]|type)!="string" then error("Нарушен контракт") else [false,false,false,($arg[1]=="проба")] end;
' fuma/правила-типов.jq > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "вызовы";
  ("проба"|scalar_kind) and all(("целое",null,1,false,[],{});scalar_kind|not)' >/dev/null
# Для нового правила достаточно занести граф и функцию в реестр.
rows=$(type_rules)
build_interpreter
check_constructor_cases fuma fuma/packages/готовность/границы-снятия.jsonl
check_constructor_cases fuma fuma/packages/готовность/границы-пути.jsonl
sources=()
while IFS=$'\t' read -r graph name mode; do
    check_interpreter "fuma/packages/типизация/$graph"
    sources+=("fuma/packages/типизация/$graph.fuma")
    check_released_rule "$graph" "$name" fuma
done <<< "$rows"
"$c" проверить-пакет "${sources[@]}"
if emit_rules неизвестный "$t" >/dev/null 2>&1; then exit 1; fi
# Проверяем входы уже выпущенных правил отдельно от проверки исходного графа.
jq -ne -L fuma 'include "правила-типов";
  all(("1.0000000000000001","1e-400"); fromjson as $n |
    (try (fuma_subtract_bounds([$n,2,-1])|false) catch .=="Нужна точная целая разность") and
    (try (fuma_paired_differences([12,4,3,$n])|false) catch .=="Нужна точная целая разность") and
    (try (fuma_mask_indices([3,4,$n,15])|false) catch startswith("Нужны две беззнаковые"))) and
  (fuma_subtract_bounds([("1.00"|fromjson),2,-1])==[2,3])' >/dev/null
# Сверяем границы с прежним условием, включая крайние точные целые.
jq -ne -L fuma 'include "правила-типов";
  def edge: (-9007199254740991,-9007199254740990,range(-32;33),9007199254740989,9007199254740990,9007199254740991);
  all((edge as $a | edge as $b | [$a,$b]);
    fuma_can_increment(.) == (.[0]<=.[1] and all(.[];fabs<9007199254740991) and .[1]<9007199254740990))' >/dev/null
# Дробный номер не должен выбирать соседний вызов или доказывать границу пути.
jq -ne -L fuma 'include "вызовы";
  def rejected($n):
    (["путь",["массив",0,1],$n]|static_path|not) and
    ($n|integer_range({})==null) and
    ({minimum:$n,positions:{},element:"целое"}|closed_kind|not) and
    (try ([[0,0,"а"],[0,0,"б"]]|select_calls([$n])|false) catch .=="Номер вне списка");
  all(("1e-400","1.0000000000000001"); fromjson|rejected(.)) and
  ([[0,0,"а"],[0,0,"б"]]|select_calls([1,0])==["б","а"])' >/dev/null
# Дробная часть может исчезнуть при переводе в двоичное число ещё до floor.
jq -ne -L fuma 'include "вызовы";
  def refused: try (infer_kind({};true)|false) catch .=="Неточное число";
  all(("0","-1","1.00","10e-1","1.22e3","0e-400","9007199254740991");
    fromjson | data_kind=="целое") and
  all(("0.5","9007199254740990.5","-9007199254740990.5","1.0000000000000001","1e-400");
    fromjson | refused and (try (matches_input("целое")|false) catch .=="Неточное число"))' >/dev/null
for literal in 0.5 9007199254740990.5 1.0000000000000001 1e-400 9007199254740992 -9007199254740992; do
    jq --argjson n "$literal" '."шаги"[0]."аргументы"."граф"."результат"=$n' \
        fuma/packages/типизация/допуск-сдвига-границ.fuma > "$tmp/bad-bound.fuma"
    if emit_rules допуск-сдвига-границ "$tmp/bad-bound.fuma" >/dev/null 2>"$tmp/bad-bound.err"; then exit 1; fi
    grep -q 'Неподдерживаемый литерал' "$tmp/bad-bound.err"
done
# Постоянный индекс допускает длинный вход, но остаётся точным и неотрицательным.
for index in -1 0.5 9007199254740992 '"7"'; do
    jq --argjson i "$index" '."шаги"[0]."аргументы"."граф"."переменные"[7]."значение"[2]=$i' \
        fuma/packages/типизация/уточнение-по-коду.fuma > "$tmp/bad-index.fuma"
    if emit_rules уточнение-по-коду "$tmp/bad-index.fuma" >/dev/null 2>"$tmp/bad-index.err"; then exit 1; fi
    grep -Eq 'Неподдерживаемая операция|Неподдерживаемый литерал' "$tmp/bad-index.err"
done
jq -ne -L fuma 'include "правила-типов";
  try (fuma_code_refinement([false,0,false,0,0,false,false])|false)
  catch .=="Индекс вне массива правила типов"' >/dev/null
jq '.+[.[0]]' "$type_registry" > "$tmp/duplicate.json"
if type_registry="$tmp/duplicate.json" type_rules >/dev/null 2>&1; then exit 1; fi
# Проверенная длина относится к тому же массиву.
jq -ne -L fuma 'include "вызовы";
  def read: ["если",["равно",["длина",["переменная","а"]],2],["путь",["переменная","а"],1],0];
  (read|guarded_read=="целое") and
  (read|.[3]=["массив"]|guarded_read=="массив") and
  (read|.[3]="нет"|guarded_read=="строка") and
  all((read|(.[1][1][1][1]="б",.[2][2]=2,.[2][2]= -1,.[1][2]=2.5,.[2][1]+=[0],.[3]=["массив",0]));
    guarded_read=="")' >/dev/null
# Имена полей остаются данными и при выпуске вложенных объектов.
jq '."шаги"[0]."аргументы"."граф"."результат"={
  "":{"кавычка\"\\(1+1)":["null"],"строка\nвторая":9007199254740991},
  "пусто":["путь",["массив",["null"]],0],"ключ.ё":["массив",["ложь"],-9007199254740991,{}]}' \
  fuma/packages/типизация/подсказка-литерала.fuma > "$tmp/object.fuma"
emit_rules подсказка-литерала "$tmp/object.fuma" > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "правила-типов";
  fuma_literal_failure([false,true])=={
    "":{"кавычка\"\\(1+1)":null,"строка\nвторая":9007199254740991},
    "пусто":null,"ключ.ё":[false,-9007199254740991,{}]}' >/dev/null
for literal in 9007199254740993 1.0000000000000001; do
  jq --argjson n "$literal" '."шаги"[0]."аргументы"."граф"."результат"[""]["число"]=$n' \
    "$tmp/object.fuma" > "$tmp/object-bound.fuma"
  if emit_rules подсказка-литерала "$tmp/object-bound.fuma" >/dev/null 2>"$tmp/object-bound.err"; then exit 1; fi
  grep -q 'Неподдерживаемый литерал' "$tmp/object-bound.err"
done
jq '."шаги"[0]."аргументы"."граф"."результат"=["путь",["путь",["массив",["массив",1]],0],1]' \
  fuma/packages/типизация/подсказка-литерала.fuma > "$tmp/nested.fuma"
if emit_rules подсказка-литерала "$tmp/nested.fuma" >"$tmp/rejected.jq" 2>"$tmp/nested.err"; then exit 1; fi
test ! -s "$tmp/rejected.jq"
grep -q 'Индекс за границей массива' "$tmp/nested.err"
# Цепочка имён сохраняет точную длину входа и литерала.
for source in '["переменная","вход"]' '["массив",1,2]'; do
  for index in 1 2; do
    jq --argjson src "$source" --argjson i "$index" '."шаги"[0]."аргументы"."граф" |=
      (."переменные"=[{"имя":"а","значение":$src},{"имя":"б","значение":["переменная","а"]}] |
       ."результат"=["путь",["переменная","б"],$i])' \
      fuma/packages/типизация/подсказка-литерала.fuma > "$tmp/alias.fuma"
    if [[ $index == 1 ]]; then
      emit_rules подсказка-литерала "$tmp/alias.fuma" >/dev/null
    else
      if emit_rules подсказка-литерала "$tmp/alias.fuma" >/dev/null 2>"$tmp/alias.err"; then exit 1; fi
      grep -q 'Индекс за границей массива' "$tmp/alias.err"
    fi
  done
done
# Постоянный промах виден при выпуске и для литерала, и для фиксированного входа.
for expr in '["путь",["массив",1],1]' '["путь",["переменная","вход"],2]'; do
  jq --argjson expr "$expr" '."шаги"[0]."аргументы"."граф"."результат"={"позиция":$expr}' \
    fuma/packages/типизация/подсказка-литерала.fuma > "$tmp/missing.fuma"
  if emit_rules подсказка-литерала "$tmp/missing.fuma" >/dev/null 2>"$tmp/missing.err"; then exit 1; fi
  grep -q 'Индекс за границей массива' "$tmp/missing.err"
done
jq '."шаги"[0]."аргументы"."граф"."переменные"[7]."значение"[2]=8' \
  fuma/packages/типизация/уточнение-по-коду.fuma > "$tmp/missing.fuma"
if emit_rules уточнение-по-коду "$tmp/missing.fuma" >/dev/null 2>"$tmp/missing.err"; then exit 1; fi
grep -q 'Индекс за границей массива' "$tmp/missing.err"
# Отображение и префиксные суммы принимают только массивы.
for op in отобразить префиксные-суммы; do
  jq --arg op "$op" '."шаги"[0]."аргументы"."граф" |=
    (."переменные"=[] | ."результат"=([$op,["переменная","вход"]] +
      (if $op=="отобразить" then ["х",["переменная","х"]] else [] end)))' \
    fuma/packages/типизация/условие-длины.fuma > "$tmp/array.fuma"
  emit_rules условие-длины "$tmp/array.fuma" > "$tmp/правила-типов.jq"
  jq -ne -L "$tmp" -L fuma --arg op "$op" 'include "правила-типов";
    def run: fuma_length_condition(.);
    all(({},{"а":1},null,false,1,""); try (run|false) catch .=="Нужен массив") and
    (if $op=="отобразить" then ([false,null,2]|run)==[false,null,2]
     else ([]|run)==[0] and ([3,-5,null,2]|run)==[0,3,-2,null,null] and
       all(([null,false],[9007199254740991,1],[null,9007199254740991,1],[1.5]);
         try (run|false) catch .=="Неточная префиксная сумма")
     end)' >/dev/null
done
# Входной и выходной режимы проверяются одним графом.
jq '."шаги"[0]."аргументы"."граф"."результат"=["ложь"]' "$vector_rule.fuma" > "$tmp/no-vector.fuma"
emit_rules скалярный-вектор "$tmp/no-vector.fuma" > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "вызовы";
  {minimum:0,positions:{},element:"строка"} | (closed_kind or scalar_vector(true))|not' >/dev/null
# Допуск префиксных индексов проверяется на госте и в анализаторе.
echo индексы-префиксов | bash "$v" --создание "$PWD/$index_rule.json" | cmp - "$index_rule.fuma"
jq -e -L fuma 'include "правила-типов"; all(.cases[]; fuma_prefix_indices(."вход")==."ожидание")' "$index_rule.json" >/dev/null
jq '."шаги"[0]."аргументы"."граф"."результат"=["ложь"]' "$index_rule.fuma" > "$tmp/no-prefix-indices.fuma"
emit_rules индексы-префиксов "$tmp/no-prefix-indices.fuma" > "$tmp/правила-типов.jq"
jq -e -L "$tmp" -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |= (."переменные" |= .[:10] | ."результат"=["переменная","ошибкиОкончаний"]) |
  try (shape_signature({})|false) catch .=="Не доказан диапазон индекса"' fuma/packages/браузер/границы.fuma >/dev/null
# Для скаляров пустой строки нет гарантированного первого элемента.
echo сигнатура-строки | bash "$v" --создание "$PWD/$string_rule.json" | cmp - "$string_rule.fuma"
jq -e -L fuma 'include "правила-типов"; all(.cases[]; fuma_string_signature(."вход")==."ожидание")' "$string_rule.json" >/dev/null
jq -ne -L fuma 'include "вызовы";
  def doc($op): {"шаги":[{"аргументы":{"граф":{"переменные":[],"результат":[$op,["переменная","вход"]]}}}]};
  (["скаляры-строки","ё"]|infer_kind({};true)=={minimum:0,positions:{},element:"целое"}) and
  (["число-графем",""]|infer_kind({};true)=="целое") and
  (["путь",["скаляры-строки",""],0]|try (infer_kind({};true)|false) catch .=="Индекс вне гарантированной части входа") and
  all(("число-графем","скаляры-строки"); . as $op |
    (doc($op)|graph_requirements(true;{})==[{path:[],kind:"строка"}]) and
    ([$op,1]|try (infer_kind({};true)|false) catch .=="Неверный тип аргумента") and
    ([$op]|try (infer_kind({};true)|false) catch .=="Неверное число аргументов"))' >/dev/null
# Каждая фактическая альтернатива должна входить в контракт.
echo допуск-вариантов | bash "$v" --создание "$PWD/$variants_rule.json" | cmp - "$variants_rule.fuma"
jq -e -L fuma 'include "правила-типов"; include "вызовы";
  def masks: (false,true) as $a | (false,true) as $b | (false,true) as $c | (false,true) as $d | [$a,$b,$c,$d];
  all(.cases[]; fuma_accept_variants(."вход")==."ожидание") and
  all(masks as $e | masks as $a | [$e,$a];
    .[0] as $e | .[1] as $a |
    (any($a[];.) and all(range(4); . as $i | ($a[$i]|not) or $e[$i])) as $ok |
    fuma_accept_variants(.)==$ok and
    (if ($e|map(select(.))|length)>=2 then ($e|mask_kind|accepts_result($a|mask_kind))==$ok else true end)) and
  all(("чужой",null,{},[],{"одинИз":["строка","чужой"]},{"одинИз":["строка","строка"]}); . as $bad |
    {"одинИз":["строка","целое"]}|accepts_result($bad)|not)' "$variants_rule.json" >/dev/null
jq '."шаги"[0]."аргументы"."граф"."результат"=["ложь"]' "$variants_rule.fuma" > "$tmp/no-variants.fuma"
emit_rules допуск-вариантов "$tmp/no-variants.fuma" > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "вызовы"; {"одинИз":["строка","целое"]}|accepts_result("целое")|not' >/dev/null
# Выбор имён по маске и проверка связи с анализатором.
echo выбрать-типы | bash "$v" --создание "$PWD/$select_rule.json" | cmp - "$select_rule.fuma"
jq -e -L fuma 'include "правила-типов"; all(.cases[]; fuma_select_types(."вход")==."ожидание")' "$select_rule.json" >/dev/null
jq '."шаги"[0]."аргументы"."граф"."результат"=["массив","","","",""]' "$select_rule.fuma" > "$tmp/no-selection.fuma"
emit_rules выбрать-типы "$tmp/no-selection.fuma" > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "вызовы"; [true,true,true,true]|mask_kind==null' >/dev/null
# Одно решение FUMA для распознавания имени и сборки объединения.
jq '."шаги"[0]."аргументы"."граф"."результат"="нет"' fuma/packages/типизация/класс-маски.fuma > "$tmp/no-class.fuma"
emit_rules класс-маски "$tmp/no-class.fuma" > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "вызовы";
  ("целое"|scalar_kind|not) and ([true,true,true,true]|mask_kind==null)' >/dev/null
# Именованный тип и метка структурной формы имеют разные допуски.
echo допуск-длины | bash "$v" --создание "$PWD/$length_rule.json" | cmp - "$length_rule.fuma"
jq -e -L fuma 'include "правила-типов"; all(.cases[]; fuma_length_kind(."вход")==."ожидание")' "$length_rule.json" >/dev/null
jq -ne -L fuma 'include "вызовы";
  all(("с-длиной","строка","массив","объект",["массив",[]],["варианты-массива",[[]]],["объект",{}],{positions:{}});has_length_kind) and
  all((null,[],{},["строка"],"варианты-массива","целое",["с-длиной"],[{}]);has_length_kind|not)' >/dev/null
jq '."шаги"[0]."аргументы"."граф"."результат"=["ложь"]' "$length_rule.fuma" > "$tmp/no-length.fuma"
emit_rules допуск-длины "$tmp/no-length.fuma" > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "вызовы"; "строка"|has_length_kind|not' >/dev/null
# При отключении уточнения вызов возвращает общий тип объекта.
jq '."шаги"[0]."аргументы"."граф"."результат"=["ложь"]' "$refine.fuma" > "$tmp/no-refine.fuma"
emit_rules уточнять-вызов "$tmp/no-refine.fuma" > "$tmp/правила-типов.jq"
(
  attention=fuma/packages/внимание
  source "$attention/состав.sh.inc"
  attention_graph "$attention" диапазон | jq -e -L "$tmp" -L fuma 'include "вызовы";
    translation_check.reason.partialResult[1][1][2][1][2]=="любое"' >/dev/null
)
# Подмена решения графа должна менять допуск объединения в анализаторе.
jq '."шаги"[0]."аргументы"."граф"."результат"=["ложь"]' "$origins.fuma" > "$tmp/no-sources.fuma"
emit_rules совместимость-источников "$tmp/no-sources.fuma" > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "вызовы"; [[0],[1]]|merged_options==null' >/dev/null
jq -ne -L fuma 'include "вызовы"; [[0],[1]]|merged_options=={options:[[0],[1]]}' >/dev/null
jq '."шаги"[0]."аргументы"."граф" |= (."переменные"=[] |
  ."результат"=["свернуть-массив",["переменная","вход"],["массив",9],"х","итог",
    ["соединить-массивы",["переменная","итог"],["массив",["переменная","х"]]]])' \
  fuma/packages/типизация/пересечение-целых-диапазонов.fuma > "$tmp/fold.fuma"
if emit_rules пересечение-целых-диапазонов "$tmp/fold.fuma" >"$tmp/rejected.jq" 2>"$tmp/fold.err"; then exit 1; fi
grep -q 'Шаг свёртки меняет тип накопителя' "$tmp/fold.err"
# Разность элемента и накопителя позволяет проверить порядок и повтор элементов.
jq '."шаги"[0]."аргументы"."граф" |= (."переменные"=[] |
  ."результат"=["свернуть-массив",["переменная","вход"],9,"х","итог",
    ["вычесть",["переменная","х"],["переменная","итог"]]])' \
  fuma/packages/типизация/условие-длины.fuma > "$tmp/fold.fuma"
emit_rules условие-длины "$tmp/fold.fuma" > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "правила-типов";
  fuma_length_condition([])==9 and fuma_length_condition([3,1,3])== -4 and
  fuma_length_condition([3,1])==7 and fuma_length_condition([1,3])==11 and
  (try (fuma_length_condition({})|false) catch .=="Свёртка требует массив")' >/dev/null
jq -ne -L fuma 'include "свёртка";
  ["путь",["переменная","вход"],0] as $x |
  ["переменная","а"] as $ref |
  def check($item;$state;$expected):
    {"шаги":[{"оператор":"вычислить-JSON","аргументы":{"граф":{
      "схема":"fuma.граф-JSON.2","переменные":[{"имя":"а","значение":$x}],
      "результат":["свернуть-массив",$x,$x,$item,$state,["массив",$x]]}}}]} |
    reuse_bindings | ."шаги"[0]."аргументы"."граф"."результат" ==
      ["свернуть-массив",$ref,$ref,$item,$state,["массив",$expected]];
  check("х";"с";$ref) and check("а";"с";$x) and check("х";"а";$x) and
  check("вход";"с";$x) and check("х";"вход";$x)' >/dev/null
bounds=fuma/packages/типизация/пересечение-целых-диапазонов
jq -e -L fuma --slurpfile plan "$bounds.json" '
  include "резерв";
  $plan[0].cases as $rows |
  (."шаги"[0]."аргументы"."граф" as $g |
    [$rows[]."вход" as $x | $g|reserve_cells($x)]==[11,14,14,14,14,22,22]) and
  (fixture_cells($rows)==25) and
  (."шаги"[0]."аргументы"."граф" | ."переменные"=[] |
    ."результат"=["свернуть-массив",["переменная","вход"],0,"х","с",["массив",["переменная","с"]]] |
    (reserve_cells([])==0) and (reserve_cells([1])==2) and
    (try (reserve_cells([1,2])|false) catch .=="Растущая форма накопителя"))' "$bounds.fuma" >/dev/null
mkdir "$tmp/shape"
# Отказ правила FUMA должен отключить сокращение резерва даже при постоянной форме.
jq '."шаги"[0]."аргументы"."граф"."результат"=["ложь"]' \
  fuma/packages/типизация/допуск-формы-накопителя.fuma > "$tmp/shape/no-fold.fuma"
emit_rules допуск-формы-накопителя "$tmp/shape/no-fold.fuma" > "$tmp/shape/правила-типов.jq"
jq -e -L "$tmp/shape" -L fuma --slurpfile plan "$bounds.json" '
  include "резерв";
  try (fixture_cells($plan[0].cases)|false) catch .=="Растущая форма накопителя"' "$bounds.fuma" >/dev/null
mkdir "$tmp/literal"
jq '."шаги"[0]."аргументы"."граф"."результат"[1]=["ложь"]' \
  fuma/packages/типизация/допуск-литерала-64.fuma > "$tmp/literal/no-int64.fuma"
emit_rules допуск-литерала-64 "$tmp/literal/no-int64.fuma" > "$tmp/literal/правила-типов.jq"
printf '%s\n' '9223372036854775807' | jq -e -L "$tmp/literal" -L fuma 'include "вызовы";
  try (infer_kind({};true)|false) catch .=="Неточное число"' >/dev/null
reject_mask() {
    jq '."шаги"[0]."аргументы"."граф"."результат" |= ('"$1"')' "$u.fuma" > "$tmp/bad-mask"
    if emit_rules добавить-тип "$tmp/bad-mask" > /dev/null 2>"$tmp/error"; then exit 1; fi
    grep -q "$2" "$tmp/error"
}
reject_mask '.[2][1][2]=.[1][1][2]' 'есть повтор'
reject_mask '.[1][3][2]=1' 'Неверная позиция маски'
jq -L fuma 'include "вызовы"; create_source("тип-бинарной-операции")' "$b.json" | cmp - "$b.fuma"
jq -n -L fuma 'include "вызовы";
def sample: {"целое":1,"строка":"а","логическое":["истина"],"пусто":["null"]};
def scalar: sample|keys[];
def test($input;$expr;$expected):
  (try ($expr|infer_kind({};true)) catch
    if .=="Неверный тип аргумента" then
      if $expr[0]=="если" then "ошибка-условия" else "ошибка-аргумента" end
    elif type=="object" and .operation=="если" and .reason=="Не выведен тип вложенного выражения"
    then "разные-типы" else error(.) end) as $result |
  if $result!=$expected then error({input:$input,actual:$result,expected:$expected})
  else {"вход":$input,"ожидание":$expected} end;
{branch:[scalar as $c | scalar as $a | scalar as $b |
  test([$c,$a,$b]; ["если",sample[$c],sample[$a],sample[$b]];
    if $c!="логическое" then "ошибка-условия" elif $a!=$b then "разные-типы" else $a end)],
 binary:[("сложить","вычесть","умножить","разделить-точно","разделить-неотрицательные-вниз",
          "побитовое-и","побитовое-или","побитовое-исключающее-или","меньше") as $op |
  scalar as $a | scalar as $b |
  test([$op,$a,$b]; [$op,sample[$a],sample[$b]];
    if [$a,$b]!=["целое","целое"] then "ошибка-аргумента"
    elif $op=="меньше" then "логическое" else "целое" end)]}' > "$tmp/cases.json"
check_matrix() {
    jq -e --slurpfile matrix "$tmp/cases.json" --arg key "$2" --argjson count "$3" '
      .cases=$matrix[0][$key] | select((.cases|length)==$count and (.cases|unique_by(."вход")|length)==$count)
    ' "$1.json" > "$tmp/matrix.json"
    basename "$1" | bash "$v" --создание "$tmp/matrix.json" | cmp - "$1.fuma"
}
check_matrix "${t%.fuma}" branch 64
check_matrix "$b" binary 144
# Эталон перечисляет допустимые отрезки, включая пустое множество для длины 0.
jq -n -L fuma 'include "вызовы";
def read_at($array;$l;$h):
  ["путь",["переменная","а"],["переменная","и"]] |
  infer_kind({"а":$array,"и":{lower:$l,upper:$h}};true);
def accepted($array;$l;$h):
  try (read_at($array;$l;$h)=="целое") catch
    if .=="Диапазон индекса выходит за таблицу" then false else error(.) end;
{bounds:[range(4) as $n |
  [[range($n)] as $keys | $keys[] as $i | $keys[$i:][] | [$i,.]] as $valid |
  range(-2;5) as $l | range(-2;5) as $h |
  (($valid|index([[$l,$h]]))!=null) as $ok |
  (["массив",[range($n)|"целое"]]) as $fixed |
  ({minimum:$n,positions:{},element:"целое"}) as $open |
  if accepted($fixed;$l;$h)!=$ok or accepted($open;$l;$h)!=$ok then error([$n,$l,$h])
  else {"вход":[$l,$h,$n],"ожидание":$ok} end]}' > "$tmp/cases.json"
check_matrix "$r" bounds 196
jq -ne -L fuma 'include "вызовы";
def read: index_type({lower:0,upper:2});
((["массив",["целое"]] | try index_type({lower:0,upper:0.5}) catch .)=="Не доказан диапазон индекса") and
({minimum:3,positions:{"0":"целое","1":"целое","2":"целое"}} |
(read=="целое") and
((del(.positions["1"]) | try read catch .)=="Разные типы в диапазоне индекса") and
((.positions["1"]="строка" | try read catch .)=={"одинИз":["строка","целое"]}) and
({minimum:1000000000,positions:{},element:"строка"} |
  index_type({lower:0,upper:999999999})=="строка"))' >/dev/null
# Все подмножества четырёх скалярных типов и каждый добавляемый тип.
jq -n '
  ["логическое","пусто","строка","целое"] as $types |
  {sets:[(false,true) as $a | (false,true) as $b | (false,true) as $c | (false,true) as $d |
    range(4) as $i | [$a,$b,$c,$d] as $mask |
    {"вход":[$mask,$types[$i]],"ожидание":($mask|.[$i]=true)}]}' > "$tmp/cases.json"
check_matrix "$u" sets 64
jq -ne -L fuma 'include "вызовы";
  def read($a;$l;$h):
    ["путь",$a,["переменная","и"]] | infer_kind({"и":{lower:$l,upper:$h}};true);
  ["массив",1,"текст",["истина"],1] as $a |
  {"одинИз":["логическое","строка","целое"]} as $all |
  {"одинИз":["строка","целое"]} as $part |
  (read($a;1;1)=="строка") and (read($a;0;1)==$part) and (read($a;0;3)==$all) and
  ([$part,"логическое","строка"]|combine_positions==$all) and
  ($part|within_shape($all)) and ($all|within_shape($part)|not) and
  ($all|closed_kind and accepts_result("строка") and (accepts_result("пусто")|not)) and
  (["массив",[$all]]|accepts_result(["массив",["целое"]])) and
  ((try (["сложить",["путь",$a,["переменная","и"]],1] |
      infer_kind({"и":{lower:0,upper:2}};true)) catch .)=="Неверный тип аргумента") and
  ((try read($a;0;4) catch .)=="Диапазон индекса выходит за таблицу")' >/dev/null
# Сверяем шаг накопления на 16 парах и его применение ко всем непустым наборам.
jq -n -L fuma 'include "вызовы";
  def types: "целое","пусто","логическое","строка";
  def subsets: [types] | reduce .[] as $x ([[]]; .+map(.+[$x])) | .[1:][] | sort;
  def as_kind: if length==1 then .[0] else {"одинИз":.} end;
  def expected($a;$b):
    if ([$a,$b]-["целое","пусто"])!=[] then "ошибка-суммы"
    elif [$a,$b]==["целое","целое"] then "целое" else "пусто" end;
  def check($a;$b):
    ([$a[] as $x | $b[] as $y | expected($x;$y)]|unique|
      if index("ошибка-суммы")!=null then "ошибка-суммы" else as_kind end) as $want |
    (try ([($a|as_kind),($b|as_kind)]|sum_prefix_types|.[-1]) catch
      if .=="Неверный тип слагаемого" then "ошибка-суммы" else error(.) end) as $got |
    if $got!=$want then error([$a,$b,$want,$got]) else true end;
  if all(subsets; . as $a | all(subsets; check($a;.)))
  then {sum:[types as $a | types as $b | {"вход":[$a,$b],"ожидание":expected($a;$b)}]}
  else error("Неверное объединение типов суммы") end' > "$tmp/cases.json"
check_matrix "$s" sum 16
# Все 16 × 16 масок. Эталон перечисляет пары, граф работает с двумя масками.
jq -n '
  def masks: (false,true) as $a | (false,true) as $b | (false,true) as $c |
    (false,true) as $d | [$a,$b,$c,$d];
  def members: to_entries[] | select(.value) | .key;
  def oracle($a;$b):
    [$a|members as $x | $b|members as $y |
      if ([$x,$y]-[1,3])!=[] then -1 elif $x==$y and $x==3 then 3 else 1 end] as $out |
    if ($out|index(-1))!=null then [false,false,false,false]
    else [range(4) as $i | ($out|index($i))!=null] end;
  [masks as $a | masks as $b | {"вход":[$a,$b],"ожидание":oracle($a;$b)}] |
  {first:.[0:128],second:.[128:]}' > "$tmp/cases.json"
check_matrix "$m" first 128
check_matrix "$m" second 128
jq -ne -L fuma 'include "вызовы";
  def infer: infer_kind({"и":{lower:0,upper:1}};true);
  ["путь",["массив",1,["null"]],["переменная","и"]] as $x |
  ["отобразить",["массив",$x,2,["null"],$x],"э",["переменная","э"]] as $items |
  {"одинИз":["пусто","целое"]} as $maybe |
  (["сумма",["массив",$x]]|infer==$maybe) and
  (["сумма",$items]|infer=="пусто") and
  (["префиксные-суммы",$items]|infer==["массив",["целое",$maybe,$maybe,"пусто","пусто"]]) and
  (["сумма",["массив",["null"],["путь",["массив",1,"текст"],["переменная","и"]]]] |
    (try infer catch .)=="Неверный тип слагаемого")' >/dev/null
# Сравнение каждого префикса с последовательным переходом на множестве типов.
jq -n -L fuma 'include "правила-типов";
  def masks: (false,true) as $a | (false,true) as $b | (false,true) as $c |
    (false,true) as $d | [$a,$b,$c,$d];
  def step($item):
    if .==[] or $item[0] or $item[2] or ($item[1] or $item[3]|not) then []
    else [ .[] as $acc | (if $item[1] then null else empty end),
      (if $item[3] then $acc else empty end) ] | unique end;
  def trial:
    . as $input |
    (reduce .[] as $item ([[0]]; .+[(.[-1]|step($item))])) as $sets |
    [$sets|map(length>0),map(index(null)!=null),map(index(0)!=null)] as $expected |
    (fuma_sum_scan($input) | transpose | map(if .[0] then . else [false,false,false] end) | transpose) as $got |
    if $got!=$expected then error([$input,$expected,$got]) else true end;
  if ([]|trial) and ([masks]|trial) and all(masks; . as $a |
    all(masks; . as $b | all(masks; [$a,$b,.]|trial)))
  then true else error("Неверные типы префиксов") end' >/dev/null
echo типы-префиксов | bash "$v" --создание "$PWD/$x.json" | cmp - "$x.fuma"
jq -n '
  def item: [false,false,false,true],[false,true,false,false],
    [false,true,false,true],[false,false,true,false];
  {scan:[item as $a|item as $b|item as $c|[$a,$b,$c] as $in |
    {"вход":$in, "ожидание":([range(4) as $n | $in[:$n] |
      [all(.[];.[2]|not),any(.[];.[1]),all(.[];.[3])]] | transpose)}]}' > "$tmp/cases.json"
check_matrix "$x" scan 64
echo защищённый-индекс | bash "$v" --создание "$PWD/$gph.json" | cmp - "$gph.fuma"
source fuma/packages/внимание/состав.sh.inc
attention_graph fuma/packages/внимание прочитать-разделение | jq -L fuma -e 'include "вызовы";
  def change($name; f): (."шаги"[0]."аргументы"."граф"."переменные"[]|select(."имя"==$name)|."значение") |= f;
  def rejected: linked_audit.stage=="типизация";
  (linked_audit | .stage=="проверено" and .signature.result==["варианты-массива",[[],["целое",["массив",["целое","целое"]]]]]) and
  (change("код"; .[3][1][2]=51)|rejected) and
  (change("код"; .[3][2]=50)|rejected) and
  (change("маски"; .[1][2]=0)|rejected) and
  (change("позиция"; .[3][1][2]=5)|rejected)' >/dev/null
attention_graph fuma/packages/внимание канал-разделения | jq -L fuma -e 'include "вызовы";
  (linked_audit | .partial.result==["варианты-массива",[[],["целое"],["целое",{minimum:0,columns:[{size:4,index:1},{size:4,index:3}],positions:{}},"целое"]]]) and
  (["массив",[]] | (within_shape({minimum:1,positions:{},columns:[]})|not) and
    (within_shape({minimum:0,positions:{},fromInput:[]})|not)) and
  ((."шаги"[0]."аргументы"."граф"."переменные"[]|select(."имя"=="данные")|."значение"[3][3])="ошибка" |
    linked_audit | .stage=="типизация" and .partial==null)' >/dev/null
attention_graph fuma/packages/внимание канал-разделения | jq -L fuma -e 'include "вызовы";
  (linked_audit | .stage=="типизация" and
    (.dependent.result[1][2][1] | .orEmpty==true and
      .fromInput==[{size:2,index:1},{size:3,index:1},{size:2,index:0},{size:3,index:1}]))' >/dev/null
jq -L fuma -ne 'include "вызовы";
  {minimum:0,positions:{},fromInput:[{size:2,index:1}]} as $source |
  ["массив",[$source]] as $a |
  (optional_source($a;["массив",[["массив",[]]]])[1][0]==($source+{orEmpty:true})) and
  (optional_source($a;["массив",[["массив",["целое"]]]])==null) and
  (optional_source($a;($a|.[1][0].fromInput[0].index=0))==null) and
  (optional_source(($a|.[1][0].minimum=1);["массив",[["массив",[]]]])==null)' >/dev/null
jq -L fuma -ne 'include "вызовы";
def choice($reverse):
  ["переменная","ряд"] as $v | ["массив"] as $e |
  ["если",["истина"],(if $reverse then $v else $e end),(if $reverse then $e else $v end)];
def probe($s;$reverse): choice($reverse) |
  try infer_kind({"ряд":$s};true) catch "отказ";
{minimum:0,positions:{},columns:[{size:2,index:0}],fromInput:[]} as $s |
all([false,true][]; . as $reverse |
  (try (["путь",choice($reverse),0] | infer_kind({"ряд":($s+{minimum:1,positions:{"0":"целое"}})};true) | false)
   catch .=="Индекс вне гарантированной части входа") and
  probe($s;$reverse)==($s+{orEmpty:true}) and
  probe(($s|.minimum=1|.positions={"0":"целое"});$reverse)=={minimum:0,positions:{}} and
  probe(($s|del(.fromInput));$reverse)==($s|del(.fromInput)) and
  probe(($s|.orEmpty=true);$reverse)==($s+{orEmpty:true}))' >/dev/null
jq -L fuma -ne 'include "вызовы";
def branch($a;$b):
  ["если",["истина"],["переменная","а"],["переменная","б"]] | infer_kind({"а":$a,"б":$b};true);
{minimum:2,positions:{"0":"целое","1":"строка"},whenLength:[4,5]} as $a |
{minimum:3,positions:{"0":"целое","1":"логическое","2":"целое"},whenLength:[5,6]} as $b |
{minimum:2,positions:{"0":"целое"}} as $common |
(common_prefix({minimum:1000000000,positions:{"999999999":"целое"}};
               {minimum:1000000001,positions:{},element:"целое"})==
  {minimum:1000000000,positions:{"999999999":"целое"}}) and
(branch($a;$b)==($common+{whenLength:[5]})) and
(branch($b;$a)==($common+{whenLength:[5]})) and
(branch(($a|del(.whenLength));($b|del(.whenLength)))==$common) and
(try (["путь",["переменная","ряд"],2] | infer_kind({"ряд":branch($a;$b)};true) | false)
 catch .=="Индекс вне гарантированной части входа")' >/dev/null
attention_graph fuma/packages/внимание использовать-резерв | jq -L fuma -e 'include "вызовы";
  (linked_audit.partial.requirements[] | select(.path==[0,2])) as $r |
  def accepts($xs): try (check_input([$r|.path=[]];($xs|data_kind(true)))|true) catch false;
  def unchanged: . as $g | grouped_reads== $g;
  $r.columns==[{size:3,index:1}] and accepts(["а",2,false]) and (accepts([1,false,3])|not) and accepts([]) and
  (."шаги"[0]."аргументы"."граф" |
    (."переменные"|=reverse | unchanged) and
    (."переменные"+=[{"имя":"резерв","значение":["массив"]}] | unchanged))' >/dev/null
attention_graph fuma/packages/внимание диапазон | jq -L fuma -e 'include "вызовы";
  dependent_signature as $before |
  ($before.result[1][1][2][1] | [.[1,2,4].originPaths]==[[[0,0]],[[0,1],[2,1]],[[2,3]]]) and
  (."шаги"[0]."аргументы"."граф"."результат" |=
    walk(if .==["переменная","факт"] then ["переменная","цель"] else . end) |
    (dependent_signature.result[1][1][2][1][2].originPaths==[[0,1]]) and
    (try (preserves_source($before)|false) catch .=="Сменился источник формы результата")) and
  ([{minimum:1,originPaths:[[0]]},{minimum:2,originPaths:[[1]]}]|merge_origins==null)' >/dev/null
attention_graph fuma/packages/внимание использовать-резерв | jq -L fuma -e 'include "вызовы";
  linked_audit | .stage=="типизация" and
  ([.dependent.result[1][][2][1][]|objects|.originPaths[]]|unique)==[[1,1],[5,1],[5,3]]' >/dev/null
jq -n '{paths:[range(4) as $a | range(4) as $b | range(4) as $i |
  {"вход":[[[],[$a],[$a,$b]],$i],"ожидание":[[$i],[$a,$i],[$a,$b,$i]]}]}' > "$tmp/cases.json"
check_matrix "$pa" paths 64
jq -L fuma -e 'include "правила-типов";
  all(.paths[]; fuma_paths(."вход")==."ожидание") and
  fuma_paths([[],0])==[] and
  fuma_paths([[[1],[1]],2])==[[1,2],[1,2]] and
  (try (fuma_paths([[1],2])|false) catch .=="Нужны массивы")' "$tmp/cases.json" >/dev/null
jq -n '{unions:[range(3) as $a|range(3) as $b|range(3) as $c|range(3) as $d|
  [$a,$b,$c,$d] as $xs |
  {"вход":[[[$a],[$b]],[[$c],[$d]]],
   "ожидание":[($xs|map([.])),($xs|map(. as $x|$xs|index($x)))]}]}' > "$tmp/cases.json"
check_matrix "$un" unions 81
jq -L fuma -e 'include "вызовы"; include "правила-типов";
  def combine: map({parameter:true,originPaths:.})|merge_origins|.originPaths;
  all(.unions[]; ."вход" as $pair |
    (fuma_union($pair)==."ожидание") and
    (($pair|combine)==($pair|add|unique)) and
    (($pair|combine)==($pair|reverse|combine))) and
  ([[],[[0],[0,1]],[[0],[]],[[1,0],[0,1]]]|combine)==[[],[0],[0,1],[1,0]] and
  fuma_union([[],[]])==[[],[]]' "$tmp/cases.json" >/dev/null
jq -n '{firsts:[range(4) as $a|range(4) as $b|range(4) as $c|
  [$a,$b,$c] as $xs |
  {"вход":[$xs|to_entries[]|.value as $x|[.key,($xs|index($x)),[$x]]],
   "ожидание":[[[$a]],(if $b==$a then [] else [[$b]] end),(if $c==$a or $c==$b then [] else [[$c]] end)]}]}' > "$tmp/cases.json"
check_matrix "$fi" firsts 64
jq -L fuma -e 'include "правила-типов"; all(.firsts[]; fuma_first(."вход")==."ожидание")' "$tmp/cases.json" >/dev/null
attention_graph fuma/packages/внимание направить-внимание | jq -L fuma -e 'include "вызовы";
  def rule: [input_requirements[]|select(.path[0]==5 and (.path|length)==2 and .kind=="целое")|.path[1]];
  (rule==[0,1,2]) and
  (dependent_signature.result[1][1][1].originPaths==[[1,1]]) and
  (."шаги"[0]."аргументы"."граф" |=
    (."переменные"+=[{"имя":"копия","значение":["переменная","маска"]}] |
     ."результат"=["сложить",["переменная","копия"],1]) | rule==[0,1,2]) and
  (."шаги"[0]."аргументы"."граф"."результат"=["отобразить",["массив",1],"маска",["сложить",["переменная","маска"],1]] |
    rule==[0]) and
  ((."шаги"[0]."аргументы"."граф"."переменные"[]|select(."имя"=="маска")|."значение"[2][3])="ошибка" |
    linked_audit | .stage=="типизация" and .dependent==null and .partial==null)' >/dev/null
jq -n '{demands:[("любое","логическое","целое") as $t |
  {"вход":["если",false,$t],"ожидание":["логическое",$t]},
  (("меньше","сложить","побитовое-и") as $op | {"вход":[$op,true,$t],"ожидание":["целое","целое"]}),
  (("равно","массив") as $op | {"вход":[$op,false,$t],"ожидание":["любое","любое"]})]}' > "$tmp/cases.json"
check_matrix "$dm" demands 18
jq -L fuma -e 'include "правила-типов"; all(.demands[]; fuma_demand(."вход")==."ожидание")' "$tmp/cases.json" >/dev/null
jq -n -L fuma -e 'include "вызовы";
  {"шаги":[{"аргументы":{"граф":{"переменные":[
    {"имя":"флаг","значение":["если",["истина"],["путь",["переменная","вход"],0],["путь",["переменная","вход"],1]]},
    {"имя":"копия","значение":["переменная","флаг"]}],
    "результат":["если",["переменная","копия"],1,0]}}}]} |
  (graph_requirements(true;{})==[{path:[],kind:"массив",minimum:2},{path:[0],kind:"логическое"},{path:[1],kind:"логическое"}]) and
  (."шаги"[0]."аргументы"."граф"."результат"[2]=["сложить",["переменная","флаг"],1] |
   try (graph_requirements(true;{})|false) catch .=="Несовместимые требования к связке флаг")' >/dev/null
jq -L fuma -e 'include "вызовы";
  def query: constructor_start|constructor_step(["вне-результата"]);
  def check($names): . as $doc | query |
    (.doc==$doc and .answer==$names) and
    (constructor_step(["проверить",$names])|.program as $program|
      ($doc|constructor_replay($program))==.);
  def graph: ."шаги"[0]."аргументы"."граф";
  check([]) and
  (graph."переменные"+=[{"имя":"итог","значение":1},{"имя":"итго","значение":["переменная","итог"]}] |
    check(["итог","итго"]) and
    (graph."результат"=["массив",graph."результат",["переменная","итго"]]|check([])) and
    (graph."результат"=["отобразить",["переменная","итог"],"итго",["переменная","итго"]] |
      check(["условие","да","нет","итго"])) and
    (graph."результат"=["переменная","неизвестное"]|
      try (query|false) catch startswith("Неизвестные имена в результате")))' "$t" >/dev/null
# При подстановке длины нельзя захватывать локальные имена обхода.
jq -ne -L fuma 'include "вызовы";
  def ref($name): ["переменная",$name];
  def graph($item;$state):
    {"переменные":[{"имя":"данные","значение":ref("вход")},
                    {"имя":"размер","значение":["длина",ref("данные")]}],
     "результат":["обойти-множество-целых",["множество-целых",1],"модуль-целого-затем-целое@1",
                  0,$item,$state,["если",["равно",ref("размер"),ref("сумма")],1,0]]};
  all([["размер","сумма"],["сумма","размер"],["данные","сумма"],["сумма","данные"]][];
    graph(.[0];.[1]) | grouped_reads==.) and
  (graph("индекс";"сумма")|grouped_reads|."результат"[6][1][1]==["длина",ref("данные")])' >/dev/null
# Контекст вызова в теле обхода сохраняет внешние зависимости и оба локальных имени.
jq -ne -L fuma 'include "вызовы";
  def ref($x): ["переменная",$x];
  def binding($x;$v): {"имя":$x,"значение":$v};
  def call($v): ["вызвать","узел","цель",1,$v];
  def context: context_for(["цель",1])[2];
  {"схема":"fuma.граф-JSON.2",
   "переменные":[binding("элемент";99),binding("сумма";42),binding("набор";["множество-целых",1]),binding("начало";0)],
   "результат":["обойти-множество-целых",ref("набор"),"модуль-целого-затем-целое@1",ref("начало"),
                "элемент","сумма",call(["массив",ref("элемент"),ref("сумма")])]} |
  (context[0:2]==[[["набор","(множество-целых 1)"],["начало","0"]],
    [["обойти-множество-целых","(переменная набор)","модуль-целого-затем-целое@1","(переменная начало)","элемент","сумма"]]]) and
  (."переменные"=."переменные"[2:] | context[0]|length==2) and
  (."результат"[6]=0 | ."результат"[3]=call(ref("сумма")) | context[0:2]==[[["сумма","42"]],[]])' >/dev/null
jq -n '{arities:[(("меньше","сложить","вычесть","умножить","разделить-точно","разделить-неотрицательные-вниз",
  "побитовое-и","побитовое-или","побитовое-исключающее-или") as $op | {"вход":$op,"ожидание":2}),
  {"вход":"потребовать-диапазон","ожидание":3},
  (("равно","если","сложить-ещё","неизвестно") as $op | {"вход":$op,"ожидание":0})]}' > "$tmp/cases.json"
check_matrix "$ar" arities 14
# Проверяем использование таблицы в выводе, включая слишком короткие и длинные вызовы.
if grep -Eq '^def (integer_arity|scalar_names):' fuma/вызовы.jq; then
    echo 'Лишняя обёртка справочника FUMA' >&2
    exit 1
fi
jq -L fuma -e 'include "правила-типов"; include "вызовы";
  def kind: try infer_kind({};true) catch null;
  all(.arities[];
    ."вход" as $op | ."ожидание" as $n |
    fuma_integer_arity($op)==$n and
    (if $n>0 then ([$op]+[range($n)|1]) as $call |
      ($call|kind)==(if $op=="меньше" then "логическое" else "целое" end) and
      ($call[:-1]|kind)==null and ($call+[1]|kind)==null
    elif $op=="равно" then ([$op,1,1]|kind)=="логическое"
    elif $op=="если" then ([$op,["истина"],1,2]|kind)=="целое"
    else ([$op,1,1]|kind)==null end))' "$tmp/cases.json" >/dev/null
jq -ne -L fuma 'include "правила-типов"; include "вызовы";
  ["логическое","пусто","строка","целое"] as $names |
  fuma_scalar_names==$names and
  all((false,true) as $a | (false,true) as $b | (false,true) as $c | (false,true) as $d | [$a,$b,$c,$d];
    . as $bits | [range(4) as $i | select($bits[$i]) | $names[$i]] as $selected |
    ($selected|scalar_mask)==$bits and
    mask_kind==(if ($selected|length)>1 then {"одинИз":$selected} else $selected[0] end))' >/dev/null
# Имена литералов имеют смысл только в узлах без аргументов.
jq -e -L fuma 'include "вызовы";
  all(.cases[]; ."вход" as [$yes,$a,$b] |
    (["если",[],[$a],[$b]]|branch_fact($yes))==."ожидание") and
  all(("ложь",["ложь",0],[],null,{},false,["переменная","ложь"]);
    (["если",[],["истина"],.]|branch_fact(true))=="?")' \
  fuma/packages/типизация/следствие-условия.json >/dev/null
# Граница определяется суммой длин с учётом повторов и пустых частей.
jq -ne -L fuma 'include "вызовы";
  ["переменная","а"] as $a | ["переменная","б"] as $b |
  ["массив"] as $empty | ["массив",1] as $one |
  def at($i): (["соединить-массивы"]+.) | prefix_boundary($i);
  ["сложить",["длина",$a],["длина",$b]] as $ab |
  ([$b,$a,$empty,$empty,$one]|at($ab))==4 and
  ([$a,$a,$b]|at($ab))==null and
  ([$a,$a,$b]|at(["сложить",["длина",$a],["длина",$a]]))==2 and
  ([$a,$b,$one,$empty]|at(["сложить",$ab,1]))==4 and
  ([$one,$a,$b]|at($ab))==null and
  ([$a,$b,["неизвестно"]]|at($ab))==2' >/dev/null
# На границе точных чисел jq завершённое состояние не требует приращения.
jq -ne -L fuma 'include "правила-типов";
  def step($state;$delta): fuma_prefix_boundary([$state,$delta,1,1,true]);
  9007199254740991 as $max |
  step([$max,4,true,2];1)==[$max,4,true,2] and
  step([$max-1,4,false,0];0)==[$max,$max,false,0] and
  step([0,0,false,$max];0)==[1,0,false,$max] and
  step([0,0,false,$max];$max)==[1,1,false,0] and
  step([0,0,false,2];$max)==[1,0,true,2] and
  (try (step([0,0,false,($max+1)];0)|false) catch .=="Для сравнения нужны два точных целых числа") and
  (try (fuma_paired_differences([$max,-1,0,0])|false) catch startswith("Нужна точная целая разность")) and
  (try (fuma_paired_differences([(-$max),1,0,0])|false) catch startswith("Нужна точная целая разность")) and
  (try (step([$max,4,false,0];0)|false) catch startswith("Нужен точный целый аргумент"))' >/dev/null
# Один контракт для входа и результата при переменном числе пар.
cat > "$tmp/pairs.json" <<'EOF'
{
  "contract": {
    "вход": {"minimum":0,"positions":{},"element":["массив",["целое","строка"]]},
    "выход": {"minimum":0,"positions":{},"element":["массив",["целое","строка"]]}
  },
  "create": [],
  "result": ["переменная","вход"],
  "cases": [
    {"вход":[],"ожидание":[]},
    {"вход":[[1,"а"]],"ожидание":[[1,"а"]]},
    {"вход":[[1,"а"],[2,"б"]],"ожидание":[[1,"а"],[2,"б"]]}
  ]
}
EOF
echo вернуть-пары | bash "$v" --создание "$tmp/pairs.json" >/dev/null
jq -e -L fuma 'include "вызовы";
  def rejected: try (create_source("вернуть-пары")|false) catch endswith("примеры точного контракта");
  . as $plan | .contract."выход" as $v |
  ($v|closed_kind and (scalar_vector(true)|not)) and
  all(([[1]],[[1,"а",2]],[["а",1]],[[1,"а"],[2,3]],[1],["а"]); . as $bad |
    ($plan|.cases[0]."вход"=$bad|rejected) and ($plan|.cases[0]."ожидание"=$bad|rejected)) and
  ($v|.minimum=1|closed_kind and (accepts_result(["массив",[]])|not)) and
  all(($v|(.element[1][1]="любое", .positions={"0":"строка"}, .fromInput=[0]));
    (closed_kind|not) and (accepts_result(["массив",[]])|not))' "$tmp/pairs.json" >/dev/null
# Пустая ветвь снимает требование непустоты, сохраняя тип каждой пары.
jq -ne -L fuma 'include "вызовы";
  def pair: ["массив",["целое","строка"]];
  def vector($n): {minimum:$n,positions:{},element:pair};
  def choose($a;$b):
    ["если",["переменная","флаг"],$a,$b] |
    infer_kind({"флаг":"логическое","ряд":vector(2),"ещё":vector(1)};true);
  ["переменная","ряд"] as $v | ["массив"] as $empty |
  (choose($v;$empty)==vector(0)) and (choose($empty;$v)==vector(0)) and
  (choose($v;["переменная","ещё"])==vector(1)) and
  (choose($v;["массив",1])|.element==null)' >/dev/null
jq '.result=["если",["равно",["длина",.result],1],.result,["массив"]] |
    .cases[2]."ожидание"=[]' "$tmp/pairs.json" > "$tmp/one-pair.json"
echo одна-пара | bash "$v" --создание "$tmp/one-pair.json" >/dev/null
# Пустой пример не исполняет тело отображения. Обе проверки обязаны вывести тип статически.
jq -e -L fuma 'include "вызовы";
  .cases=[.cases[0]] |
  ["переменная","вход"] as $x | ["переменная","пара"] as $pair |
  def rebuild($i): ["отобразить",$x,"пара",["массив",["путь",$pair,0],["путь",$pair,$i]]];
  .create=[["копия",$x],["пары",rebuild(1)]] | .result=["переменная","пары"] |
  . as $plan | create_source("проверить-пары") as $src |
  def create($i): try ($plan | .create[1][1]=rebuild($i) | create_source("проверить-пары") | true) catch .;
  def edit($i): try ($src | compound_session({
    target:[."идентификатор",."версия"],contract:$plan.contract,cases:$plan.cases,
    compound:[["копия",$x,rebuild($i)],["пары",rebuild(1),["переменная","копия"]]]
  }) | .doc!=null) catch .;
  (create(1)==true and edit(1)==true) and
  (create(0)=="Результат не соответствует контракту" and edit(0)=="Сменился тип результата") and
  (create(2)=="Индекс за границей массива" and edit(2)=="Индекс за границей массива")
' "$tmp/pairs.json" >/dev/null
# Обмен операндов сохраняет контракт двух независимых массивов имён.
terms=fuma/packages/типизация/равенство-слагаемых-длины
jq -e -L fuma --slurpfile source "$terms.fuma" '
  include "вызовы";
  def swap:
    . as $p | $source[0] |
    compound_session({target:[."идентификатор",."версия"],contract:$p.contract,cases:$p.cases,
      compound:[$p.create[0]+[$p.create[1][1]],$p.create[1]+[$p.create[0][1]]]});
  def refused:
    (try (create_source("проверка")|false) catch endswith("примеры точного контракта")) and
    (try (swap|false) catch .=="Проверочный случай не соответствует контракту");
  . as $plan |
  ["массив",["целое",.contract."вход"]] as $nested |
  ([1,[[],["а"]]]|matches_input($nested)) and
  ([[[],["а"]],1]|matches_input($nested)|not) and
  ([1,[[],[1]]]|matches_input($nested)|not) and
  (swap|true) and
  all(([],[[]],[[],[],[]],[[1],[]],[[],["а",1]],["а",[]],[[],null]); . as $bad |
    $plan | .cases[0]."вход"=$bad | refused)
' "$terms.json" >/dev/null
# Сверяем частоты с независимой сортировкой для всех пар слов длиной до четырёх.
jq -ne -L fuma 'include "правила-типов";
  def words($n): if $n==0 then [] else ("а","б") as $x | words($n-1)+[$x] end;
  [range(5) as $n | words($n)] as $samples |
  all($samples[] as $a | $samples[] as $b | [$a,$b];
      fuma_equal_length_terms(.)==((.[0]|sort)==(.[1]|sort)))' >/dev/null
# Изменение веса или захват имени исключают подстановку подсчёта частот.
for change in '.[3][1][3][2]=0' '.[3][1][2]="имя"' '.[3][1][1]=["переменная","имя"]'; do
  jq '."шаги"[0]."аргументы"."граф"."переменные"[3]."значение" |= ('"$change"')' \
    fuma/packages/типизация/равенство-слагаемых-длины.fuma > "$tmp/terms.fuma"
  if emit_rules равенство-слагаемых-длины "$tmp/terms.fuma" >/dev/null 2>&1; then exit 1; fi
done
# При отключении сравнения слагаемых совпадение не доказано.
sed '/^def fuma_equal_length_terms(/,/;$/c\
def fuma_equal_length_terms($arg): false;
' fuma/правила-типов.jq > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "вызовы";
  ["переменная","а"] as $a |
  (["соединить-массивы",$a,["массив",1]]|prefix_boundary(["длина",$a]))==null' >/dev/null
# При подмене решения графа анализатор обязан прекратить поиск.
sed '/^def fuma_prefix_boundary(/,/;$/c\
def fuma_prefix_boundary($arg): [1,0,true,0];
' fuma/правила-типов.jq > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "вызовы";
  ["переменная","а"] as $a |
  (["соединить-массивы",$a,["массив",1]]|prefix_boundary(["длина",$a]))==null' >/dev/null
# Скобки соединения не должны скрывать границу внутри одной из частей.
jq -ne -L fuma 'include "вызовы";
  def join_parts: ["соединить-массивы"]+.;
  def infer($i): ["путь",.,$i]|infer_kind({"а":{minimum:0,positions:{}}};true);
  ["переменная","а"] as $a | ["массив","x"] as $b | ["массив",1] as $c |
  ["длина",$a] as $n |
  all(([$a,$b,$c],[([$a,$b]|join_parts),$c],[$a,([$b,$c]|join_parts)],
       [([["соединить-массивы"],$a,$b]|join_parts),$c]);
    join_parts as $root |
    ($root|infer($n))=="строка" and
    ($root|infer(["сложить",$n,1]))=="целое" and
    (try ($root|infer(["сложить",$n,2])|false) catch true)) and
  # Два допустимых соединения по 64 части. Граница до и после 64-й части.
  ([([$a,$b] + [range(62)|$c] | join_parts),
    ([range(64)|$c] | join_parts)] | join_parts |
    infer($n)=="строка" and infer(["сложить",$n,64])=="целое" and
    (try (infer(["сложить",$n,127])|false) catch .=="Индекс за границей массива")) and
  ([([range(64)|$c]|join_parts),([$a,$b]|join_parts)] | join_parts |
    infer(["сложить",$n,64])=="строка") and
  (try ([([$a,$b]|join_parts),1]|join_parts|infer($n)|false)
   catch startswith("Нужна точная форма соединяемого массива")) and
  (try ([(([$a,$b]+[range(63)|["массив"]])|join_parts),$c]|join_parts|infer($n)|false)
   catch startswith("Нужно не более 64 массивов"))' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def read: ["отобразить",["массив","до","после","до"],"этап",
    ["путь",["переменная","вход"],["переменная","этап"],"ответ"]];
  def infer: infer_kind({"вход":["объект",{"до":["объект",{"ответ":"целое"}],"после":["объект",{"ответ":"строка"}]}]};true);
  ({"шаги":[{"аргументы":{"граф":{"переменные":[],"результат":read}}}]} |
    input_requirements | any(.[]; .path==[] and .fields==["до","после"])) and
  (read|.[3]=["отобразить",["массив","после"],"этап",.[3]] |
    {"шаги":[{"аргументы":{"граф":{"переменные":[],"результат":.}}}]} |
    input_requirements | any(.[]; .path==[] and .fields==["после"])) and
  (read|infer==["массив",["целое","строка","целое"]]) and
  (read|.[1][1]="нет"|try (infer|false) catch .=="Не подтверждено поле нет") and
  (read|.[3][0]="путь-или-null"|.[1][1]="нет"|infer==["массив",["пусто","строка","целое"]]) and
  (read|.[3]=["переменная","этап"]|infer==["массив",["строка","строка","строка"]]) and
  (read|.[3]=["отобразить",["массив","после"],"этап",.[3]]|infer==["массив",[range(3)|["массив",["строка"]]]])' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def graph($items):
    {"шаги":[{"аргументы":{"граф":{"переменные":[{"имя":"номера","значение":$items}],
      "результат":["отобразить",["переменная","номера"],"номер",
        ["путь",["переменная","вход"],["переменная","номер"]]]}}}]};
  def read: graph_kind({"вход":["массив",["целое","целое"]]};{});
  (graph(["массив",1,0,1])|read==["массив",["целое","целое","целое"]]) and
  all(([-1,0],[0,2]); graph(["массив"]+.)|try (read|false) catch .=="Диапазон индекса выходит за таблицу") and
  (graph(["массив","до","после"]) |
    graph_kind({"вход":["объект",{"до":"целое","после":"строка"}]};{})==["массив",["целое","строка"]]) and
  (graph(["массив",0]) | ."шаги"[0]."аргументы"."граф" |
    ."результат"=["отобразить",["массив",["массив",2]],"номера",."результат"] |
    grouped_reads."результат"[3][1]==["переменная","номера"])' >/dev/null
# Начальный ноль гарантирован даже при неизвестной длине входа.
jq -ne -L fuma 'include "вызовы";
  def prefix: ["префиксные-суммы",["переменная","вход"]];
  def infer($n): infer_kind({"вход":{minimum:$n,positions:{},element:"целое"}};true);
  def doc: {"шаги":[{"аргументы":{"граф":{"переменные":[],"результат":prefix}}}]};
  (prefix|infer(0)=={minimum:1,positions:{},element:"целое"}) and
  (prefix|infer(4)=={minimum:5,positions:{},element:"целое"}) and
  (["путь",prefix,0]|infer(0)=="целое") and
  (["путь",prefix,1]|try (infer(0)|false) catch .=="Индекс вне гарантированной части входа") and
  (prefix|try (infer_kind({"вход":{minimum:2,positions:{},element:"строка"}};true)|false) catch .=="Нужна точная форма массива для суммы") and
  (doc|graph_requirements(true;{})==[{path:[],kind:"массив",minimum:0,element:"целое"}]) and
  (doc|graph_requirements(false;{})==[])' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def infer: infer_kind({"вход":{minimum:3,positions:{},element:"целое"}};true);
  ["отобразить",["переменная","вход"],"х",["переменная","х"]] as $map |
  ["индекс-равных",$map] as $indices |
  ["префиксные-суммы",$indices] as $prefix |
  ($map|infer=={minimum:3,positions:{},element:"целое"}) and
  ($indices|infer.minimum==3) and ($prefix|infer.minimum==4) and
  (["путь",$prefix,3]|infer=="целое") and
  (["путь",$prefix,4]|try (infer|false) catch .=="Индекс вне гарантированной части входа")' >/dev/null
jq -n '{lengths:[(-1,0,1,7,1000000000) as $n |
  ("отобразить","индекс-равных","префиксные-суммы","сумма") as $op |
  {"вход":[$op,$n],"ожидание":(if $n<0 or $op=="сумма" then -1
    elif $op=="префиксные-суммы" then $n+1 else $n end)}]}' > "$tmp/cases.json"
check_matrix "$len" lengths 20
jq -e -L fuma 'include "правила-типов";
  all(.lengths[]; fuma_min_length(."вход")==."ожидание") and
  (try (fuma_min_length(["префиксные-суммы",9007199254740991])|false)
   catch .=="Нужен точный целый аргумент приращения")' "$tmp/cases.json" >/dev/null
# Соединение сохраняет тип каждого элемента только при общей гарантии.
jq -ne -L fuma 'include "вызовы";
  ["переменная","а"] as $a | ["переменная","б"] as $b |
  ["длина",$a] as $n | ["длина",$b] as $m |
  ["сложить",$n,$m] as $sum |
  def read_at($parts;$i):
    ["путь",(["соединить-массивы"]+$parts),$i] |
    infer_kind({"а":{minimum:0,positions:{}}, "б":{minimum:0,positions:{}}};true);
  ["массив","цель"] as $tail |
  (read_at([$a,$b,$tail];$sum)=="строка") and
  ((try read_at([$a,["массив",["сложить",1,"а"]],$b,$tail];["сложить",$sum,1]) catch null)==null) and
  ((try read_at([$a,$b,$tail];["сложить",$sum,["длина",["массив",["сложить",1,"а"]]]]) catch null)==null) and
  (read_at([["соединить-массивы",$a,$b],$tail];$sum)=="строка") and
  (read_at([$a,$b,$tail];["сложить",$m,$n])=="строка") and
  (read_at([$a,$a,$tail];["сложить",$n,$n])=="строка") and
  (read_at([$a,$b,$a,$tail];["сложить",$n,$sum])=="строка") and
  (read_at([$a,["массив"],$b,$tail];$sum)=="строка") and
  (read_at([$a,["массив",3],$b,$tail];["сложить",$sum,1])=="строка") and
  (read_at([$a,$b,$tail];["длина",["соединить-массивы",$a,$b]])=="строка") and
  ((try read_at([$a,$a,$tail];$sum) catch null)==null) and
  ((try read_at([$a,$b];$sum) catch null)==null) and
  ((try read_at([$a,$b,$tail];["сложить",$sum,1]) catch null)==null)' >/dev/null
jq -ne -L fuma 'include "вызовы";
  ["переменная","а"] as $a | ["переменная","б"] as $b |
  ["переменная","в"] as $c | ["длина",$a] as $n |
  def read_at($op;$suffix;$index):
    [$op,["соединить-массивы",$a,$suffix],$index] |
    infer_kind({"а":{minimum:0,positions:{},element:"целое"},
      "б":{minimum:1,positions:{"0":"строка"}},
      "в":{minimum:0,positions:{},element:"целое"}};true);
  (read_at("путь";$b;$n)=="строка") and
  ((try (["путь",["соединить-массивы",$a,["массив",1]],$n]|infer_kind({"а":"строка"};true)) catch null)==null) and
  (["путь",["соединить-массивы",$a,["массив",["массив",1,"б"]]],$n,1]|
    infer_kind({"а":{minimum:0,positions:{}}};true)=="строка") and
  (read_at("путь";["массив","а",2];$n)=="строка") and
  (read_at("путь-или-null";["массив"];$n)=="пусто") and
  (read_at("путь-или-null";$c;$n)=={"одинИз":["пусто","целое"]}) and
  ((try read_at("путь";$c;$n) catch null)==null) and
  ((try read_at("путь";$b;["длина",$c]) catch null)==null) and
  ((try read_at("путь";["массив","а",["сложить",1,"а"]];$n) catch null)==null)' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def infer: infer_kind({"а":{minimum:2,positions:{},element:"целое"},
    "б":{minimum:0,positions:{},element:"целое"},
    "в":{minimum:1,positions:{"0":"строка"},element:"целое"}};true);
  ["переменная","а"] as $a | ["переменная","б"] as $b |
  ["соединить-массивы",["массив",1],$a,$b,["массив"],["массив",2]] as $joined |
  ($joined|infer.minimum==4) and
  (["путь",$joined,3]|infer=="целое") and
  (["сумма",$joined]|infer=="целое") and
  (["префиксные-суммы",$joined]|infer.minimum==5) and
  all((["соединить-массивы",$a,["массив","а"],$b],
       ["соединить-массивы",["массив","а"],$a],
       ["соединить-массивы",$a,["переменная","в"]]);
    infer|has("element")|not)' >/dev/null
jq -n '{uniform:[("целое","строка","пусто","логическое") as $kind |
  ("целое","строка","пусто","логическое") as $a |
  ("целое","строка","пусто","логическое") as $b |
  {"вход":[$kind,[$a,$b]],"ожидание":($kind==$a and $kind==$b)}]}' > "$tmp/cases.json"
check_matrix "$uni" uniform 64
jq -e -L fuma 'include "правила-типов";
  all(.uniform[]; fuma_uniform(."вход")==."ожидание") and
  fuma_uniform(["целое",[]]) and
  (fuma_uniform(["целое",["целое","целое","строка"]])|not)' "$tmp/cases.json" >/dev/null
# Один контракт для всех длин. Каждый пример с ошибкой меняет одну позицию.
jq '.cases=[(0,1,3,8) as $n | ([range($n)|"целое"]) as $same |
  {"вход":["целое",$same],"ожидание":true},
  (range($n) as $i | {"вход":["целое",($same|.[$i]="строка")],"ожидание":false})] |
  select((.cases|length)==16)' "$uni.json" > "$tmp/width.json"
basename "$uni" | bash "$v" --создание "$tmp/width.json" | cmp - "$uni.fuma"
jq -e -L fuma 'include "правила-типов"; all(.cases[]; fuma_uniform(."вход")==."ожидание")' "$tmp/width.json" >/dev/null
# Сравнение с постоянным отображением не должно строить копию массива.
sed -n '/^def fuma_uniform(/,/;$/p' fuma/правила-типов.jq | grep -F 'all(' >/dev/null
jq -ne -L fuma 'include "правила-типов";
  [range(262144)|"целое"] as $a |
  fuma_uniform(["целое",$a]) and
  all((0,131072,262143); . as $i | fuma_uniform(["целое",($a|.[$i]="строка")])|not)' >/dev/null
# Тождественное отображение зависит от элемента. Оно сохраняет смешанный массив.
jq '."шаги"[0]."аргументы"."граф"."результат"[2] |= (.[3]=["переменная",.[2]])' "$uni.fuma" > "$tmp/identity.fuma"
emit_rules однородность-типов "$tmp/identity.fuma" > "$tmp/identity.jq"
jq -ne -L "$tmp" -L fuma 'include "identity"; fuma_uniform(["целое",["строка","целое"]])' >/dev/null
# Явное исключение не позволяет распространить общий тип на весь массив.
jq -ne -L fuma 'include "вызовы";
  def shape($t): {minimum:2,element:"целое",positions:{"1":$t}};
  def infer($t): infer_kind({"а":shape($t)};true);
  def require_int($t): check_input([{path:[],kind:"массив",minimum:0,element:"целое"}];shape($t));
  ["переменная","а"] as $a |
  all((["сумма",$a],["префиксные-суммы",$a],["отобразить",$a,"х",["переменная","х"]]);
    (try (infer("строка")|false) catch .=="Неоднородные позиции массива") and
    (infer("целое")|.=="целое" or .element=="целое")) and
  (try (require_int("строка")|false) catch startswith("Контракт нарушает требование")) and
  (require_int("целое")|true) and
  (["путь",$a,1]|infer("строка")=="строка")' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def infer($t): infer_kind({"а":{minimum:2,element:"целое",positions:{"1":$t}},
    "проверка":{strictIndex:true,bounds:{index:"и",array:"а"}},"и":"целое",
    "конец":{tailOf:"а",valid:true,window:2}};true);
  all((["переменная","и"],["вычесть",["переменная","конец"],0]);
    ["путь",["переменная","а"],.] |
    (infer("целое")=="целое") and
    (try (infer("строка")|false) catch .=="Неоднородные позиции массива"))' >/dev/null
jq -L fuma 'include "вызовы";
  .cases=[("целое","строка") as $x | ("целое","строка") as $y |
    ("целое","строка") as $z | ("целое","строка") as $w |
    {"вход":[["массив",["целое","строка"]],[["массив",[$x,$y]],["массив",[$z,$w]]]],
     "ожидание":($x=="целое" and $y=="строка" and $z=="целое" and $w=="строка")}] |
  .contract."вход"=(.cases[0]."вход"|data_kind)' "$uni.json" > "$tmp/nested.json"
basename "$uni" | bash "$v" --создание "$tmp/nested.json" | cmp - "$uni.fuma"
jq -e -L fuma 'include "правила-типов"; all(.cases[]; fuma_uniform(."вход")==."ожидание")' "$tmp/nested.json" >/dev/null
# Одинаковые формы вложенных массивов сохраняются при соединении.
jq -ne -L fuma 'include "вызовы";
  def infer: infer_kind({"а":{minimum:2,positions:{},element:"целое"}};true);
  ["отобразить",["переменная","а"],"х",["массив",["переменная","х"],"текст"]] as $pairs |
  ["соединить-массивы",$pairs,["массив",["массив",1,"а"]]] as $joined |
  ($joined|infer.element==["массив",["целое","строка"]]) and
  (["путь",$joined,2,1]|infer=="строка") and
  all((["массив",1],["массив",1,2],["массив","а",1]);
    ["соединить-массивы",$pairs,["массив",.]]|infer|has("element")|not)' >/dev/null
jq -ne -L fuma 'include "вызовы";
  all(("целое",["массив",[]],["массив",["строка",["массив",["пусто"]]]]);fixed_kind) and
  all(("массив","любое",["массив",1],["массив",[],0],["массив",["целое",{originPaths:[[1]]}]],
    ["варианты-массива",[[]]],{minimum:0,positions:{}});fixed_kind|not)' >/dev/null
jq -n '{forms:[(true,false) as $a | (true,false) as $b |
  {"вход":[false,"массив",[$a,$b]],"ожидание":($a and $b)},
  {"вход":[false,"объект",[$a,$b]],"ожидание":false}]}' > "$tmp/cases.json"
check_matrix "$fix" forms 8
jq -e -L fuma 'include "правила-типов"; all(.forms[]; fuma_fixed(."вход")==."ожидание")' "$tmp/cases.json" >/dev/null
# Поток узлов обязан остановиться на первом отказе.
jq -ne -L fuma 'include "вызовы"; include "правила-типов";
  def bottom_up:
    if type=="array" and length==2 and (.[0]|type)=="string" and (.[1]|type)=="array"
    then fuma_fixed([false,.[0],(.[1]|map(bottom_up))])
    else fuma_fixed([scalar_kind,"",[]]) end;
  def samples: "целое","строка","любое",null,["массив",[]],["массив",["целое","пусто"]],
    ["массив",["строка",{originPaths:[[1]]}]],["объект",[]],["массив",1];
  fuma_fixed_stream and (fixed_nodes(("целое","любое",error("Лишнее чтение")))|not) and
  all(samples as $a|samples as $b|samples as $c|["массив",[$a,["массив",[$b,$c]]]];
    fixed_kind==bottom_up) and
  (reduce range(512) as $i ("целое"; ["массив",[.]])|fixed_kind)' >/dev/null
# Изменённое правило игнорирует дочерние решения. Потоковый отказ здесь неверен.
jq '."шаги"[0]."аргументы"."граф"."результат"[3][2]=["истина"]' "$fix.fuma" > "$tmp/changed.fuma"
emit_rules фиксированная-форма "$tmp/changed.fuma" > "$tmp/правила-типов.jq"
jq -ne -L "$tmp" -L fuma 'include "правила-типов"; include "вызовы";
  (fuma_fixed_stream|not) and (["массив",["любое"]]|fixed_kind) and
  ("любое"|fixed_kind|not)' >/dev/null
jq 'walk(if .=="части" then "потомки" else . end)' "$fix.fuma" > "$tmp/renamed.fuma"
emit_rules фиксированная-форма "$tmp/renamed.fuma" | cmp - fuma/правила-типов.jq

# Публикуем только сводку текущей выборки, полный отчёт доступен отдельной командой.
# Обе шкалы идут в stderr из того же отчёта. В stdout сохраняем прежний JSON.
bash fuma/проверить-связанные-графы.sh | jq -ce -L fuma 'include "покрытие-типов";
  (type_progress + "\n" | stderr | empty), {coverage:.coverage}'
