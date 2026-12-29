// Ввод-вывод для команд FUMA. Каталог и файл метаданных предоставляет хост.
#include "CLT/shim.h"
#include <libtorrent/create_torrent.hpp>
#include <libtorrent/hasher.hpp>
#include <libtorrent/hex.hpp>
#include <libtorrent/load_torrent.hpp>
#include <libtorrent/session.hpp>
#include <libtorrent/torrent_status.hpp>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <thread>

namespace lt = libtorrent;
namespace fs = std::filesystem;
using namespace std::chrono_literals;

static std::string line() {
    std::string value;
    if (!std::getline(std::cin, value) || value.find('\0') != std::string::npos)
        throw std::invalid_argument("Оборванная команда");
    return value;
}

static void check_name(std::string const& name) {
    if (name.empty() || name == "." || name == ".." ||
        name.find_first_of("/\\\r") != std::string::npos)
        throw std::invalid_argument("Ожидалось имя файла");
}

static void create(fs::path const& root) {
    auto const folder = line();
    check_name(folder);
    auto const size = std::stoi(line());
    auto const creator = line();
    std::vector<std::string> trackers;
    for (auto url = line(); !url.empty(); url = line()) trackers.push_back(url);
    lt::file_storage files;
    if (!fs::is_directory(fs::symlink_status(root / folder)))
        throw std::invalid_argument("Нет каталога");
    while (std::cin.peek() != EOF) {
        auto const name = line();
        check_name(name);
        auto const path = fs::path(folder) / name;
        if (!fs::is_regular_file(fs::symlink_status(root / path)))
            throw std::invalid_argument("Нужен обычный файл");
        files.add_file(path.string(), fs::file_size(root / path));
    }
    if (files.num_files() == 0) throw std::invalid_argument("Нет файлов");
    lt::create_torrent torrent(files, size);
    torrent.set_creator(creator.c_str());
    torrent.set_creation_date(0);
    for (auto const& url : trackers) torrent.add_tracker(url);
    lt::set_piece_hashes(torrent, root.string());
    auto const data = torrent.generate_buf();
    std::cout.write(data.data(), data.size());
}

static void share(fs::path const& root, char const* metadata) {
    auto const digest = line();
    auto const uri = line();
    uint8_t hash[52]{};
    if (std::cin.peek() != EOF || fum_lt_hashes(uri.data(), uri.size(), hash, sizeof hash) != 1)
        throw std::invalid_argument("Нужен точный адрес v1");
    std::ifstream input(metadata, std::ios::binary);
    std::vector<char> data((std::istreambuf_iterator<char>(input)), {});
    if (!input || data.empty() || lt::aux::to_hex(lt::hasher256(data).final()) != digest)
        throw std::invalid_argument("Файл раздачи не совпал с командой");
    auto request = lt::load_torrent_buffer(data);
    if (request.ti->info_hashes().v1 != lt::sha1_hash(reinterpret_cast<char const*>(hash)))
        throw std::invalid_argument("Другой адрес раздачи");
    request.save_path = root.string();
    request.flags &= ~(lt::torrent_flags::paused | lt::torrent_flags::auto_managed);
    request.flags |= lt::torrent_flags::upload_mode | lt::torrent_flags::stop_when_ready;
    lt::settings_pack settings;
    for (auto key : {lt::settings_pack::enable_lsd, lt::settings_pack::enable_upnp,
                     lt::settings_pack::enable_natpmp, lt::settings_pack::enable_dht})
        settings.set_bool(key, false);
    settings.set_str(lt::settings_pack::listen_interfaces, "");
    lt::session session{settings};
    auto handle = session.add_torrent(request);
    while (true) {
        auto const status = handle.status();
        if (status.errc) throw std::runtime_error(status.errc.message());
        if (status.flags & lt::torrent_flags::paused) {
            if (!status.is_seeding) throw std::runtime_error("Данные не прошли проверку libtorrent");
            break;
        }
        std::this_thread::sleep_for(100ms);
    }
    settings.set_str(lt::settings_pack::listen_interfaces, "0.0.0.0:0");
    settings.set_bool(lt::settings_pack::enable_dht, true);
    session.apply_settings(settings);
    handle.resume();
    std::int64_t sent = -1;
    int port = -1, peers = -1;
    while (true) {
        auto const status = handle.status();
        if (status.errc || !status.is_seeding) throw std::runtime_error("Раздача прервана");
        if (port != session.listen_port() || peers != status.num_peers || sent != status.total_payload_upload) {
            port = session.listen_port();
            peers = status.num_peers;
            sent = status.total_payload_upload;
            std::cout << "seed " << port << " peers " << peers << " sent " << sent << std::endl;
        }
        std::this_thread::sleep_for(1s);
    }
}

int main(int argc, char** argv) try {
    auto const op = line();
    if (op == "создать" && argc == 2) create(fs::absolute(argv[1]));
    else if (op == "раздать" && argc == 3) share(fs::absolute(argv[1]), argv[2]);
    else throw std::invalid_argument("Нет команды FUMA для этих аргументов");
    return std::cout.good() ? 0 : 1;
} catch (std::exception const& error) {
    std::cerr << error.what() << '\n';
    return 1;
}
