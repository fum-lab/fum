#include "вход-json.h"

// FJQ1/FJR1, длина и код в младшем порядке байтов, затем полезные данные.
enum { TRANSLATOR_SLOT = 8192 };
static void translate_slot(volatile unsigned char *page) {
    const unsigned capacity = TRANSLATOR_SLOT;
    // Чужой или повреждённый конверт оставляем без ответа и без изменения байтов.
    if (page[0] != 'F' || page[1] != 'J' ||
        page[2] != 'Q' || page[3] != '1') return;
    unsigned length = page[4] | (page[5] << 8);
    if (length > capacity - 12) return;
    for (unsigned i = 6; i < 12; ++i) if (page[i]) return;
    for (unsigned i = 12 + length; i < capacity; ++i) if (page[i]) return;

    cursor = failed = 0;
    Value result = graph_json_input(text((const void *)(page + 12), length));
    if (!failed) result = graph_main(result);
    if (!failed && result.kind != TEXT) failed = GRAPH_OUTPUT_TYPE_ERROR;
    if (!failed && result.count > capacity - 12) failed = GRAPH_RANGE_ERROR;
    length = failed ? 0 : result.count;
    const unsigned char *bytes = (const unsigned char *)(intptr_t)result.data;
    for (unsigned i = 0; i < capacity - 12; ++i)
        page[12 + i] = i < length ? bytes[i] : 0;
    page[4] = length;
    page[5] = length >> 8;
    page[8] = failed;
    page[2] = 'R';
}

// При опросе читается только первый сектор. Готовый ответ принадлежит хосту.
unsigned fuma_translator_command(const volatile unsigned char *page) {
    if (page[0] != 'F' || page[1] != 'J' || page[3] != '1') return 0;
    unsigned tag = page[2];
    return tag == 'Q' || tag == 'E' ? tag : 0;
}

// После повторного чтения всего конверта: ждать (0), записать (1), завершить (-1).
int fuma_translator_exchange(volatile unsigned char *page, unsigned command) {
    if (!command || fuma_translator_command(page) != command) return 0;
    if (command == 'E') {
        for (unsigned i = 4; i < TRANSLATOR_SLOT; ++i) if (page[i]) return 0;
        return -1;
    }
    translate_slot(page);
    return page[2] == 'R';
}

int fuma_check_graph_write(volatile int64_t *saved, uint32_t capacity) {
    if (!capacity || capacity % TRANSLATOR_SLOT) return 2;
    volatile unsigned char *disk = (volatile unsigned char *)saved;
    for (unsigned offset = 0; offset < capacity; offset += TRANSLATOR_SLOT)
        translate_slot(disk + offset);
    return 0;
}
