#ifndef FUM_ARCHIVE_POSIX_H
#define FUM_ARCHIVE_POSIX_H

#include <sys/types.h>

int fum_archive_open_at(int directory, const char *path, int flags, mode_t mode);
int fum_archive_rename_exclusive(int source_directory, const char *source,
                                 int destination_directory, const char *destination);

#endif
