# Общий сетевой контроль для бинарников Apple Simulator.
проверить_автономный_процесс() {
    local device=$1 binary=$2 documents=$3 log=$4 key value
    local runtime_env=()
    for key in SIMULATOR_ROOT IPHONE_SIMULATOR_ROOT DYLD_ROOT_PATH DYLD_SHARED_CACHE_DIR \
        CFFIXED_USER_HOME SIMULATOR_SHARED_RESOURCES_DIRECTORY; do
        value=$(xcrun simctl getenv "$device" "$key") || return
        [[ -n "$value" ]] || return 1
        runtime_env+=("$key=$value")
    done
    if /usr/bin/env "${runtime_env[@]}" "$binary" --автономный-повтор "$documents" 2>"$log"; then
        echo 'Контрольный процесс неожиданно лишён сети' >&2
        return 1
    fi
    grep -Fxq 'Автономный повтор: сетьДоступна' "$log" || return
    /usr/bin/sandbox-exec -p '(version 1) (allow default) (deny network*)' \
        /usr/bin/env "${runtime_env[@]}" "$binary" --автономный-повтор "$documents"
}
