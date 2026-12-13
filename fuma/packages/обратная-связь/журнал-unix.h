#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/stat.h>
#include <time.h>
#include <inttypes.h>

static int observe(int64_t address, int64_t attempt, int phase, int error, struct timespec start) {
    struct timespec end;
    int64_t ns = -1;
    if (!clock_gettime(CLOCK_MONOTONIC, &end))
        ns = (end.tv_sec - start.tv_sec) * INT64_C(1000000000) + end.tv_nsec - start.tv_nsec;
    int64_t fact[] = {address, attempt, phase, error, EEXIST, ns};
    cursor = 0;
    Value input = reserve(ARRAY, sizeof fact / sizeof fact[0]);
    if (failed) return 0;
    for (unsigned i = 0; i < input.count; ++i)
        cells[input.data + i] = (Value){fact[i], 0, INT};
    Value action = publication_result(input);
    if (failed || action.kind != INT) return 0;
    for (unsigned i = 0; i < input.count; ++i)
        if (fprintf(stderr, "%c%" PRId64, i ? ',' : '[', fact[i]) < 0) return 0;
    if (fprintf(stderr, ",%" PRId64 "]\n", action.data) < 0 || fflush(stderr)) return 0;
    return (int)action.data;
}

// Стенд использует отдельный каталог. Читатели видят только опубликованные имена.
static int barrier(const char *producer) {
    char name[16];
    snprintf(name, sizeof name, "%s.ready", producer);
    int fd = open(name, O_CREAT | O_EXCL | O_WRONLY, 0600);
    if (fd < 0 || close(fd)) return 1;
    snprintf(name, sizeof name, "%s.go", producer);
    for (int i = 0; i < 500; ++i) {
        if (!access(name, F_OK)) return 0;
        usleep(10000);
    }
    return 1;
}

int main(int argc, char **argv) {
    if (argc > 3 || (argc > 1 && (strlen(argv[1]) != 1 || *argv[1] < 'A' || *argv[1] > 'Z'))) return 2;
    char temp[] = ".pending-XXXXXX";
    int writing = argc > 1;
    int wait = argc == 3 && !strcmp(argv[2], "wait");
    if (writing) {
        int fd = mkstemp(temp);
        if (fd < 0 || write(fd, argv[1], 1) != 1 || fsync(fd) || close(fd)) return 3;
        if (argc == 3 && !strcmp(argv[2], "stop")) _exit(8);
    }
    int64_t state = 0, attempt = 0;
    for (int64_t address = 1; address < INT64_MAX; ) {
        char name[32];
        snprintf(name, sizeof name, "%lld.entry", (long long)address);
        int fd = open(name, O_RDONLY | O_NOFOLLOW | O_NONBLOCK);
        if (fd < 0 && errno != ENOENT) return 4;
        int ready = fd >= 0;
        if (ready) {
            char bytes[2];
            struct stat info;
            if (fstat(fd, &info) || !S_ISREG(info.st_mode) || read(fd, bytes, 2) != 1 ||
                close(fd) || bytes[0] < 'A' || bytes[0] > 'Z') return 4;
            if (!writing && printf("%c\n", bytes[0]) < 0) return 4;
        }
        cursor = 0;
        int64_t decision = state;
        if (journal_decide(&decision, ready || writing, ready, address)) return 5;
        if (ready) {
            state = decision;
            ++address;
            continue;
        }
        if (!writing) return decision != -1 || fflush(stdout);
        if (decision != address) return 5;
        if (wait && barrier(argv[1])) return 6;
        wait = 0;
        struct timespec start;
        if (clock_gettime(CLOCK_MONOTONIC, &start)) return 6;
        int error = link(temp, name) ? errno : 0;
        int action = observe(address, ++attempt, 1, error, start);
        if (action == 1 && error == EEXIST) continue;
        if (action != 2 || error) return error ? 6 : 7;
        if (clock_gettime(CLOCK_MONOTONIC, &start)) return 7;
        int dir = open(".", O_RDONLY | O_DIRECTORY);
        if (dir < 0) return 7;
        int inject = argc == 3 && !strcmp(argv[2], "sync-error");
        error = unlink(temp) || fsync(inject ? -1 : dir) ? errno : 0;
        if (close(dir) && !error) error = errno;
        action = observe(address, attempt, 2, error, start);
        if (action != 3 || error) return 7;
        return printf("%lld\n", (long long)decision) < 0 || fflush(stdout);
    }
    return 5;
}
