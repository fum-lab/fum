#include <libtorrent/session.hpp>
#include <libtorrent/alert_types.hpp>
#include <libtorrent/settings_pack.hpp>
#include <chrono>
#include <vector>
#include <thread>
#include "CLT/shim.h"

// Только наблюдение DHT. Никаких раздач, файлов и проброса портов.
int fum_lt_dht_nodes(void) {
    namespace lt = libtorrent;
    using namespace std::chrono;
    try {
        lt::settings_pack settings;
        for (auto k : {lt::settings_pack::enable_lsd, lt::settings_pack::enable_upnp,
                       lt::settings_pack::enable_natpmp, lt::settings_pack::enable_incoming_tcp})
            settings.set_bool(k, false);
        settings.set_bool(lt::settings_pack::dht_read_only, true);
        settings.set_bool(lt::settings_pack::enable_dht, true);
        settings.set_str(lt::settings_pack::listen_interfaces, "0.0.0.0:0");
        lt::session session{settings};
        auto const deadline = steady_clock::now() + seconds(20);
        while (steady_clock::now() < deadline) {
            session.post_dht_stats();
            std::this_thread::sleep_for(milliseconds(200));
            std::vector<lt::alert*> alerts;
            session.pop_alerts(&alerts);
            for (auto *a : alerts) {
                if (auto *stats = lt::alert_cast<lt::dht_stats_alert>(a)) {
                    int nodes = 0;
                    for (auto const& bucket : stats->routing_table) nodes += bucket.num_nodes;
                    if (nodes > 0) return nodes;
                }
            }
        }
        return 0;
    } catch (...) { return -1; }
}

#include <libtorrent/torrent_info.hpp>
#include <libtorrent/torrent_status.hpp>
#include <libtorrent/torrent_handle.hpp>
#include <libtorrent/add_torrent_params.hpp>
#include <libtorrent/peer_info.hpp>

// Одна проверенная раздача CC0. Путь задаёт хост, гостю доступен только номер операции.
int fum_lt_sample(const char *metadata, const char *destination) {
    namespace lt = libtorrent;
    using namespace std::chrono;
    try {
        lt::add_torrent_params request;
        request.ti = std::make_shared<lt::torrent_info>(std::string(metadata));
        auto const& files = request.ti->files();
        request.file_priorities.assign(files.num_files(), lt::dont_download);
        bool selected = false;
        for (auto i : files.file_range()) {
            if (files.file_path(i) == "squirrel_202601/Squirrel.mp4" && files.file_size(i) == 576865) {
                request.file_priorities[static_cast<int>(i)] = lt::default_priority;
                selected = true;
            }
        }
        if (!selected) return -2;
        request.ti->set_web_seeds({});
        request.ti->add_url_seed("https://ia601801.us.archive.org/26/items/");
        request.ti->add_url_seed("https://archive.org/download/");
        request.save_path = destination;
        request.flags &= ~(lt::torrent_flags::paused | lt::torrent_flags::auto_managed);
        lt::settings_pack settings;
        for (auto k : {lt::settings_pack::enable_lsd, lt::settings_pack::enable_upnp,
                       lt::settings_pack::enable_natpmp, lt::settings_pack::enable_incoming_tcp})
            settings.set_bool(k, false);
        settings.set_bool(lt::settings_pack::dht_read_only, true);
        settings.set_str(lt::settings_pack::listen_interfaces, "0.0.0.0:0");
        lt::session session{settings};
        auto handle = session.add_torrent(request);
        auto const deadline = steady_clock::now() + seconds(60);
        int sources = 0;
        while (steady_clock::now() < deadline) {
            std::vector<lt::peer_info> peers;
            handle.get_peer_info(peers);
            for (auto const& peer : peers) {
                if (peer.total_download > 0) sources |= (peer.connection_type == lt::peer_info::standard_bittorrent ? 1 : 2);
            }
            auto const status = handle.status();
            if (status.errc) return -3;
            if (status.is_finished && status.total_wanted_done >= 576865) return 4 | sources;
            std::this_thread::sleep_for(milliseconds(50));
        }
        return 0;
    } catch (...) { return -1; }
}
