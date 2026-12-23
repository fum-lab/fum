// Линейные версии. На каждую нужны хотя бы три кадра по 88 байтов без данных.
#include "sha224-256.c"

typedef struct { const uint8_t *p; uint32_t n; } ObsBytes;
typedef struct { ObsBytes rest; uint8_t chain[32]; uint32_t seq; } ObsReader;
#if !defined(FUMA_OBS_INPUT) || !defined(FUMA_VZ_STREAM) || defined(FUMA_VZ_WRITE)
#error "Expected a read-only observation stream"
#endif
enum { OBS_BYTES = FUMA_VZ_STREAM_PAGES*4096, OBS_VERSIONS = (OBS_BYTES-8)/(3*88) };
_Static_assert(OBS_VERSIONS <= 1000, "Version index exceeds three digits");
typedef struct { uint8_t name[sizeof("версия:000:")-1+64]; unsigned start; int definition; } ObsVersion;
static ObsVersion versions[OBS_VERSIONS];
static unsigned version_count;

static int obs_take(ObsBytes *b, const void *s, uint32_t n) {
    if (b->n < n) return 0;
    for (uint32_t i=0; i<n; ++i) if (b->p[i] != ((const uint8_t *)s)[i]) return 0;
    b->p += n;
    b->n -= n;
    return 1;
}
#define OBS(b,s) obs_take(b,s,sizeof(s)-1)
static int obs_number(ObsBytes *b, unsigned n) {
    if (n >= 10 && !obs_number(b,n/10)) return 0;
    uint8_t digit = '0'+n%10;
    return obs_take(b,&digit,1);
}
static uint32_t obs_be(const uint8_t *p) {
    return (uint32_t)p[0]<<24 | (uint32_t)p[1]<<16 | (uint32_t)p[2]<<8 | p[3];
}
static int obs_hash(const uint8_t *p, unsigned n, uint8_t *out) {
    SHA256Context ctx;
    return !SHA256Reset(&ctx) && !SHA256Input(&ctx,p,n) && !SHA256Result(&ctx,out);
}
static int obs_frame(ObsReader *r, unsigned kind, ObsBytes *header, ObsBytes *payload) {
    ObsBytes *b = &r->rest;
    const uint8_t *p = b->p;
    if (b->n < 88 || !OBS(b,"OBS1") || obs_be(p+4) != kind<<24 ||
        obs_be(p+16) || obs_be(p+20) != r->seq++) return 0;
    unsigned h = obs_be(p+8), n = obs_be(p+12);
    if (h > b->n-84 || n > b->n-84-h || (kind==2 ? !n : n!=0)) return 0;
    uint8_t digest[32];
    b->p += 20;
    b->n -= 20;
    if (!obs_hash(p,24,digest) || !obs_take(b,digest,32)) return 0;
    SHA256Context ctx;
    if (SHA256Reset(&ctx) || SHA256Input(&ctx,r->chain,32) || SHA256Input(&ctx,p,24) ||
        SHA256Input(&ctx,b->p,h+n) || SHA256Result(&ctx,r->chain)) return 0;
    *header = (ObsBytes){b->p,h};
    *payload = (ObsBytes){b->p+h,n};
    b->p += h+n;
    b->n -= h+n;
    return obs_take(b,r->chain,32);
}

static int obs_string(ObsBytes *b) {
    if (!OBS(b,"\"")) return 0;
    while (b->n) {
        uint8_t c = *b->p++;
        --b->n;
        if (c=='"') return 1;
        if (c<32) return 0;
        if (c=='\\') {
            if (!b->n) return 0;
            ++b->p;
            --b->n;
        }
    }
    return 0;
}
static int obs_record(ObsBytes b, unsigned i) {
    versions[i].definition = -1;
    if (!i) return OBS(&b,"{\"основание\":{\"план\":") && obs_string(&b) && OBS(&b,"}}") && !b.n;
    if (!OBS(&b,"{\"команда\":\"сохранить\",\"решение\":{\"добавить\":true,\"из\":") ||
        !obs_number(&b,i-1) || !OBS(&b,",\"исход\":\"сохранено\",\"куда\":") || !obs_number(&b,i) ||
        !OBS(&b,",\"продолжение\":{\"потомок\":") || !obs_number(&b,i) ||
        !OBS(&b,",\"родитель\":") || !obs_number(&b,i-1) || !OBS(&b,"}},\"снимок\":{")) return 0;
    if (OBS(&b,"\"определение\":{\"_0\":"))
        return obs_string(&b) && OBS(&b,"}}}") && !b.n;
    if (!OBS(&b,"\"вызов\":{\"_0\":{\"вход\":") || !obs_string(&b) ||
        !OBS(&b,",\"определение\":{\"номер\":") || !b.n) return 0;
    if (*b.p<'1' || *b.p>'9') return 0;
    unsigned d = 0;
    while (b.n && *b.p>='0' && *b.p<='9') {
        d = d*10 + (*b.p-'0');
        if (d>=i) return 0;
        ++b.p;
        --b.n;
    }
    if (versions[d].definition!=-1 || !OBS(&b,",\"хэшЗаписи\":\"") ||
        !obs_take(&b,versions[d].name+sizeof(versions[d].name)-64,64) ||
        !OBS(&b,"\"},\"предшественник\":") || !obs_number(&b,i-1) ||
        !OBS(&b,",\"хэшНаблюдения\":") || !obs_string(&b) || !OBS(&b,"}}}}") || b.n) return 0;
    versions[i].definition = (int)d;
    return 1;
}

// Сборка одной версии. Однофрагментный объект читается из исходного сегмента.
static int obs_payload(ObsReader *r, ObsBytes *data, unsigned *count) {
    static uint8_t joined[OBS_BYTES];
    *count = 0;
    while (r->rest.n >= 5 && r->rest.p[4] == 2) {
        ObsBytes h, part;
        if (!obs_frame(r,2,&h,&part) || !OBS(&h,"{\"номер\":") ||
            !obs_number(&h,*count) || !OBS(&h,",\"смещение\":") ||
            !obs_number(&h,data->n) || !OBS(&h,"}") || h.n ||
            part.n > sizeof(joined)-data->n) return 0;
        if (!*count) {
            *data = part;
        } else {
            if (*count == 1) {
                for (unsigned j=0; j<data->n; ++j) joined[j]=data->p[j];
                data->p = joined;
            }
            for (unsigned j=0; j<part.n; ++j) joined[data->n+j]=part.p[j];
            data->n += part.n;
        }
        ++*count;
    }
    return *count != 0;
}

static int obs_open(const uint8_t *p, unsigned n) {
    ObsReader r;
    r.rest = (ObsBytes){p,n};
    r.seq = version_count = 0;
    if (!OBS(&r.rest,"FUMOBS01") || !obs_hash(p,8,r.chain)) return 0;
    while (r.rest.n && *r.rest.p) {
        unsigned i = version_count;
        ObsBytes h, unused, data = {0,0};
        unsigned count;
        if (i>=OBS_VERSIONS || !obs_frame(&r,1,&h,&unused) ||
            !OBS(&h,"{\"версияСхемы\":1,\"время\":\"порядок-") || !obs_number(&h,i) ||
            !OBS(&h,"\",\"идентификатор\":\"версия-") || !obs_number(&h,i) ||
            !OBS(&h,"\",\"источник\":\"история-версий-FUMA\",\"спецификация\":") || !obs_string(&h) ||
            !(i ? OBS(&h,",\"тип\":\"fum.переход-истории\"}") : OBS(&h,",\"тип\":\"fum.основание-истории\"}")) || h.n ||
            !obs_payload(&r,&data,&count) ||
            !obs_frame(&r,3,&h,&unused) || !OBS(&h,"{\"размер\":") || !obs_number(&h,data.n) ||
            !OBS(&h,",\"фрагменты\":") || !obs_number(&h,count) || !OBS(&h,",\"хэш\":\"")) return 0;
        uint8_t digest[32], *name = versions[i].name;
        if (!obs_hash(data.p,data.n,digest)) return 0;
        const char prefix[] = "версия:";
        uint8_t *hex = name+sizeof(versions[i].name)-64;
        uint8_t *cursor = hex;
        *--cursor = ':';
        unsigned number = i;
        do {
            *--cursor = '0'+number%10;
            number /= 10;
        } while (number);
        for (unsigned j=sizeof(prefix)-1; j>0; --j) *--cursor=prefix[j-1];
        versions[i].start = (unsigned)(cursor-name);
        for (unsigned j=0; j<64; ++j)
            hex[j]="0123456789abcdef"[(digest[j/2] >> (j%2 ? 0 : 4)) & 15];
        if (!obs_take(&h,hex,64) || !OBS(&h,"\"}") || h.n || !obs_record(data,i)) return 0;
        ++version_count;
    }
    for (unsigned j=0; j<r.rest.n; ++j) if (r.rest.p[j]) return 0;
    return version_count != 0;
}
static Value obs_name(unsigned i) {
    const ObsVersion *v = &versions[i];
    return text(v->name+v->start,sizeof(v->name)-v->start);
}
static Value obs_get(Value key, Value buffer) {
    for (unsigned i=0; i<version_count; ++i) if (same_text(key,obs_name(i))) {
        int d = versions[i].definition;
        if (buffer.count<2) return invalid();
        buffer.count=0;
        if (i) cells[buffer.data+buffer.count++]=obs_name(i-1);
        if (d>=0 && (unsigned)d!=i-1) cells[buffer.data+buffer.count++]=obs_name(d);
        return buffer;
    }
    return (Value){0,0,NIL};
}
#undef OBS
