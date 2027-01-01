// Привязка одного эталона к таймеру ARM64 и странице ответа VZ.
// Подключается после graph_main и до тела штатной проверки.
static uint64_t before_cells, after_cells, start_tick, end_tick;
static unsigned calls;
static inline uint64_t read_tick(void) {
    uint64_t tick;
    __asm__ volatile ("isb; mrs %0, cntvct_el0; isb" : "=r"(tick) :: "memory");
    return tick;
}
static Value measured_main(Value input) {
    ++calls;
    before_cells = cursor;
    start_tick = read_tick();
    Value answer = graph_main(input);
    end_tick = read_tick();
    after_cells = cursor;
    return answer;
}
#define graph_main measured_main

int fuma_check_graph(void);
int fuma_check_graph_write(volatile int64_t *page, uint32_t capacity) {
    if (capacity != 4096 || page[0] != 0x31544d46) return 1;
    for (unsigned i = 1; i < 512; ++i) if (page[i]) return 1;
    uint64_t frequency, control;
    __asm__ volatile ("mrs %0, cntfrq_el0" : "=r"(frequency));
    __asm__ volatile ("mrs %0, sctlr_el1" : "=r"(control));
    int status = fuma_check_graph();
    if (status) {
        page[1] = status;
        page[0] = 0x31454d46;
        return 0;
    }
    if (calls != 1 || !frequency || end_tick <= start_tick ||
        after_cells < before_cells || after_cells > CELL_LIMIT) return 1;
    page[1] = frequency;
    page[2] = end_tick - start_tick;
    page[3] = sizeof(Value);
    page[4] = before_cells;
    page[5] = after_cells;
    page[6] = control & 1;
    page[7] = sizeof(cells);
    page[0] = 0x31524d46;
    return 0;
}
