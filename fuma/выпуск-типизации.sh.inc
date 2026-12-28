# Единый реестр задаёт порядок выпуска и стандартные проверки графов.
type_registry=fuma/реестр-типизации.json
type_directory=fuma/packages/типизация
type_rules() {
    jq -er '
      if type=="array" and length>0 and
         all(.[]; (.graph|test("^[а-яё0-9-]+\\z")) and
                  (.name|test("^fuma_[a-z0-9_]+\\z")) and
                  ((keys-["graph","name","custom"])==[]) and
                  ((has("custom")|not) or .custom==true)) and
         (unique_by(.graph)|length)==length and (unique_by(.name)|length)==length
      then .[] | [.graph,.name,(if .custom then "custom" else "standard" end)] | @tsv
      else error("Некорректный реестр типизации") end' "$type_registry"
}
# Для контрольной подмены передаются имя графа и файл.
emit_rules() {
    emit_registry verify_creation_plan "$@"
}
# Только для снимков, уже допущенных конструктором по правилам FUMA.
emit_rules_after_input_check() {
    [[ $# == 0 ]] || return 64
    emit_registry verify_creation_plan_after_input_check
}
emit_registry() {
    local verify=$1 extra= masks="$type_directory/класс-маски.json"
    shift
    case "$verify" in
        verify_creation_plan) extra='include "проверка-прежнего-допуска";' ;;
        verify_creation_plan_after_input_check) [[ $# == 0 ]] || return 64; masks=- ;;
        *) return 64 ;;
    esac
    local rows graph name mode found=0
    local dispatch='def evaluate($id): if false then empty'
    local -a files=()
    [[ $# == 0 || ( $# == 2 && -n $1 && -f $2 ) ]] || return 64
    rows=$(type_rules) || return 1
    while IFS=$'\t' read -r graph name mode; do
        # Имена для вызова ограничены алфавитом реестра. Данные примеров остаются входом.
        dispatch+=" elif \$id==\"$graph\" then $name(.)"
        files+=("$type_directory/$graph.json")
        if [[ $graph == "${1-}" ]]; then
            files+=("$2")
            found=1
        else
            files+=("$type_directory/$graph.fuma")
        fi
    done <<< "$rows"
    [[ $# == 0 || $found == 1 ]] || return 64
    # Конструктор передаёт пары одним потоком, план масок — через stdin.
    if [[ $verify == verify_creation_plan_after_input_check ]]; then files=(пары); fi
    # Проверяем правила их собственным выпуском до выдачи первого байта.
    (
        candidate=$(mktemp -d "${TMPDIR:-/tmp}/fuma-rules.XXXXXXXX") || exit 1
        trap 'rm -f -- "$candidate/правила-типов.jq"; rmdir "$candidate"' EXIT
        jq -L fuma -rs --slurpfile registry "$type_registry" -f fuma/выпустить-правила-типов.jq "${files[@]}" > "$candidate/правила-типов.jq" || exit 1
        # Контрольная подмена намеренно ломает вывод. Её проверяет неизменённый анализатор.
        local analyzer="$candidate" original=/dev/null
        if [[ $# == 2 ]]; then analyzer=fuma; original="$type_directory/$1.fuma"; fi
        jq -L "$analyzer" -L fuma -es --arg replacement "${1-}" --slurpfile original "$original" 'include "вызовы"; '"$extra"' include "правила-типов";
          '"$dispatch"' else error("Нет правила для примеров") end;
          def examples($id):
            all(.cases | to_entries[];
              if ([.value."вход" | evaluate($id)] == [.value."ожидание"]) then true
              else error("Расхождение результата, пример "+((.key+1)|tostring)) end);
          [range(1;length;2) as $j | .[$j] |
            if ."идентификатор"==$replacement then $original[0] else . end] as $graphs |
          [$graphs[] | [."идентификатор",."версия"]] as $keys |
          all(range(0;length;2) as $i |
            .[$i] as $plan | .[$i+1] |
            ."идентификатор" as $id |
            try ((all(."определения"[];
                    [."идентификатор",."версия"] as $key |
                    ($keys|index([$key])) as $slot |
                    ($slot!=null and fuma_check_rule_address([$key,$keys[:($i/2)],$slot,
                      ."граф",$graphs[$slot]."шаги"[0]."аргументы"."граф"]))) or
                  error("Не подтверждён адрес или граф правила")) and
                 ([local_signatures(true) as $known | definition_context($known) as $context |
                   graph_kind({"вход":$plan.contract."вход"};$context)]|length==1) and
                 ($id==$replacement or
                  ((['"$verify"'($plan).verified]==[true]) and ($plan|examples($id)))))
            catch error($id+": "+tostring); .)' "${files[@]}" >/dev/null || exit 1
        # Повторное свидетельство строится на текущем выпуске без кэша.
        # Подмена нужна только для отрицательных проверок анализатора.
        if [[ $# == 0 ]]; then
            jq -e -L "$candidate" -L fuma 'include "правила-типов";
              [.cases[]."вход"] as $masks |
              fuma_verify_mask_class([fuma_scalar_names,$masks,[$masks[]|fuma_mask_class(.)]])
            ' "$masks" >/dev/null || {
                echo "Не подтверждено свидетельство класса маски" >&2
                exit 1
            }
        fi
        cat "$candidate/правила-типов.jq"
    )
}
