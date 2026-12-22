# Пути внутри отпечатка не зависят от расположения рабочего дерева.
sheet_payload=(graph.c drag.c 0.ppm 1.ppm 2.ppm)
sheet_window_graph() {
    node "$1/выпустить-граф-json-a64.mjs" \
        "$1/../../../../fuma/packages/текстовый-буфер/бустрофедон.fuma" \
        "$1/бустрофедон.json" --растр-окна
}
sheet_sources() (
    set -eo pipefail
    cd "$1"
    export LC_ALL=C
    shasum -a 256 ./*.h жест-листа.c.inc кадр-процесса.c картины.sh.inc \
        собрать-листы.sh состав-листов.sh.inc ПодготовкаШрифта.swift \
        ../../Операторы/Шрифт/Ресурсы/Canada1500-Regular.ttf \
        ../../../../fuma/packages/текстовый-буфер/картины.json
    # Захватываем все подключённые графы FUMA через их фактический выпуск.
    sheet_window_graph "$PWD" | shasum -a 256 | sed 's/  -$/  window.c/'
    bash ./выпустить-жест-листа.sh | shasum -a 256 | sed 's/  -$/  drag.c/'
)
sheet_manifest() {
    shasum -a 256 "${sheet_payload[@]}" inputs.sha256
}
check_sheet_sources() {
    sheet_sources "$1" | cmp -s - "$2" || {
        echo "Исходники FUMOS отличаются от комплекта листов. Нужна пересборка." >&2
        return 1
    }
}
