#include <stdint.h>
#include <stdio.h>

typedef struct {
    int64_t value;
    int64_t valid;
} Result;

extern Result fuma_machine_page(int64_t first, int64_t second, int64_t third);
extern const int64_t fuma_cases[];

int main(void) {
    const int64_t rows = fuma_cases[0];
    if (rows != FUMA_ROW_COUNT || rows < 1 || rows > 2047) return 2;
    const int64_t *row = fuma_cases + 1;
    for (int64_t index = 0; index < rows; ++index, row += 5) {
        const Result answer = fuma_machine_page(row[0], row[1], row[2]);
        if (answer.value != row[3] || answer.valid != row[4]) {
            puts("FUMA:UNIX:IMAGE:NO");
            return 1;
        }
    }
    puts("FUMA:UNIX:IMAGE:OK");
    return 0;
}
