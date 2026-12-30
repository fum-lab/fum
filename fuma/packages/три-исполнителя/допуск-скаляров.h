// FUMA: выпустить-допуск-скаляров [16,32,15] + резерв JSON Int64
int fuma_guest_scalar_buffers(size_t count, size_t bytes) {
    size_t tail = fuma_guest_contiguous_bytes();
    if (bytes > tail) return 0;
    tail -= bytes;
    return tail >= 161 && count <= (tail - 161) / 16;
}
