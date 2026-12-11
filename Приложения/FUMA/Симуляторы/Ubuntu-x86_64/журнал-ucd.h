/* Included after the generated UCD guest code to share its resource and page types. */
const PropertyPage *fuma_try_property_disk_page(unsigned kind, uint32_t block) {
    (void)kind;
    (void)block;
    return 0;
}

int fuma_publish_property_disk_page(const PropertyPage *page) {
    (void)page;
    return 0;
}

const PropertyPage *fuma_fault_property_page(const unsigned char *start, const unsigned char *end,
                                             unsigned kind, uint32_t block) {
    static PropertyPage page;
    return fuma_build_property_page(start, end, kind, block, &page) ? 0 : &page;
}

static uint64_t read_le64(const unsigned char *bytes) {
    uint64_t value = 0;
    for (unsigned index = 0; index < 8; ++index)
        value |= (uint64_t)bytes[index] << (8 * index);
    return value;
}

static uint32_t resource_crc(const unsigned char *bytes, uint64_t length) {
    uint32_t crc = UINT32_MAX;
    for (uint64_t index = 0; index < length; ++index) {
        crc ^= bytes[index];
        for (unsigned bit = 0; bit < 8; ++bit)
            crc = (crc >> 1) ^ (0xedb88320u & (0u - (crc & 1u)));
    }
    return ~crc;
}

int fuma_check_ucd_journal(const unsigned char *bytes, uint64_t length,
                           const JournalQuery *queries, uint64_t query_count) {
    if (length < 16 || read_le64(bytes) != 0x31304e524a4d5546ull) return 1;
    const uint64_t count = read_le64(bytes + 8);
    if (count > (length - 16) / 32) return 1;
    const uint64_t data_start = 16 + 32 * count;
    const uint64_t ids[] = {9, 10, 11, 1, 12};
    JournalResource resources[5] = {0};
    for (unsigned index = 0; index < 5; ++index) {
        const JournalQuery *query = 0;
        for (uint64_t i = 0; i < query_count; ++i)
            if (queries[i].id == ids[index] && queries[i].version == PROPERTY_UCD_VERSION)
                query = &queries[i];
        if (!query) return 1;
        for (uint64_t i = 0; i < count; ++i) {
            const unsigned char *record = bytes + 16 + 32 * i;
            if (read_le64(record) != query->id || read_le64(record + 8) != query->version) continue;
            const uint64_t offset = read_le64(record + 16);
            const uint64_t size = read_le64(record + 24);
            if (resources[index].bytes || offset < data_start || offset > length ||
                size > length - offset || size != query->length || size > UINT32_MAX) return 1;
            if (resource_crc(bytes + offset, size) != query->crc) return 2;
            resources[index] = (JournalResource){bytes + offset, size};
        }
        if (!resources[index].bytes) return 1;
    }
    if (fuma_check_graphemes(resources[0].bytes, (uint32_t)resources[0].length,
                            resources[1].bytes, (uint32_t)resources[1].length,
                            resources[2].bytes, (uint32_t)resources[2].length)) return 1;
    return fuma_check_normalization_journal(resources, 0, queries, query_count);
}
