// Поток байтов «передачи» версии 5 для привязки ARM64 к RFC 6234.
// В хеш попадают только номера и форма меток, без значений аргумента.
#include "sha224-256.c"

static SHA256Context site_sha;
static uint32_t site_number;

static void site_feed(const void *p, unsigned n) {
    if (SHA256Input(&site_sha, p, n)) site.short_write = 1;
}
#define SITE_FEED(s) site_feed(s, sizeof(s)-1)

static void site_decimal(uint32_t n) {
    uint8_t bytes[10];
    unsigned offset = sizeof(bytes);
    do {
        bytes[--offset] = '0' + n % 10;
        n /= 10;
    } while (n);
    site_feed(bytes + offset, sizeof(bytes) - offset);
}

// Один кадр на непустой массив в текущем пути. Данные значений не изменяются.
static void site_tree(Value value) {
    static struct { uint32_t next, end; } frames[CELL_LIMIT];
    uint32_t depth = 0;
    while (!site.short_write) {
        if (value.origin == FUMA_PARTS) {
            if (value.kind != ARRAY || (uint64_t)value.data > cursor ||
                value.count > cursor - value.data || (value.count && depth >= CELL_LIMIT)) {
                site.short_write = 1;
                return;
            }
            SITE_FEED("[");
            if (value.count) {
                frames[depth].next = (uint32_t)value.data + 1;
                frames[depth++].end = (uint32_t)value.data + value.count;
                value = cells[value.data];
                continue;
            }
            SITE_FEED("]");
        } else if (value.origin == FUMA_INPUT) {
            SITE_FEED("\"вход\"");
        } else if (value.origin) {
            site_decimal(value.origin);
        } else {
            SITE_FEED("null");
        }
        while (depth && frames[depth-1].next == frames[depth-1].end) {
            SITE_FEED("]");
            --depth;
        }
        if (!depth) return;
        SITE_FEED(",");
        value = cells[frames[depth-1].next++];
    }
}

static inline uint32_t site_argument(Value argument) {
    if (failed || site.short_write) return 0;
    if (++site_number >= FUMA_PARTS) {
        site.short_write = 1;
        return 0;
    }
    SITE_FEED("{\"вызов\":");
    site_decimal(site_number);
    SITE_FEED(",\"источник\":");
    if (argument.origin == FUMA_PARTS) {
        SITE_FEED("null,\"части\":");
        site_tree(argument);
    } else {
        site_tree(argument);
        SITE_FEED(",\"части\":null");
    }
    SITE_FEED("}\n");
    return site_number;
}

static int site_seal(void) {
    static const char digits[] = "0123456789abcdef";
    static const char begin[] = "{\"ok\":true,\"источники\":\"sha256:";
    static const char end[] = "\"}\n";
    uint8_t digest[SHA256HashSize];
    char hex[2*sizeof(digest)];
    if (site.capacity - site.used < sizeof(begin)-1 + sizeof(hex) + sizeof(end)-1 ||
        SHA256Result(&site_sha, digest)) return 0;
    for (unsigned i=0; i<sizeof(digest); ++i) {
        hex[2*i] = digits[digest[i] >> 4];
        hex[2*i+1] = digits[digest[i] & 15];
    }
    site_put(begin, sizeof(begin)-1);
    site_put(hex, sizeof(hex));
    site_put(end, sizeof(end)-1);
    return 1;
}
