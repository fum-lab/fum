// FMS3 → FMR3. Первые 512 байтов страницы подтверждают остальные семь секторов.
// Граф не получает указатель на диск. См. Документация/22-порции-гостя.md.
extern int fuma_site_write(uint32_t page, uint32_t body);
static volatile uint8_t *site_base;
static uint32_t site_index, site_pages, site_events;
static int site_io_failed;
enum { SITE_PAGE = 4096, SITE_MARK = 512, SITE_BODY = SITE_PAGE - SITE_MARK };

static int site_publish(uint8_t kind) {
    volatile uint8_t *mark = site.page - SITE_MARK;
    uint8_t sources[SHA256HashSize], digest[SHA256HashSize];
    SHA256Context snapshot, sum;
    // В госте нет libc. Снимаем копию без изменения продолжающегося потока.
    for (unsigned i=0; i<sizeof(snapshot); ++i)
        ((volatile uint8_t *)&snapshot)[i] = ((const uint8_t *)&site_sha)[i];
    if (SHA256Result(&snapshot, sources)) return 0;
    for (unsigned i=0; i<40; ++i) mark[i] = site_base[i];
    mark[2] = 'R';
    for (unsigned i=0; i<SHA256HashSize; ++i) {
        if (site_index) mark[40+i] = (mark-SITE_PAGE)[480+i];
        mark[72+i] = sources[i];
    }
    mark[104] = (uint8_t)site_index;
    mark[105] = kind;
    if (SHA256Reset(&sum) || SHA256Input(&sum, (const uint8_t *)mark, 480) ||
        SHA256Input(&sum, (const uint8_t *)site.page, SITE_BODY) ||
        SHA256Result(&sum, digest)) return 0;
    for (unsigned i=0; i<SHA256HashSize; ++i) mark[480+i] = digest[i];
    // Каждый вызов дожидается WRITE и FLUSH. Ни одну страницу не переписываем.
    if (fuma_site_write(site_index, 1) || fuma_site_write(site_index, 0)) {
        site_io_failed = 1;
        return 0;
    }
    ++site_index;
    return 1;
}

static inline void site_event_written(void) {
    if (failed || site.short_write) return;
    ++site_events;
    // Следующей строке нужны скобки, не более десяти цифр и LF.
    if (site.capacity - site.used >= 13
#ifdef FUMA_SITE_INTERVAL
        && site_events < FUMA_SITE_INTERVAL
#endif
    ) return;
    if (!site_publish('P') || site_index == site_pages) {
        site.short_write = 1;
        return;
    }
    site.page += SITE_PAGE;
    site.used = site_events = 0;
}

static int fuma_site_page(volatile uint8_t *page, uint32_t capacity,
                          const char *header, uint32_t length, int (*run)(void)) {
    if (!capacity || capacity % SITE_PAGE || capacity/SITE_PAGE > 256 ||
        page[0]!='F' || page[1]!='M' || page[2]!='S' || page[3]!='3') return 1;
    for (uint32_t i=40; i<capacity; ++i) if (page[i]) return 1;
    site_base = page;
    site_pages = capacity / SITE_PAGE;
    site_index = site_events = site_number = 0;
    site_io_failed = 0;
    if (SHA256Reset(&site_sha)) return 1;
    site = (FumaSitePage){page + SITE_MARK, 0, SITE_BODY, 0};
    site_put(header, length);
    if (site.short_write || run() || site.short_write) return site_io_failed;
    // Если отметка конца не помещается, подтверждаем только целые события.
    if (!site_seal()) {
        if (!site_events || !site_publish('P') || site_index == site_pages) return site_io_failed;
        site.page += SITE_PAGE;
        site.used = 0;
        if (!site_seal()) return 1;
    }
    return site_publish('E') ? 0 : 1;
}
