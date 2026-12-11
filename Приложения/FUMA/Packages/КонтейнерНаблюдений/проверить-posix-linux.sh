#!/bin/bash
set -euo pipefail

[[ $# == 1 && -n $1 ]]
package=$(cd "$(dirname "$0")" && pwd -P)
tar -C "$package/Sources/CFUMArchivePOSIX" -cf - CFUMArchivePOSIX.c include |
    limactl shell "$1" -- bash -c '
        set -euo pipefail
        [[ $(uname -sm) == "Linux aarch64" ]]
        directory=$(mktemp -d)
        trap '\''rm -rf -- "$directory"'\'' EXIT
        cd "$directory"
        tar -xf -
        cat > проверка.c <<'\''C'\''
#include "CFUMArchivePOSIX.h"
#include <assert.h>
#include <errno.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

static int create_file(int directory, const char *name) {
    return fum_archive_open_at(directory, name, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0600);
}

int main(void) {
    assert(mkdir("target", 0700) == 0);
    int target = open("target", O_RDONLY | O_DIRECTORY | O_CLOEXEC);
    assert(target >= 0);
    int source = create_file(AT_FDCWD, "source");
    assert(source >= 0);
    struct stat status;
    assert(fstat(source, &status) == 0 && (status.st_mode & 0777) == 0600);
    assert(write(source, "s", 1) == 1 && close(source) == 0);

    int existing = create_file(target, "file");
    assert(existing >= 0 && write(existing, "t", 1) == 1 && close(existing) == 0);
    errno = 0;
    assert(fum_archive_rename_exclusive(AT_FDCWD, "source", target, "file") == -1 && errno == EEXIST);
    assert(faccessat(AT_FDCWD, "source", F_OK, 0) == 0);
    char byte = 0;
    existing = fum_archive_open_at(target, "file", O_RDONLY | O_NOFOLLOW, 0);
    assert(existing >= 0 && read(existing, &byte, 1) == 1 && byte == "t"[0] && close(existing) == 0);

    assert(fum_archive_rename_exclusive(AT_FDCWD, "source", target, "copy") == 0);
    assert(faccessat(AT_FDCWD, "source", F_OK, 0) == -1 && errno == ENOENT);
    int copy = fum_archive_open_at(target, "copy", O_RDONLY | O_NOFOLLOW, 0);
    assert(copy >= 0 && read(copy, &byte, 1) == 1 && byte == "s"[0] && close(copy) == 0);
    assert(symlinkat("copy", target, "alias") == 0);
    errno = 0;
    assert(fum_archive_open_at(target, "alias", O_RDONLY | O_NOFOLLOW, 0) == -1 && errno == ELOOP);

    assert(mkdir("package", 0700) == 0);
    errno = 0;
    assert(fum_archive_rename_exclusive(AT_FDCWD, "package", AT_FDCWD, "target") == -1 && errno == EEXIST);
    assert(fum_archive_rename_exclusive(AT_FDCWD, "package", target, "published") == 0);
    assert(close(target) == 0);
    return 0;
}
C
        cc -std=gnu11 -Wall -Wextra -Werror -I include CFUMArchivePOSIX.c проверка.c -o проверить
        ./проверить
        printf "%s\n" "Linux ARM64: публикация файла и каталога, EEXIST, O_NOFOLLOW, права 0600"
    '
