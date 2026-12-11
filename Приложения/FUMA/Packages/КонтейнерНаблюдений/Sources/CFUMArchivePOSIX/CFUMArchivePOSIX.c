#if defined(__linux__)
#define _GNU_SOURCE
#endif

#include "CFUMArchivePOSIX.h"
#include <fcntl.h>

#if defined(__APPLE__)
#include <stdio.h>
#elif defined(__linux__)
#include <linux/fs.h>
#include <sys/syscall.h>
#include <unistd.h>
#endif

int fum_archive_open_at(int directory, const char *path, int flags, mode_t mode) {
    return openat(directory, path, flags, mode);
}

int fum_archive_rename_exclusive(int source_directory, const char *source,
                                 int destination_directory, const char *destination) {
#if defined(__APPLE__)
    return renameatx_np(source_directory, source, destination_directory, destination, RENAME_EXCL);
#elif defined(__linux__)
    return (int)syscall(SYS_renameat2, source_directory, source,
                        destination_directory, destination, RENAME_NOREPLACE);
#else
#error "Unsupported archive platform"
#endif
}
