// Граница подготовленного входа графа. Как в ЗакрытыйРазбор, корень
// имеет глубину 0, имена полей не считаются отдельными значениями.
// Отдельный заголовок сохраняет сборку с прежним ядром графа.
enum { GRAPH_STRUCTURE_ERROR = 19, INPUT_MAX_DEPTH = 16, INPUT_MAX_NODES = 8192 };

static int graph_input_fits(Value value, unsigned depth, unsigned *remaining) {
    if (depth > INPUT_MAX_DEPTH || !*remaining) return 0;
    --*remaining;
    // LOOKUP представляет внешний источник, его содержимое здесь не читаем.
    if (value.kind != ARRAY && value.kind != OBJECT) return 1;
    unsigned stride = value.kind == OBJECT ? 2 : 1;
    if (value.count > *remaining || value.data < 0 || (uint64_t)value.data > cursor ||
        value.count > (cursor - (uint32_t)value.data) / stride) return 0;
    for (unsigned i = 0; i < value.count; ++i) {
        Value child = cells[value.data + i * stride + stride - 1];
        if (!graph_input_fits(child, depth + 1, remaining)) return 0;
    }
    return 1;
}
