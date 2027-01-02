# Пути внутри отпечатка не зависят от расположения рабочего дерева.
sheet_files=(graph.c drag.c 0.ppm 1.ppm 2.ppm inputs.sha256 картины.sha256)
sheet_image_path() {
    local name
    name=$(jq -er --argjson i "$2" '.[$i]."картина"|select(test("^[А-Яа-яЁё]+$"))' "$1") || return 1
    printf '%s/%s.png\n' "${FUMA_CANVAS_DIR:-$HOME/Library/Application Support/FUMA}" "$name"
}
sheet_images() (
    local i png_file
    for i in 0 1 2; do
        png_file=$(sheet_image_path "$1/../../../../fuma/packages/текстовый-буфер/картины.json" "$i") || return 1
        shasum -a 256 < "$png_file" || return 1
    done
)
check_sheet_images() {
    (set -o pipefail; sheet_images "$1" | cmp -s - "$2") || {
        echo "Картины FUMOS отличаются от комплекта листов. Нужна пересборка." >&2
        return 1
    }
}
sheet_layout() (
    cd "$1/../../../.." || exit 1
    "${FUMA_CONSTRUCTOR:-$PWD/.build/release/fum-konstruktor}" развернуть-исходник \
        fuma/packages/текстовый-буфер/разложить-абзацы-бустрофедона.fuma
)
sheet_window_graph() {
    # До устранения регрессии на 3584 переносах новую раскладку проверяем в паре с этой.
    node "$1/выпустить-граф-json-a64.mjs" \
        "$1/../../../../fuma/packages/текстовый-буфер/бустрофедон.fuma" \
        "$1/бустрофедон.json" --растр-окна "${@:2}"
}
sheet_sources() (
    set -eo pipefail
    cd "$1"
    export LC_ALL=C
    shasum -a 256 ./*.h жест-листа.c.inc кадр-процесса.c картины.sh.inc \
        собрать-листы.sh состав-листов.sh.inc ПодготовкаШрифта.swift навигация-листа.json две-ошибки-сверки.json \
        ../../../../fuma/packages/сверка-результата-теста/определение.json \
        ../../../../fuma/packages/сверка-результата-теста/шаг-набора.fuma \
        ../../Операторы/Шрифт/Ресурсы/Canada1500-Regular.ttf \
        ../../../../fuma/packages/текстовый-буфер/картины.json
    # Захватываем все подключённые графы FUMA через их фактический выпуск.
    sheet_window_graph "$PWD" | shasum -a 256 | sed 's/  -$/  window.c/'
    sheet_window_graph "$PWD" --символы-листа | shasum -a 256 | sed 's/  -$/  symbols/'
    bash ./выпустить-жест-листа.sh | shasum -a 256 | sed 's/  -$/  drag.c/'
)
sheet_manifest() {
    shasum -a 256 "${sheet_files[@]}"
}
check_sheet_sources() {
    sheet_sources "$1" | cmp -s - "$2" || {
        echo "Исходники FUMOS отличаются от комплекта листов. Нужна пересборка." >&2
        return 1
    }
}
