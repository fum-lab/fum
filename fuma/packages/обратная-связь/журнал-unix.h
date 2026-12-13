#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <dirent.h>
#include <sys/file.h>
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

typedef struct { int64_t id, parent, cause; int payload, tag; uint32_t units[4]; } Entry;

enum { INITIAL = 252, GRANT = 253 };

static int allocate_units(uint32_t remaining[4], const uint32_t units[4], int64_t revision) {
    cursor = 0;
    Value input = reserve(ARRAY, 2), root = reserve(ARRAY, 1);
    if (failed) return 5;
    cells[root.data] = (Value){1, 0, INT};
    for (int i = 0; i < 2; ++i) {
        Value row = reserve(ARRAY, 4), amounts = reserve(ARRAY, 4);
        if (failed) return 5;
        cells[input.data + i] = row;
        cells[row.data] = root;
        cells[row.data + 1] = (Value){revision, 0, INT};
        cells[row.data + 2] = (Value){i ? 1 : 7, 0, INT};
        cells[row.data + 3] = amounts;
        for (int j = 0; j < 4; ++j)
            cells[amounts.data + j] = (Value){i ? units[j] : remaining[j], 0, INT};
    }
    Value result = delegate_budget(input);
    if (failed || result.kind != ARRAY || result.count != 2) return 5;
    if (cells[result.data + 1].kind == NIL) return 11;
    Value parent = cells[result.data];
    if (parent.kind != ARRAY || parent.count != 4) return 5;
    Value next = cells[parent.data + 3];
    if (next.kind != ARRAY || next.count != 4) return 5;
    for (int i = 0; i < 4; ++i) {
        Value v = cells[next.data + i];
        if (v.kind != INT || v.data < 0 || v.data > remaining[i]) return 5;
        remaining[i] = (uint32_t)v.data;
    }
    return 0;
}

static int64_t positive(const char *text) {
    char *end;
    errno = 0;
    int64_t n = strtoll(text, &end, 10);
    return errno || *end || n <= 0 ? 0 : n;
}

enum { SLOT_BYTES = 27 };
static const unsigned char *image;
static int64_t count;
static int packing;

static int decode_entry(const unsigned char *bytes, size_t n, Entry *entry) {
    if (n != 1 && n != 10 && n != 26) return 4;
    int bad = 0;
    *entry = (Entry){.payload = bytes[n - 1]};
    if (n > 1) {
        if (n == 26 && (bytes[0] == INITIAL || bytes[0] == GRANT)) {
            entry->tag = bytes[0];
            for (int i = 0; i < 16; ++i)
                entry->units[i/4] = entry->units[i/4] * 256 + bytes[9+i];
        } else bad = bytes[0] != (n == 10 ? 255 : 254);
        int64_t *fields[] = {&entry->id, &entry->parent, &entry->cause};
        for (size_t j = 0; j < (entry->tag ? 1 : (n - 2) / 8); ++j) {
            uint64_t value = 0;
            for (int i = 1; i <= 8; ++i) value = value * 256 + bytes[8 * j + i];
            if (!value || value > INT64_MAX) bad = 1;
            else *fields[j] = (int64_t)value;
        }
    }
    if (bad || entry->payload < 'A' || entry->payload > 'Z') return 4;
    return 0;
}

static int mapped_entry(int64_t address, Entry *entry) {
    if (address < 1 || address > count) return 4;
    const unsigned char *slot = image + (size_t)(address - 1) * SLOT_BYTES;
    for (size_t i = 1u + slot[0]; i < SLOT_BYTES; ++i)
        if (slot[i]) return 4;
    return decode_entry(slot + 1, slot[0], entry);
}

static int read_entry(int fd, Entry *entry, int export_slot) {
    struct stat info;
    if (fstat(fd, &info) || !S_ISREG(info.st_mode)) return 4;
    size_t n = info.st_size;
    if (n != 1 && n != 10 && n != 26) return 4;
    unsigned char *bytes = mmap(NULL, n, PROT_READ, MAP_SHARED, fd, 0);
    if (bytes == MAP_FAILED) return 4;
    int result = decode_entry(bytes, n, entry);
    if (!result && export_slot) {
        unsigned char slot[SLOT_BYTES] = {(unsigned char)n};
        memcpy(slot + 1, bytes, n);
        if (fwrite(slot, 1, sizeof slot, stdout) != sizeof slot) result = 4;
    }
    return munmap(bytes, n) ? 4 : result;
}

static int verify_cause(int64_t address, int64_t parent, int64_t cause) {
    if (!parent) return cause == 0;
    char name[32];
    snprintf(name, sizeof name, "%lld.entry", (long long)parent);
    int fd = parent <= count ? -1 : open(name, O_RDONLY | O_NOFOLLOW | O_NONBLOCK);
    Entry entry = {0};
    if (parent <= count) {
        if (mapped_entry(parent, &entry)) return 0;
    } else if (fd >= 0) {
        int invalid = read_entry(fd, &entry, 0);
        if (close(fd) || invalid) return 0;
    }
    int64_t fact[] = {address, parent, cause, entry.id, 0, 0};
    Value result = apply_fact(fact, check_cause);
    return !failed && result.kind == INT && result.data == 1;
}

// Нижняя оценка последнего занятого адреса. После обхода допустимы новые публикации.
static int observed_end(int64_t *last) {
    struct stat mark;
    if (!lstat(".issued", &mark)) {
        if (!S_ISREG(mark.st_mode) || mark.st_nlink != 1) return 4;
        if (mark.st_size > *last) *last = mark.st_size;
    } else if (errno != ENOENT) return 4;
    DIR *dir = opendir(".");
    if (!dir) return 4;
    int bad = 0;
    for (;;) {
        errno = 0;
        struct dirent *item = readdir(dir);
        if (!item) {
            bad = errno != 0;
            break;
        }
        const char *name = item->d_name;
        size_t length = strlen(name);
        if (length < 6 || strcmp(name + length - 6, ".entry")) continue;
        char *end;
        int64_t address = strtoll(name, &end, 10);
        if (errno || name[0] < '1' || name[0] > '9' || end != name + length - 6) {
            bad = 1;
            break;
        }
        if (address > *last) *last = address;
    }
    return closedir(dir) || bad ? 4 : 0;
}

// Длина разреженного файла задаёт последнюю выдачу даже при потере данных.
static int publish(const char *temp, const char *name, int64_t address, int interrupt) {
    int fd = open(".issued", O_WRONLY | O_CREAT | O_NOFOLLOW | O_NONBLOCK, 0600);
    if (fd < 0) return errno;
    struct stat mark;
    int error = 0;
    if (flock(fd, LOCK_EX) || fstat(fd, &mark)) error = errno;
    else if (!S_ISREG(mark.st_mode) || mark.st_nlink != 1) error = EINVAL;
    else if (mark.st_size >= address) {
        struct stat winner;
        error = lstat(name, &winner) ? EIO : EEXIST;
    } else {
        ssize_t written = pwrite(fd, "1", 1, address - 1);
        if (written != 1) error = written < 0 ? errno : EIO;
        else if (fsync(fd)) error = errno;
        else if (interrupt) _exit(8);
        else if (link(temp, name)) error = errno;
    }
    if (close(fd) && !error) error = errno;
    return error;
}

int main(int argc, char **argv) {
    int branch = argc == 5 && !strcmp(argv[1], "--fork");
    int resume = argc >= 4 && !strcmp(argv[1], "--resume");
    struct stat pinned;
    int bound = !lstat(".base", &pinned);
    if (!bound && errno != ENOENT) return 4;
    if (bound && !resume && !branch) return 4;
    if (branch || resume || (argc == 4 && !strcmp(argv[1], "--mapped"))) {
        count = positive(argv[3]);
        if (!count || (uint64_t)count > PTRDIFF_MAX / SLOT_BYTES) return 2;
        size_t size = (size_t)count * SLOT_BYTES;
        int fd = open(argv[2], O_RDONLY | O_NOFOLLOW | O_NONBLOCK);
        struct stat info;
        if (fd < 0 || fstat(fd, &info) || !S_ISREG(info.st_mode) || info.st_size != (off_t)size) return 4;
        if (branch) {
            if (mkdir(argv[4], 0700)) return 4;
            int dir = open(argv[4], O_RDONLY | O_DIRECTORY | O_NOFOLLOW);
            struct stat linked;
            if (dir < 0 || linkat(AT_FDCWD, argv[2], dir, ".base", 0) ||
                fstatat(dir, ".base", &linked, AT_SYMLINK_NOFOLLOW) ||
                linked.st_dev != info.st_dev || linked.st_ino != info.st_ino ||
                fsync(dir) || close(dir) || close(fd)) return 4;
            return 0;
        }
        if (resume && ((argc > 4 && !bound) || (bound &&
            (pinned.st_dev != info.st_dev || pinned.st_ino != info.st_ino)))) return 4;
        image = mmap(NULL, size, PROT_READ, MAP_SHARED, fd, 0);
        if (close(fd) || image == MAP_FAILED) return 4;
        argc -= 3;
        argv += 3;
        if (argc > 1 && argc != 4 && argc != 6 && argc != 8 &&
            !(argc == 2 && !strcmp(argv[1], "--balance"))) return 2;
    }
    packing = argc == 2 && !strcmp(argv[1], "--pack");
    if (packing) argc = 1;
    int balance = argc == 2 && !strcmp(argv[1], "--balance");
    if (balance) argc = 1;
    int history = (!balance && image && argc == 1) || (argc == 2 && !strcmp(argv[1], "--history"));
    if (argc > 8 || argc == 7 || argc == 5 || (!history && argc > 1 && (strlen(argv[1]) != 1 || *argv[1] < 'A' || *argv[1] > 'Z'))) return 2;
    char temp[] = ".pending-XXXXXX";
    int writing = argc > 1 && !history;
    const char *mode = argc >= 3 ? argv[2] : "append";
    uint32_t remaining[4] = {0}, units[4] = {0};
    int budget = 0, init = !strcmp(mode, "init");
    int tag = argc == 8 ? (init ? INITIAL : GRANT) : 0;
    if (init && !tag) return 2;
    if (tag) for (int i = 0; i < 4; ++i) {
        int64_t value = positive(argv[4+i]);
        if (value > UINT32_MAX || (!value && strcmp(argv[4+i], "0"))) return 2;
        units[i] = (uint32_t)value;
    }
    const char *wait = NULL;
    if (!strcmp(mode, "wait")) wait = argv[1];
    else if (!strcmp(mode, "wait-A") || !strcmp(mode, "wait-B")) wait = mode + 5;
    else if (!init && strcmp(mode, "append") && strcmp(mode, "sync-error") &&
             strcmp(mode, "lost") && strcmp(mode, "reserved") && strcmp(mode, "stop")) return 2;
    int64_t id = argc >= 4 ? positive(argv[3]) : 0, found = 0;
    int64_t parent = argc == 6 ? positive(argv[4]) : 0;
    int64_t cause = argc == 6 ? positive(argv[5]) : 0;
    if ((argc >= 4 && !id) || (argc == 6 && (!parent || !cause))) return 2;
    int64_t last = count;
    if ((!image || resume) && observed_end(&last)) return 4;
    int staged = 0;
    int64_t state = 0, attempt = 0;
    for (int64_t address = 1; address < INT64_MAX; ) {
        char name[32];
        snprintf(name, sizeof name, "%lld.entry", (long long)address);
        int mapped = address <= count;
        int offline = image && !resume;
        int fd = mapped || offline ? -1 : open(name, O_RDONLY | O_NOFOLLOW | O_NONBLOCK);
        if (!mapped && !offline && fd < 0 && errno != ENOENT) return 4;
        int ready = mapped || fd >= 0;
        if (ready) {
            Entry entry;
            int invalid = mapped ? mapped_entry(address, &entry) : read_entry(fd, &entry, packing);
            if ((!mapped && close(fd)) || invalid) return 4;
            if (!verify_cause(address, entry.parent, entry.cause)) return 9;
            if (address == 1 && entry.tag == INITIAL) {
                budget = 1;
                memcpy(remaining, entry.units, sizeof remaining);
            } else if (budget) {
                if (entry.tag != GRANT || allocate_units(remaining, entry.units, address - 2)) return 4;
            } else if (entry.tag) return 4;
            int payload = entry.payload;
            int64_t stored = entry.id;
            if (history && printf("%" PRId64 " %" PRId64 " %" PRId64 " %c\n",
                                  stored, entry.parent, entry.cause, payload) < 0) return 4;
            if (writing && id) {
                if (id == stored && (tag != entry.tag || memcmp(units, entry.units, sizeof units) || entry.parent != parent || entry.cause != cause)) return 9;
                int64_t fact[] = {id, stored, *argv[1], payload, found, address};
                Value match = apply_fact(fact, match_operation);
                if (failed || match.kind != INT || match.data < 0 || match.data > address) return 9;
                found = match.data;
            }
            if (!writing && !balance && !packing && !history && printf("%c\n", payload) < 0) return 4;
        }
        cursor = 0;
        int64_t decision = state;
        int64_t observation[] = {address, last, ready, 0, 0, 0};
        Value status = apply_fact(observation, address_status);
        if (failed || status.kind != INT) return 5;
        if (status.data == -1) return 10;
        if (status.data != ready || (!ready && address <= last)) return 5;
        cursor = 0;
        if (journal_decide(&decision, ready || writing, ready, address)) return 5;
        if (ready) {
            state = decision;
            ++address;
            continue;
        }
        if (balance) {
            if (!budget || decision != -1) return 11;
            return printf("%u %u %u %u\n", remaining[0], remaining[1], remaining[2], remaining[3]) < 0 || fflush(stdout);
        }
        if (!writing) return decision != -1 || fflush(stdout);
        if (decision != address) return 5;
        if (found) return confirm(found, 0, staged ? temp : NULL, 0);
        if (budget) {
            if (tag != GRANT) return 11;
            uint32_t trial[4];
            memcpy(trial, remaining, sizeof trial);
            int result = allocate_units(trial, units, address - 2);
            if (result) {
                if (staged) unlink(temp);
                return result;
            }
        } else if (tag && (tag != INITIAL || address != 1)) return 11;
        if (!staged) {
            if (!verify_cause(address, parent, cause)) return 9;
            unsigned char record[26] = {parent ? 254 : 255};
            int length = (parent || tag) ? 26 : id ? 10 : 1;
            int64_t fields[] = {id, parent, cause};
            for (int j = 0; j < (length - 1) / 8; ++j)
                for (int i = 1; i <= 8; ++i) record[8*j+i] = (unsigned char)(fields[j] >> (8*(8-i)));
            if (tag) {
                record[0] = tag;
                for (int i = 0; i < 16; ++i) record[9+i] = (unsigned char)(units[i/4] >> (24 - 8*(i%4)));
            }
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
        int error = publish(temp, name, address, !strcmp(mode, "reserved"));
        int action = observe(address, ++attempt, 1, error, start);
        if (action == 1 && error == EEXIST) continue;
        if (action != 2 || error) return error ? 6 : 7;
        if (!strcmp(mode, "lost")) _exit(8);
        return confirm(decision, attempt, temp, !strcmp(mode, "sync-error"));
    }
    return 5;
}
