#define K(key) text(key, sizeof(key) - 1)
#define N(number) ((Value){(number), 0, INT})
#define NONE ((Value){0, 0, NIL})
#define OBJECT_OF(...) object_from((Value[]){__VA_ARGS__}, sizeof((Value[]){__VA_ARGS__}) / sizeof(Value) / 2)

enum { XML_WINDOW = 2048, XML_TOKENS = 32, XML_PATH = 4096,
       XML_EVENTS = 4096, XML_EVENT_BYTES = 1024 * 1024 };

typedef struct { uint32_t from, opening_end, closing, to; } XmlToken;
typedef struct { Value file, kind, choice, line, offset, stack; } XmlEvent;
typedef struct { int stage; uint32_t offset; Value reason, stack; } XmlCheck;

static XmlEvent xml_events[XML_EVENTS];
static unsigned char xml_event_bytes[XML_EVENT_BYTES], xml_stack[XML_PATH];
static unsigned char xml_window[XML_WINDOW * 3];
static uint32_t xml_count, xml_bytes, fixture_floor;

static Value object_from(const Value *fields, uint32_t count) {
    Value value = reserve(OBJECT, count);
    if (value.kind != INVALID)
        for (uint32_t i = 0; i < count * 2; ++i)
            cells[value.data + i] = fields[i];
    return value;
}

static void xml_reset(void) {
    cursor = fixture_floor;
    failed = 0;
}

static Value encoded_window(const unsigned char *source, uint32_t length) {
    uint32_t size = 0;
    for (uint32_t i = 0; i < length; ++i) {
        unsigned byte = source[i];
        if (byte == '\t' || byte == '\r' || byte == '\n') byte = ' ';
        if (byte >= 32 && byte < 127) {
            xml_window[size++] = (unsigned char)byte;
        } else {
            xml_window[size++] = 0xee;
            xml_window[size++] = (unsigned char)(0x80 | (byte >> 6));
            xml_window[size++] = (unsigned char)(0x80 | (byte & 63));
        }
    }
    return text(xml_window, size);
}

static uint32_t utf8_scalar_width(const unsigned char *bytes, uint32_t length) {
    unsigned first = bytes[0];
    if (first < 0x80) return 1;
    unsigned width = first < 0xc2 ? 0 : first <= 0xdf ? 2 : first <= 0xef ? 3 : first <= 0xf4 ? 4 : 0;
    if (width == 0 || width > length)
        return 0;
    for (unsigned i = 1; i < width; ++i)
        if ((bytes[i] & 0xc0) != 0x80)
            return 0;
    if ((first == 0xe0 && bytes[1] < 0xa0) || (first == 0xed && bytes[1] >= 0xa0) ||
        (first == 0xf0 && bytes[1] < 0x90) || (first == 0xf4 && bytes[1] >= 0x90))
        return 0;
    return width;
}

static Value xml_tag(const unsigned char *source, uint32_t length) {
    Value signs = reserve(ARRAY, length);
    if (signs.kind == INVALID)
        return signs;
    signs.count = 0;
    for (uint32_t at = 0; at < length;) {
        uint32_t width = utf8_scalar_width(source + at, length - at);
        if (!width)
            return invalid();
        cells[signs.data + signs.count++] = text(source + at, width);
        at += width;
    }
    return OBJECT_OF(K("текст"), text(source, length), K("знаки"), signs);
}

static int read_token(Value span, uint32_t length, XmlToken *token) {
    if (span.kind != ARRAY || (span.count != 2 && span.count != 4))
        return 0;
    const Value *values = &cells[span.data];
    uint32_t indices[4];
    for (uint32_t i = 0; i < span.count; ++i) {
        if (values[i].kind != INT || values[i].data < 0 || values[i].data > length)
            return 0;
        indices[i] = (uint32_t)values[i].data;
        if (i && indices[i] < indices[i - 1])
            return 0;
    }
    if (span.count == 2) {
        *token = (XmlToken){indices[0], indices[1], indices[1], indices[1]};
    } else {
        *token = (XmlToken){indices[0], indices[1], indices[2], indices[3]};
        if (token->closing == token->to)
            return 0;
    }
    return token->from < token->opening_end;
}

static Value make_token(const unsigned char *window, const XmlToken *token, uint32_t offset) {
    Value opening = xml_tag(window + token->from, token->opening_end - token->from);
    Value closing = NONE, closing_address = NONE;
    if (token->closing != token->to) {
        closing = xml_tag(window + token->closing, token->to - token->closing);
        closing_address = N(offset + token->closing);
    }
    for (uint32_t at = token->opening_end; at < token->closing;) {
        uint32_t width = utf8_scalar_width(window + at, token->closing - at);
        if (!width)
            return invalid();
        at += width;
    }
    return OBJECT_OF(K("начало"), opening, K("конец"), closing,
        K("тело"), text(window + token->opening_end, token->closing - token->opening_end),
        K("смещение"), N(offset + token->from), K("адрес-закрытия"), closing_address);
}

static Value retain_text(Value value) {
    if (value.kind == NIL)
        return value;
    if (value.kind != TEXT || value.count > XML_EVENT_BYTES - xml_bytes)
        return invalid();
    const unsigned char *source = (const unsigned char *)(intptr_t)value.data;
    unsigned char *destination = xml_event_bytes + xml_bytes;
    for (uint32_t i = 0; i < value.count; ++i)
        destination[i] = source[i];
    xml_bytes += value.count;
    return text(destination, value.count);
}

static int retain_event(Value file, Value event) {
    if (xml_count == XML_EVENTS)
        return 0;
    XmlEvent *out = &xml_events[xml_count++];
    out->file = file;
    out->kind = retain_text(path(event, K("вид"), 0));
    out->choice = retain_text(path(event, K("выбор"), 0));
    out->line = retain_text(path(event, K("текст"), 0));
    out->offset = path(event, K("смещение"), 0);
    out->stack = retain_text(path(event, K("путь"), 0));
    return !failed && out->offset.kind == INT;
}

static XmlCheck scan_xml(Value file, const unsigned char *bytes, uint32_t length) {
    uint32_t stack_size = 0, offset = 0;
    while (offset < length) {
        uint32_t available = length - offset;
        if (available > XML_WINDOW) available = XML_WINDOW;
        const unsigned char *window = bytes + offset;
        xml_reset();
        Value input = OBJECT_OF(K("окно"), encoded_window(window, available),
                                K("конец"), ((Value){offset + available == length, 0, BOOL}));
        Value scanned = ldml_lex(input);
        Value spans = path(scanned, K("метки"), 0);
        Value progress = path(scanned, K("продвижение"), 0);
        Value reason = path(scanned, K("отказ"), 0);
        if (failed || spans.kind != ARRAY || spans.count != XML_TOKENS ||
            progress.kind != INT || progress.data < 0 || progress.data > available)
            return (XmlCheck){1, offset, NONE, NONE};
        // Отказ лексики живёт в арене. Сохраняем его до следующего вызова.
        reason = retain_text(reason);
        if (failed)
            return (XmlCheck){1, offset, NONE, NONE};
        XmlToken tokens[XML_TOKENS];
        unsigned count = 0;
        for (uint32_t i = 0; i < spans.count; ++i) {
            Value span = cells[spans.data + i];
            if (span.kind != NIL && !read_token(span, (uint32_t)progress.data, &tokens[count++]))
                return (XmlCheck){2, offset, NONE, NONE};
        }
        if (count) {
            xml_reset();
            Value items = reserve(ARRAY, count);
            for (unsigned i = 0; i < count; ++i)
                cells[items.data + i] = make_token(window, &tokens[i], offset);
            Value state = ldml_select(OBJECT_OF(K("файл"), file, K("токены"), items,
                                                 K("путь"), text(xml_stack, stack_size)));
            Value stack = path(state, K("путь"), 0);
            Value events = path(state, K("события"), 0);
            if (failed || stack.kind != TEXT || stack.count > sizeof(xml_stack) || events.kind != ARRAY)
                return (XmlCheck){3, offset, NONE, NONE};
            for (uint32_t i = 0; i < events.count; ++i) {
                Value event = cells[events.data + i];
                if (event.kind == NIL)
                    continue;
                Value refusal = path(event, K("отказ"), 1);
                if (refusal.kind == TEXT) {
                    Value at = path(event, K("смещение"), 0);
                    return (XmlCheck){4, (uint32_t)at.data, refusal, path(event, K("путь"), 0)};
                }
                if (!retain_event(file, event))
                    return (XmlCheck){5, offset, NONE, NONE};
            }
            const unsigned char *source = (const unsigned char *)(intptr_t)stack.data;
            for (uint32_t i = 0; i < stack.count; ++i)
                xml_stack[i] = source[i];
            stack_size = stack.count;
        }
        Value current_stack = text(xml_stack, stack_size);
        if (reason.kind == TEXT)
            return (XmlCheck){4, offset + (uint32_t)progress.data, reason, current_stack};
        if (progress.data == 0)
            return (XmlCheck){4, offset, K("предел-токена"), current_stack};
        offset += (uint32_t)progress.data;
    }
    if (stack_size)
        return (XmlCheck){4, offset, K("обрыв-XML"), text(xml_stack, stack_size)};
    return (XmlCheck){0, offset, NONE, NONE};
}

static int collect_fields(Value requests, uint32_t values_at) {
    for (uint32_t i = 0; i < requests.count; ++i) {
        xml_reset();
        Value request = cells[requests.data + i];
        Value file = path(request, K("файл"), 0);
        Value kind = path(request, K("вид"), 0);
        Value parents = path(request, K("родители"), 0);
        Value expected = path(request, K("ожидание"), 0);
        Value events = reserve(ARRAY, xml_count);
        if (events.kind == INVALID)
            return 0;
        events.count = 0;
        for (uint32_t j = 0; j < xml_count; ++j) {
            const XmlEvent *event = &xml_events[j];
            if (equal(event->file, file) && equal(event->kind, kind))
                cells[events.data + events.count++] = OBJECT_OF(K("выбор"), event->choice,
                    K("текст"), event->line, K("смещение"), event->offset, K("путь"), event->stack);
        }
        Value resolved = ldml_resolve(OBJECT_OF(K("файл"), file, K("вид"), kind,
                                                 K("родители"), parents, K("события"), events));
        Value field = ldml_field(resolved);
        Value value = path(field, K("значение"), 0);
        if (failed || !equal(value, expected))
            return 0;
        Value key_items = reserve(ARRAY, 2);
        cells[key_items.data] = file;
        cells[key_items.data + 1] = kind;
        cells[values_at + 2 * i] = retain_text(join_text(K(":"), key_items));
        cells[values_at + 2 * i + 1] = retain_text(value);
        if (failed)
            return 0;
    }
    return 1;
}

static int check_numbers(Value numbers, Value fields) {
    for (uint32_t i = 0; i < numbers.count; ++i) {
        xml_reset();
        Value sample = cells[numbers.data + i];
        Value input = OBJECT_OF(K("целое"), path(sample, K("целое"), 0),
                                 K("десятая"), path(sample, K("десятая"), 0), K("поля"), fields);
        if (path(sample, K("подмена-правила"), 1).kind != NIL) {
            Value changed = object_from(&cells[fields.data], fields.count);
            if (changed.kind == INVALID)
                return 0;
            for (uint32_t j = 0; j < fields.count; ++j)
                if (equal(cells[changed.data + 2 * j], K("supplemental/plurals.xml:правило-one")))
                    cells[changed.data + 2 * j + 1] = K("v = 0 @integer 1");
            cells[input.data + 5] = changed;
        }
        Value result = ldml_label(input);
        if (failed || !equal(result, path(sample, K("ожидание"), 0)))
            return 0;
    }
    return 1;
}

int fuma_check_cldr(const unsigned char *root, uint64_t root_size,
                    const unsigned char *ru, uint64_t ru_size,
                    const unsigned char *plurals, uint64_t plurals_size) {
    cursor = 0;
    failed = 0;
    Value fixtures = ldml_fixtures();
    Value requests = path(fixtures, K("поля"), 0);
    Value numbers = path(fixtures, K("числа"), 0);
    Value negatives = path(fixtures, K("отказы"), 0);
    Value fields = reserve(OBJECT, requests.count);
    fixture_floor = cursor;
    if (failed || requests.count != 20 || numbers.count != 14 || negatives.count != 4)
        return 1;
    xml_count = 0;
    xml_bytes = 0;
    XmlCheck check = scan_xml(K("main/root.xml"), root, (uint32_t)root_size);
    if (check.stage) return 50 + check.stage;
    check = scan_xml(K("main/ru.xml"), ru, (uint32_t)ru_size);
    if (check.stage == 4 && check.offset == 0 &&
        equal(check.reason, K("текст-вне-листа")) && equal(check.stack, K("")))
        return FUMA_A64_CLDR_REJECTION;
    if (check.stage) return 60 + check.stage;
    check = scan_xml(K("supplemental/plurals.xml"), plurals, (uint32_t)plurals_size);
    if (check.stage) return 70 + check.stage;
    if (!collect_fields(requests, (uint32_t)fields.data)) return 8;
    if (!check_numbers(numbers, fields)) return 9;

    for (uint32_t i = 0; i < negatives.count; ++i) {
        xml_reset();
        xml_count = 0;
        xml_bytes = 0;
        Value fixture = cells[negatives.data + i];
        Value xml = path(fixture, K("xml"), 0);
        Value reason = path(fixture, K("отказ"), 0);
        Value offset = path(fixture, K("смещение"), 0);
        Value stack = path(fixture, K("путь"), 0);
        check = scan_xml(K("main/ru.xml"), (const unsigned char *)(intptr_t)xml.data, xml.count);
        if (check.stage != 4 || !equal(check.reason, reason) ||
            check.offset != offset.data || !equal(check.stack, stack))
            return 10 + (int)i;
    }
    return 0;
}
