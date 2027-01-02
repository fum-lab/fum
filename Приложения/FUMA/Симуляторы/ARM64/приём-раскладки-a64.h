// Граница ABI растрового потребителя. Даже пустой текст даёт один ряд.
// Отказ FUMA без рядов переводим в штатный код гостя только здесь.
static Value graph_main(Value input) {
#ifdef FUMA_WINDOW_LAYOUT_RESERVE
    // Только окно. Прямая проверка графа должна видеть нехватку памяти.
    if (failed) return invalid();
    const uint32_t mark = cursor;
#endif
    Value rows = fuma_layout_rows(input);
#ifdef FUMA_WINDOW_LAYOUT_RESERVE
    // Раскладка чистая. Вход целиком ниже отметки, внешних эффектов нет.
    if (failed == GRAPH_CELL_SHORTAGE) {
        cursor = mark;
        failed = 0;
        rows = window_layout_reserve(input);
    }
#endif
    if (failed || rows.kind != ARRAY) return invalid();
    if (!rows.count) return graph_error(GRAPH_LINE_ERROR);
    return rows;
}
