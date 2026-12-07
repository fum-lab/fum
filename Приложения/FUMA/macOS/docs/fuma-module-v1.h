#ifndef FUMA_MODULE_V1_H
#define FUMA_MODULE_V1_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define FUMA_MODULE_V1_MAX_INPUT_BYTES UINT32_C(262144)
#define FUMA_MODULE_V1_MAX_OUTPUT_BYTES UINT32_C(1048576)

enum {
    FUMA_MODULE_V1_OK = 0,
    FUMA_MODULE_V1_OPERATOR_ERROR = 1,
    FUMA_MODULE_V1_CALL_ERROR = 2,
};

typedef uint64_t fuma_module_evaluate_v1_fn(
    const uint8_t *input, uint32_t input_size,
    uint8_t *output, uint32_t output_capacity);

/* Старшие 32 бита — статус, младшие — длина полезных байтов. */
fuma_module_evaluate_v1_fn fuma_module_evaluate_v1;

#ifdef __cplusplus
}
#endif

#endif
