#include <stdio.h>
#include <inttypes.h>

static int report(Value state) {
    const Value *s = cells + state.data;
    return printf("[%" PRId64 ",%" PRId64 ",%" PRId64 ",%" PRId64 "]\n",
                  s[0].data, s[1].data, s[2].data, s[3].data) < 0 || fflush(stdout);
}

#include <string.h>
#define KEY(x) text(x, sizeof(x) - 1)

#include <fcntl.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <unistd.h>

// Архив принадлежит одному источнику и одному писателю.
static FILE *open_archive(const char *name, const char *path, off_t *prefix) {
    int flags = O_RDWR | O_APPEND | O_NOFOLLOW | O_NONBLOCK;
    int fd = open(path, flags | O_CREAT | O_EXCL, 0600);
    int fresh = fd >= 0;
    if (!fresh) fd = open(path, flags);
    struct stat info;
    if (fd < 0 || flock(fd, LOCK_EX | LOCK_NB) || fstat(fd, &info) ||
        !S_ISREG(info.st_mode) || info.st_uid != geteuid() || info.st_nlink != 1 ||
        (info.st_mode & 077)) return NULL;
    FILE *file = fdopen(fd, "a+b");
    if (!file || fseeko(file, 0, SEEK_SET)) return NULL;
    const char magic[] = "FUMSTREAM1";
    if (fresh) {
        if (fwrite(magic, 1, sizeof magic, file) != sizeof magic ||
            fwrite(name, 1, strlen(name)+1, file) != strlen(name)+1 ||
            fflush(file) || fsync(fd)) return NULL;
    } else {
        for (size_t i = 0; i < sizeof magic; ++i)
            if (getc(file) != magic[i]) return NULL;
        for (const unsigned char *p = (const unsigned char *)name; ; ++p) {
            if (getc(file) != *p) return NULL;
            if (!*p) break;
        }
        off_t offset = ftello(file);
        if (offset < 0 || offset > info.st_size) return NULL;
        *prefix = info.st_size - offset;
    }
    return file;
}

static int accept_range(Value source, Value state, Value position, int publish) {
    uint32_t mark = cursor;
    Value start = reserve(ARRAY, 2), range = reserve(ARRAY, 2);
    Value event = reserve(OBJECT, 2), request = reserve(OBJECT, 2);
    if (failed) return 1;
    const Value *s = cells + state.data;
    cells[start.data] = source;
    cells[start.data + 1] = (Value){s[2].data - 1, 0, INT};
    cells[range.data] = s[3];
    cells[range.data + 1] = s[0];
    cells[event.data] = KEY("начало");
    cells[event.data + 1] = start;
    cells[event.data + 2] = KEY("диапазон");
    cells[event.data + 3] = range;
    cells[request.data] = KEY("позиция");
    cells[request.data + 1] = position;
    cells[request.data + 2] = KEY("событие");
    cells[request.data + 3] = event;
    Value result = receive_event(request);
    Value entry = path(result, KEY("запись"), 0);
    Value next = path(result, KEY("позиция"), 0);
    if (failed || !equal(entry, event) || next.kind != ARRAY || next.count != 2 ||
        !equal(cells[next.data], source) || !equal(cells[next.data + 1], s[2])) return 1;
    cells[position.data + 1] = cells[next.data + 1];
    cursor = mark;
    return publish && report(state);
}

int main(int argc, char **argv) {
    if ((argc != 2 && argc != 3) || !*argv[1]) return 2;
    Value source = text(argv[1], (uint32_t)strlen(argv[1]));
    Value position = reserve(ARRAY, 2);
    if (failed) return 1;
    cells[position.data] = source;
    cells[position.data + 1] = (Value){0, 0, INT};
    Value state = reserve(ARRAY, 4);
    if (failed) return 1;
    for (unsigned j = 0; j < state.count; ++j)
        cells[state.data + j] = (Value){j == 3 ? -1 : 0, 0, INT};
    off_t prefix = 0;
    FILE *archive = argc == 3 ? open_archive(argv[1], argv[2], &prefix) : NULL;
    if (argc == 3 && !archive) return 1;
    int byte, changed = 0;
    while ((byte = getchar()) != EOF) {
        int replay = prefix > 0;
        if (replay) {
            if (getc(archive) != byte) return 1;
            if (--prefix == 0 && fseeko(archive, 0, SEEK_END)) return 1;
        }
        if (stream_step(state, (Value){byte, 0, INT})) return 1;
        if (!replay) {
            changed = 1;
            if (archive && putc(byte, archive) == EOF) return 1;
        }
        if (cells[state.data + 3].data >= 0) {
            if (archive && !replay && (fflush(archive) || fsync(fileno(archive)))) return 1;
            if (accept_range(source, state, position, !replay)) return 1;
        }
    }
    if (ferror(stdin) || prefix) return 1;
    if (archive && (fflush(archive) || fsync(fileno(archive)) || fclose(archive))) return 1;
    return (changed || !archive) && cells[state.data + 3].data < 0 && report(state);
}
