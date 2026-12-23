// На каждую запись нужны хотя бы три кадра по 88 байтов без данных.
#include "sha224-256.c"

typedef struct { const uint8_t *p; uint32_t n; } ObsBytes;
typedef struct { const volatile uint8_t *page; unsigned pos; uint8_t prefix[24], chain[32]; uint32_t seq; } ObsReader;
#if !defined(FUMA_OBS_INPUT) || !defined(FUMA_VZ_STREAM) || defined(FUMA_VZ_WRITE)
#error "Expected a read-only observation stream"
#endif
enum { OBS_BYTES = FUMA_VZ_STREAM_PAGES*4096, OBS_VERSIONS = (OBS_BYTES-8)/(3*88) };
_Static_assert(OBS_VERSIONS <= 10000, "Version index exceeds four digits");
typedef struct { uint8_t name[sizeof("версия:0000:")-1+64]; unsigned start, parent, preferred; int definition, source, refused; } ObsVersion;
enum { OBS_PARENT_LIMIT = 3 };
static ObsVersion versions[OBS_VERSIONS];
static unsigned version_count, selected_version;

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
extern int fuma_obs_read_page(uint32_t index);

// Первая страница уже получена загрузчиком. Указатели внутрь неё не сохраняются.
static int obs_read(ObsReader *r, uint8_t *out, unsigned size) {
    if (size > OBS_BYTES-r->pos) return 0;
    while (size) {
        unsigned offset = r->pos % 4096;
        if (!offset && r->pos && fuma_obs_read_page(r->pos/4096)) return 0;
        unsigned take = 4096-offset;
        if (take>size) take=size;
        for (unsigned j=0; j<take; ++j) *out++=r->page[offset+j];
        r->pos += take;
        size -= take;
    }
    return 1;
}

// Смотрим вид следующего кадра один раз, даже если его префикс пересекает страницу.
static int obs_next(ObsReader *r) {
    if (r->pos==OBS_BYTES) return 0;
    if (!obs_read(r,r->prefix,1)) return -1;
    if (!r->prefix[0]) {
        while (r->pos<OBS_BYTES)
            if (!obs_read(r,r->prefix,1) || r->prefix[0]) return -1;
        return 0;
    }
    if (!obs_read(r,r->prefix+1,23)) return -1;
    ObsBytes tag = {r->prefix,4};
    unsigned kind = r->prefix[4];
    if (!OBS(&tag,"OBS1") || kind<1 || kind>3 || obs_be(r->prefix+4)!=(kind<<24) || obs_be(r->prefix+16) ||
        obs_be(r->prefix+20)!=r->seq++) return -1;
    return (int)kind;
}

static uint8_t record_bytes[256*1024];
static int obs_frame(ObsReader *r, unsigned kind, ObsBytes *header, ObsBytes *record) {
    static uint8_t metadata[4096];
    const uint8_t *p=r->prefix;
    unsigned h=obs_be(p+8), n=obs_be(p+12);
    if (p[4]!=kind || h>sizeof(metadata) || (kind==2 ? !n : n!=0) ||
        n>sizeof(record_bytes)-record->n) return 0;
    uint8_t digest[32], stored[32];
    uint8_t *part=record_bytes+record->n;
    if (!obs_read(r,stored,32) || !obs_hash(p,24,digest) ||
        !same_text(text(stored,32),text(digest,32)) ||
        !obs_read(r,metadata,h) || !obs_read(r,part,n) || !obs_read(r,stored,32)) return 0;
    SHA256Context ctx;
    if (SHA256Reset(&ctx) || SHA256Input(&ctx,r->chain,32) || SHA256Input(&ctx,p,24) ||
        SHA256Input(&ctx,metadata,h) || (n && SHA256Input(&ctx,part,n)) ||
        SHA256Result(&ctx,r->chain) || !same_text(text(stored,32),text(r->chain,32))) return 0;
    *header=(ObsBytes){metadata,h};
    record->p=record_bytes;
    record->n+=n;
    return 1;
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
static unsigned obs_previous(ObsBytes *b, unsigned i) {
    if (!b->n || *b->p<'1' || *b->p>'9') return 0;
    unsigned d=0;
    while (b->n && *b->p>='0' && *b->p<='9') {
        d=d*10+(*b->p-'0');
        if (d>=i) return 0;
        ++b->p;
        --b->n;
    }
    return versions[d].definition == -2 ? 0 : d;
}
static int obs_reference(ObsBytes *b, unsigned i, int *out) {
    if (!OBS(b,"{\"номер\":")) return 0;
    unsigned d=obs_previous(b,i);
    if (!d || !OBS(b,",\"хэшЗаписи\":\"") ||
        !obs_take(b,versions[d].name+sizeof(versions[d].name)-64,64) || !OBS(b,"\"}")) return 0;
    *out=(int)d;
    return 1;
}

// UInt32 сохраняется и при отказе оператора на недопустимом скаляре.
static int obs_input(ObsBytes *b, unsigned i) {
    if (OBS(b,"{\"байты\":")) return obs_string(b) && OBS(b,"}");
    if (OBS(b,"{\"скалярыИз\":")) {
        int source;
        if (!obs_reference(b,i,&source) || versions[source].definition<0 ||
            versions[source].refused || !OBS(b,"}")) return 0;
        versions[i].source=source;
        return 1;
    }
    if (!OBS(b,"{\"скаляры\":[")) return obs_string(b);
    if (OBS(b,"]}")) return 1;
    do {
        if (!b->n || *b->p<'0' || *b->p>'9') return 0;
        if (OBS(b,"0")) continue;
        uint64_t value=0;
        while (b->n && *b->p>='0' && *b->p<='9') {
            value=value*10+(*b->p-'0');
            if (value>UINT32_MAX) return 0;
            ++b->p;
            --b->n;
        }
    } while (OBS(b,","));
    return OBS(b,"]}");
}

static void obs_hex(uint8_t *hex, const uint8_t *digest) {
    for (unsigned j=0; j<64; ++j)
        hex[j]="0123456789abcdef"[(digest[j/2] >> (j%2 ? 0 : 4)) & 15];
}

// После сверки хэша записи декодируем только в её рабочей копии.
static int obs_base64(ObsBytes *b, ObsBytes *decoded) {
    if (!OBS(b,"\"")) return 0;
    uint8_t *out=(uint8_t *)b->p;
    unsigned bits=0, value=0, size=0;
    while (b->n && *b->p!='"' && *b->p!='=') {
        unsigned c=*b->p++;
        --b->n;
        if (c>='A' && c<='Z') c-='A';
        else if (c>='a' && c<='z') c=c-'a'+26;
        else if (c>='0' && c<='9') c=c-'0'+52;
        else if (c=='+') c=62;
        else if (c=='/') c=63;
        else return 0;
        value=(value<<6)|c;
        bits+=6;
        if (bits>=8) {
            bits-=8;
            out[size++]=(uint8_t)(value>>bits);
        }
    }
    if (bits==6 || (value & ((1u<<bits)-1)) ||
        (bits==4 && !OBS(b,"==")) || (bits==2 && !OBS(b,"=")) || !OBS(b,"\"")) return 0;
    *decoded=(ObsBytes){out,size};
    return 1;
}

static uint8_t transform_address[sizeof("программа-преобразования:")-1+64];
static int transform_present;
static int obs_origin(ObsBytes *b, unsigned i, Value allowed) {
    ObsBytes trace, program;
    int source;
    if (!obs_base64(b,&trace) || !OBS(&trace,"{\"исходноеОпределение\":") ||
        !obs_reference(&trace,i,&source) || versions[source].definition!=-1 ||
        !OBS(&trace,",\"программаПреобразования\":") || !obs_base64(&trace,&program) ||
        !OBS(&trace,"}") || trace.n || allowed.kind!=TEXT ||
        !same_text(allowed,text(program.p,program.n))) return 0;
    uint8_t digest[32];
    if (!obs_hash(program.p,program.n,digest)) return 0;
    const char *prefix="программа-преобразования:";
    unsigned length=sizeof(transform_address)-64;
    for (unsigned j=0;j<length;++j) transform_address[j]=prefix[j];
    obs_hex(transform_address+length,digest);
    transform_present=1;
    versions[i].source=source;
    return 1;
}

static int obs_record(ObsBytes b, unsigned i, Value allowed) {
    unsigned parent = selected_version;
    versions[i].preferred = 0;
    if (i) {
        ObsBytes step = b;
        unsigned child = versions[parent].preferred;
        if (OBS(&step,"{\"ветвь\":")) {
            child = obs_previous(&step,i);
            if (!child || !OBS(&step,",")) return 0;
        } else if (!OBS(&step,"{")) return 0;
        if (OBS(&step,"\"команда\":\"повторить\",\"решение\":{\"добавить\":false,\"из\":")) {
            if (!child || versions[child].parent!=parent || !obs_number(&step,parent) ||
                !OBS(&step,",\"исход\":\"повторено\",\"куда\":") || !obs_number(&step,child) ||
                !OBS(&step,",\"продолжение\":{\"потомок\":") || !obs_number(&step,child) ||
                !OBS(&step,",\"родитель\":") || !obs_number(&step,parent) ||
                !OBS(&step,"}}}") || step.n) return 0;
            versions[i].definition = -2;
            selected_version = versions[parent].preferred = child;
            return 1;
        }
    }
    if (i && OBS(&b,"{\"команда\":\"отменить\",\"решение\":{\"добавить\":false,\"из\":")) {
        if (!parent || !obs_number(&b,parent) ||
            !OBS(&b,",\"исход\":\"отменено\",\"куда\":") || !obs_number(&b,versions[parent].parent) ||
            !OBS(&b,",\"продолжение\":{\"потомок\":") || !obs_number(&b,parent) ||
            !OBS(&b,",\"родитель\":") || !obs_number(&b,versions[parent].parent) ||
            !OBS(&b,"}}}") || b.n) return 0;
        // Отмена занимает номер записи, но не создаёт адресуемую версию.
        versions[i].definition = -2;
        selected_version = versions[parent].parent;
        versions[selected_version].preferred = parent;
        return 1;
    }
    versions[i].parent = parent;
    if (i) versions[parent].preferred = i;
    selected_version = i;
    versions[i].definition = -1;
    versions[i].source = -1;
    versions[i].refused = 0;
    if (!i) return OBS(&b,"{\"основание\":{\"план\":") && obs_string(&b) && OBS(&b,"}}") && !b.n;
    if (!OBS(&b,"{\"команда\":\"сохранить\"")) return 0;
    if (OBS(&b,",\"происхождение\":") && !obs_origin(&b,i,allowed)) return 0;
    if (!OBS(&b,",\"решение\":{\"добавить\":true,\"из\":") ||
        !obs_number(&b,parent) || !OBS(&b,",\"исход\":\"сохранено\",\"куда\":") || !obs_number(&b,i) ||
        !OBS(&b,",\"продолжение\":{\"потомок\":") || !obs_number(&b,i) ||
        !OBS(&b,",\"родитель\":") || !obs_number(&b,parent) || !OBS(&b,"}},\"снимок\":{")) return 0;
    if (OBS(&b,"\"определение\":{\"_0\":"))
        return obs_string(&b) && OBS(&b,"}}}") && !b.n;
    int d;
    if (versions[i].source>=0 || !OBS(&b,"\"вызов\":{\"_0\":{\"вход\":") || !obs_input(&b,i) ||
        !OBS(&b,",\"определение\":") || !obs_reference(&b,i,&d) || versions[d].definition!=-1) return 0;
    // У каждого сохранения номер родителя строго меньше номера версии.
    // Определение может быть дальним предком, но не соседней ветвью.
    unsigned ancestor = parent;
    while (ancestor > (unsigned)d) ancestor = versions[ancestor].parent;
    if (ancestor != (unsigned)d) return 0;
    if (OBS(&b,",\"отказ\":{")) {
        if (!OBS(&b,"\"код\":") || !obs_string(&b) || !OBS(&b,",\"пояснение\":") ||
            !obs_string(&b) || !OBS(&b,"}")) return 0;
        versions[i].refused=1;
    }
    if (!OBS(&b,",\"предшественник\":") || !obs_number(&b,parent)) return 0;
    if (!versions[i].refused && (!OBS(&b,",\"хэшНаблюдения\":") || !obs_string(&b))) return 0;
    if (!OBS(&b,"}}}}") || b.n) return 0;
    versions[i].definition = (int)d;
    return 1;
}

static int obs_payload(ObsReader *r, ObsBytes *data, unsigned *count) {
    *count = 0;
    int kind;
    while ((kind=obs_next(r))==2) {
        ObsBytes h;
        unsigned offset=data->n;
        if (!obs_frame(r,2,&h,data) || !OBS(&h,"{\"номер\":") ||
            !obs_number(&h,*count) || !OBS(&h,",\"смещение\":") ||
            !obs_number(&h,offset) || !OBS(&h,"}") || h.n) return 0;
        ++*count;
    }
    return kind==3 && *count!=0;
}

static int obs_open(const uint8_t *p, unsigned n, Value allowed) {
    transform_present=0;
    ObsReader r;
    if (n!=OBS_BYTES) return 0;
    r.page=p;
    r.pos=8;
    ObsBytes magic={p,8};
    r.seq = selected_version = version_count = 0;
    if (!OBS(&magic,"FUMOBS01") || !obs_hash(p,8,r.chain)) return 0;
    int kind;
    while ((kind=obs_next(&r))==1) {
        unsigned i = version_count;
        ObsBytes h, data = {0,0};
        unsigned count;
        if (i>=OBS_VERSIONS || !obs_frame(&r,1,&h,&data) ||
            !OBS(&h,"{\"версияСхемы\":1,\"время\":\"порядок-") || !obs_number(&h,i) ||
            !OBS(&h,"\",\"идентификатор\":\"версия-") || !obs_number(&h,i) ||
            !OBS(&h,"\",\"источник\":\"история-версий-FUMA\",\"спецификация\":") || !obs_string(&h) ||
            !(i ? OBS(&h,",\"тип\":\"fum.переход-истории\"}") : OBS(&h,",\"тип\":\"fum.основание-истории\"}")) || h.n ||
            !obs_payload(&r,&data,&count) ||
            !obs_frame(&r,3,&h,&data) || !OBS(&h,"{\"размер\":") || !obs_number(&h,data.n) ||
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
        obs_hex(hex,digest);
        if (!obs_take(&h,hex,64) || !OBS(&h,"\"}") || h.n || !obs_record(data,i,allowed)) return 0;
        ++version_count;
    }
    return kind==0 && version_count != 0;
}
static Value obs_name(unsigned i) {
    const ObsVersion *v = &versions[i];
    return text(v->name+v->start,sizeof(v->name)-v->start);
}
static Value obs_get(Value key, Value buffer) {
    Value program=text(transform_address,sizeof transform_address);
    if (transform_present && same_text(key,program)) return (Value){buffer.data,0,ARRAY};
    for (unsigned i=0; i<version_count; ++i) if (versions[i].definition!=-2 && same_text(key,obs_name(i))) {
        unsigned parent = versions[i].parent;
        int d = versions[i].definition;
        int source = versions[i].source;
        if (buffer.count<OBS_PARENT_LIMIT) return invalid();
        buffer.count=0;
        if (i) cells[buffer.data+buffer.count++]=obs_name(parent);
        if (d>=0 && (unsigned)d!=parent) cells[buffer.data+buffer.count++]=obs_name(d);
        if (source>=0 && source!=d && (unsigned)source!=parent)
            cells[buffer.data+buffer.count++]=obs_name(source);
        if (source>=0 && d<0) cells[buffer.data+buffer.count++]=program;
        return buffer;
    }
    return (Value){0,0,NIL};
}
#undef OBS
