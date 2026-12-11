#include <windows.h>
#include <bcrypt.h>
#include <limits.h>

static inline int fum_windows_sha256(const unsigned char *data, size_t count, unsigned char *digest) {
    if (count > ULONG_MAX) {
        return 0;
    }
    BCRYPT_ALG_HANDLE algorithm = NULL;
    if (BCryptOpenAlgorithmProvider(&algorithm, BCRYPT_SHA256_ALGORITHM, NULL, 0) < 0) {
        return 0;
    }
    NTSTATUS status = BCryptHash(algorithm, NULL, 0, (PUCHAR)data, (ULONG)count, digest, 32);
    BCryptCloseAlgorithmProvider(algorithm, 0);
    return status >= 0;
}
