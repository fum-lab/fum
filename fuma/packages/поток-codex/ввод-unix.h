#include <stdio.h>
#include <inttypes.h>

static int report(Value state) {
    const Value *s = cells + state.data;
    return printf("[%" PRId64 ",%" PRId64 ",%" PRId64 ",%" PRId64 "]\n",
                  s[0].data, s[1].data, s[2].data, s[3].data) < 0 || fflush(stdout);
}

#include <string.h>
#define KEY(x) text(x, sizeof(x) - 1)

static int accept_range(Value source, Value state, Value position) {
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
    return report(state);
}

int main(int argc, char **argv) {
    if (argc != 2 || !*argv[1]) return 2;
    Value source = text(argv[1], (uint32_t)strlen(argv[1]));
    Value position = reserve(ARRAY, 2);
    if (failed) return 1;
    cells[position.data] = source;
    cells[position.data + 1] = (Value){0, 0, INT};
    Value state = reserve(ARRAY, 4);
    if (failed) return 1;
    for (unsigned j = 0; j < state.count; ++j)
        cells[state.data + j] = (Value){j == 3 ? -1 : 0, 0, INT};
    int byte;
    while ((byte = getchar()) != EOF) {
        if (stream_step(state, (Value){byte, 0, INT})) return 1;
        if (cells[state.data + 3].data >= 0 && accept_range(source, state, position)) return 1;
    }
    if (ferror(stdin)) return 1;
    return cells[state.data + 3].data < 0 && report(state);
}
