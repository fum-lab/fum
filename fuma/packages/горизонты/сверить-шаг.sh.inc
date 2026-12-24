step() {
    local actual compiled
    actual=$(printf %s "$1" | "$2" исполнить --определение "$graph" --вход текст |
        jq -er '."результат"."значение" | strings')
    compiled=$(printf %s "$1" | "$3" "$graph" граф)
    [[ -n $actual && $actual == "$compiled" ]] || exit 1
    printf %s "$actual"
}
