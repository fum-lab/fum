// Граница ABI растрового потребителя. Даже пустой текст даёт один ряд.
// Отказ FUMA без рядов переводим в штатный код гостя только здесь.
static Value graph_main(Value input) {
    Value rows = fuma_layout_rows(input);
    if (failed || rows.kind != ARRAY) return invalid();
    if (!rows.count) return graph_error(GRAPH_LINE_ERROR);
    return rows;
}
