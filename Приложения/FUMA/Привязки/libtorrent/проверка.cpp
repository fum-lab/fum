#include "CLT/shim.h"
#include <array>
#include <cassert>
#include <cstring>

int main() {
    constexpr char v1[] = "magnet:?xt=urn:btih:0123456789abcdef0123456789abcdef01234567";
    constexpr char v2[] = "magnet:?xt=urn:btmh:1220abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789";
    std::array<uint8_t,54> a, b;
    a.fill(0x99);
    const auto untouched = a;
    assert(fum_lt_hashes(nullptr, 0, a.data(), 52) == -1);
    assert(fum_lt_hashes(v1, sizeof(v1)-1, nullptr, 52) == -1);
    assert(fum_lt_hashes(v1, sizeof(v1)-1, a.data(), 51) == -1);
    assert(fum_lt_hashes(v1, sizeof(v1), a.data(), 52) == -1);
    assert(a == untouched);
    assert(fum_lt_hashes(v1, sizeof(v1)-1, a.data()+1, 52) == 1);
    const auto copy = a;
    assert(fum_lt_hashes(v2, sizeof(v2)-1, b.data()+1, 52) == 2);
    assert(a == copy && a.front() == 0x99 && a.back() == 0x99);
    assert(a[1] == 0x01 && a[20] == 0x67 && b[21] == 0xab && b[52] == 0x89);
}
