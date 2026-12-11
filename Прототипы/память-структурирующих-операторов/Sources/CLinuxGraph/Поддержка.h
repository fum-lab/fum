#include <openssl/sha.h>

static inline int fum_sha256(const unsigned char *data, size_t count, unsigned char *digest) {
    return SHA256(data, count, digest) != NULL;
}

#include <fcntl.h>
#include <linux/fs.h>
#include <sys/syscall.h>
#include <unistd.h>

static inline int fum_rename_exclusive(const char *source, const char *destination) {
    return (int)syscall(SYS_renameat2, AT_FDCWD, source, AT_FDCWD, destination, RENAME_NOREPLACE);
}
