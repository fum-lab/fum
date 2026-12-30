// Выделенные страницы VirtIO, отдельные от памяти значений графа.
// Запрос FMS1 + 36 байтов UUID + нулевое заполнение. Метка ответа FMR1 ставится последней.
typedef struct {
    volatile uint8_t *page;
    uint32_t used, capacity;
    int short_write;
} FumaSitePage;
static FumaSitePage site;

static void site_put(const char *bytes, uint32_t count) {
    if (site.short_write) return;
    if (count > site.capacity - site.used) {
        site.short_write = 1;
        return;
    }
    for (uint32_t i=0; i<count; ++i) site.page[site.used++] = (uint8_t)bytes[i];
}

// Литералы уже содержат LF. При ошибке вычисления выхода из вызова нет.
#define FUMA_SITE(s) do { if (!failed) site_put(s, sizeof(s)-1); } while (0)

static int fuma_site_page(volatile uint8_t *page, uint32_t capacity,
                          const char *header, uint32_t length, int (*run)(void)) {
    static const char ok[] = "{\"ok\":true}\n", stop[] = "{\"ok\":false}\n";
    if (capacity < 4096 || page[0]!='F' || page[1]!='M' || page[2]!='S' || page[3]!='1') return 1;
    for (unsigned i=40; i<capacity; ++i) if (page[i]) return 1;
    page[40] = '\n';
    site = (FumaSitePage){page, 41, capacity-(sizeof(stop)-1), 0};
    site_put(header, length);
    int status = run();
    int full = !status && !site.short_write;
    site.capacity = capacity;
    site.short_write = 0;
    site_put(full ? ok : stop, full ? sizeof(ok)-1 : sizeof(stop)-1);
    page[2] = 'R';
    return 0;
}
