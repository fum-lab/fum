#include <stdbool.h>
#include <stdint.h>

static inline uint32_t слово(const uint8_t *p) {
    return ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) |
           ((uint32_t)p[2] << 8) | p[3];
}

static inline bool имя(const uint8_t *p, const uint8_t *конец,
                       const char *ожидаемое, uint32_t длина) {
    if ((uint64_t)(конец - p) <= длина || p[длина] != 0) return false;
    for (uint32_t i = 0; i < длина; ++i) {
        if (p[i] != (uint8_t)ожидаемое[i]) return false;
    }
    return true;
}

// Узкий профиль загрузчика Apple VM: один узел /memory, один reg,
// две ячейки адреса и две ячейки размера.
bool покрывает_банк_ram(const uint8_t *fdt, uint64_t начало, uint64_t конец) {
    if (слово(fdt) != 0xd00dfeed) return false;
    const uint32_t всего = слово(fdt + 4);
    if (всего < 40 || всего > 16384 || начало >= конец) return false;
    const uint32_t структура = слово(fdt + 8), строки = слово(fdt + 12);
    const uint32_t размер_строк = слово(fdt + 32), размер_структуры = слово(fdt + 36);
    if (структура < 40 || структура > всего || размер_структуры > всего - структура ||
        строки < структура + размер_структуры || строки > всего ||
        размер_строк > всего - строки) return false;

    // Карта резервов состоит из пар BE64 и заканчивается парой нулей.
    uint32_t позиция = слово(fdt + 16);
    if (позиция < 40 || позиция % 8) return false;
    for (;;) {
        if (позиция > структура || структура - позиция < 16) return false;
        const uint8_t *r = fdt + позиция;
        const uint64_t адрес = ((uint64_t)слово(r) << 32) | слово(r + 4);
        const uint64_t размер = ((uint64_t)слово(r + 8) << 32) | слово(r + 12);
        if (!адрес && !размер) break;
        if (!размер || размер > UINT64_MAX - адрес ||
            (адрес < конец && начало < адрес + размер)) return false;
        позиция += 16;
    }

    const uint8_t *p = fdt + структура, *граница = p + размер_структуры;
    unsigned глубина = 0;
    bool корень = false, память = false, узел_памяти = false, банк = false;
    bool ячейки_адреса = false, ячейки_размера = false;
    uint64_t база = 0, длина = 0;
    while (граница - p >= 4) {
        const uint32_t метка = слово(p);
        p += 4;
        switch (метка) {
        case 1: { // FDT_BEGIN_NODE
            if (глубина == 0) {
                if (корень || p == граница || *p != 0) return false;
                корень = true;
            }
            if (глубина == 1) {
                // Для отдельного дерева резервов нужен разбор reg и ranges.
                // До его поддержки отклоняем такой профиль целиком.
                if (граница - p >= 16 && слово(p) == 0x72657365 &&
                    слово(p + 4) == 0x72766564 && слово(p + 8) == 0x2d6d656d &&
                    слово(p + 12) == 0x6f727900) return false; // reserved-memory
                память = имя(p, граница, "memory", 6);
                if (память && узел_памяти) return false;
                узел_памяти |= память;
            }
            ++глубина;
            const uint8_t *s = p;
            while (s < граница && *s != 0) ++s;
            if (s == граница) return false;
            const uint32_t шаг = ((uint32_t)(s - p) + 4) & ~3u;
            if (граница - p < шаг) return false;
            p += шаг;
            break;
        }
        case 2: // FDT_END_NODE
            if (глубина == 0) return false;
            if (--глубина == 1) память = false;
            break;
        case 3: { // FDT_PROP
            if (глубина == 0 || граница - p < 8) return false;
            const uint32_t размер = слово(p), смещение = слово(p + 4);
            p += 8;
            if (размер > (uint64_t)(граница - p) || смещение >= размер_строк) return false;
            const uint32_t шаг = (размер + 3) & ~3u;
            if (граница - p < шаг) return false;
            const uint8_t *название = fdt + строки + смещение, *последнее = fdt + строки + размер_строк;
            if (глубина == 1 && имя(название, последнее, "#address-cells", 14)) {
                if (ячейки_адреса || размер != 4 || слово(p) != 2) return false;
                ячейки_адреса = true;
            } else if (глубина == 1 && имя(название, последнее, "#size-cells", 11)) {
                if (ячейки_размера || размер != 4 || слово(p) != 2) return false;
                ячейки_размера = true;
            } else if (глубина == 2 && память && имя(название, последнее, "reg", 3)) {
                if (банк || размер != 16) return false;
                банк = true;
                база = ((uint64_t)слово(p) << 32) | слово(p + 4);
                длина = ((uint64_t)слово(p + 8) << 32) | слово(p + 12);
            }
            p += шаг;
            break;
        }
        case 4: // FDT_NOP
            break;
        case 9: // FDT_END
            return глубина == 0 && корень && банк && ячейки_адреса && ячейки_размера &&
                   длина <= UINT64_MAX - база && начало >= база && конец <= база + длина;
        default:
            return false;
        }
    }
    return false;
}
