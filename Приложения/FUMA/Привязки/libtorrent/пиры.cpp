#include "CLT/shim.h"
#include <libtorrent/session.hpp>
#include <libtorrent/create_torrent.hpp>
#include <libtorrent/torrent_status.hpp>
#include <libtorrent/torrent_info.hpp>
#include <libtorrent/hex.hpp>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <thread>

namespace lt = libtorrent;
namespace fs = std::filesystem;
using namespace std::chrono_literals;

static lt::settings_pack local_settings() {
    lt::settings_pack s;
    for (auto k : {lt::settings_pack::enable_dht, lt::settings_pack::enable_lsd,
                   lt::settings_pack::enable_upnp, lt::settings_pack::enable_natpmp,
                   lt::settings_pack::enable_incoming_utp, lt::settings_pack::enable_outgoing_utp})
        s.set_bool(k, false);
    s.set_str(lt::settings_pack::listen_interfaces, "127.0.0.1:0");
    s.set_str(lt::settings_pack::outgoing_interfaces, "127.0.0.1");
    return s;
}

int main() {
    char name[] = "peers.XXXXXX";
    if (!mkdtemp(name)) return 1;
    auto root = fs::absolute(name);
    auto src = root / "src", dst = root / "dst";
    fs::create_directory(src);
    fs::create_directory(dst);
    std::string bytes(65537, 0);
    for (size_t i = 0; i < bytes.size(); ++i) bytes[i] = char((i * 73 + i / 256) % 251);
    std::ofstream(src / "data", std::ios::binary) << bytes;
    lt::file_storage files;
    files.add_file("data", bytes.size());
    lt::create_torrent torrent(files, 16384, lt::create_torrent::v1_only);
    lt::set_piece_hashes(torrent, src.string());
    lt::add_torrent_params seed;
    seed.ti = std::make_shared<lt::torrent_info>(torrent.generate());
    seed.save_path = src.string();
    seed.flags &= ~(lt::torrent_flags::paused | lt::torrent_flags::auto_managed);
    auto hash = seed.ti->info_hashes().v1;
    std::string uri = "magnet:?xt=urn:btih:" + lt::aux::to_hex(hash);
    uint8_t decoded[52]{};
    if (fum_lt_hashes(uri.data(), uri.size(), decoded, sizeof decoded) != 1) return 2;
    lt::add_torrent_params fetch;
    fetch.save_path = dst.string();
    fetch.flags = seed.flags;
    fetch.info_hashes = lt::info_hash_t(lt::sha1_hash(reinterpret_cast<char*>(decoded)));
    if (fetch.info_hashes.v1 != hash) return 3;
    {
        lt::session sender(local_settings()), receiver(local_settings());
        auto a = sender.add_torrent(seed);
        auto b = receiver.add_torrent(fetch);
        auto other = fetch;
        other.info_hashes.v1[0] ^= 1;
        other.save_path = (root / "wrong").string();
        auto wrong = receiver.add_torrent(other);
        auto end = std::chrono::steady_clock::now() + 20s;
        bool connected = false;
        while (std::chrono::steady_clock::now() < end) {
            auto x = a.status(), y = b.status();
            if (x.errc || y.errc) return 4;
            if (y.is_seeding && y.total_payload_download >= int64_t(bytes.size())) break;
            if (!connected && x.is_seeding && sender.listen_port()) {
                wrong.connect_peer({lt::make_address("127.0.0.1"), sender.listen_port()});
                b.connect_peer({lt::make_address("127.0.0.1"), sender.listen_port()});
                connected = true;
            }
            std::this_thread::sleep_for(50ms);
        }
        auto rejected = wrong.status();
        if (rejected.errc || rejected.has_metadata || rejected.total_payload_download != 0) return 7;
        if (!connected || !b.status().is_seeding || b.status().total_payload_download < int64_t(bytes.size())) return 5;
    }
    std::ifstream in(dst / "data", std::ios::binary);
    std::string result(std::istreambuf_iterator<char>{in}, {});
    if (result != bytes) return 6;
    std::cout << result.size() << " bytes verified via BitTorrent TCP\n";
    fs::remove_all(root);
}
