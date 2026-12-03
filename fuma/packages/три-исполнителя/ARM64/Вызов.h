#include <stdint.h>

// Apple arm64. В x0 возвращается число, в x1 признак успеха (0 или 1).
typedef struct { int64_t value, valid; } FUMResult;
FUMResult fum_arithmetic(int64_t a, int64_t b, int64_t c);
