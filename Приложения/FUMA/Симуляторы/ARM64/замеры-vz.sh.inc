# Bash time пишет измерение отдельно от stdout и stderr проверяемой команды.
fuma_a64_timed() {
    local phase=$1 scenario=$2 artifact=$3
    shift 3
    if [[ -z ${FUMA_A64_TIMINGS:-} ]]; then
        "$@"
        return
    fi
    local TIMEFORMAT
    printf -v TIMEFORMAT '%s\t%s\t%s\t%%3R\t%%3U\t%%3S' "$phase" "$scenario" "$artifact"
    { time "$@" 2>&3; } 3>&2 2>> "$FUMA_A64_TIMINGS"
}
