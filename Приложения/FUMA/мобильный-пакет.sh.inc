# Состав фиксируется до переключения ссылки. Проверяем только известные пути.
mobile_manifest() (
    cd "$1" || exit 1
    case "$2" in
        iOS|visionOS)
            shasum -a 256 комплект.sha256 {release,test}.app/{FUMA,Info.plist,комплект.sha256} ;;
        Android) shasum -a 256 комплект.sha256 FUMA.apk ;;
        *) exit 64 ;;
    esac
)
mobile_build() {
    local platform=$1 base="$HOME/Library/Application Support/FUMA/Builds" dir
    if dir=$(cd "$base/$platform" 2>/dev/null && pwd -P) &&
       [[ -s "$dir/запуск.sha256" ]] &&
       mobile_manifest "$dir" "$platform" | cmp -s - "$dir/запуск.sha256"; then
        printf '%s\n' "$dir"
        return 0
    fi
    echo "Нет проверенного пакета $platform. Выполните bash Приложения/FUMA/собрать-платформы.sh $platform" >&2
    return 66
}
