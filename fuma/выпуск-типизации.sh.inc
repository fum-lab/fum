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
    local -a files=()
    [[ $# == 0 || ( $# == 2 && -n $1 && -f $2 ) ]] || return 64
    rows=$(type_rules) || return 1
    while IFS=$'\t' read -r graph name mode; do
        files+=("fuma/packages/типизация/$graph.json")
        if [[ $graph == "${1-}" ]]; then
            files+=("$2")
            found=1
        else
            files+=("fuma/packages/типизация/$graph.fuma")
        fi
    done <<< "$rows"
    [[ $# == 0 || $found == 1 ]] || return 64
    jq -L fuma -rs --slurpfile registry "$type_registry" -f fuma/выпустить-правила-типов.jq "${files[@]}"
}
