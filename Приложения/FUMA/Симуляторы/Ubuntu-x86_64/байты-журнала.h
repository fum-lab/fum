#include <stdint.h>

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
