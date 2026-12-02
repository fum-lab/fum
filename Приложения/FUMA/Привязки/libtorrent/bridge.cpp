#include "CLT/shim.h"
#include <libtorrent/add_torrent_params.hpp>
#include <libtorrent/magnet_uri.hpp>
#include <libtorrent/version.hpp>
#include <cstring>
#include <string_view>

static_assert(LIBTORRENT_VERSION_NUM == 20014);

// Accept only exact topics. Never interpret trackers or file selections.
int fum_lt_hashes(const char *uri, size_t length, uint8_t *out, size_t capacity) {
    if (!uri || !out || capacity < 52 || length > 256) return -1;
    try {
        if (std::strcmp(libtorrent::version(), LIBTORRENT_VERSION)) return -2;
        std::string_view rest(uri, length);
        if (rest.substr(0,8) != "magnet:?") return -1;
        rest.remove_prefix(8);
        int expected = 0;
        while (true) {
            auto const end = rest.find('&');
            auto topic = rest.substr(0, end);
            int type;
            if (topic.substr(0,12) == "xt=urn:btih:") type = 1;
            else if (topic.substr(0,16) == "xt=urn:btmh:1220") type = 2;
            else return -1;
            if (expected & type) return -1;
            expected |= type;
            topic.remove_prefix(type == 1 ? 12 : 16);
            if (topic.empty() || topic.find_first_not_of(
                "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ") != topic.npos) return -1;
            if (end == rest.npos) break;
            rest.remove_prefix(end + 1);
        }
        libtorrent::error_code ec;
        auto const params = libtorrent::parse_magnet_uri({uri, length}, ec);
        if (ec) return -1;
        auto const& hashes = params.info_hashes;
        int mask = (hashes.has_v1() ? 1 : 0) | (hashes.has_v2() ? 2 : 0);
        if (mask != expected) return -1;
        std::memcpy(out, hashes.v1.data(), 20);
        std::memcpy(out + 20, hashes.v2.data(), 32);
        return mask;
    } catch (...) {
        return -3;
    }
}
