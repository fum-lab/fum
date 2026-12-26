# Единый реестр задаёт порядок выпуска и стандартные проверки графов.
type_registry=fuma/реестр-типизации.json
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
    local rows graph name mode found=0
    local dispatch='def evaluate($id): if false then empty'
    local -a files=()
    [[ $# == 0 || ( $# == 2 && -n $1 && -f $2 ) ]] || return 64
    rows=$(type_rules) || return 1
    while IFS=$'\t' read -r graph name mode; do
        # Имена для вызова ограничены алфавитом реестра. Данные примеров остаются входом.
        dispatch+=" elif \$id==\"$graph\" then $name(.)"
        files+=("fuma/packages/типизация/$graph.json")
        if [[ $graph == "${1-}" ]]; then
            files+=("$2")
            found=1
        else
            files+=("fuma/packages/типизация/$graph.fuma")
        fi
    done <<< "$rows"
    [[ $# == 0 || $found == 1 ]] || return 64
    # Проверяем правила их собственным выпуском до выдачи первого байта.
    (
        local candidate
        candidate=$(mktemp -d "${TMPDIR:-/tmp}/fuma-rules.XXXXXXXX") || exit 1
        trap 'rm -f -- "$candidate/правила-типов.jq"; rmdir "$candidate"' EXIT
        jq -L fuma -rs --slurpfile registry "$type_registry" -f fuma/выпустить-правила-типов.jq "${files[@]}" > "$candidate/правила-типов.jq" || exit 1
        # Контрольная подмена намеренно ломает вывод. Её проверяет неизменённый анализатор.
        local analyzer="$candidate"
        if [[ $# == 2 ]]; then analyzer=fuma; fi
        jq -L "$analyzer" -L fuma -es --arg replacement "${1-}" 'include "вызовы"; include "правила-типов";
          '"$dispatch"' else error("Нет правила для примеров") end;
          def examples($id):
            all(.cases | to_entries[];
              if ([.value."вход" | evaluate($id)] == [.value."ожидание"]) then true
              else error("Расхождение результата, пример "+((.key+1)|tostring)) end);
          all(range(0;length;2) as $i |
            .[$i] as $plan | .[$i+1] |
            ."идентификатор" as $id |
            try (([graph_kind({"вход":$plan.contract."вход"};{})]|length==1) and
                 ($id==$replacement or
                  (([verify_creation_plan($plan).verified]==[true]) and ($plan|examples($id)))))
            catch error($id+": "+tostring); .)' "${files[@]}" >/dev/null || exit 1
        # Повторное свидетельство строится на текущем выпуске без кэша.
        # Подмена нужна только для отрицательных проверок анализатора.
        if [[ $# == 0 ]]; then
            jq -e -L "$candidate" -L fuma 'include "правила-типов";
              [.cases[]."вход"] as $masks |
              fuma_verify_mask_class([fuma_scalar_names,$masks,[$masks[]|fuma_mask_class(.)]])
            ' fuma/packages/типизация/класс-маски.json >/dev/null || {
                echo "Не подтверждено свидетельство класса маски" >&2
                exit 1
            }
        fi
        cat "$candidate/правила-типов.jq"
    )
}
