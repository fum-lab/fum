# Один проверенный выпуск для сборки и запуска листов в Apple VM.
release=7.4
kernel_version=7.4.0
archive_sha=59e4a4492710120c2bbbb4308a230137d40e5c3addfda656ef443153f02c5db6
check_release() {
    local latest
    latest=$(curl -fsSL --max-time 15 https://www.kernel.org/releases.json |
        jq -er '.latest_stable.version | select(test("^[0-9]+([.][0-9]+){1,2}$"))') || return 1
    [[ "$latest" == "$release" ]] || {
        echo "kernel.org сообщает $latest. Требуется обновить выпуск $release и хеш архива." >&2
        return 1
    }
}
check_image() {
    [[ -s "$1" ]] && LC_ALL=C grep -aFq "Linux version $kernel_version-fuma (" "$1" || {
        echo "Для Apple VM нужен образ Linux $kernel_version-fuma в $1" >&2
        return 1
    }
}
