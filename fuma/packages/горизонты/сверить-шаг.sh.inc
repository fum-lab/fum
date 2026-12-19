step() {
    local actual compiled
    actual=$(printf %s "$1" | "$2" исполнить --определение "$graph" --вход текст |
        sed -n 's/.*"значение":"\([^"]*\)".*/\1/p')
    compiled=$(printf %s "$1" | "$3" "$graph" граф)
    [[ -n $actual && $actual == "$compiled" ]] || exit 1
    printf %s "$actual"
}
