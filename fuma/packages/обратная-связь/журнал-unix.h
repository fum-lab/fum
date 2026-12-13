#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/stat.h>
#include <sys/mman.h>
#include <time.h>
#include <inttypes.h>

static Value apply_fact(const int64_t fact[6], Value (*graph)(Value)) {
    cursor = 0;
    Value input = reserve(ARRAY, 6);
    if (failed) return input;
    for (unsigned i = 0; i < input.count; ++i)
        cells[input.data + i] = (Value){fact[i], 0, INT};
    return graph(input);
}

static int observe(int64_t address, int64_t attempt, int phase, int error, struct timespec start) {
    struct timespec end;
    int64_t ns = -1;
    if (!clock_gettime(CLOCK_MONOTONIC, &end))
        ns = (end.tv_sec - start.tv_sec) * INT64_C(1000000000) + end.tv_nsec - start.tv_nsec;
    int64_t fact[] = {address, attempt, phase, error, EEXIST, ns};
    Value action = apply_fact(fact, publication_result);
    if (failed || action.kind != INT) return 0;
    for (unsigned i = 0; i < sizeof fact / sizeof fact[0]; ++i)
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

static int confirm(int64_t address, int64_t attempt, const char *temp, int inject) {
    struct timespec start;
    if (clock_gettime(CLOCK_MONOTONIC, &start)) return 7;
    int dir = open(".", O_RDONLY | O_DIRECTORY);
    if (dir < 0) return 7;
    int error = (temp && unlink(temp)) || fsync(inject ? -1 : dir) ? errno : 0;
    if (close(dir) && !error) error = errno;
    if (observe(address, attempt, 2, error, start) != 3 || error) return 7;
    return printf("%lld\n", (long long)address) < 0 || fflush(stdout);
}

typedef struct { int64_t id, parent, cause; int payload; } Entry;

static int64_t positive(const char *text) {
    char *end;
    errno = 0;
    int64_t n = strtoll(text, &end, 10);
    return errno || *end || n <= 0 ? 0 : n;
}

static int read_entry(int fd, Entry *entry) {
    struct stat info;
    if (fstat(fd, &info) || !S_ISREG(info.st_mode)) return 4;
    size_t n = info.st_size;
    if (n != 1 && n != 10 && n != 26) return 4;
    unsigned char *bytes = mmap(NULL, n, PROT_READ, MAP_SHARED, fd, 0);
    if (bytes == MAP_FAILED) return 4;
    int bad = 0;
    *entry = (Entry){.payload = bytes[n - 1]};
    if (n > 1) {
        bad = bytes[0] != (n == 10 ? 255 : 254);
        int64_t *fields[] = {&entry->id, &entry->parent, &entry->cause};
        for (size_t j = 0; j < (n - 2) / 8; ++j) {
            uint64_t value = 0;
            for (int i = 1; i <= 8; ++i) value = value * 256 + bytes[8 * j + i];
            if (!value || value > INT64_MAX) bad = 1;
            else *fields[j] = (int64_t)value;
        }
    }
    if (munmap(bytes, n) || bad || entry->payload < 'A' || entry->payload > 'Z') return 4;
    return 0;
}

static int verify_cause(int64_t address, int64_t parent, int64_t cause) {
    if (!parent) return cause == 0;
    char name[32];
    snprintf(name, sizeof name, "%lld.entry", (long long)parent);
    int fd = open(name, O_RDONLY | O_NOFOLLOW | O_NONBLOCK);
    Entry entry = {0};
    if (fd >= 0) {
        int invalid = read_entry(fd, &entry);
        if (close(fd) || invalid) return 0;
    }
    int64_t fact[] = {address, parent, cause, entry.id, 0, 0};
    Value result = apply_fact(fact, check_cause);
    return !failed && result.kind == INT && result.data == 1;
}

int main(int argc, char **argv) {
    int history = argc == 2 && !strcmp(argv[1], "--history");
    if (argc > 6 || argc == 5 || (!history && argc > 1 && (strlen(argv[1]) != 1 || *argv[1] < 'A' || *argv[1] > 'Z'))) return 2;
    char temp[] = ".pending-XXXXXX";
    int writing = argc > 1 && !history;
    const char *mode = argc >= 3 ? argv[2] : "append";
    const char *wait = NULL;
    if (!strcmp(mode, "wait")) wait = argv[1];
    else if (!strcmp(mode, "wait-A") || !strcmp(mode, "wait-B")) wait = mode + 5;
    else if (strcmp(mode, "append") && strcmp(mode, "sync-error") &&
             strcmp(mode, "lost") && strcmp(mode, "stop")) return 2;
    int64_t id = argc >= 4 ? positive(argv[3]) : 0, found = 0;
    int64_t parent = argc == 6 ? positive(argv[4]) : 0;
    int64_t cause = argc == 6 ? positive(argv[5]) : 0;
    if ((argc >= 4 && !id) || (argc == 6 && (!parent || !cause))) return 2;
    int staged = 0;
    int64_t state = 0, attempt = 0;
    for (int64_t address = 1; address < INT64_MAX; ) {
        char name[32];
        snprintf(name, sizeof name, "%lld.entry", (long long)address);
        int fd = open(name, O_RDONLY | O_NOFOLLOW | O_NONBLOCK);
        if (fd < 0 && errno != ENOENT) return 4;
        int ready = fd >= 0;
        if (ready) {
            Entry entry;
            int invalid = read_entry(fd, &entry);
            if (close(fd) || invalid) return 4;
            if (!verify_cause(address, entry.parent, entry.cause)) return 9;
            int payload = entry.payload;
            int64_t stored = entry.id;
            if (history && printf("%" PRId64 " %" PRId64 " %" PRId64 " %c\n",
                                  stored, entry.parent, entry.cause, payload) < 0) return 4;
            if (writing && id) {
                if (id == stored && (entry.parent != parent || entry.cause != cause)) return 9;
                int64_t fact[] = {id, stored, *argv[1], payload, found, address};
                Value match = apply_fact(fact, match_operation);
                if (failed || match.kind != INT || match.data < 0 || match.data > address) return 9;
                found = match.data;
            }
            if (!writing && !history && printf("%c\n", payload) < 0) return 4;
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
        if (found) return confirm(found, 0, staged ? temp : NULL, 0);
        if (!staged) {
            if (!verify_cause(address, parent, cause)) return 9;
            unsigned char record[26] = {parent ? 254 : 255};
            int length = parent ? 26 : id ? 10 : 1;
            int64_t fields[] = {id, parent, cause};
            for (int j = 0; j < (length - 1) / 8; ++j)
                for (int i = 1; i <= 8; ++i) record[8*j+i] = (unsigned char)(fields[j] >> (8*(8-i)));
            record[length - 1] = *argv[1];
            int pending = mkstemp(temp);
            if (pending < 0 || write(pending, record, length) != length ||
                fsync(pending) || close(pending)) return 3;
            staged = 1;
            if (!strcmp(mode, "stop")) _exit(8);
        }
        if (wait && barrier(wait)) return 6;
        wait = NULL;
        struct timespec start;
        if (clock_gettime(CLOCK_MONOTONIC, &start)) return 6;
        int error = link(temp, name) ? errno : 0;
        int action = observe(address, ++attempt, 1, error, start);
        if (action == 1 && error == EEXIST) continue;
        if (action != 2 || error) return error ? 6 : 7;
        if (!strcmp(mode, "lost")) _exit(8);
        return confirm(decision, attempt, temp, !strcmp(mode, "sync-error"));
    }
    return 5;
}
