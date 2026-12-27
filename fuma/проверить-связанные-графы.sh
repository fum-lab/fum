#!/bin/bash
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
root=$(cd "$(dirname "$0")/.." && pwd -P)
cd "$root"
if [[ ${1-} == --реестр || ${1-} == --прогресс ]]; then
    [[ $# == 1 ]] || exit 64
    report=$(bash "$root/fuma/проверить-связанные-графы.sh")
    printf '%s\n' "$report" | jq -er -L fuma 'include "покрытие-типов"; type_progress'
    if [[ $1 == --прогресс ]]; then exit 0; fi
    printf '\n'
    doc=Документация/22-система-типов-FUMA.md
    section=$(sed -n '/^### Реестр статической типизации FUMA$/,/^<!-- конец реестра типизации -->$/p' "$doc")
    [[ $section == *'<!-- конец реестра типизации -->' ]] || exit 1
    # Форматируем уже вычисленные показатели. Условия подсчёта остаются в одном месте.
    table=$(printf '%s\n' "$report" | jq -er '
      .coverage | to_entries[] | "| \(.key) | \(.value.count) / \(.value.total) | \(.value.percent) |"' | sed '
      s/localSignatures/Локальные сигнатуры/
      s/closedLocalResults/Определённые типы локальных результатов/
      s/allLocalSignatures/Графы со всеми локальными сигнатурами/
      s/inferredRoots/Выведен тип результата корня/
      s/contractOnlyRoots/Тип подтверждён только явным контрактом/
      s/coveredRoots/Тип выведен или подтверждён контрактом/
      s/conditionalRoots/В том числе с условиями на вход/
      s/dynamicRoots/Динамический результат корня/
      s/checkedGraphs/Безусловно проверенные графы/')
    printf '%s\n\n#### Текущий замер\n\n| Показатель | Число / всего | %% |\n|---|---:|---:|\n%s\n' "$section" "$table"
    exit
fi
attention=fuma/packages/внимание
journal=fuma/packages/обратная-связь
source "$attention/состав.sh.inc"

# Состав проверки журнала из проверить.sh и ПримерЖурнала.swift.
journal_graph() {
    local src=$1
    jq -cs '
      def definition: {"идентификатор","версия","вход":"объект","выход":"массив",
                       "граф":."шаги"[0]."аргументы"."граф"};
      .[0] as $base | .[1] as $rule | .[2] as $selector | .[3] as $builder |
      .[4] as $progress | $rule."определения" as $tests |
      ($tests + (.[5:]|map(definition))) as $choice |
      $base | ."определения"=(
        if $base==$selector then $choice
        elif $base==$builder then $choice+([$selector,$rule]|map(definition))
        elif ."идентификатор"=="следующая-правка-журнала" then
          $choice+([$selector,$rule,$builder,$progress]|map(definition))
        elif $base==$progress or ."идентификатор"=="испытать-пример-журнала" then $tests
        else error("Неизвестная сборка журнала") end)' "$src" "$journal"/{развить-журнал.json,выбрать-исправление-журнала.fuma,построить-правку-журнала.fuma,проверить-улучшение-журнала.fuma,предложить-исправления-журнала.fuma,исправить-адрес-журнала.fuma,исправить-хвост-журнала.fuma,снять-запрет-адреса.fuma}
}

linked_inputs() (
local plans
plans=$(mktemp -d "${TMPDIR:-/tmp}/fuma-linked.XXXXXXXX") || return 1
trap 'rm -f -- "$plans/plan.json"; rmdir "$plans"' EXIT
git -C "$root" ls-files -z -- 'fuma/packages/*.fuma' |
xargs -0 jq -r 'select((."шаги"|length)==1 and ."шаги"[0]."аргументы"."граф"."схема"=="fuma.граф-JSON.2")
  | select(any(..|arrays;.[0]=="вызвать")) | input_filename' |
while IFS= read -r src; do
    name=${src##*/}
    plan=/dev/null
    if [[ ${1-} == --контракты && -f ${src%.fuma}.json && ! -L ${src%.fuma}.json ]] &&
       git -C "$root" ls-files --error-unmatch -- "${src%.fuma}.json" >/dev/null 2>&1; then
        plan=${src%.fuma}.json
        case "$src" in
          fuma/packages/обсуждения/*)
            # Для сравнения нужен тот же состав плана, что и при создании графа.
            d=${src%/*}
            if jq -e 'any(."определения"[]?; ."идентификатор"=="ключ-обсуждения")' "$src" >/dev/null; then
                linked_plan=$(jq -cs '{"ключ":.[0],"план":.[1]}' "$d/ключ-обсуждения.json" "$plan" |
                    "${FUMA_MESH_PROBE:-$root/Прототипы/память-структурирующих-операторов/.build/debug/FUMStructuringOperatorMemoryProbe}" исполнить --определение "$d/подключить-ключ.fuma" --вход текст |
                    jq -er '."результат"."значение"|fromjson|select(type=="object")') || return 1
                plan="$plans/plan.json"
                printf '%s\n' "$linked_plan" > "$plan" || return 1
            fi ;;
        esac
    fi
    case "$src" in
      "$attention"/*) attention_graph "$attention" "${name%.fuma}" ;;
      "$journal"/*)
        if jq -e '(."определения" | length)>0' "$src" >/dev/null; then
            # Автономный пакет уже содержит зависимости. Проверяем его вместе с планом.
            local_plan=${src%.fuma}.json
            [[ -f $local_plan && ! -L $local_plan ]] || return 1
            git -C "$root" ls-files --error-unmatch -- "$local_plan" >/dev/null || return 1
            printf '%s\n' "${name%.fuma}" |
              bash Приложения/FUMA/Симуляторы/ARM64/проверить-поток-vz.sh --создание "$root/$local_plan" |
              cmp - "$src" >&2 || return 1
            cat "$src"
        else
            journal_graph "$src"
        fi ;;
      *) cat "$src" ;;
    esac | jq -ces --arg src "$src" --slurpfile original "$src" --slurpfile plan "$plan" '
       if length!=1 or ($original|length)!=1 or
          (.[0]|del(."определения"))!=($original[0]|del(."определения"))
       then error("Изменён корень сборки "+$src) else
         {source:$src,graph:.[0]} +
         (if any($plan[]; type=="object" and has("contract")) then
            if ($plan|length)!=1 then error("Неоднозначный план "+$src)
            else {legacyPlan:$plan[0]} end
          else {} end) end' || return 1
done || return 1
.build/debug/fum-konstruktor связанные-планы "$@"
)

audit_inputs() {
    jq -L "$1" -nce '
       include "вызовы";
       inputs |
       .source as $src | .declaredContract as $contract | .graph | linked_audit as $audit |
       (if $contract==null then {} else {declaredContract:$contract} end) +
         {equalFields:(."шаги"[0]."аргументы"."граф"|equal_fields),source:$src,root:[."идентификатор",."версия"]} + $audit + {translation:translation_check} +
         (if $audit.stage=="связывание" then {} else {resultEqualities:result_equalities} end)'
}

# Один и тот же поток для сравнения версий вывода типов.
if [[ $# -gt 0 && $1 == --входы ]]; then
    [[ $# == 1 ]] || exit 64
    linked_inputs
    exit
fi

# Сравниваем анализаторы на текущих входах, включая ещё не выпущенные правила.
if [[ $# -gt 0 ]]; then
    [[ $1 == --сравнить && $# == 2 ]] || exit 64
    base=$(git -C "$root" rev-parse --verify --end-of-options "$2^{commit}")
    tmp=$(mktemp -d "$root/.build/type-compare.XXXXXXXX")
    trap 'rm -rf -- "$tmp"' EXIT
    mkdir "$tmp/base" "$tmp/current"
    for file in вызовы.jq запись.jq типы-интерфейса.json правила-типов.jq; do
        git -C "$root" show "$base:fuma/$file" > "$tmp/base/$file"
        if [[ $file != правила-типов.jq ]]; then cp "fuma/$file" "$tmp/current/"; fi
    done
    .build/debug/fum-konstruktor выпустить-типизацию > "$tmp/current/правила-типов.jq"
    linked_inputs > "$tmp/input"
    jq -es 'length>0 and (map(.source)|unique|length)==length' "$tmp/input" >/dev/null
    count=$(wc -l < "$tmp/input")
    for version in base current; do
        audit_inputs "$tmp/$version" < "$tmp/input" > "$tmp/$version.out"
        [[ $(wc -l < "$tmp/$version.out") -eq $count ]] || exit 1
    done
    diff -u "$tmp/base.out" "$tmp/current.out"
    printf 'Совпали отчёты для %d графов с %s\n' "$count" "$base"
    exit
fi

# Поиск контракта ещё не входит в анализатор. Проверяем его самостоятельные примеры.
.build/debug/fum-konstruktor проверить-пакет fuma/packages/типизация/найти-контракт-определения.fuma >&2
# Устаревший выпуск не подтверждает перенос правил.
(
    .build/debug/fum-konstruktor выпустить-типизацию | cmp - fuma/правила-типов.jq >&2
) || { echo "Выпуск типизации расходится с исходниками FUMA" >&2; exit 1; }
# Длина определяет число позиций. Равенство допускает разные значения JSON.
jq -e -L fuma 'include "вызовы";
  def accepts($v): input_requirements as $rules |
    try (check_input($rules;($v|data_kind(true)))|true) catch false;
  (accepts([4,0,1,1]) and accepts([4,[0],[1],[1]]) and accepts([4,0,[1],0])
   and accepts([]) and (accepts([[],0,1,1])|not) and (inferred_signature.result|closed_kind))
  and (."шаги"[0]."аргументы"."граф"."результат"=["меньше",["переменная","ответ"],0] |
    (accepts([4,0,1,[]])|not))' fuma/packages/внимание/сверить-прогнозы.fuma >/dev/null
attention_graph "$attention" сверить-историю-возврата | jq -e -L fuma 'include "вызовы";
  input_requirements as $rules |
  def accepts: . as $v | try (check_input($rules;($v|data_kind(true)))|true) catch false;
  (inferred_signature.result|closed_kind) and
  ([0,4,[0,4,0],[0,4,1],[0,[0,4,0]]] |
    accepts and (.[1]=[]|accepts|not) and (.[4]=0|accepts|not))' >/dev/null
# Доказательство конкретного вызова не является общей сигнатурой определения.
jq -ne -L fuma 'include "вызовы";
  def graph($body): {"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],"результат":$body};
  def call($n;$src): ["вызвать",$n,"пример",1,$src];
  def doc($body): {"определения":[{"идентификатор":"пример","версия":1,"вход":"массив","выход":"целое",
    "граф":graph(["свернуть-массивы-дерева",["переменная","вход"],0,"узел","итог",["путь",["переменная","узел"],0]])}],
    "шаги":[{"аргументы":{"граф":graph($body)}}]};
  ["массив",7] as $a | ["массив",7,["массив"]] as $b |
  (doc(call("а";$a))|translation_check|.root=="checked" and .status=="dynamic" and .count==0 and .closed==0) and
  (doc(call("б";$b))|translation_check.root=="dynamic") and
  (doc(["массив",call("а";$a),call("б";$b)])|translation_check.root=="dynamic") and
  (doc(call("а";$a))|."определения"[0]."выход"="строка"|translation_check.root=="dynamic")' >/dev/null
# Все формы посещения должны сохранять тип, включая массивы внутри полей и поздние варианты.
jq -ne -L fuma 'include "вызовы";
  def read($source):
    ["свернуть-массивы-дерева",["переменная","вход"],0,"узел","итог",["путь",["переменная","узел"],0]]
    | infer_kind({"вход":$source};true);
  def denied($source): try (read($source)|false) catch true;
  ["массив",["целое"]] as $one | ["массив",[]] as $empty |
  (read($one)=="целое") and
  (read(["массив",["целое",$one]])=="целое") and
  (read(["объект",{a:$one}])=="целое") and
  (read(["варианты-массива",[["целое"],["целое",$one]]])=="целое") and
  denied(["массив",["целое",$empty]]) and
  denied(["массив",["целое",["объект",{a:$empty}]]]) and
  denied(["массив",["целое","любое"]]) and
  denied(["варианты-массива",[["целое"],["строка"]]])' >/dev/null
# Без сведений об источнике узел может быть пустым. Тип состояния неизменен.
jq -ne -L fuma 'include "вызовы";
  def tree($body): ["свернуть-массивы-дерева",["переменная","вход"],0,"узел","итог",$body];
  def infer: infer_kind({"вход":"любое"};true);
  (tree(["длина",["переменная","узел"]])|infer=="целое") and
  (tree(["истина"])|try (infer|false) catch .=="Шаг свёртки меняет тип накопителя") and
  (tree(["путь",["переменная","узел"],0])|try (infer|false) catch true) and
  (tree(0)|.[4]="узел"|try (infer|false) catch true)' >/dev/null
# Порядок обхода виден по цифрам длин, включая два повторных вхождения.
tree_rule=$(.build/debug/fum-konstruktor развернуть-исходник fuma/packages/типизация/требование-позиции.fuma | jq -c '.contract={"вход":"любое"} | {contract},
  (del(.contract)|."шаги"[0]."аргументы"."граф" |= (."переменные"=[] |
   ."результат"=["свернуть-массивы-дерева",["переменная","вход"],0,"узел","итог",
    ["вычесть",["умножить",["переменная","итог"],10],["вычесть",0,["длина",["переменная","узел"]]]]]))' |
  jq -rs -L fuma --argjson registry '[[{"graph":"требование-позиции","name":"fuma_fixed"}]]' -f fuma/выпустить-правила-типов.jq)
jq -ne -L fuma "$tree_rule"'
  fuma_fixed({z:[1,2],a:[[],[3],[3]]})==30112 and fuma_fixed(0)==0 and fuma_fixed([[],[]])==200' >/dev/null
# Префикс и диапазон читают номера тем же способом, что и контракт.
jq -ne -L fuma 'include "вызовы";
  def bad: {minimum:2,positions:{(.):"целое"}};
  all(("01","1e0","-1","1.0","", "x","9007199254740992");
    bad as $a |
    (try (common_prefix($a;$a)|false) catch .=="Некорректный номер позиции") and
    (try ($a|index_type({lower:1,upper:1})|false) catch .=="Некорректный номер позиции"))' >/dev/null
# Доказательство длины требует целочисленных границ с обеих сторон.
jq -ne -L fuma 'include "вызовы";
  def shape($n): {minimum:$n,positions:{}};
  def rule($n): [{path:[],kind:"массив",minimum:$n}];
  def fits($a;$b): try (check_input(rule($b);shape($a))|true) catch false;
  def keeps($a;$b): try (preserves_rules(rule($a);rule($b))|true) catch false;
  all((null,"1",{},[],true,-1,1.5,9007199254740992); . as $n |
    (fits($n;1)|not) and (fits(1;$n)|not) and
    (shape($n)|within_shape(shape($n))|not) and
    (shape($n)|within_shape(shape(1))|not) and
    (keeps($n;$n)|not) and (keeps($n;0)|not) and (keeps(1;$n)|not)) and
  all((0,1,2,9007199254740991) as $a | (0,1,2,9007199254740991) as $b | [$a,$b];
    . as [$a,$b] | (fits($a;$b)==($a>=$b)) and
    (keeps($a;$b)==($a>=$b)) and
    ((shape($a)|within_shape(shape($b)))==($a>=$b)))' >/dev/null
# Проверяем длину и индексы строки до чтения первого элемента.
jq -ne -L fuma 'include "вызовы";
  def accepts($rule;$arg): try (check_input([$rule];$arg)|true) catch false;
  def array($n): {path:[],kind:"массив",minimum:$n};
  def row($n;$p): {minimum:$n,positions:$p};
  def rejects: . as $r | (row_requirement|not) and
    (accepts(array(0)+{element:$r};["массив",[]])|not);
  all((null,-1,1.5,"1",9007199254740992); . as $n |
    (accepts(array($n);["массив",["целое","целое"]])|not) and (row($n;{})|rejects)) and
  all((null,[],{"0":"ошибка"}); row(1;.)|rejects) and
  all(("","-1","1","01","0.0","0e0","x","9007199254740992"); row(1;{(.):"целое"})|rejects) and
  (row(0;{})|row_requirement) and (row(0;{"0":"целое"})|rejects) and
  (row(2;{"1":"строка"}) as $r | ($r|row_requirement) and
    accepts(array(0)+{element:$r};["массив",[]]) and
    accepts(array(0)+{element:$r};["массив",[["массив",["целое","строка"]]]]))' >/dev/null
# Даже пустая выборка требует известного типа элемента.
jq -ne -L fuma 'include "вызовы";
  def fits($rule;$arg): try (check_input([$rule];$arg)|true) catch false;
  def inputs($k):
    fits({path:[],kind:$k};$k),
    fits({path:[0],kind:$k};["массив",[$k]]),
    fits({path:["x"],kind:$k};["объект",{x:$k}]),
    ((["массив",[]],["массив",[$k]],{minimum:0,positions:{},element:$k}) as $a |
      fits({path:[],kind:"массив",minimum:0,element:$k};$a));
  all(("целоее","","любое","JSON") as $k | inputs($k); not) and
  ({minimum:0,positions:{},element:"любое"}|checked_element=="любое") and
  all(("целое","строка","пусто","логическое") as $k | inputs($k); .) and
  fits({path:[],kind:"с-длиной"};"строка") and
  fits({path:[],kind:"массив",minimum:0};["массив",[]])' >/dev/null
# Совпадение неизвестных имён не доказывает тип результата.
jq -ne -L fuma 'include "вызовы";
  def union: {"одинИз":["строка","целое"]};
  all(("целоее","","любое","с-длиной","JSON","массив","объект");
    . as $bad | (union|accepts_result($bad)|not) and
    all(($bad,["массив",[$bad]],["объект",{x:$bad}],["варианты-массива",[[],[$bad]]]);
      (closed_kind|not) and (accepts_result(.)|not) and
      ({requirements:[],result:.}|root_status=="dynamic"))) and
  all(("целое","строка","пусто","логическое",union); closed_kind and accepts_result(.)) and
  (union|accepts_result("целое") and (accepts_result("логическое")|not))' >/dev/null
# Даже одинаковые описания результата требуют корректной вложенной формы.
jq -ne -L fuma 'include "вызовы";
  def rejected: . as $t | (accepts_result($t)|not) and (closed_kind|not) and
    (try (check_input([{path:[],kind:"массив",minimum:0}];$t)|false) catch true);
  all((["варианты-массива",[]],["массив",{}],["массив",[],0],["объект",[]]);
    rejected and (has_length_kind|not) and
    (["массив",[.]]|rejected) and (["объект",{x:.}]|rejected) and
    (["варианты-массива",[[.],[]]]|rejected) and
    (. as $bad | all(("путь","путь-или-null");
      [.,["переменная","а"],0] |
      try (infer_kind({"а":["массив",[$bad]]};true)|false) catch .=="Некорректная форма источника пути")) and
    (try (index_type({lower:0,upper:0})|false) catch true)) and
  (["массив",[["объект",{x:["варианты-массива",[[]]]}]]]|accepts_result(.) and closed_kind)' >/dev/null
# Отсутствие вариантов не доказывает произвольный контракт.
jq -ne -L fuma 'include "вызовы";
  def accepts($k): try (check_input([{path:[],kind:$k,minimum:0}];.)|true) catch false;
  all((["варианты-массива",[]],["варианты-массива",{}],["варианты-массива",[{}]],["варианты-массива",[[]],1]);
    (closed_kind|not) and (fits_interface("массив")|not) and (accepts("целое")|not) and (accepts("массив")|not)) and
  all((["массив",[]],["варианты-массива",[[]]]);
    closed_kind and fits_interface("массив") and accepts("массив") and (accepts("целое")|not))' >/dev/null
# Имена типов представления jq преобразуются перед проверкой правила FUMA.
jq -ne -L fuma 'include "вызовы";
  all(("целое","строка","пусто","логическое") as $k | $k;
    . as $k | fits_interface($k) and ([$k]|matches_shape([$k]))) and
  ({element:"целое"}|fits_interface("массив") and ([.]|matches_shape(["массив"])|not)) and
  (["варианты-массива",[[]]]|fits_interface("массив") and ([.]|matches_shape(["массив"]))) and
  ({fields:[]}|fits_interface("объект") and (fits_interface("массив")|not))' >/dev/null
# Совпадение всех проверок длины с истиной уточняет только положительную ветвь.
jq -ne -L fuma 'include "вызовы";
  def env: {"а":{minimum:0,positions:{}},"б":{minimum:0,positions:{}}};
  def eq($v;$n): ["равно",["длина",["переменная",$v]],$n];
  def group: ["равно",["массив",eq("а";2),eq("б";3)],["массив",["истина"],["истина"]]];
  def read: ["равно",["путь",["переменная","а"],1],["путь",["переменная","б"],2]];
  def run($c;$yes): {"переменные":[{"имя":"формат","значение":$c}],
    "результат":(["если",["переменная","формат"]]+(if $yes then [read,["ложь"]] else [["ложь"],read] end))} |
    body_kind(env; .env as $s|.expr|infer_kind($s;true));
  def fails($c;$yes): try (run($c;$yes)|false) catch true;
  (run(group;true)=="логическое") and fails(group;false) and
  fails((group|.[2][2]=["ложь"]);true) and fails((group|.[2]|=.[0:2]);true) and
  fails((group|.[1][2]=eq("а";3));true)' >/dev/null
# Отказ составного условия не доказывает обратного сравнения длины.
jq -ne -L fuma 'include "вызовы";
  def env: {"а":{minimum:0,positions:{}},"флаг":"логическое"};
  def eq: ["равно",["длина",["переменная","а"]],2];
  def check($fallback): ["если",eq,["переменная","флаг"],$fallback];
  def read: ["равно",["путь",["переменная","а"],1],0];
  def run($c;$yes): {"переменные":[{"имя":"допуск","значение":$c}],
    "результат":(if $yes then ["если",["переменная","допуск"],read,["ложь"]]
      else ["если",["переменная","допуск"],["ложь"],read] end)} |
    body_kind(env; .env as $s|.expr|infer_kind($s;true));
  def fails($c;$yes): try (run($c;$yes)|false) catch true;
  (try ({"переменные":[{"имя":"допуск","значение":eq},{"имя":"а","значение":["массив"]}],
    "результат":["если",["переменная","допуск"],read,["ложь"]]} |
    body_kind(env; .env as $s|.expr|infer_kind($s;true)) | false) catch true) and
  (run((eq|[.[0],.[2],.[1]]);true)=="логическое") and
  (run((check(["ложь"])|.[1]|=([.[0],.[2],.[1]]));true)=="логическое") and
  fails(["меньше",2,["длина",["переменная","а"]]];true) and
  (run(eq;true)=="логическое") and
  (run(check(["ложь"]);true)=="логическое") and
  (run(check(["истина"]);false)=="логическое") and
  fails(check(["истина"]);true) and fails(check(["ложь"]);false) and
  fails(check(["переменная","флаг"]);true) and
  (check(["ложь"])|branch_environment(env;true)."а".minimum==2) and
  (check(["ложь"])|branch_environment(env;false)==env)' >/dev/null
# Положение числового кода не меняет уточнение диапазона и метки.
jq -ne -L fuma 'include "вызовы";
  def code: ["переменная","c"];
  def env: {c:{lower:-1,upper:9,nonnegative:3,selected:{x:"целое"}}};
  def tag: {c:{tagOf:"a",tag:0,other:"целое",bounds:{index:"i",size:"n",array:"a"}}};
  all((["равно",code,-1],["равно",-1,code]);
    (branch_environment(env;false) | .c.lower==3 and .x=="целое") and
    (branch_environment(env;true)==env)) and
  all((["равно",code,0],["равно",0,code]);
    (branch_environment(tag;false) | .c.checked==true and .a=="целое") and
    (branch_environment(tag;true)==tag)) and
  (["меньше",-1,code]|branch_environment(env;false)==env)' >/dev/null
# При доказанном i ≤ n исключение равенства даёт i < n в обоих порядках.
jq -ne -L fuma 'include "вызовы";
  def ref($n): ["переменная",$n];
  def strict($a;$b;$yes):
    ["равно",$a,$b]|branch_environment({c:{checked:true,bounds:{index:"i",size:"n",array:"a"}}};$yes)|.c.strictIndex==true;
  ref("i") as $i | ref("n") as $n | ["длина",ref("a")] as $len |
  all(($n,$len); . as $b |
    strict($i;$b;false) and strict($b;$i;false) and
    (strict($b;$i;true)|not) and (strict($b;ref("j");false)|not))' >/dev/null
# Постоянный индекс и доказанный одноточечный диапазон дают один тип.
jq -ne -L fuma 'include "вызовы";
  def read($a;$i): ["путь",["переменная","a"],$i]|infer_kind({a:["варианты-массива",$a],i:{lower:0,upper:0}};true);
  ["массив",[]] as $empty | ["массив",["целое"]] as $one |
  all((0,["переменная","i"]); . as $i |
    (read([["целое"],["строка"]];$i)=={"одинИз":["строка","целое"]}) and
    (read([[$empty],[$one]];$i)==["варианты-массива",[[],["целое"]]]) and
    (read([[{originPaths:[[1]]}],[{originPaths:[[0]]}]];$i)=={originPaths:[[0],[1]]}) and
    (try (read([[$one],["целое"]];$i)|false) catch .=="Разные типы в диапазоне индекса"))' >/dev/null
# Доступность постоянного и вычисленного индекса не зависит от порядка форм.
jq -ne -L fuma 'include "вызовы";
  def read($rows;$op;$i):
    [$op,["переменная","a"],$i] | infer_kind({a:["варианты-массива",$rows],i:{lower:0,upper:1}};true);
  def refused($rows;$i):
    try (read($rows;"путь";$i)|false) catch .=="Индекс доступен не во всех ветвях";
  ["переменная","i"] as $i |
  all(([["целое"],[]],[[],["целое"]]); . as $rows |
    refused($rows;0) and refused($rows;$i) and
    (read($rows;"путь-или-null";0)=={"одинИз":["пусто","целое"]})) and
  (read([["целое","целое"],["целое","целое","строка"]];"путь";$i)=="целое")' >/dev/null
# Имя поля не доказывает происхождение значения.
jq -ne -L fuma 'include "вызовы";
  def doc($result): {"определения":[],"шаги":[{"аргументы":{"граф":{"переменные":[{"имя":"а","значение":["путь",["переменная","вход"],0]}],"результат":$result}}}]};
  all(({"originPaths":1},{"minimum":1,"fromInput":2});
    doc(.) | try (dependent_signature|false) catch .=="Не установлено происхождение формы результата") and
  (doc({"originPaths":["переменная","а"]})|dependent_signature.result[1].originPaths.originPaths==[[0]])' >/dev/null
# Проверенная длина даёт границу и без сведений о типе столбцов.
jq -ne -L fuma 'include "вызовы";
  def env: {"а":{minimum:0,positions:{}}};
  def test($n): ["равно",["длина",["переменная","а"]],$n];
  def read($n;$i): ["если",test($n),["равно",["путь",["переменная","а"],$i],0],["ложь"]];
  (read(2;1)|infer_kind(env;true)=="логическое") and
  (try (read(2;2)|infer_kind(env;true)|false) catch true) and
  (test(2)|branch_environment(env;false)==env) and
  (test(2)|branch_environment((env|."а".minimum=4);true)."а".minimum==4) and
  (test(9007199254740992)|branch_environment(env;true)==env)' >/dev/null

# Именованные операнды сохраняют связь только в своей области видимости.
jq -ne -L fuma 'include "вызовы";
  def ref($n): ["переменная",$n];
  def bind($n;$e): {"имя":$n,"значение":$e};
  def pick($n;$a;$b): ["если",["равно",ref($n),1],$a,$b];
  def graph($n;$v): {"шаги":[{"аргументы":{"граф":{
    "переменные":[bind("а";pick("вход";12;3)),bind("б";pick($n;$v;1)),
      bind("индекс";["вычесть",ref("а"),ref("б")])],
    "результат":["путь",["массив",0,1,2,3,4,5,6,7,8],ref("индекс")]}}}]};
  def check: graph_kind({"вход":"целое"};{});
  (graph("вход";4)|check=="целое") and
  (graph("вход";4)|."шаги"[0]."аргументы"."граф"."переменные" |=
    (.[0:2]+[bind("копия";ref("а")),(.[2]|."значение"[1]=ref("копия"))])|check=="целое") and
  (graph("другой";4)|."шаги"[0]."аргументы"."граф"."переменные" |=
    ([bind("другой";0)]+.)|try (check|false) catch .=="Не доказан диапазон индекса") and
  (graph("вход";1)|try (check|false) catch .=="Диапазон индекса выходит за таблицу")' >/dev/null
# Две разности при общем условии. Смешивать значения разных ветвей нельзя.
jq -ne -L fuma 'include "вызовы";
  def choice($n;$a;$b): ["если",["равно",["переменная",$n],1],$a,$b];
  def diff($n;$v): ["вычесть",choice("х";12;3),choice($n;$v;1)];
  def read: ["путь",["массив",0,1,2,3,4,5,6,7,8],.]|infer_kind({"х":"целое","у":"целое"};true);
  def refused: try (read|false) catch (IN("Не доказан диапазон индекса","Диапазон индекса выходит за таблицу"));
  (diff("х";4)|read=="целое") and
  (diff("х";4)|integer_range({})=={lower:2,upper:8}) and
  (diff("у";4)|refused) and (diff("х";1)|refused) and (diff("х";13)|refused) and
  (diff("х";["переменная","у"])|integer_range({})==null)' >/dev/null
# Любой заведомо неотрицательный операнд И ограничивает результат сверху.
jq -ne -L fuma 'include "вызовы";
  def x: ["переменная","х"];
  def mask($a;$b): ["побитовое-и",$a,$b];
  def env: {"х":"целое","м":{lower:1,upper:3}};
  def read($e): ["путь",["массив",0,1,2,3],$e]|infer_kind(env;true);
  def rejected($e): try (read($e)|false) catch true;
  (read(mask(x;3))=="целое") and (read(mask(3;x))=="целое") and
  (read(mask(x;["переменная","м"]))=="целое") and
  (mask(3;1)|integer_range(env)=={lower:0,upper:1}) and
  (mask(-1;0)|integer_range(env)=={lower:0,upper:0}) and
  rejected(mask(x;-1)) and rejected(mask(x;4)) and rejected(mask(x;x)) and
  rejected(["побитовое-или",x,3]) and rejected(mask("строка";1))' >/dev/null
# Отступ от проверенной длины относится только к исходному массиву.
jq -e -L fuma 'include "вызовы";
  def prefix: ."определения" [1]."граф" |
    ."переменные" |= .[:8] | ."результат"=["переменная","разделитель"] |
    {"шаги":[{"аргументы":{"граф":.}}]};
  def offset: ."шаги"[0]."аргументы"."граф"."переменные"[7]."значение"[1][2][2];
  prefix |
  (shape_signature({}).result=="целое") and
  ((offset=2)|shape_signature({}).result=="целое") and
  all((offset=0,offset=3,
       ."шаги"[0]."аргументы"."граф"."переменные"[6]."значение"[1][1][1]="коды",
       ."шаги"[0]."аргументы"."граф"."переменные"[6]."значение"[2]=0);
    try (shape_signature({})|false) catch (.=="Диапазон индекса выходит за таблицу" or .=="Не доказан диапазон индекса"))' fuma/packages/браузер/границы.fuma >/dev/null
# Нулевая длина исключена только в обратной ветви для проверенного массива.
jq -ne -L fuma 'include "вызовы";
  {"части":{minimum:0,positions:{},element:"строка"},"другие":{minimum:0,positions:{},element:"строка"}} as $env |
  ["если",["равно",["длина",["переменная","части"]],0],"",["путь",["переменная","части"],0]] as $read |
  ($read|infer_kind($env;true)=="строка") and
  all(($read|(.[3][2]=1,.[1][2]=1,.[1][1][1][1]="другие",.[2]=.[3]));
      try (infer_kind($env;true)|false) catch .=="Индекс вне гарантированной части входа")' >/dev/null
# Разбиение допускает пустой результат и требует двух кодов ASCII.
jq -ne -L fuma 'include "вызовы";
  def split_text: ["разбить-перед-и-после","",0,127];
  (split_text|infer_kind({};true)=={minimum:0,positions:{},element:"строка"}) and
  all((split_text| (.[1]=1,.[2]="а",.[3]="б"));
      try (infer_kind({};true)|false) catch .=="Неверный тип аргумента") and
  all((split_text| (.[2]=-1,.[3]=128));
      try (infer_kind({};true)|false) catch .=="Нужны два кода ASCII") and
  all((split_text| (.[:3],.+[1]));
      try (infer_kind({};true)|false) catch .=="Неверное число аргументов") and
  (try (["путь",split_text,0]|infer_kind({};true)|false)
   catch .=="Индекс вне гарантированной части входа")' >/dev/null
# Однородные строковые аргументы и их допустимое число.
jq -ne -L fuma 'include "вызовы";
  def concat($n): ["соединить", (range($n)|"ё")];
  all((1,2,64); concat(.)|infer_kind({};true)=="строка") and
  all((0,65); try (concat(.)|infer_kind({};true)|false) catch .=="Неверное число аргументов") and
  all((1,32,64); . as $i | try (concat(64)|.[$i]=1|infer_kind({};true)|false) catch .=="Неверный тип аргумента") and
  ({"шаги":[{"аргументы":{"граф":{"переменные":[],"результат":["соединить","а","б",["переменная","вход"]]}}}]} |
   shape_signature({})=={requirements:[{path:[],kind:"строка"}],result:"строка"})' >/dev/null
# Разделитель и все части должны быть строками.
jq -ne -L fuma 'include "вызовы";
  def join_text($parts): ["соединить-строки",",",$parts];
  all((["массив"],["массив","а","б"]); join_text(.)|infer_kind({};true)=="строка") and
  all((join_text(["массив","а",1]),join_text("а"),["соединить-строки",1,["массив"]],["соединить-строки",","]);
    try (infer_kind({};true)|false) catch (.=="Неверный тип аргумента" or .=="Неверное число аргументов")) and
  ({"шаги":[{"аргументы":{"граф":{"переменные":[],"результат":join_text(["переменная","вход"])}}}]} |
    shape_signature({})=={requirements:[{path:[],kind:"массив",minimum:0,element:"строка"}],result:"строка"})' >/dev/null
jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |= (
    ."переменные" |= .[:18] | ."результат"=["переменная","текст"]) |
  shape_signature({}).result=={minimum:1,positions:{},element:"строка"}' fuma/packages/браузер/границы.fuma >/dev/null
# Преобразование в строку принимает ровно одно целое.
jq -ne -L fuma 'include "вызовы";
  (["в-строку",-1]|infer_kind({};true)=="строка") and
  all((["в-строку","1"],["в-строку",["истина"]],["в-строку",["массив"]]);
    try (infer_kind({};true)|false) catch .=="Неверный тип аргумента") and
  all((["в-строку"],["в-строку",1,2]);
    try (infer_kind({};true)|false) catch .=="Неверное число аргументов") and
  ({"шаги":[{"аргументы":{"граф":{"переменные":[],"результат":["в-строку",["переменная","вход"]]}}}]} |
    shape_signature({})=={requirements:[{path:[],kind:"целое"}],result:"строка"})' >/dev/null
jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |= (
    ."переменные" |= .[:17] | ."результат"=["переменная","образец"]) |
  shape_signature({}).result=={minimum:0,positions:{},element:"целое"}' fuma/packages/браузер/границы.fuma >/dev/null
# Необязательный вычисляемый индекс сохраняет пусто при возможном промахе.
jq -ne -L fuma 'include "вызовы";
  def read_at($a;$i): ["путь-или-null",["переменная","a"],["переменная","i"]]|infer_kind({a:$a,i:$i};true);
  {minimum:1,element:"целое",positions:{}} as $a |
  (read_at($a;"целое")=={"одинИз":["пусто","целое"]}) and
  (read_at($a;{lower:-2,upper:-1})=="пусто") and
  (read_at($a;{lower:0,upper:0})=="целое") and
  (read_at($a;{lower:0,upper:1})=={"одинИз":["пусто","целое"]}) and
  (read_at(["массив",["строка","целое"]];"целое")=={"одинИз":["пусто","строка","целое"]}) and
  (read_at(["массив",[]];"целое")=="пусто") and
  (try (read_at($a;"строка")|false) catch true) and
  (try (["путь",["переменная","a"],["переменная","i"]]|infer_kind({a:$a,i:"целое"};true)|false) catch .=="Не доказан диапазон индекса")' >/dev/null
# Известный тип каждого элемента допускает переменную длину, но не чтение без границ.
jq -e -L fuma 'include "вызовы";
  {minimum:0,positions:{},element:"строка"} as $strings |
  (inferred_signature.result==["массив",["строка",$strings]]) and
  (translation_check | .root=="conditional" and .status=="dynamic") and
  (inferred_signature.result | (fixed_kind|not) and
    accepts_result(["массив",["строка",["массив",[]]]]) and
    accepts_result(["массив",["строка",["массив",["строка","строка"]]]]) and
    (accepts_result(["массив",["строка",["массив",["строка","целое"]]]])|not)) and
  (($strings+{minimum:1})|closed_kind and
    accepts_result(["массив",["строка"]]) and (accepts_result(["массив",[]])|not)) and
  all(($strings| (del(.element),.element="любое",.minimum= -1,.minimum=0.5,
    .positions={"0":"целое"},.fromInput=[0])); closed_kind|not) and
  (try (["путь",["переменная","a"],0]|infer_kind({a:$strings};true)|false)
   catch .=="Индекс вне гарантированной части входа")' fuma/packages/браузер/границы.fuma >/dev/null
# Извлечение тела требует проверенного номера и строкового окончания.
jq -e -L fuma 'include "вызовы";
  shape_signature as $s |
  ($s.result==["массив",["строка",{minimum:0,positions:{},element:"строка"}]]) and
  any($s.requirements[]; .path==[0] and .element.positions["1"]=="строка") and
  all((."шаги"[0]."аргументы"."граф"."переменные"[23]."значение"[3] |=
      (.[1],.[2]= -1,.[3]=["переменная","началоТела"]));
      try (shape_signature|false) catch .=="Не доказан диапазон индекса")' fuma/packages/браузер/границы.fuma >/dev/null
# Для полного определения необходимы обе дополнительные позиции.
jq -e -L fuma 'include "вызовы";
  def length_result: local_signatures(true)["[\"длина-поля\",1]"].result;
  (."определения"[0]."граф"."переменные" |= (
    .[8]."значение"[1][1][1]="занято" |
    .[10]."значение"=["отобразить",["переменная","номера"],"номер",0] |
    .[13]."значение"=["отобразить",["переменная","номера"],"номер",
      ["путь",["переменная","занятоСДополнением"],["переменная","номер"]]]) |
    length_result==["объект",{"длина":"целое"}]) and
  (local_signatures["[\"поле-http\",2]"].result==["объект",{"длина":"целое"}]) and
  (length_result==["объект",{"длина":"целое"}]) and
  (. as $doc | all((9,12); . as $n | $doc |
    ."определения"[0]."граф"."переменные"[$n]."значение"[2]=["массив"] |
    length_result==null))' fuma/packages/браузер/границы.fuma >/dev/null
# Прямые вызовы не включают условие, аргументы и содержимое массива.
jq -ne -L fuma 'include "вызовы";
  def call($name): ["вызвать","место",$name,1,0];
  ["если",call("условие"),["если",["истина"],call("первая"),call("вторая")],
    ["массив",call("внутри")]] as $tree |
  {"шаги":[{"аргументы":{"граф":{"переменные":[],"результат":$tree}}}]} |
  ([direct_calls|.[2]]==["первая","вторая"]) and
  ([$tree|result_nodes(true;true)|select(.[0]=="вызвать")|.[2]]==["условие","первая","вторая","внутри"]) and
  ([$tree|result_nodes(false;true)|select(.[0]=="вызвать")|.[2]]==["первая","вторая","внутри"])' >/dev/null
# Общая гарантия поглощает только допустимые позиции той же длины.
jq -ne -L fuma 'include "вызовы";
  def combine($i): [{minimum:0,whenLength:[2]},{minimum:0,columns:[{size:2,index:$i}]}] | merge_array_rules;
  (combine(1)=={minimum:0,whenLength:[2]}) and (combine(2).columns==[{size:2,index:2}]) and
  ([{minimum:0,whenLength:[2]},{minimum:0,columns:[{size:3,index:1},{size:2,index:0}]}]|
   merge_array_rules.columns==[{size:3,index:1}])' >/dev/null
# Независимый перебор разбиений четырёх состояний задаёт целые строки результата.
(
  source fuma/packages/внимание/примеры-внимания.sh.inc
  plans=()
  reading_plans
  rows=$(printf '%s\n' '[]' "${plans[@]}" | jq -sc 'unique')
  jq -e --argjson rows "$rows" '.cases[0]."вход"==[$rows[]|select(length==3)]' "$attention/пороги-двух-чтений.fuma" >/dev/null
  attention_graph "$attention" продолжить-два-чтения | jq -e -L fuma --argjson rows "$rows" 'include "вызовы";
    def rows: local_signatures(true) | .[("план-двух-чтений" as $id | [$id,1]|tojson)].rows;
    ($rows|length)==17 and (rows==$rows) and
    (."определения"[0]."граф"."результат"[3][3][1]=["переменная","ввод"] | rows==null) and
    (."определения"[0]."граф"."переменные"[1]."значение"[3][1][2]=1000000 | rows==null)' >/dev/null
)
attention_graph "$attention" продолжить-два-чтения | jq -e -L fuma 'include "вызовы";
  def infer: local_signatures(true) as $k | shape_signature($k);
  def denied: try (infer|false) catch (IN("Диапазон индекса выходит за таблицу","Не доказан диапазон индекса"));
  (."шаги"[0]."аргументы"."граф"."результат"[1][2]=1 | denied) and
  (."шаги"[0]."аргументы"."граф"."переменные"[5]."значение"[2][1][2]=1 | denied) and
  (."определения"[0]."граф"."переменные"[1]."значение"[3][1][2]=1000000 | denied) and
  (infer.result==["варианты-массива",[[],["целое","целое","целое"]]]) and
  (."шаги"[0]."аргументы"."граф"."переменные"[-1]."значение" |= .[:-1] | denied) and
  (."шаги"[0]."аргументы"."граф"."переменные"[6]."значение"[3][1]=31 | denied)' >/dev/null
# Прямая проверка требует целую позицию только при совпадении длины.
attention_graph "$attention" продолжить-два-чтения | jq -e -L fuma 'include "вызовы";
  [."определения"[] | select(."идентификатор"=="план-двух-чтений")] | select(length==1) |
  {"шаги":[{"аргументы":{"граф":.[0]."граф"}}]} |
  input_requirements as $rules |
  def accepts($xs): try (check_input($rules;($xs|data_kind(true)))|true) catch false;
  $rules==[{path:[],kind:"массив",minimum:0,columns:[{size:1,index:0}]}] and
  accepts([]) and accepts([5]) and accepts([false,false]) and (accepts([false])|not) and
  (inferred_signature.result==["варианты-массива",[[],["целое"],["целое","целое","целое"]]])' >/dev/null
# Вызов внутри результата требует форму аргумента только при доказанной длине.
attention_graph "$attention" шаг-программы | jq -e -L fuma 'include "вызовы";
  def required: input_requirements | [.[].nested[]? | select(.outer==3 and .index==1) |
    .rule.nested[]? | select(.outer==2 and .index==1) | .rule];
  def inverted:
    ."шаги"[0]."аргументы"."граф" |= (
      (."переменные"[] | select(."имя"=="допуск") | ."значение"[3])=["истина"] |
      ."результат" |= [.[0],.[1],.[3],.[2]]);
  def read($i): ["меньше",0,["путь",["переменная","шаг"],$i]];
  def column($i): input_requirements | any(.[].nested[]?; .outer==3 and .index==1 and
      any(.rule.columns[]?; .size==2 and .index==$i));
  def result($yes;$no): ."шаги"[0]."аргументы"."граф"."результат"=["если",["переменная","допуск"],$yes,$no];
  (result(read(1);["ложь"]) | column(1) and (inverted|column(1))) and
  (result(["ложь"];read(1)) | column(1)|not) and
  (result(read(2);["ложь"]) | column(2)|not) and
  (result(read(-1);["ложь"]) | column(-1)|not) and
  (result(["массив",read(1)];["массив"]) | column(1)) and
  (required as $expected | inverted | required==$expected) and
  (inverted | ."шаги"[0]."аргументы"."граф"."результат" |= [.[0],.[1],.[3],.[2]] | required==[]) and
  (shape_signature.result.minimum==0) and
  (input_requirements | environment_for(.)["вход"] | nested_array(3;1) |
    (nested_array(2;1) | .minimum==3 and .positions["1"].shapes==[["массив","массив"]]) and
    (nested_array(3;1).minimum==0) and (nested_array(2;0).minimum==0)) and
  (required | any(.[]; .path==[] and .minimum==3) and any(.[]; .path==[1] and .shapes==[["массив","массив"]])) and
  (."шаги"[0]."аргументы"."граф"."результат"[1]=["переменная","новый"] | required==[])' >/dev/null
# Собранный аргумент передаёт форму и вложенные требования только своей длины.
jq -ne -L fuma 'include "вызовы";
  def rules($n):
    {"шаги":[{"аргументы":{"граф":{"переменные":[],
      "результат":["вызвать","пример","проверить",1,
        ["массив",["путь",["переменная","вход"],1],["путь",["переменная","вход"],0]]]}}}]} |
    graph_requirements(true;{(["проверить",1]|tojson):{arg:"массив",rules:[
      {path:[],kind:"массив",minimum:0,shapes:[["целое","массив"],["массив"]],
       nested:[{outer:$n,index:1,rule:{path:[],kind:"массив",minimum:3}}]}]}});
  (rules(2) | any(.[];.path==[1] and .kind=="целое") and
    any(.[];.path==[0] and .kind=="массив" and .minimum==3)) and
  (rules(3) | any(.[];.path==[0] and .kind=="массив" and .minimum==0) and
    all(.[];.path!=[1] or .kind!="массив"))' >/dev/null
# Требование к образцу выводится через две границы вызова.
jq -e -L fuma 'include "вызовы";
  ."определения"[0]."граф" |= (."переменные"|=.[:12] | ."результат"={"длина":["длина",["переменная","ожидания"]]}) |
  def sample: local_signatures(true)["[\"длина-поля\",1]"].rules | any(.[]?; .path==[1] and .element=="целое");
  sample and
  ((."шаги"[0]."аргументы"."граф"."переменные"[]|select(."имя"=="образец")."значение")="строка" | sample|not)' fuma/packages/браузер/границы.fuma >/dev/null
# Изолируем чтение при заданном типе образца. Вывод требования проверяется отдельно.
jq -e -L fuma 'include "вызовы";."определения"[0]."граф"|."переменные"|=.[:12]|."результат"=["переменная","ожидания"]|{"шаги":[{"аргументы":{"граф":.}}]}|
  graph_requirements(true;{}) as $rules | environment_for($rules) as $initial |
  (graph_kind(($initial|."вход".positions["1"]={minimum:0,positions:{},element:"целое"});{}) =={minimum:1,positions:{},element:{"одинИз":["пусто","целое"]}})' fuma/packages/браузер/границы.fuma >/dev/null
# Две последовательности префиксов исходят из одного массива.
jq -e -L fuma 'include "вызовы";
  ."определения"[0]."граф" |
  ."переменные" |= .[:11] | ."результат"=["переменная","смещения"] |
  {"шаги":[{"аргументы":{"граф":.}}]} |
  (shape_signature({}).result=={minimum:1,positions:{},element:"целое"}) and
  all((."шаги"[0]."аргументы"."граф"."переменные" |=
      (.[8]."значение"[1][3]=2,.[8]."значение"[1][1][1]="образец",
       .[5]."значение"=["переменная","занято"]));
    try (shape_signature({})|false) catch .=="Не доказан диапазон индекса")' fuma/packages/браузер/границы.fuma >/dev/null
# Две цепочки сохраняют длину соединения и ряда номеров.
jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |= (
    ."переменные" |= .[:15] | ."результат"=["переменная","размерыТела"]) |
  (shape_signature({}).result=={minimum:1,positions:{},element:"целое"}) and
  (. as $doc | all((11,12); . as $i | $doc |
    ."шаги"[0]."аргументы"."граф"."переменные"[$i]."значение"=["отобразить",["переменная","завершённые"],"х",
      (if $i==11 then ["массив",1] else 1 end)] |
    try (shape_signature({})|false) catch .=="Не доказан диапазон индекса"))' fuma/packages/браузер/границы.fuma >/dev/null
# Префиксные суммы единиц дают индексы 0…n только для ряда с добавленной записью.
jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |= (
    ."переменные" |= .[:10] | ."результат"=["переменная","ошибкиОкончаний"]) |
  (shape_signature({}).result=={minimum:1,positions:{},element:"целое"}) and
  (. as $doc | all((0,1,2,3); . as $case | $doc |
    ."шаги"[0]."аргументы"."граф"."переменные" |= (
      if $case==0 then .[3]."значение"[2]=["массив"]
      elif $case==1 then .[2]."значение"[1][3]=2
      elif $case==2 then .[2]."значение"[1][1]=["переменная","вход"]
      else .[9]."значение"[3]=["отобразить",["переменная","пройдено"],"номер",["путь",["переменная","окончания"],["переменная","номер"]]] end) |
    try (shape_signature({})|false) catch .=="Не доказан диапазон индекса"))' fuma/packages/браузер/границы.fuma >/dev/null
# Отображение по извлечённому полю требует массив скаляров в каждой исходной записи.
jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |= (
    ."переменные" |= .[:12] | ."результат"=["переменная","ширины"]) |
  shape_signature({}) as $s |
  $s.result=={minimum:1,positions:{},element:{minimum:0,positions:{},element:"целое"}} and
  any($s.requirements[]; .path==[0] and .element=={minimum:2,positions:{"0":{minimum:0,positions:{},element:"строка"}}}) and
  any($s.requirements[]; .path==[1] and .element=="строка") and
  all(([[],[]],[[[["а","б"],0],[[],null]],["ё"]]); . as $v | check_input($s.requirements;($v|data_kind(true)))==$v) and
  all(([[["а",0]],[]],[[[[1],0]],[]],[[],[1]],[[[[],0],[["а",1],0]],[]]); . as $v |
    try (check_input($s.requirements;($v|data_kind(true)))|false) catch startswith("Контракт нарушает требование"))' fuma/packages/браузер/границы.fuma >/dev/null
# Длина первой позиции требуется каждой записи, без ограничения на строку.
jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |= (
    ."переменные" |= .[:7] | ."результат"=["переменная","пустые"]) |
  shape_signature({}) as $s |
  $s.result=={minimum:0,positions:{},element:"целое"} and
  any($s.requirements[]; .path==[0] and .element=={minimum:2,positions:{"0":"с-длиной"}}) and
  all(([],[["а",0],[[],null],[{},false]]); [., ""] as $v |
    check_input($s.requirements;($v|data_kind(true)))|true) and
  all((1,null,false); [[["а",0],[.,0]],""] as $v |
    try (check_input($s.requirements;($v|data_kind(true)))|false) catch startswith("Контракт нарушает требование")) and
  ([{minimum:0,element:{minimum:1,positions:{"0":"строка"}}},
    {minimum:0,element:{minimum:1,positions:{"0":"с-длиной"}}}] |
    (merge_array_rules.element.positions["0"]=="строка") and
    (reverse|merge_array_rules.element.positions["0"]=="строка") and
    (.[0].element.positions["0"]="целое"|try (merge_array_rules|false) catch .=="Несовместимые типы позиции элемента"))' fuma/packages/браузер/границы.fuma >/dev/null
# При добавлении записи сохраняются только общие гарантии.
jq -ne -L fuma 'include "вызовы";
  def joined($fields): {minimum:0,positions:{},element:{minimum:2,positions:{"0":"с-длиной","1":"целое"}}} |
    append_array_kind(["массив",[["массив",$fields]]]);
  (joined(["любое","целое"]).element=={minimum:2,positions:{"1":"целое"}}) and
  (joined(["строка","целое"]).element.positions["0"]=="с-длиной") and
  (joined(["строка"])|has("element")|not)' >/dev/null
# Требования к каждой записи соединения относятся ко всем его частям.
jq -ne -L fuma 'include "вызовы";
  def read($i): ["путь",["переменная","вход"],$i];
  def doc($row): {"шаги":[{"аргументы":{"граф":{
    "переменные":[{"имя":"ряды","значение":["соединить-массивы",read(0),read(1),["массив",$row]]}],
    "результат":["отобразить",["переменная","ряды"],"х",["число-графем",["путь",["переменная","х"],1]]]}}}]};
  (doc(["массив",0,read(2)])|shape_signature({})) as $s |
  $s.result=={minimum:1,positions:{},element:"целое"} and
  $s.requirements==[{path:[],kind:"массив",minimum:3},
    ((0,1) as $i|{path:[$i],kind:"массив",minimum:0,element:{minimum:2,positions:{"1":"строка"}}}),
    {path:[2],kind:"строка"}] and
  ([[[0,"ё",false]],[],"а"] | . as $v | check_input($s.requirements;data_kind(true))==$v) and
  all(([[[0]],[],"а"],[[],[[0,1]],"а"],[[],[],1]); . as $v |
    try (check_input($s.requirements;($v|data_kind(true)))|false) catch startswith("Контракт нарушает требование")) and
  all((["массив",0],["массив",0,1]); . as $row |
    try (doc($row)|shape_signature({})|false) catch true)' >/dev/null
# Требуем только читаемые позиции каждой строки, сохраняя свободный хвост.
jq -ne -L fuma 'include "вызовы";
  def doc($body): {"шаги":[{"аргументы":{"граф":{"переменные":[],
    "результат":["отобразить",["переменная","вход"],"х",$body]}}}]};
  def at($i): ["путь",["переменная","х"],$i];
  (doc(["если",at(2),["число-графем",at(0)],0])|shape_signature({})) as $s |
  $s=={requirements:[{path:[],kind:"массив",minimum:0,element:{minimum:3,positions:{"0":"строка","2":"логическое"}}}],
       result:{minimum:0,positions:{},element:"целое"}} and
  all(([],[["а",null,true],["б",[],false,1]]); . as $v | check_input($s.requirements;($v|data_kind(true)))==$v) and
  all(([1],[["а",0]],[["а",0,1]],[["а",0,true],[1,0,false]]); . as $v |
    try (check_input($s.requirements;($v|data_kind(true)))|false) catch startswith("Контракт нарушает требование")) and
  (doc(["если",at(0),["число-графем",at(0)],0])|
    try (graph_requirements(true;{})|false) catch .=="Несовместимые типы позиции элемента")' >/dev/null
# Тип каждого элемента следует из тела отображения, включая пустой вход.
jq -ne -L fuma 'include "вызовы";
  def doc($body): {"шаги":[{"аргументы":{"граф":{"переменные":[],
    "результат":["отобразить",["переменная","вход"],"х",$body]}}}]};
  ["переменная","х"] as $x |
  doc(["число-графем",$x]) as $d |
  ($d|shape_signature({})) as $s |
  $s=={requirements:[{path:[],kind:"массив",minimum:0,element:"строка"}],
       result:{minimum:0,positions:{},element:"целое"}} and
  all(([],["ё","a"]); . as $v | check_input($s.requirements;($v|data_kind(true)))==$v) and
  all((["ё",1],[null],[true]); . as $v |
    try (check_input($s.requirements;($v|data_kind(true)))|false) catch startswith("Контракт нарушает требование")) and
  ($d | ."шаги"[0]."аргументы"."граф"."результат"=["вызвать","определение","ф",1,["массив",["переменная","вход"]]] |
    graph_requirements(true;{(["ф",1]|tojson):{arg:"массив",rules:$s.requirements}})==[{path:[],kind:"строка"}]) and
  (doc(["если",$x,1,0])|graph_requirements(true;{})==[{path:[],kind:"массив",minimum:0,element:"логическое"}]) and
  (doc(["массив",["число-графем",$x],["сложить",$x,1]])|
    try (graph_requirements(true;{})|false) catch .=="Несовместимые типы элементов массива")' >/dev/null
# Требования к длине не меняют форму элемента. Проверяем первые чтения HTTP.
jq -e -L fuma 'include "вызовы";
  ["массив",["строка","строка"]] as $pair |
  [{path:[],kind:"массив",minimum:2},{path:[0],kind:"массив",minimum:0,element:$pair},
   {path:[0],kind:"массив",minimum:1},{path:[1],kind:"строка"}] as $rules |
  ($rules|group_by(.path)|map(if .[0].kind=="массив" then merge_array_rules else .[0] end)) as $merged |
  ($merged[1].element==$pair) and
  ([$rules[2],$rules[1],$rules[1]]|merge_array_rules.element==$pair) and
  ([$rules[1],{minimum:0,element:"целое"}]|try (merge_array_rules|false) catch .=="Несовместимые типы элементов массива") and
  (check_input($merged;["массив",[["массив",[$pair]],"строка"]])|true) and
  (try (check_input($merged;["массив",[["массив",[["массив",["строка"]]]],"строка"]])|false) catch startswith("Контракт нарушает требование")) and
  (. as $doc | all(("части","окончания"); . as $name | $doc |
    ."шаги"[0]."аргументы"."граф" |= (
      ."переменные" |= .[:(map(."имя")|index($name))+1] | ."результат"=["переменная",$name]) |
    graph_kind(environment_for($merged);{})=={minimum:2,positions:{},element:"строка"}))' fuma/packages/браузер/границы.fuma >/dev/null
# Без подсказки о типах прямые чтения требуют обе позиции, но не задают их значения.
jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |= (."переменные" |= .[:6]|."результат"=["переменная","окончания"]) |
  shape_signature({}) |
  .result=={minimum:1,positions:{},element:"любое"} and
  any(.requirements[]; .path==[0] and .element=={minimum:2,positions:{}})' fuma/packages/браузер/границы.fuma >/dev/null
# Отчёт указывает чтение внутри отображения без раскрытия входных данных.
jq -ne -L fuma 'include "вызовы";
  def sample($op): {"определения":[],"шаги":[{"аргументы":{"граф":{
    "переменные":[{"имя":"части","значение":["отобразить",["переменная","вход"],"строка",[$op,["переменная","строка"],0]]}],
    "результат":["переменная","части"]}}}]};
  all(("путь","путь-или-null"); . as $op | sample($op) |
    (try (graph_kind({"вход":{minimum:0,positions:{}}};{})|false) catch .)=={reason:"Индекс требует массива",operation:$op,binding:"части",source:"строка",index:0,kind:"любое"})' >/dev/null
# Две шкалы используют разные единицы и независимо достигают границ.
jq -ne -L fuma 'include "покрытие-типов";
  (progress_bar(0;4)==("░"*20)) and (progress_bar(3;4)==("█"*15+"░"*5)) and
  (progress_bar(4;4)==("█"*20)) and ((try progress_bar(0;0) catch null)==null) and
  (migration("# Заголовок\ndef fuma_a($arg):\ndef fuma_table: [];";
    "# BEGIN TYPE CORE\ndef x: fuma_a(.);\ndef x($p): $p;\n# END TYPE CORE\ndef menu: 1;")
    =={count:1,total:2,percent:50}) and
  all(("# fuma_a(.)","\"fuma_a(.)\"","other_fuma_a(.)","\"# текст\" # fuma_a(.)"); . as $fake |
    (try migration("def fuma_a($arg):";"# BEGIN TYPE CORE\ndef x: "+$fake+"\n# END TYPE CORE") catch null)==null) and
  (migration("def fuma_a($arg):\ndef fuma_b($arg):";"# BEGIN TYPE CORE\ndef x: fuma_a(.);\n# END TYPE CORE";"rules::fuma_b(.)")==metric(1;2)) and
  ((try migration("def fuma_a($arg):";"def menu: 1;") catch null)==null)' >/dev/null
# Имена полей не меняют уточнение вызова, но типы значений участвуют в нём.
jq -ne -L fuma 'include "вызовы";
  all(({"originPaths":"целое"},{"fromInput":"целое"},{"minimum":"целое","positions":"целое"});
    (["объект",.]|refinement_flags)==[false,false,false]) and
  ((["объект",{originPaths:{originPaths:[[0]]}}]|refinement_flags)==[true,false,false]) and
  ((["объект",{positions:{minimum:1,positions:{"0":"целое"}}}]|refinement_flags)==[false,true,false])' >/dev/null
# Сверяем каждый признак независимо от решения графа «уточнять-вызов».
jq -ne -L fuma 'include "вызовы";
  def samples: ("целое","любое","с-длиной",{}, {minimum:0,positions:{}},
    {minimum:1,positions:{"0":"целое"}},{originPaths:[[0]]},{fromInput:[]},
    {minimum:1,positions:{"0":"любое"},suffix:[]});
  all((samples, (samples as $a | samples as $b | ["массив",[$a,["массив",[$b]]]]));
    refinement_flags==[
      any(..|objects;has("fromInput") or has("originPaths")),
      (any(..|objects;keys==["minimum","positions"] and (.positions|length)>0) or
       (type=="array" and .[0]=="массив" and any(..|objects;keys==["minimum","positions"]))),
      all(..; .!="любое" and .!="с-длиной" and type!="object")
    ])' >/dev/null

# Тип возвращаемой ссылки зависит от двух свободных полей входа.
attention_graph "$attention" направить-внимание | jq -e -L fuma '
  include "вызовы";
  def packet($r): [[1,82,[17,80,82]],[17,$r,13],81,[0,$r,1,49],[1,81,[80,17,$r,1,49]],[50,4,8]];
  local_signatures(true) as $known | shape_signature($known) as $s |
  def specialized($ref):
    (packet($ref)|data_kind(true)) as $input |
    check_input($s.requirements;$input) | graph_kind({"вход":$input};$known);
  def expected($left;$right): ["варианты-массива",[[],["целое",["массив",[$left,"целое",$right,"целое"]],"целое"]]];
  ($s.result|closed_kind|not) and
  def exact($r): (packet($r)|data_kind(true)) as $input | exact_result($input);
  (length_requirements | map([.target,.paths])==[[["наблюдать-ссылку",1],[[1,1],[3,1]]]]) and
  (exact([1,100,7])==["варианты-массива",[[],["целое",["массив",["целое","целое","целое"]],"целое"]]]) and
  (exact([1,100,7,104])==expected("целое";"целое")) and
  (try (exact([1,100,7,"b"])|false) catch startswith("Контракт нарушает требование")) and
  (specialized([1,100,7,104])==expected("целое";"целое")) and
  (specialized(["a",100,"b",104])==expected("строка";"строка")) and
  (specialized(["a",100,7,104])==expected("строка";"целое")) and
  all(([1,"a",7,104],[1,100,7,"b"]); . as $bad |
    try (packet($bad)|data_kind(true) as $input | check_input($s.requirements;$input) | false)
    catch startswith("Контракт нарушает требование"))
' >/dev/null

# Перебираем все дополнения неизвестных длин. 2 представляет длину вне {0,1}.
jq -ne -L fuma 'include "правила-типов";
  def cases($n): if $n==0 then [] else range(-1;3) as $x | range(2) as $y | cases($n-1)+[[$x,$y]] end;
  def complete: if .<0 then range(3) else . end;
  def outcomes:
    if length==0 then true else . as $row |
      (.[0][0]|complete) as $n | .[1:]|outcomes and ($n==$row[0][1]) end;
  all((range(5)|cases(.)); ([outcomes]|unique) as $answers |
    fuma_partial_lengths(.)==(if $answers==[true] then "да" elif $answers==[false] then "нет" else "?" end))' >/dev/null
attention_graph "$attention" ссылка | jq -e -L fuma 'include "вызовы";
  def reduced($a;$b):
    specialize_lengths(["массив",[["массив",["целое",$a]],"любое",["массив",["целое",$b]]]]) |
    ."шаги"[0]."аргументы"."граф"."результат";
  def size($n): ["массив",[range($n)|"целое"]];
  {minimum:0,positions:{}} as $unknown |
  (reduced(size(3);$unknown)|.[0]=="если" and .[2][1]=="точка" and .[3][0]=="массив") and
  (reduced($unknown;size(4))|.[0]=="если" and .[2][1]=="интервал" and .[3][0]=="массив") and
  (reduced({minimum:4,positions:{}};$unknown)|.[0]=="если" and .[2][1]=="интервал" and .[3][0]=="массив") and
  (reduced($unknown;{minimum:5,positions:{}})|.[0]=="массив") and
  (reduced({minimum:3,positions:{}};$unknown)==."шаги"[0]."аргументы"."граф"."результат") and
  (reduced(["варианты-массива",[(size(2)[1]),(size(5)[1])]];$unknown)|.[0]=="массив") and
  (reduced(["варианты-массива",[(size(3)[1]),(size(4)[1])]];size(3))|.[0]=="если" and .[2][1]=="точка") and
  (reduced(size(2);$unknown)|.[0]=="массив") and
  (reduced($unknown;$unknown)==."шаги"[0]."аргументы"."граф"."результат")' >/dev/null
jq -e -L fuma 'include "вызовы"; include "проверка-прежнего-допуска";
  def refused: try (create_source("проверка")|false) catch true;
  (refused|not) and
  (.cases[0]."ожидание"[0][0]=[] | refused) and
  (.cases[0]."ожидание"[0][1]=["текст"] | refused) and
  (.cases[0]."вход"[0][0]=["текст"] | refused) and
  (.cases[0]."вход"[0][0]=1 | refused) and
  (.contract."выход".element.element.minimum=2 | refused) and
  (."contract"."выход".element as $rows |
   ([[0],[1,2]]|matches_input($rows)) and
   ([[]]|matches_input($rows)|not) and
   ([[0],["текст"]]|matches_input($rows)|not))' "$attention/../типизация/продолжения-форм.fuma" >/dev/null
jq -ne -L fuma 'include "правила-типов";
  all(range(0;65); . as $n |
    fuma_shape_extensions([[[2,1]],[range($n)]])==[[range($n) as $i | [2,1,$i]]]) and
  all(range(9); . as $n | all(range(9); . as $m |
    fuma_shape_extensions([[range($n)|[.]],[range($m)]])==
      [range($n) as $i | [range($m) as $j | [$i,$j]]]))' >/dev/null
# При составной правке обе ветви обязаны сохранять тип непустых строк.
jq -e -L fuma 'include "вызовы"; include "проверка-прежнего-допуска";
  .contract."выход".element as $rows |
  ["переменная","вход"] as $x | ["переменная","строки"] as $r |
  {contract:{"вход":$rows,"выход":$rows},
   create:[["строки",$x],["выбор",["если",["меньше",0,["длина",$r]],$r,$r]]],result:["переменная","выбор"],
   cases:[{"вход":[[1]],"ожидание":[[1]]}]} as $p |
  ($p|create_source("проверка")) |
  def allowed($row;$flip):
    (if $flip then [["массив",$row],$r] else [$r,["массив",$row]] end) as $arms |
    try (compound_session({target:["проверка",1],cases:$p.cases,contract:$p.contract,
      compound:[["строки",$x,["соединить-массивы",$x,["массив"]]],
        ["выбор",$p.create[1][1],(["если",["меньше",0,["длина",$r]]]+$arms)]]})|true) catch false;
  allowed(["массив",1];false) and allowed(["массив",1];true) and
  (allowed(["массив"];false)|not) and (allowed(["массив","текст"];true)|not) and
  ($rows|.element.minimum=2|within_shape($rows)) and
  ($rows|.element.minimum=0|within_shape($rows)|not)' "$attention/../типизация/продолжения-форм.fuma" >/dev/null
jq -ne -L fuma 'include "правила-типов";
  def rows($n): if $n==0 then [] else range(-1;3) as $a | range(-1;3) as $b | rows($n-1)+[[$a,$b]] end;
  all((range(4)|rows(.)); . as $pairs |
    all((true,false); . as $same |
      fuma_vector_fits([$same,$pairs])==($same and ($pairs|length)>0 and all($pairs[]; .[0]>=.[1] and .[1]>=0))))' >/dev/null
journal_graph "$journal/испытать-пример-журнала.fuma" | jq -e -L fuma 'include "вызовы";
  dependent_signature as $sig |
  ."шаги"[0]."аргументы"."граф"."переменные"[0]."значение" as $old |
  ["входы",($old|.[1]="повтор")] as $edit |
  (binding_edit($edit;true)|dependent_signature==$sig) and
  ((try (binding_edit(["входы",["массив"]];true)|false) catch .)=="Сменился источник формы результата") and
  (."шаги"[0]."аргументы"."граф"."результат"[2]=["равно",1,1] |
    (binding_edit($edit;true)|dependent_signature.result.emptyObject.result=="логическое") and
    (linked_audit | .stage=="проверено" and .dependent.result.emptyObject.requirements==[{path:[],kind:"объект",fields:[]}] and
      .dependent.result.nonemptyObject.requirements[0].fields==["исходное"]) and
    (."шаги"[0]."аргументы"."граф"."результат"[2][1]=["путь",["переменная","вход"],"нет"] |
      (translation_check | .root=="conditional" and .status=="dynamic" and
        .objectModes=="unproved" and (.dependentFailure.reason|contains("нет"))) and
      (linked_audit | .signature.result=="логическое" and (has("dependent")|not) and
        (.dependentFailure.reason|contains("нет"))) and
      try (binding_edit($edit;true)|false) catch true)) and
  (."шаги"[0]."аргументы"."граф"."результат"[2]=["путь",["переменная","вход"],"нет"] |
    try (binding_edit($edit;true)|false) catch true)' >/dev/null
journal_graph "$journal/испытать-пример-журнала.fuma" | jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |= (."переменные"=[] |
    ."результат"=["свернуть-массив",["переменная","вход"],0,"х","с",
      ["сложить",["переменная","х"],["переменная","с"]]]) |
  (linked_audit.signature=={requirements:[{path:[],kind:"массив",minimum:0,element:"целое"}],result:"целое"}) and
  (translation_check.root=="conditional")' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def fold($items;$start;$body): ["свернуть-массив",$items,$start,"х","с",$body];
  def rejected: try (infer_kind({};true)|false) catch true;
  ["переменная","х"] as $x | ["переменная","с"] as $s |
  ["массив",0,1] as $pair | ["массив",["целое","целое"]] as $type |
  ["массив",["путь",$s,1],["путь",$x,0]] as $step |
  (fold(["массив",$pair,$pair];$pair;$step)|infer_kind({};true)==$type) and
  (fold(["переменная","вход"];$pair;$step) |
    infer_kind({"вход":{minimum:0,positions:{},element:$type}};true)==$type) and
  (fold(["массив",1,"строка"];0;$x)|rejected) and
  (fold(["массив",1];$pair;["массив",0])|rejected) and
  (fold(["массив"];0;$x)|infer_kind({};true)=="целое") and
  (fold(1;0;$s)|rejected) and
  (fold(["массив",1];0;$s)|.[3]="с"|rejected) and
  (fold(["массив",1];0;$s)|try (infer_kind({"с":"целое"};true)|false) catch true)' >/dev/null
jq -ne -L fuma 'include "вызовы";
  ["свернуть-массив",["переменная","список"],["переменная","начало"],"х","с",
   ["массив",["переменная","х"],["переменная","с"],["переменная","параметр"]]] |
  [call_refs([])]==["список","начало","параметр"]' >/dev/null
jq -ne -L fuma 'include "правила-типов";
  all(("false",0,1,null,[],{});
    . as $bad |
    (try (fuma_root_status([$bad,true])|false) catch .=="Условие графа должно быть логическим") and
    (try (fuma_root_status([true,$bad])|false) catch .=="Условие графа должно быть логическим") and
    fuma_root_status([false,$bad])=="dynamic")' >/dev/null
jq -ne -L fuma 'include "правила-типов";
  all(("a",null,false,[],{},1.5,9007199254740992);
    . as $bad | all(range(4);
      . as $i | try (fuma_intersect_bounds([0,1,0,1]|.[$i]=$bad|[.[:2],[.[2:]]])|false)
        catch .=="Для сравнения нужны два точных целых числа")) and
  (fuma_intersect_bounds([[-9007199254740991,9007199254740991],[[0,1]]])==[0,1,false])' >/dev/null
printf '%s\n' '[-9223372036854775809,-9223372036854775808,-9223372036854775807,9223372036854775806,9223372036854775807,9223372036854775808]' |
jq -e -L fuma 'include "вызовы";
  def bounded($a;$b): ["потребовать-диапазон",["переменная","вход"],$a,$b];
  def branch($l;$r): ["если",["меньше",$l,$r],-1,7];
  def mixed: integer_range({})=={lower:-1,upper:7,nonnegative:7};
  . as $limits |
  (map(tostring)==["-9223372036854775809","-9223372036854775808","-9223372036854775807",
                   "9223372036854775806","9223372036854775807","9223372036854775808"]) and
  (map(try infer_kind({};true) catch .)==["Неточное число","целое","целое","целое","целое","Неточное число"]) and
  (branch($limits[0];0)|mixed) and (branch(0;$limits[5])|mixed) and
  all((1,3); . as $i |
    $limits[$i] as $a | $limits[$i+1] as $b |
    (branch($a;$b)|integer_range({})=={lower:-1,upper:-1}) and
    (branch($b;$a)|integer_range({})=={lower:7,upper:7}) and
    (branch($a;$a)|integer_range({})=={lower:7,upper:7}) and
    (branch($a;bounded($b;$b))|integer_range({})=={lower:-1,upper:-1}) and
    (branch(bounded($a;$b);$b)|mixed) and
    (branch(bounded($a;$a);bounded($b;$b))|integer_range({})=={lower:-1,upper:-1}) and
    (branch(bounded($b;$b);bounded($a;$a))|integer_range({})=={lower:7,upper:7}) and
    (branch(bounded($a;$b);bounded($a;$b))|mixed) and
    (branch(bounded($b;$b);bounded($b;$b))|integer_range({})=={lower:7,upper:7}) and
    (bounded($b;$a)|try (integer_range({})|false) catch .=="Пустой диапазон") and
    (["вычесть",["если",["меньше",["переменная","вход"],$a],4,8],["если",["меньше",["переменная","вход"],$b],1,5]] |
      integer_range({})==null)) and
  all((bounded(-9007199254740992;0),bounded($limits[1];0)); . as $x |
    (branch($x;3)|integer_range({})=={lower:-1,upper:-1}) and
    (branch(3;$x)|integer_range({})=={lower:7,upper:7})) and
  all((bounded(0;9007199254740992),bounded(0;$limits[4]),bounded($limits[0];0),bounded(0;$limits[5]),["переменная","нет"]);
    . as $x |
    (branch($x;3)|mixed) and (branch(3;$x)|mixed)) and
  (branch(bounded(0;9007199254740991);-1)|integer_range({})=={lower:7,upper:7}) and
  (branch(bounded(0;1.5);3)|try (infer_kind({"вход":"целое"};true)|false) catch .=="Неточное число")' >/dev/null
# Сверяем границы с перебором конкретных значений, включая совпадающие концы.
jq -ne -L fuma 'include "вызовы";
  def intervals: range(4) as $a | range($a;4) as $b | {lower:$a,upper:$b};
  def values: range(.lower;.upper+1);
  all(intervals; . as $l |
    all(range(5); . as $k |
      [$l|values-$k] as $v |
      (["вычесть",["переменная","л"],$k]|integer_range({"л":$l}))=={lower:($v|min),upper:($v|max)}) and
    all(intervals; . as $r |
      [($l|values)<($r|values)]|unique as $out |
      (["если",["меньше",["переменная","л"],["переменная","п"]],-1,7] |
        integer_range({"л":$l,"п":$r}))==
      (if $out==[true] then {lower:-1,upper:-1} elif $out==[false] then {lower:7,upper:7}
       else {lower:-1,upper:7,nonnegative:7} end)))' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def r($a;$b): {path:[],kind:"целое",lower:$a,upper:$b};
  ([r(0;4),r(2;6)] | merge_integer_rules==r(2;4)) and
  ([r(2;6),r(0;4),r(4;5)] | merge_integer_rules==r(4;4)) and
  ([{path:[],kind:"целое"},r(2;3)] | merge_integer_rules==r(2;3)) and
  ([r(0;1),r(2;3)] | try (merge_integer_rules|false) catch contains("Пустое пересечение"))' >/dev/null
jq -ne -L fuma 'include "правила-типов";
  all(([false,true][] as $k | ["нет","целое","ошибка"][] as $l | ["нет","целое","ошибка"][] as $u | range(-1;2) as $a | range(-1;2) as $b | [$k,$l,$u,$a,$b]);
    fuma_valid_bounds(.) == (.[1:3]==["нет","нет"] or (.[0] and .[1:3]==["целое","целое"] and .[3]<=.[4])))' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def rule($a;$b): [{path:[],kind:"целое",lower:$a,upper:$b}];
  def accepted($a;$b): try (preserves_rules($a;$b)|true) catch false;
  def input_ok($r): try (check_bounds($r;0)|true) catch false;
  all((rule(0;"нет"),rule(-0.5;2),rule(null;null),rule(0;9007199254740992),
       (rule(0;1)|del(.[0].upper)),(rule(0;1)|del(.[0].lower)));
    . as $bad | (input_ok($bad)|not) and (accepted($bad;$bad)|not) and
    (accepted(rule(0;0);$bad)|not) and (accepted($bad;[])|not)) and
  input_ok(rule(0;0)) and input_ok([{kind:"целое",path:[]}]) and
  accepted(rule(0;0);[{kind:"целое",path:[]}]) and
  accepted(rule(-1;1);rule(-2;1)) and
  (accepted(rule(-1;1);rule(0;1))|not) and
  (accepted(rule(1;0);rule(1;0))|not) and
  (accepted(rule(-1;1);rule(null;1))|not) and
  (accepted(rule(1;0);rule(-1;1))|not)' >/dev/null
jq -ne -L fuma 'include "правила-типов";
  [[false,false],[false,true],[true,false],[true,true]] | map(fuma_root_status(.)) ==
    ["dynamic","dynamic","conditional","checked"]' >/dev/null
jq -ne -L fuma 'include "правила-типов";
  all(([0,1,2][] as $n | [0,1,2][] as $k | ["checked","conditional","dynamic"][] as $r |
    ["none","proved","unproved","unknown"][] as $m | [$n,$k,$r,$m]);
    (fuma_translation_status(.)=="checked") ==
    (.[0]==.[1] and .[2]=="checked" and (.[3]|IN("none","proved"))))' >/dev/null
# Две сигнатуры выводятся без примеров и сохраняются при правке одной ветви.
journal_graph "$journal/испытать-пример-журнала.fuma" | jq -e -L fuma 'include "вызовы";
  dependent_signature as $sig |
  $sig.result.emptyObject as $empty | $sig.result.nonemptyObject as $other |
  $empty.requirements==[{path:[],kind:"объект",fields:[]}] and
  ($empty.result[1]|length)==22 and $other.result=="логическое" and
  $other.requirements==[{path:[],kind:"объект",fields:["исходное"]}] and
  (linked_audit.dependent==$sig and (translation_check | .root=="dynamic" and .objectModes=="proved")) and
  (."шаги"[0]."аргументы"."граф"."результат"[1] |= [.[0],.[2],.[1]] | dependent_signature==$sig) and
  (."шаги"[0]."аргументы"."граф"."переменные"+=[{"имя":"вход","значение":1}] | object_modes|not) and
  (."шаги"[0]."аргументы"."граф"."результат"[3]=["равно",["путь",["переменная","вход"],"другое"],1] |
    try (preserves_source($sig)|false) catch .=="Сменился источник формы результата") and
  (."шаги"[0]."аргументы"."граф"."результат"[3]=1 |
    try (preserves_source($sig)|false) catch .=="Сменился источник формы результата") and
  (."шаги"[0]."аргументы"."граф"."результат"[2]=["путь",["переменная","вход"],"нет"] |
    try (dependent_signature|false) catch true)' >/dev/null
# Пустой закрытый объект запрашивает пробы, непустой проверяет ответы.
journal_graph "$journal/испытать-пример-журнала.fuma" | jq -e -L fuma 'include "вызовы"; include "проверка-прежнего-допуска";
  def rejected($t): try (exact_result($t)|false) catch true;
  ["объект",{}] as $empty |
  ["объект",{"исходное":"целое","замена":"целое","ответы":"целое"}] as $request |
  (exact_result($empty) | .[0]=="массив" and (.[1]|length)==22 and all(.[1][]; .[0]=="объект")) and
  exact_result($request)=="логическое" and
  rejected(["объект",{"ответы":"целое"}]) and
  (."шаги"[0]."аргументы"."граф"."переменные"+=[{"имя":"до","значение":["путь",["переменная","вход"],"нет"]}] | rejected($empty)) and
  ({}|matches_input($empty)) and
  ({"исходное":1,"замена":2,"ответы":3}|matches_input($request)) and
  ({"исходное":"а","замена":2,"ответы":3}|matches_input($request)|not) and
  ({"лишнее":1}|matches_input($empty)|not) and
  rejected({fields:[],positions:{}}) and
  (."шаги"[0]."аргументы"."граф"."результат"[1][2]={"другое":1} | rejected($empty)) and
  (."шаги"[0]."аргументы"."граф"."результат"[1] |= [.[0],.[2],.[1]] |
    exact_result($request)=="логическое")' >/dev/null
# Контракт относится только к совпадающей программе. Подмена тела и выхода недопустима.
pair=fuma/packages/конструктор/переставить-входы
jq -ne --slurpfile g <(.build/debug/fum-konstruktor развернуть-исходник "$pair.fuma") --slurpfile p "$pair.fuma" -L fuma 'include "вызовы"; include "проверка-прежнего-допуска";
  def admitted($plan): try ($g[0]|verify_creation_plan($plan)|.verified) catch false;
  admitted($p[0]) and
  (admitted($p[0]|.result[1]=["ложь"])|not) and
  (admitted($p[0]|.contract."выход"="целое")|not) and
  (admitted($p[0]|.definitions=[])|not)' >/dev/null
# Диагностика сохраняет порядок ветвей без содержимого входа и имён полей.
jq -ne -L fuma 'include "вызовы";
  def rejected($a;$b):
    ["если",["истина"],$a,$b] |
    try (infer_kind({"вход":"любое"};true)|false) catch .;
  (rejected(["переменная","вход"];["массив"]).branches==["любое","массив"]) and
  (rejected(["массив",{"поле":1}];["ложь"]) |
    .branches==["массив","логическое"] and (tostring|contains("поле")|not)) and
  (rejected(1;"пример").branches==["целое","строка"]) and
  (rejected(["массив",1];["ложь"]).branches==["массив","логическое"]) and
  (rejected(["ложь"];["массив",1]).branches==["логическое","массив"]) and
  (["если",["истина"],1,"пример"]|infer_kind({};false))==null' >/dev/null
# Отбор по длине не объединяет одинаковые формы и не переставляет поля.
jq -ne -L fuma 'include "вызовы";
  def lists($n): if $n==0 then [] else ([],["целое"],["строка"],["целое","строка"]) as $row |
    lists($n-1)+[$row] end;
  all((range(5)|lists(.)); . as $rows |
    all(range(-1;4); . as $n |
      all((true,false); . as $yes |
        ($rows|forms_by_length($n;$yes))==($rows|map(select((length==$n)==$yes))))))' >/dev/null
# Последняя истина указывает на первое совпадение или конец списка.
jq -ne -L fuma 'include "правила-типов";
  def sizes: [],[0],[3,3],[3,4],[4,4];
  def lists($n): if $n==0 then [] else sizes as $s | lists($n-1)+[$s] end;
  all((range(5)|lists(.)); . as $arms |
    all(sizes; . as $s |
      fuma_choose_arm([$s,$arms])[-1]==
        (first(range($arms|length) as $i | select($arms[$i]==[] or $arms[$i]==$s) | $i) // ($arms|length))))' >/dev/null
# Вызов читает гарантированные позиции однородного массива так же, как путь.
jq -ne -L fuma 'include "вызовы";
  def admits($type;$path): try (check_input([{path:$path,kind:"целое"}];$type)|true) catch false;
  {minimum:2,element:"целое",positions:{}} as $row |
  {minimum:1,element:$row,positions:{}} as $rows |
  admits($rows;[0,1]) and (admits($rows;[0,2])|not) and (admits($rows;[1,0])|not) and
  (admits($rows;[0,-1])|not) and (admits($rows;[0,0.5])|not) and
  (admits($rows|.element.element="строка";[0,1])|not) and
  (admits(["массив",["целое"]];[-1])|not) and
  admits({fields:["поле"],positions:{"поле":$row}};["поле",0])' >/dev/null
# Более сильная гарантия на любом уровне удовлетворяет более слабой.
jq -ne -L fuma 'include "вызовы";
  def nest($dims;$leaf): reduce ($dims|reverse[]) as $n ($leaf; {minimum:$n,positions:{},element:.});
  def accepts($a;$b): ["массив",[$a]] | accepts_elements($b);
  nest([1,2,3];"целое") as $required |
  accepts(nest([1,3,4];"целое");$required) and
  (accepts(nest([2,3,2];"целое");$required)|not) and
  (accepts(nest([2,3,4];"строка");$required)|not) and
  (accepts(nest([2,3];"целое");$required)|not) and
  (common_prefix(nest([2,1,4];"целое");$required)==nest([1,1,3];"целое"))' >/dev/null
# Гарантия каждой строки не зависит от порядка пакетов и ветвей.
jq -ne -L fuma 'include "вызовы";
  def batch($n): {minimum:0,positions:{},element:{minimum:$n,positions:{},element:"целое"}};
  all(range(9); . as $a | all(range(9); . as $b |
    batch(([$a,$b]|min)) as $expected |
    (batch($a)|append_array_kind(batch($b)))==$expected and
    common_prefix(batch($a);batch($b))==$expected)) and
  (batch(2)|append_array_kind(batch(1)|.element.element="строка"))==(batch(1)|.element.element={"одинИз":["строка","целое"]}) and
  common_prefix(batch(1);(batch(2)|.element.element="строка"))==(batch(1)|.element.element={"одинИз":["строка","целое"]}) and
  (common_prefix(batch(2);["массив",[]])==batch(2))' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def cube($n;$m): {minimum:1,positions:{},element:{minimum:$n,positions:{},element:{minimum:$m,positions:{},element:"целое"}}};
  (cube(1;3)|append_array_kind(cube(2;1)))==(cube(1;1)|.minimum=2) and
  common_prefix(cube(2;1);cube(1;3))==cube(1;1)' >/dev/null
# Соединение двух пакетов сохраняет гарантии каждой строки.
jq -e -L fuma 'include "вызовы"; include "проверка-прежнего-допуска";
  .contract."выход".element as $rows |
  {contract:{"вход":$rows,"выход":$rows},create:[],
   result:["соединить-массивы",["переменная","вход"],["переменная","вход"]],
   cases:[{"вход":[[1],[2,3]],"ожидание":[[1],[2,3],[1],[2,3]]}]} |
  def admitted: try (create_source("пакеты")|true) catch false;
  admitted and
  (.contract."выход".minimum=1 | .result[2]=["массив",["массив",1,2]] | .cases[0]."ожидание"=[[1],[2,3],[1,2]] | admitted) and
  (.contract."выход".minimum=1 | .result[2]=["массив",["массив"]] | admitted|not) and
  (.contract."выход".minimum=1 | .result[2]=["массив",["массив","текст"]] | admitted|not) and
  (.contract."вход".element.minimum=0 | admitted|not) and
  ($rows | append_array_kind($rows)==$rows)' "$attention/../типизация/продолжения-форм.fuma" >/dev/null
# Минимум внутреннего вектора гарантирует чтение даже при пустом внешнем примере.
jq -e -L fuma 'include "вызовы"; include "проверка-прежнего-допуска";
  def admitted: try (create_source("головы")|true) catch false;
  .contract."выход".element as $rows |
  {contract:{"вход":$rows,"выход":($rows.element|.minimum=0)},create:[],
   result:["отобразить",["переменная","вход"],"ряд",
           ["сложить",["путь",["переменная","ряд"],0],1]],
   cases:[{"вход":[],"ожидание":[]}]} |
  admitted and
  (.contract."вход".element.minimum=0 | admitted|not) and
  (.contract."вход".element.element="строка" | admitted|not) and
  (.result[3][1][2]=1 | admitted|not) and
  (.result[3][1][2]=1 | .contract."вход".element.minimum=2 | admitted) and
  (.result[3]=.result[3][1] | admitted)' "$attention/../типизация/продолжения-форм.fuma" >/dev/null
# Отказ на промежуточном шаге сохраняется при добавлении следующей оси.
jq -ne -L fuma 'include "правила-типов";
  all(range(-1;67); . as $n | all(range(-1;67); . as $m |
    fuma_shape_step([$n,$m])==(if $n>0 and $m>0 and $n*$m<=64 then $n*$m else 0 end)))' >/dev/null
# Конечный контракт должен дать объединение четырёх проверенных сочетаний.
attention_graph "$attention" ссылка | jq -e -L fuma 'include "вызовы";
  ([[17,[1,100,7],8],[80,81,84],[0,[1,100,7],8,90]]|data_kind(true)) as $t |
  $t[1][0][1][1][1] as $a | [$a,$a+["целое"]] as $shapes |
  ($t|.[1][0][1][1]=["варианты-массива",$shapes]|.[1][2][1][1]=.[1][0][1][1]) as $u |
  ([$shapes[] as $x | $shapes[] as $y |
    exact_result($t|.[1][0][1][1][1]=$x|.[1][2][1][1][1]=$y)]|join_arrays) as $expected |
  def budget($n;$m):
    ($u | .[1][0][1][1][1]=[range($n) as $i | [range($i+1)|"целое"]] |
          .[1][2][1][1][1]=[range($m) as $i | [range($i+1)|"целое"]]) as $arg |
    measured_cases($arg)|length;
  budget(8;8)==2 and budget(5;13)==0 and
  exact_result($u)==$expected and
  (try (exact_result($u|.[1][0][1][1][1][1][3]=["массив",[]])|false) catch contains("[0,1,3]"))' >/dev/null
# Возвращается ссылка из запроса. Неизвестная длина ссылки события
# не стирает тип запроса, обратное направление не даёт такой гарантии.
attention_graph "$attention" ссылка | jq -e -L fuma 'include "вызовы";
  def partial($i):
    ([[17,["а",100,7],8],[80,81,84],[0,["а",100,7],8,90]]|data_kind(true) |
      .[1][$i][1][1]={minimum:0,positions:{}}) as $t | exact_result($t);
  (partial(2)==["варианты-массива",[
    ["целое","целое",["массив",[]]],
    ["целое","целое",["массив",["целое","целое",["массив",["строка","целое","целое"]],"целое","целое"]]]]]) and
  (try (partial(0)|false) catch .=="Не определена полная форма результата")' >/dev/null
# Корневое определение выбирает те же ветви длины, что и вложенный вызов.
attention_graph "$attention" ссылка | jq -e -L fuma 'include "вызовы";
  def exact($r): ([[17,$r,8],[80,81,84],[0,$r,8,90]]|data_kind(true)) as $input | exact_result($input);
  def expected($fields): ["варианты-массива",[
    ["целое","целое",["массив",[]]],
    ["целое","целое",["массив",["целое","целое",["массив",$fields],"целое","целое"]]]]];
  length_requirements as $before |
  ($before|map([.target,.paths])==[[null,[[0,1],[2,1]]]]) and
  (exact([1,100,7])==expected(["целое","целое","целое"])) and
  (exact([1,100,7,104])==expected(["целое","целое","целое","целое"])) and
  (try (exact([1,100,7,"а"])|false) catch startswith("Контракт нарушает требование")) and
  (."шаги"[0]."аргументы"."граф"."переменные"[0]."значение"[1:] |= reverse |
    try (preserves_lengths($before)|false) catch startswith("Сменилось разбиение"))' >/dev/null
attention_graph "$attention" публикация-разделения | jq -e -L fuma 'include "вызовы";
  local_signatures(true)[(["наблюдать-ссылку",1]|tojson)].rules as $rules |
  def ok($a;$b):
    ([[17,$a,8],[80,81,84],[0,$b,8,90]]|data_kind(true)) as $input |
    try (check_input($rules;$input)|true) catch false;
  ($rules!=null) and ok([1,100,7];[1,100,7]) and
  ok([1,100,7,104];[1,100,7,104]) and
  (ok([1,100,7,"а"];[1,100,7,104])|not) and
  (ok([1,100,7,104];[1,"а",7,104])|not)' >/dev/null
# Известные длины выбирают первую подходящую ветвь без потери типа нагрузки.
attention_graph "$attention" публикация-разделения | jq -e -L fuma 'include "вызовы";
  local_signatures(true) as $f |
  def result($a;$b;$v):
    [[17,$a,13],[80,81],[0,$b,8,$v]] | data_kind(true) as $k |
    ["вызвать","пример","наблюдать-ссылку",1,["переменная","вход"]] |
    infer_with({"вход":$k};true;$f);
  [1,100,7] as $a | [1,100,7,104] as $b |
  all(($a,$b); . as $ref |
    all((90,"90",[7,8],true); . as $v |
      [result($ref;$ref;$v)|array_shapes|.[2]|array_shapes|select(length>0)] as $rows |
      ($rows|length)>0 and all($rows[]; .[4]==($v|data_kind(true))))) and
  [result($a;$b;90)|array_shapes]==[["целое","целое",["массив",[]]]]' >/dev/null
# Варианты одинаковой длины сохраняют оба типа ссылки. Разные длины не дают точного выбора.
attention_graph "$attention" публикация-разделения | jq -e -L fuma 'include "вызовы";
  local_signatures(true) as $f |
  def typed($a;$b):
    ([[17,[1,100,7],13],[80,81],[0,[1,100,7],8,"90"]]|data_kind(true) | .[1][0][1][1]=$a | .[1][2][1][1]=$b) as $k |
    ["вызвать","пример","наблюдать-ссылку",1,["переменная","вход"]] |
    infer_with({"вход":$k};true;$f);
  ["целое","целое","целое"] as $x |
  ["строка","целое","целое"] as $y |
  def result($a): typed($a;["массив",$x]);
  def rows: [array_shapes|.[2]|array_shapes|select(length>0)];
  ["варианты-массива",[$x,$y]] as $refs |
  (result($refs)|rows) as $items |
  ($items|length)>0 and all($items[]; .[4]=="строка" and .[2]==$refs) and
  (result(["варианты-массива",[$x+["целое"],$y+["целое"]]])|rows)==[] and
  (result(["варианты-массива",[$x[:1],$x[:2]]])|rows)==[] and
  (result(["варианты-массива",[$x,$x+["целое"]]])|rows) as $mixed |
  ["массив",$x+["целое"]] as $four |
  ["варианты-массива",[$x,$four[1]]] as $both |
  (typed($both;$four)|rows) as $long |
  ($long|length)>0 and all($long[]; .[2]==$four and .[4]=="строка") and
  (typed($both;$both)|rows|map(.[2])|unique)==[["массив",$x],$four] and
  ($mixed|length)>0 and all($mixed[]; .[2]==["массив",$x] and .[4]=="строка")' >/dev/null
# Проверяем весь путь до записи публикации с одной и той же формой запроса.
attention_graph "$attention" публикация-разделения | jq -e -L fuma 'include "вызовы";
. as $doc | local_signatures(true) as $f |
  all((90,"90",[7,8],true); . as $v |
    [[[[82,9,0],[82,9,3]],[[17,[1,100,7],13],[50,4,8]],0],[1,84,[17,80,84]],81,[0,[1,100,7],8,$v]] as $p |
    ([$p,$p,[]]|data_kind(true)) as $k |
    ($doc|graph_kind({"вход":$k};$f)) as $r |
    ($r|closed_kind) and
    ([$r|array_shapes|select(length==3)|.[2]|array_shapes|select(length==2)|
      .[1]|array_shapes|select(length==5)|.[4]] | unique)==[($v|data_kind(true))])' >/dev/null
# Чтение канала требует доказательства длины даже при успешном ответе.
attention_graph "$attention" публикация-разделения | jq -e -L fuma 'include "вызовы";
  translation_check.reason.partialResult as $r |
  ($r[0]=="варианты-массива") and
  ([$r[1][]|length]|sort==[0,3,3]) and
  (all($r[1][]|select(length==3); .[:2]==["целое","целое"])) and
  (."шаги"[0]."аргументы"."граф"."переменные"[] |=
    (if ."имя"=="запись" then ."значение" |= .[2] else . end) |
    translation_check.reason=="Индекс вне гарантированной части входа")' >/dev/null
# Повторное исключение кода отказа сохраняет именованную проверку формата.
attention_graph "$attention" публикация-разделения | jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |=
    (."переменные" |= map(select(."имя"!="запись")) | ."результат"=["переменная","ответ"]) |
  translation_check.reason.partialResult as $r |
  $r[0]=="варианты-массива" and ($r[1]|length)==3 and
  all($r[1][]; .[0:2]==["целое","целое"])' >/dev/null
# Обе ветви сохраняют границы, субъект и нагрузка зависят от входа.
for name in диапазон добавить ссылка использовать-резерв; do
    subject=любое
    if [[ $name == использовать-резерв ]]; then subject=целое; fi
    attention_graph "$attention" "$name" | jq -e --arg subject "$subject" --arg name "$name" -L fuma '
  include "вызовы";
  translation_check as $t |
  $t.root=="dynamic" and
  ([{size:4,index:1},{size:4,index:3}] as $columns |
  def item($ref): ["целое","целое",["массив",["целое",$subject,$ref,"целое","любое"]]];
  {minimum:4,positions:{"1":"целое","3":"целое"}} as $range |
  $t.reason.partialResult == ["варианты-массива",[
    ["целое","целое",["массив",[]]],
    (if $name=="диапазон" then item($range) else
       item({minimum:0,columns:$columns,positions:{}}),item($range+{columns:$columns}) end)]])' >/dev/null
done

# При возврате входа длина известна, типы элементов ещё открыты.
jq -ne -L fuma 'include "вызовы";
  def branch($n;$other): ["если",["равно",["длина",["переменная","вход"]],$n],["переменная","вход"],$other];
  {"определения":[],"шаги":[{"аргументы":{"граф":{"переменные":[{"имя":"а","значение":branch(1;branch(2;["массив"]))}],"результат":["переменная","а"]}}}]} |
  def swap: [.[0],.[2],.[1]];
  def reverse_tests: walk(if type=="array" and .[0]=="равно" then swap else . end);
  def size($n): ."шаги"[0]."аргументы"."граф"."переменные"[0]."значение"[1][2]=$n;
  all((.,reverse_tests);
    length_cases({}).result==["варианты-массива",[[],["любое"],["любое","любое"]]] and
    (length_cases({}).result|closed_kind|not)) and
  (size(0)|length_cases({}).result[1]|map(length)==[0,2]) and
  (size(64)|length_cases({}).result[1]|map(length)==[0,2,64]) and
  all((size(65),size(1000000000)); try (length_cases({})|false) catch .=="Ожидался тип массива")' >/dev/null
# Ветвь отказа при неподходящей длине входа создаёт четыре пустых массива.
attention_graph "$attention" согласовать-прогноз | jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |= (grouped_reads |
    ."переменные" |= .[:8] |
    ."переменные"[1]."значение" |= .[3][3] |
    ."переменные"[2]."значение" = ["массив"] |
    ."результат"=["переменная","статус"]) |
  (translation_check.root=="conditional") and
  ((."шаги"[0]."аргументы"."граф"."переменные"[7]."значение"[1][2]=["массив",0,0,0]) |
    translation_check.root=="dynamic")' >/dev/null
# Сохраняем код отказа до чтения нулевой позиции. Неизвестный код не исключает вызов.
attention_graph "$attention" согласовать-прогноз | jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |= (grouped_reads |
    ."переменные"[1]."значение" |= .[3][3] |
    ."переменные"[2]."значение" = ["массив"]) |
  (translation_check.root=="conditional") and
  all((1,["переменная","размер"]) as $tag | (."шаги"[0]."аргументы"."граф"."переменные"[6]."значение"[1]=$tag);
    translation_check.root=="dynamic")' >/dev/null
# Каждая длина сохраняет собственные требования. При другой длине работает отказ.
attention_graph "$attention" согласовать-прогноз | jq -e -L fuma 'include "вызовы";
  def accepts($rules;$value): try (check_input($rules;($value|data_kind(true)))|true) catch false;
  [[0,[]],[0,[]],[0,[]],[]] as $ok |
  translation_check.root=="conditional" and
  (inferred_signature.result==closed_result(inferred_environment)) and
  (inferred_signature | .requirements as $rules |
    ($rules|map(.nested[].outer)|unique)==[4,5] and
    all(([],[0,0,0],$ok,$ok+[[]],[0,0,0,0,0,0]); accepts($rules;.)) and
    all((0,[$ok[0],[],[],[]],($ok|.[0][0]="нет"),($ok|.[3]=1),($ok+[[]]|.[2][1]=1)); accepts($rules;.)|not))' >/dev/null
# Чтение пятой позиции в обеих ветвях не имеет доказательства при длине четыре.
attention_graph "$attention" согласовать-прогноз | jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф"."переменные"[2]."значение" |= .[2] |
  translation_check.root=="dynamic" and
  (try (inferred_signature|false) catch true)' >/dev/null
# Тип полей задаёт вызов в истинной ветви. Длина ограничивает область требования.
attention_graph "$attention" публикация-разделения | jq -e -L fuma 'include "вызовы";
  input_requirements as $rules |
  def accepts($reserve;$event):
    ([[],[[],$reserve,0,$event],[]]|data_kind(true)) as $input |
    try (check_input($rules;$input)|true) catch false;
  accepts([0,1,[]];[0,[0,1,2,3],0,0]) and
  (accepts([0,"а",[]];[])|not) and
  (accepts([0,1,[0,"а",0]];[])|not) and
  accepts([];[0,[],0,0]) and
  accepts([];[0,[1,100,7],0,0]) and
  (accepts([];[0,1,0,0])|not) and
  (accepts([];[0,[1,"а",7,104],0,0])|not) and
  (accepts([];[0,[1,100,7,"а"],0,0])|not) and
  (accepts([];[0,[0,1,2,3],"а",0])|not) and
  accepts([0,"а"];[0,[]]) and
  (."шаги"[0]."аргументы"."граф"."переменные"[11]."значение"[2][1]=["ложь"] |
    all(input_requirements[].nested[]?.rule.nested[]?; .index!=1 and .index!=3))' >/dev/null
# Фильтр пропускает только четвёрки. Проверка полей относится ко второму элементу тройки.
attention_graph "$attention" публикация-разделения | jq -e -L fuma 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |=
    (."переменные"=."переменные"[:6] | ."результат"=["путь",["переменная","поля"],2]) |
  def has_fields: any(input_requirements[].nested[]?;
    .outer==3 and .index==1 and .rule.shapes==[["массив","массив","целое","массив"]]);
  has_fields and (inferred_signature.result=="целое") and
  ((."шаги"[0]."аргументы"."граф"."переменные"[4]."значение"[2][1][2]=5) | has_fields|not) and
  ((."шаги"[0]."аргументы"."граф"."переменные"[4]."значение"[3]=["массив",1]) | has_fields|not)' >/dev/null
# Требования и результат одной программы совпадают в корне и в локальном определении.
attention_graph "$attention" следующий-снимок-прогноза | jq -e -L fuma 'include "вызовы";
  (local_signatures(true) | .[(["согласовать-прогноз",2]|tojson)]) as $sig |
  (."определения"[]|select(."идентификатор"=="согласовать-прогноз")|."граф") as $body |
  $sig!=null and
  ((."определения"[]|select(."идентификатор"=="согласовать-прогноз")|
     ."граф"."переменные"[2]."значение") |= .[2] |
    (local_signatures(true) | has((["согласовать-прогноз",2]|tojson))|not)) and
  (."шаги"[0]."аргументы"."граф"=$body | shape_signature |
    .requirements==$sig.rules and .result==$sig.result)' >/dev/null
# Позиции, доступные только после проверки длины, не обязательны на входе.
jq -ne -L fuma 'include "вызовы";
  def env: {"ряд":{minimum:0,positions:{}}};
  ["длина",["переменная","ряд"]] as $len |
  ["равно",["массив",["переменная","курсор"],$len],["массив",["переменная","адрес"],5]] as $eq |
  ($eq|branch_environment(env;true)["ряд"].minimum==5) and
  ([$eq[0],$eq[2],$eq[1]]|branch_environment(env;true)["ряд"].minimum==5) and
  ($eq|branch_environment(env;false)==env) and
  ($eq|.[2]+=[6]|branch_environment(env;true)==env) and
  ($eq|.[2][2]=["переменная","адрес"]|branch_environment(env;true)==env) and
  ($eq|.[0]="меньше"|branch_environment(env;true)==env)' >/dev/null
attention_graph "$attention" восстановить | jq -e -L fuma 'include "вызовы";
  [input_requirements[]|select(.path==[2])|.path=[]] as $cell |
  def accepts($items): try (check_input($cell;["массив",$items])|true) catch false;
  (translation_check.root=="conditional") and
  (($cell|map(del(.nested)))==[{path:[],kind:"массив",minimum:0,shapes:[["массив"]]}]) and
  def record($a;$b): accepts([["массив",["целое","целое",$a,$b,"целое"]]]);
  record(["массив",[]];"целое") and
  (record("целое";"целое")|not) and
  (record(["массив",[]];["массив",[]])|not) and
  (record(["массив",["целое",["массив",[]],"целое","целое"]];"целое")|not) and
  # Сдвиг чтения переносит требование вместе с ним. Совмещение с целым
  # и выход за длину записи не дают статической гарантии.
  ([paths(arrays) as $p | select(getpath($p)==["путь",["переменная","запись"],2]) | $p] as $reads |
   ($reads|length)==1 and (. as $original | all(range(6); . as $i |
    $original | setpath($reads[0]+[2];$i) |
    if $i==3 or $i==5 then translation_check.root=="dynamic"
    else translation_check.root=="conditional" and
      any(input_requirements[] | select(.path==[2]) | .nested[]?;
        .outer==1 and .index==0 and any(.rule.nested[]?;
          .outer==5 and .index==$i and .rule.kind=="массив"))
    end))) and
  (accepts([["массив",["целое","целое","целое","целое"]]])) and
  (accepts([["массив",["целое","целое","целое","целое","целое","целое"]]])) and
  accepts([]) and accepts([["массив",[]]]) and accepts(["целое","целое"]) and
  (accepts(["целое"])|not) and
  ((."шаги"[0]."аргументы"."граф"."переменные"[6]."значение"[1][2]=2) |
    any(input_requirements[]; .path==[2] and .minimum>=1))' >/dev/null
for name in восстановить использовать-резерв направить-внимание согласовать-прогноз; do
    attention_graph "$attention" "$name" | jq -e -L fuma --arg name "$name" '
      include "вызовы";
      (if $name=="восстановить" then [2,0]
       elif $name=="согласовать-прогноз" then []
       else [0,2] end) as $prefix |
      graph_requirements(true;local_signatures(true)) |
      all(.[]; (.path[:($prefix|length)]!=$prefix or (.path|length)<=($prefix|length) or
        ($name=="согласовать-прогноз" and .path[0]>=3)))' >/dev/null
done
# Независимые ожидания для статического вывода и проверок в коде ARM64.
translator=Приложения/FUMA/Симуляторы/ARM64/выпустить-граф-json-a64.mjs
jq -ne -L fuma 'include "вызовы";
  def doc($r): {"определения":[],"шаги":[{"аргументы":{"граф":{"схема":"fuma.граф-JSON.2","переменные":[],"результат":$r}}}]};
  def call($body;$arg):
    doc(["вызвать","место","пример",1,$arg]) |
    ."определения"=[{"идентификатор":"пример","версия":1,"вход":"JSON","выход":"целое","граф":(doc($body)."шаги"[0]."аргументы"."граф")}];
  ["переменная","вход"] as $x |
  ["путь",$x,"число"] as $field |
  def plus($v): ["сложить",$v,1];
  def bind($name;$value): ."шаги"[0]."аргументы"."граф"."переменные"+=[{"имя":$name,"значение":$value}];
  ["переменная","пакет"] as $box |
  ["переменная","копия"] as $copy |
  ["путь",$x,"а"] as $a | ["путь",$x,"б"] as $b |
  def choice($l;$r): ["если",["путь",$x,"флаг"],$l,$r];
  choice({"число":$a};{"число":$b}) as $pair |
  (doc(choice(plus($a);plus($b)))|shape_signature) as $both |
  (reduce range(24) as $i ({"пакет":($pair|resolve_argument({"вход":[]};[]))};
     . as $env | ."пакет"=(choice($box;$box)|resolve_argument($env;[]))) |
   (."пакет".options|length)==2) and
  all((call(plus($field);$pair),
       (call(plus($field);$box)|bind("пакет";$pair)),
       (call(plus($x);["путь",$box,"число"])|bind("пакет";$pair)),
       (call(plus($x);$copy)|bind("пакет";$pair)|bind("копия";["путь",$box,"число"])),
       (call(plus($x);$box)|bind("пакет";choice($b;$a))),
       (call(plus($x);["путь",$box,0])|bind("пакет";choice(["массив",$a];["массив",$b]))));
    shape_signature==$both and translation_check.root=="conditional") and
  (call(plus($field);$box)|bind("пакет";choice({"число":$a};{"число":"а"}))|
    translation_check.root=="dynamic") and
  (doc(plus($x))|shape_signature) as $direct |
  all(((call(plus($x);["путь",$box,"число"])|bind("пакет";{"число":$x})),
       (call(plus($x);$copy)|bind("пакет";["массив",0,{"число":$x}])|bind("копия";["путь",$box,1,"число"])),
       (call(plus($field);["путь",$box,0])|bind("пакет";["массив",{"число":$x}])),
       (call(plus($field);$copy)|bind("пакет";["массив",{"число":$x}])|bind("копия";["путь",$box,0])),
       (doc(plus(["путь",$box,"число"]))|bind("пакет";{"число":$x})),
       call(plus($x);["путь",{"число":$x},"число"]));
    shape_signature==$direct) and
  all((["путь",$box,"0"],["путь",$box,1],["путь",$box,-1]);
    call(plus($x);.) | bind("пакет";["массив",$x]) | translation_check.root=="dynamic") and
  all(((call(plus($field);$box)|bind("пакет";{"число":$x})),
       (call(plus($field);$copy)|bind("пакет";{"число":$x})|bind("копия";$box)),
       (call(plus(["путь",$x,0,"число"]);$copy)|bind("пакет";{"число":$x})|bind("копия";["массив",$box])));
    shape_signature==$direct) and
  (call(plus($field);$box) | bind("пакет";{"число":$x}) |
   ."шаги"[0]."аргументы"."граф"."результат" |= ["отобразить",["массив",{"число":1}],"пакет",.] |
   input_requirements==[]) and
  (call(plus($field);$box) | bind("ч";$x) | bind("пакет";{"число":["переменная","ч"]}) |
   ."шаги"[0]."аргументы"."граф"."результат" |= ["отобразить",["массив",1],"ч",.] |
   input_requirements==[{path:[],kind:"целое"}]) and
  (call(plus($field);$box) | bind("пакет";{"число":"а"}) | translation_check.root=="dynamic") and
  all((call(plus($x);$x),
       call(plus(["путь",$x,0]);["массив",$x]),
       call(plus($field);{"число":$x,"метка":"а"}),
       call(plus(["путь",$x,0,"число"]);["массив",{"число":$x}]),
       call(plus(["путь",$x,"пара",1]);{"пара":["массив",0,$x]}));
    shape_signature==$direct and translation_check.root=="conditional") and
  (call(plus($field);{"число":$field})|shape_signature==(doc(plus($field))|shape_signature)) and
  (call(plus($field);{"число":2})|translation_check.status=="checked") and
  all(({},{"число":"а"},["массив",2]);call(plus($field);.)|translation_check.root=="dynamic")' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def doc($r): {"определения":[],"шаги":[{"аргументы":{"граф":{"схема":"fuma.граф-JSON.2","переменные":[],"результат":$r}}}]};
  ["переменная","вход"] as $x |
  ["сложить",$x,1] as $plus |
  (doc(["путь-или-null",["массив",$plus],0]) as $direct |
   doc(["путь-или-null",["массив",["переменная","ч"]],0]) |
   ."шаги"[0]."аргументы"."граф"."переменные"=[{"имя":"ч","значение":$plus}] |
   shape_signature==($direct|shape_signature)) and
  all((["путь",["массив",$plus],0],
       ["путь-или-null",["массив",$plus],0],
       ["путь-или-null",["массив"],0,$plus]);
    doc(.) | input_requirements==[{path:[],kind:"целое"}] and (translation_check.root=="conditional")) and
  (doc(["путь-или-null",$x,2])|input_requirements==[]) and
  (doc(["отобразить",$x,"а",1])|input_requirements==[{path:[],kind:"массив",minimum:0}]) and
  (doc(["если",["меньше",$x,1],$plus,1])|input_requirements==[{path:[],kind:"целое"}])' >/dev/null
jq -ne -L fuma 'include "покрытие-типов";
  def row($r;$n;$k;$c): {definitions:[range($n)],translation:{root:$r,count:$k,closed:$c,status:(if $r=="checked" and $k==$n then "checked" else "dynamic" end)}};
  [row("checked";1;1;1),row("conditional";2;1;0),row("dynamic";1;1;0)] as $rows |
  ($rows|type_coverage|
    .localSignatures=={count:3,total:4,percent:75} and .closedLocalResults.percent==25 and
    .allLocalSignatures.percent==66.7 and .inferredRoots.count==2 and
    .conditionalRoots.count==1 and .dynamicRoots.count==1 and .checkedGraphs.percent==33.3) and
  ($rows | .[0,2].declaredContract={verified:true,cases:1} | type_coverage |
    .coveredRoots=={count:3,total:3,percent:100} and .contractOnlyRoots.count==1 and
    .inferredRoots.count==2 and .checkedGraphs.count==1) and
  ($rows | type_coverage | .coveredRoots==.inferredRoots and .contractOnlyRoots.count==0) and
  (all((null,{verified:false,cases:1},{verified:true,cases:0},{verified:true,cases:1.5});
    . as $bad | (try ($rows|.[2].declaredContract=$bad|type_coverage) catch null)==null)) and
  ([row("dynamic";0;0;0)]|type_coverage|.localSignatures.percent==null) and
  ((try ([row("dynamic";1;2;0)]|type_coverage) catch null)==null) and
  ((try ([row("dynamic";2;1;2)]|type_coverage) catch null)==null)' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def read_at($a;$i): ["путь-или-null",["переменная","a"],$i]|infer_kind({a:$a};true);
  {minimum:1,element:"целое",positions:{}} as $a |
  ["варианты-массива",[[],["целое"],["строка"]]] as $v |
  ["массив",["целое","целое"]] as $pair |
  ["варианты-массива",[[],[$pair,$pair]]] as $samples |
  (["путь-или-null",["переменная","a"],0,1]|infer_kind({a:$samples};true)=={"одинИз":["пусто","целое"]}) and
  (read_at($a;1)=={"одинИз":["пусто","целое"]}) and
  (read_at($a;0)=="целое") and
  (read_at($a;-1)=="пусто") and
  (read_at($v;0)=={"одинИз":["пусто","строка","целое"]}) and
  (read_at($v;1)=="пусто") and
  (read_at($v;-1)=="пусто") and
  ((try (["путь",["переменная","a"],1]|infer_kind({a:$a};true)) catch null)==null) and
  ((try read_at({minimum:0,positions:{}};0) catch null)==null)' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def check: infer_kind({};true);
  (["путь-или-null",["массив",{"a":7}],0,"a"]|check=="целое") and
  (["путь-или-null",{"a":7},"b",0]|check=="пусто") and
  (["путь-или-null",["массив"],0,1]|check=="пусто") and
  (["путь-или-null",["массив",1],-1]|check=="пусто") and
  (["путь-или-null",["массив",["null"]],0,1]|(try check catch null)==null) and
  (["путь-или-null",["массив"],0,["сложить",1,"а"]]|(try check catch null)==null) and
  (["путь-или-null",["переменная","x"],0]|(try infer_kind({x:{minimum:0,positions:{}}};true) catch null)==null) and
  (["путь",["массив"],0]|(try check catch null)==null)' >/dev/null
jq -ne -L fuma 'include "вызовы";
  def doc($r): {"определения":[],"шаги":[{"аргументы":{"граф":{"схема":"fuma.граф-JSON.2","переменные":[],"результат":$r}}}]};
  def verdict: doc(.)|translation_check;
  (["сложить",["переменная","вход"],1]|verdict|.status=="dynamic" and .root=="conditional") and
  (["переменная","вход"]|verdict|.status=="dynamic" and .root=="dynamic" and .count==0 and .reason.partialResult=="любое") and
  (["массив",1,"текст"]|verdict|.status=="checked" and .root=="checked" and .count==0 and (has("reason")|not)) and
  (["массив",1,["переменная","вход"]]|verdict|.root=="dynamic" and .reason.partialResult==["массив",["целое","любое"]]) and
  (["сложить",1,"текст"]|verdict|.status=="dynamic" and .root=="dynamic" and has("reason")) and
  (doc(["переменная","вход"]) | ."определения"=[{"идентификатор":"пример","версия":1,
    "вход":"целое","выход":"целое","граф":."шаги"[0]."аргументы"."граф"}] |
    (translation_check|.status=="dynamic" and .count==1 and .root=="dynamic") and
    (."шаги"[0]."аргументы"."граф"."результат"=["вызвать","место","пример",1,1] |
      translation_check|.status=="checked" and .count==1 and .root=="checked"))' >/dev/null
# Логические значения и null допустимы в данных. В выражениях нужны операторы.
literal_graph() {
  attention_graph "$attention" восстановить | jq --argjson expr "$1" '
    ."определения"=[] |
    ."шаги"[0]."аргументы"."граф"+={"переменные":[],"результат":["массив",$expr,["ложь"],["null"]]}' |
    node "$translator" /dev/stdin <(echo '[{"вход":[true,false,null],"ожидание":[true,false,null]}]') --тесты-fuma
}
for literal in true false null; do
  if reason=$(literal_graph "$literal" 2>&1); then
    echo "Транслятор принял литерал $literal без оператора" >&2
    exit 1
  fi
  [[ "$reason" == *"В выражении нужен явный оператор литерала"* ]]
done
literal_graph '["истина"]' >/dev/null
# Проверка диапазона не должна скрывать несовместимость типа индекса.
index_graph() {
  attention_graph "$attention" восстановить | jq '
  ."определения"=[."определения"[0] |
    ."граф"+={"переменные":[],"результат":["путь",["массив",1,2],["переменная","вход"]]} |
    ."вход"="массив" | ."выход"="целое"] |
  ."шаги"[0]."аргументы"."граф"+={"переменные":[],"результат":["вызвать","выбор",."определения"[0]."идентификатор",1,["переменная","вход"]]}'
}
index_graph | jq -e -L fuma 'include "вызовы";
  (translation_check | .status=="conflict" and (.reason|startswith("Тело противоречит типу входа"))) and
  (. as $doc | all("целое","JSON"; . as $arg | $doc |
    ."определения"[0]."вход"=$arg | translation_check.status=="dynamic"))' >/dev/null
if reason=$(index_graph | node "$translator" /dev/stdin <(echo '[{"вход":[],"ожидание":1}]') --тесты-fuma 2>&1); then
  echo 'Транслятор принял массив в качестве индекса' >&2
  exit 1
fi
[[ "$reason" == *"Тело противоречит типу входа определения"* ]]
emit_identity() {
  attention_graph "$attention" опубликовать | jq --arg name "$1" --arg out "$2" --arg prefix "${3-}" '
    ."определения"=[."определения"[0] |
      ."граф"+={"переменные":[],"результат":["переменная","вход"]} |
      ."вход"=$name | ."выход"=$out] |
    if $prefix=="dynamic" then ."определения" |= ([.[0]|."идентификатор"="a"|."вход"="JSON"]+.) else . end |
    ."шаги"[0]."аргументы"."граф"=."определения"[0]."граф"' |
    node "$translator" /dev/stdin <(echo '[{"вход":null,"ожидание":null}]') --тесты-fuma
}
if reason=$(emit_identity null целое dynamic 2>&1); then
  echo 'Транслятор принял null вместо целого' >&2
  exit 1
fi
[[ "$reason" == *"Неверный тип выхода определения"* ]]
# JSON допускает целое. Без доказательства оставляем проверку на исполнение.
emit_identity JSON целое | grep -F 'input.kind != INT) return graph_error(GRAPH_OUTPUT_TYPE_ERROR)' >/dev/null
while read -r name kind tag; do
  jq -L fuma -ne --arg name "$name" --arg kind "$kind" 'include "вызовы"; ($name|interface_kind)==$kind' >/dev/null
  emit_identity "$name" "$name" |
    awk -v tag="$tag" '
      /Value graph_main_local_0\(Value input\) {/ {active=1}
      /^}/ {active=0}
      active && index($0, tag=="JSON" ? "input.kind > OBJECT" : "input.kind != " tag) {
        if (/GRAPH_INPUT_TYPE_ERROR/) i++
        if (/GRAPH_OUTPUT_TYPE_ERROR/) o++
      }
      END {exit !(i==1 && o==1)}'
done <<'TYPES'
null пусто NIL
целое целое INT
логическое логическое BOOL
объект объект OBJECT
массив массив ARRAY
строка строка TEXT
JSON JSON JSON
TYPES

# У массива неизвестной длины сохраняется только доказанная часть формы.
attention_graph "$attention" опубликовать | jq -L fuma -e '
  include "вызовы";
  def check($edit): try (binding_edit($edit)|"принято") catch .;
  ([check(["снимок",["массив",0,0,["массив"]]]),
    check(["снимок",["путь",["переменная","вход"],5]]),
    check(["адрес",["путь",["переменная","вход"],5]]),
    check(["адрес",["переменная","начало"]])] ==
    ["Индекс за границей массива","Усилено требование к входу []",
     "Усилено требование к входу []","принято"]) and
  def read($p):
    ."шаги"[0]."аргументы"."граф"."результат" |= (["путь",.,1]+$p) | linked_audit;
  (linked_audit | .stage=="типизация" and (has("signature")|not) and
    .partial.result[1][1].minimum==4 and .partial.result[1][1].positions["3"].minimum==0) and
  (read([0]).signature.result=="целое") and
  (read([2,2]).signature.result=="целое") and
  (read([4]).reason.reason=="Индекс вне гарантированной части входа") and
  (read([3,0]).reason.reason=="Индекс вне гарантированной части входа") and
  (["массив",["целое","строка"]]|within_shape({minimum:2,positions:{"1":"целое"}})|not) and
  (["массив",["целое"]]|within_shape({minimum:1,positions:{},element:"строка"})|not) and
  # Сохраняем добавление и чтение, сравниваем их целочисленные результаты.
  def index_check:
    ."шаги"[0]."аргументы"."граф"."результат" |=
      ["если",.[1],["если",.[2][1],["длина",.[2][2][2][4]],.[2][3][1]],0] |
    linked_audit;
  def reject: index_check.reason.reason=="Не доказан диапазон индекса";
  def change($path;$value):
    (."шаги"[0]."аргументы"."граф"."переменные"[] | select(."имя"=="отбор")."значение") |= setpath($path;$value);
  (index_check.signature.result=="целое") and
  (change([1,2];-1)|reject) and
  (change([3,1,1];["переменная","конец"])|reject) and
  (."шаги"[0]."аргументы"."граф"."результат"[2][1][2]=0|reject) and
  (."шаги"[0]."аргументы"."граф"."результат"[2][3][1][1][1][1]=["переменная","запрос"]|reject) and
  # Изолируем чтение третьего поля от независимого вычисляемого индекса.
  def guarded:
    ."шаги"[0]."аргументы"."граф"."результат" |=
      ["если",.[1],["длина",["путь",["переменная","отбор"],2]],0] |
    linked_audit;
  (guarded.signature.result=="целое") and
  ((."шаги"[0]."аргументы"."граф"."переменные"[] |
    select(."имя"=="отбор")."значение"[3][2][1])=1 |
    guarded.reason.reason=="Индекс доступен не во всех ветвях") and
  (input_requirements|any(.path==[0,3] and .kind=="массив"))' >/dev/null
jq -L fuma -ne 'include "вызовы";
  def kind: try infer_kind({"вход":{minimum:2,positions:{}}};true) catch .;
  ["соединить-массивы",["массив","а"],["переменная","вход"],["массив",7]] as $array |
  ["индекс-равных",$array] as $indices |
  ($array|kind=={minimum:4,positions:{"0":"строка"}}) and
  (["длина",$array]|kind=="целое") and
  (["путь",$array,0]|kind=="строка") and
  (["путь",$array,3]|kind=="любое") and
  (["путь",$indices,3]|kind=="целое") and
  (["путь",$indices,4]|kind=="Индекс вне гарантированной части входа")' >/dev/null

# Сохранение порядка и длины. На 51 позиции последний допустимый индекс равен 50.
attention_graph "$attention" сжать-разделение | jq -L fuma -e '
  include "вызовы";
  def kind: try infer_kind({};true) catch .;
  (linked_audit.signature.result==["варианты-массива",[[],["целое","целое","целое"]]]) and
  ((."шаги"[0]."аргументы"."граф"."переменные"[]|select(."имя"=="код")."значение"[2])=51 |
    linked_audit.reason.reason=="Индекс за границей массива") and
  (["соединить-массивы"]|kind==["массив",[]]) and
  (["соединить-массивы",["массив",1],["массив","а"]]|kind==["массив",["целое","строка"]]) and
  (["индекс-равных",["массив"]]|kind==["массив",[]]) and
  (["индекс-равных",["массив",1,"а"]]|kind==["массив",["целое","целое"]]) and
  (["индекс-равных",0]|kind=="Нужна точная форма массива для индексов равных") and
  (["соединить-массивы",0]|kind=="Нужна точная форма соединяемого массива") and
  (["соединить-массивы",range(65)]|kind=="Нужно не более 64 массивов")' >/dev/null

# Обмен сохраняет равенство только для связанной пары.
jq -L fuma -e 'include "вызовы"; include "проверка-прежнего-допуска";
  ["переменная","вход"] as $in |
  (."шаги"[0]."аргументы"."граф"|."переменные"=[]) as $empty |
  def swap($arg): ["вызвать","связь","обмен",1,$arg];
  ."определения"=[{"идентификатор":"обмен","версия":1,"вход":"массив","выход":"массив",
    "граф":($empty|."результат"=["массив",["путь",$in,1],["путь",$in,0]])}] |
  ."шаги"[0]."аргументы"."граф"=($empty|
    ."переменные"=[{"имя":"пара","значение":["массив",$in,$in]}] |
    ."результат"=swap(["переменная","пара"])) |
  ["массив",$in,0] as $other |
  (
    ."шаги"[0]."аргументы"."граф"."переменные" |=
      ([{"имя":"ноль","значение":0},{"имя":"ссылка","значение":["массив"]}]+.) |
    ["переменная","ссылка"] as $v |
    {target:[."идентификатор",."версия"],
     cases:[{"вход":0,"ожидание":[0,0]},{"вход":"а","ожидание":["а","а"]},
       {"вход":{"х":[true,null]},"ожидание":[{"х":[true,null]},{"х":[true,null]}]}],
     compound:[["ссылка",["массив"],$in],["пара",["массив",$in,$in],["массив",$v,$v]]]} as $p |
    tojson as $raw |
    def check($plan): try ($raw|constructor_source($raw;$plan)|fromjson|"принято") catch .;
    ($p|.cases=.cases[:1]|.contract={"вход":"целое","выход":["массив",["целое","целое"]]}|.preserveInputs=true) as $exact |
    [check($p),check($p|.cases=.cases[:1]|.compound[0][2]=["переменная","ноль"]),
     check($p|.cases[1]."ожидание"=[0,0]),check($exact),
     check($exact|.compound[0][2]=["переменная","ноль"])] |
    .==["принято","Сменился источник формы результата","Неверный тип ожидания",
        "принято","Сменился источник формы результата"]
  ) as $compoundParameter |
  (
    ."шаги"[0]."аргументы"."граф"."переменные" |= ([{"имя":"ноль","значение":0},{"имя":"ссылка","значение":$in}]+.) |
    def change($name;$strict):
      ["переменная",$name] as $v |
      try (binding_edit(["пара",["массив",$v,$v]];$strict)|"принято") catch .;
    [(try dependent_signature.result catch .), change("ноль";false),change("ссылка";true),change("ноль";true),exact_result("строка"),exact_result("целое")] |
    {fromInput:[],parameter:true} as $t |
    .==[["массив",[$t,$t]],"Сменился источник формы результата","принято",
        "Сменился источник формы результата",["массив",["строка","строка"]],["массив",["целое","целое"]]]
  ) as $parametric |
  [result_equalities,
   (."шаги"[0]."аргументы"."граф"."результат"=swap($other)|result_equalities),
   (try (binding_edit(["пара",$other])|"принято") catch .)] |
  $compoundParameter and $parametric and .==[[[0,1]],[],"Не доказано равенство полей результата [0,1]"]' fuma/packages/источники-состояния/два-вклада/стоимость-свойств.fuma >/dev/null

# Для каждого набора значений сравниваем выборку с прямым чтением.
jq -L fuma -ne 'include "вызовы";
  def triple($n): [range(3) as $i|($n/pow(3;$i)|floor)%3];
  def classes: to_entries|group_by(.value)|map(select(length>1)|map(.key))|sort;
  all(range(27); triple(.) as $values |
    all(range(27); triple(.) as $indices |
      ($indices|projected_groups($values|classes)|sort)==
      ([$indices[] as $i|$values[$i]]|classes)))' >/dev/null

# Гарантии выходных полей передаются через вызовы по точной версии.
jq -L fuma -e 'include "вызовы";
  def call($id;$v;$arg): ["вызвать","связь",$id,$v,$arg];
  ["переменная","вход"] as $in |
  ."шаги"[0]."аргументы"."граф" as $graph |
  ($graph|."переменные"=[]) as $empty |
  def node($name;$v;$g):
    {"идентификатор":$name,"версия":$v,"вход":"целое","выход":"массив","граф":$g};
  ."определения"=[
    node("передача";1;($empty|."результат"=call("цена";1;$in))),
    (node("константа";1;($empty|."результат"=["массив",0,1]))|."вход"="массив"),
    node("цена";2;($empty|."результат"=["массив",$in,1])),
    node("цена";4;($empty|."результат"=["массив",$in,$in])),
    node("цена";1;($empty|."результат"=["массив",$in,$in]))] |
  ."шаги"[0]."аргументы"."граф"=($empty|
    ."переменные"=[{"имя":"ответ","значение":call("передача";1;$in)}] |
    ."результат"=["переменная","ответ"]) |
  def replace($e): ."шаги"[0]."аргументы"."граф"."переменные"[0]."значение"=$e;
  [linked_audit.stage,result_equalities,
   (replace(call("константа";1;["массив",$in,$in]))|result_equalities),
   (replace(call("цена";3;$in))|result_equalities),
   (try (binding_edit(["ответ",call("цена";4;$in)];true)|"принято") catch .),
   (try (binding_edit(["ответ",call("цена";2;$in)])|"принято") catch .)] |
  .==["проверено",[[0,1]],[],[],"принято","Не доказано равенство полей результата [0,1]"]' fuma/packages/источники-состояния/два-вклада/стоимость-свойств.fuma >/dev/null

# Две связки одного источника в копии графа. Правка проверяется целиком.
jq -L fuma -e 'include "вызовы"; include "проверка-прежнего-допуска";
  ["переменная","одинаковые"] as $a | ["переменная","разные"] as $b |
  ["переменная","копия"] as $c | ["переменная","основа"] as $d |
  ."шаги"[0]."аргументы"."граф" |= (
    ."переменные"+=[{"имя":"основа","значение":$a},{"имя":"копия","значение":$a}] |
    ."результат"[1]=$d | ."результат"[4]=$c) |
  (
    def choose($yes;$no): ["если",["равно",["переменная","вход"],0],$yes,$no];
    def result($e): ."шаги"[0]."аргументы"."граф"."результат"=$e;
    ["массив",$d,$c,$a,$b] as $left |
    ["массив",$b,$b,$a,$b] as $right |
    result(choose($left;$right)) |
    [result_equalities,
     (try (binding_edit(["копия",$b];true)|"принято") catch .),
     (result(choose($left;["массив",$a,$b]))|result_equalities),
     (result(choose($left;choose($right;["массив"])))|result_equalities),
     (."шаги"[0]."аргументы"."граф" |=
       (."переменные"+=[{"имя":"выбор","значение":."результат"}] |
        ."результат"=["переменная","выбор"]) | result_equalities)] |
    .==[[[0,1]],"Не доказано равенство полей результата [0,1]",[],[],[[0,1]]]
  ) as $branches |
  {target:[."идентификатор",."версия"],cases:[{"вход":0,"ожидание":[[0,0],[0,0],[0,0],[0,0]]}],
   compound:[["основа",$a,$b],["копия",$a,$b]]} as $plan |
  def outcome(f): try (f|"принято") catch .;
  [outcome(binding_edit(["копия",$b];true)),
   outcome(compound_session($plan)),
   outcome(compound_session($plan|.compound[1][2]=$d)),
   outcome(compound_session($plan|.compound[1][2]=["массив",0,0]))] |
  $branches and (.==["Не доказано равенство полей результата [0,3]","принято","принято",
      "Не доказано равенство полей результата [0,3]"])' fuma/packages/источники-состояния/два-вклада/стоимость-свойств.fuma >/dev/null

# Все 729 пар троек из трёх источников. Эталон сравнивает позиции попарно.
jq -ne -L fuma 'include "вызовы";
def sample($n):
  [range(3) as $i|($n/pow(3;$i)|floor)%3];
def vector($v): ["массив"]+[$v[]|["переменная",tostring]];
def test($a;$b):
  {"шаги":[{"аргументы":{"граф":{"схема":"fuma.граф-JSON.2",
   "переменные":[range(3)|{"имя":tostring,"значение":.}],
   "результат":["если",["равно",["переменная","вход"],0],vector($a),vector($b)]}}}]} |
  result_equalities as $facts |
  all(range(3); . as $i | all(range(3); . as $j |
    $i==$j or (any($facts[];index($i)!=null and index($j)!=null)==
      ($a[$i]==$a[$j] and $b[$i]==$b[$j]))));
all(range(27);sample(.) as $a | all(range(27);test($a;sample(.))))' >/dev/null

# Повторное чтение одного пути через связку, другой индекс и динамический путь.
jq -L fuma -ne '
  include "вызовы";
  ["переменная","вход"] as $in |
  ["путь",$in,0] as $first |
  ["переменная","поле"] as $alias |
  {"схема":"fuma.граф-JSON.2","переменные":[{"имя":"поле","значение":$first}],
   "результат":["массив",$first,$alias,["путь",$in,1],["путь",$in,$alias]]} |
  equal_fields==[{at:["результат"],fields:[0,1]}]' >/dev/null
jq -L fuma -e 'include "вызовы";
  ."шаги"[0]."аргументы"."граф" |
  equal_fields==[{at:["результат",3,4,1],fields:[1,2,3]}]' "$attention/порог-после-ответа.fuma" >/dev/null

linked_inputs | jq -se -L fuma 'include "вызовы"; map(select(.source|endswith("/проверить-улучшение-журнала.fuma")))| if length==1 then .[0].graph else error("Нужен один граф проверки журнала") end |local_signatures as $k |
  ($k[["входы-адреса-3",1]|tojson].result) as $inputs |
  ($k[["ответы-адреса-3",1]|tojson].result) as $answers |
  ["объект",{"входы":$inputs,"ответы":$answers}] as $stage |
  def infer: graph_kind({"вход":["объект",{"до":$stage,"после":$stage}]};$k);
  (translation_check.root=="conditional") and
  ([input_requirements[] | select(.path[1]=="ответы")] | sort_by(.path)==[
    {path:["до","ответы"],kind:"массив",minimum:0},
    {path:["после","ответы"],kind:"массив",minimum:0}]) and
  (."шаги"[0]."аргументы"."граф"."переменные"[] |=
    (if ."имя"=="номера" then ."значение"+=[22] else . end) |
    translation_check.root=="dynamic") and
  (walk(if type=="array" and .[0]=="длина" and (.[1]|type)=="array" and .[1][0]=="путь"
        then .[1][-1]="другие" else . end) | translation_check.root=="dynamic") and
  (walk(if type=="array" and .[0]=="равно" and (.[1]|type)=="array" and .[1][0]=="длина"
        then [.[0],.[2],.[1]] else . end) | translation_check.root=="conditional") and
  ($answers[1]|length)==22 and
  (infer==["варианты-массива",[[],["целое"]]]) and
  (."шаги"[0]."аргументы"."граф"."переменные"[] |=
    (if ."имя"=="номера" then ."значение"+=[22] else . end) |
    try (infer|false) catch .=="Диапазон индекса выходит за таблицу")' >/dev/null
linked_inputs --контракты | jq -L fuma -nce 'include "вызовы"; include "проверка-прежнего-допуска";
  def swap_equalities:
    def operand: type=="number" or
      (type=="array" and length==2 and (.[0]|IN("переменная","длина")));
    walk(if type=="array" and length==3 and .[0]=="равно" and
            (.[1]|operand) and (.[2]|operand) and
            ((.[1]|type)=="array" or (.[2]|type)=="array")
         then ["равно",.[2],.[1]] else . end);
  def evidence:
    {translation:translation_check,requirements:[try {result:input_requirements} catch {failure:.}]};
  inputs |
  # Тождественное преобразование тоже обратимо. Проверяем сам факт перестановки.
  if (["равно",0,["переменная","i"]]|swap_equalities)!=["равно",["переменная","i"],0]
  then "Не переставлено равенство с числом слева\n" | halt_error(1)
  else . end |
  .graph as $original | ($original|swap_equalities) as $copy |
  if ($copy|swap_equalities)!=$original
  then ("Повторная перестановка не восстановила граф " + .source + "\n") | halt_error(1)
  else . end |
  if $original!=$copy and ($original|evidence)!=($copy|evidence)
  then ("Перестановка равенств изменила вывод типов или требования входа в " + .source + "\n") | halt_error(1)
  else . end |
  if has("legacyPlan") then .legacyPlan as $plan | del(.legacyPlan) |
    .declaredContract=(.graph|verify_creation_plan($plan))
  elif has("plan") then .plan as $plan | del(.plan) |
    .declaredContract=(.graph|verify_creation_plan_after_input_check($plan)) else . end' |
# Учитываются также вызовы в телах выпущенных правил. Строки объявлений не являются вызовами.
audit_inputs fuma | jq -L fuma -es --rawfile generated fuma/правила-типов.jq --rawfile reserve fuma/резерв.jq --rawfile release fuma/выпуск-типизации.sh.inc --rawfile manual <(cat fuma/вызовы.jq; grep '^  ' fuma/правила-типов.jq) '
  include "покрытие-типов";
  if length==0 or (map(.source)|unique|length)!=length then error("Пустой или повторный набор")
  elif any(.[]; .translation.root=="dynamic" and .translation.reason==null) then error("Не указана причина динамического результата")
  elif any(.[]; .translation.status=="conflict") then error("Противоречие типов при выпуске ARM64")
  elif any(.[]; .stage=="проверено" and (.translation.root|IN("checked","conditional")|not))
  then error("Расхождение вывода корневого типа при выпуске ARM64")
  elif any(.[]; .stage=="типизация" and (has("dependent")==has("dependentFailure")))
  then error("Нужна зависимая сигнатура или причина отказа")
  else {total:length,coverage:type_coverage,migration:migration($generated;$manual;($reserve+"\n"+$release)),counts:(group_by(.stage)|map({key:.[0].stage,value:length})|from_entries),graphs:.} end'
