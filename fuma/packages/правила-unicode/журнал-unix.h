#include <stdio.h>
#include <stdlib.h>

static const JournalQuery queries[] = {
#include "queries.h"
};

int main(int argc, char **argv) {
    if (argc != 2) return 3;
    FILE *file = fopen(argv[1], "rb");
    if (!file) return 3;
    if (fseek(file, 0, SEEK_END)) {
        fclose(file);
        return 3;
    }
    const long length = ftell(file);
    if (length <= 0 || fseek(file, 0, SEEK_SET)) {
        fclose(file);
        return 3;
    }
    unsigned char *bytes = malloc((size_t)length);
    if (!bytes) {
        fclose(file);
        return 3;
    }
    const size_t count = fread(bytes, 1, (size_t)length, file);
    const int close_status = fclose(file);
    const int result = count == (size_t)length && close_status == 0 ?
        fuma_check_ucd_journal(bytes, count, queries, sizeof(queries) / sizeof(*queries)) : 3;
    free(bytes);
    puts(result == 0 ? "FUMA:UNIX:UCD:OK" : result == 2 ? "FUMA:UNIX:UCD:CRC" : "FUMA:UNIX:UCD:NO");
    return result;
}
