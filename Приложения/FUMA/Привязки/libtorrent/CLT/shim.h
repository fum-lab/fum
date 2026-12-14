#pragma once
#include <stddef.h>
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
// Returns a mask (v1=1, v2=2) or a negative status. Output is 20+32 bytes.
int fum_lt_dht_nodes(void);
int fum_lt_sample(const char *metadata, const char *destination);
int fum_lt_hashes(const char *uri, size_t length, uint8_t *out, size_t capacity);
#ifdef __cplusplus
}
#endif
