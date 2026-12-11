import CFUMArchivePOSIX
import Foundation
#if os(Linux)
import Glibc
#else
import Darwin
#endif

extension ФайловыеОперации {
    public static let системные = ФайловыеОперации(запись: { дескриптор, буфер in
        let число = write(дескриптор, буфер.baseAddress, буфер.count)
        if число < 0 { throw ОшибкаКонтейнера.система(errno) }
        return число
    }, синхронизация: { дескриптор in
        if fsync(дескриптор) != 0 { throw ОшибкаКонтейнера.система(errno) }
    })
}

func повторПриСигнале<Значение>(_ действие: () throws -> Значение) throws -> Значение {
    while true {
        do { return try действие() }
        catch ОшибкаКонтейнера.система(let код) where код == EINTR { continue }
    }
}

func заблокировать(_ дескриптор: Int32, запись: Bool) throws {
    try повторПриСигнале {
        guard flock(дескриптор, (запись ? LOCK_EX : LOCK_SH) | LOCK_NB) == 0 else {
            if errno == EWOULDBLOCK { throw ОшибкаКонтейнера.занят }
            throw ОшибкаКонтейнера.система(errno)
        }
    }
}

func открытьКорень(_ путь: URL) throws -> Int32 {
    guard путь.isFileURL, путь.path.hasPrefix("/"), !путь.path.utf8.contains(0),
          !(путь.absoluteString.removingPercentEncoding?.utf8.contains(0) ?? true),
          !путь.pathComponents.contains("..") else {
        throw ОшибкаКонтейнера.небезопасныйПуть
    }
    var дескриптор = open("/", O_RDONLY | O_DIRECTORY | O_CLOEXEC)
    guard дескриптор >= 0 else { throw ОшибкаКонтейнера.система(errno) }
    do {
        for компонент in путь.pathComponents.dropFirst() {
            guard компонент != ".", !компонент.isEmpty else { throw ОшибкаКонтейнера.небезопасныйПуть }
            let следующий = fum_archive_open_at(дескриптор, компонент, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC, 0)
            guard следующий >= 0 else { throw ОшибкаКонтейнера.система(errno) }
            close(дескриптор); дескриптор = следующий
        }
        var сведения = stat()
        guard fstat(дескриптор, &сведения) == 0,
              сведения.st_uid == geteuid(), сведения.st_mode & 0o022 == 0 else {
            throw ОшибкаКонтейнера.небезопасныйПуть
        }
        return дескриптор
    } catch { close(дескриптор); throw error }
}

func размерФайла(_ дескриптор: Int32) throws -> Int {
    Int(try сведенияСегмента(дескриптор).st_size)
}

func сведенияСегмента(_ дескриптор: Int32) throws -> stat {
    var сведения = stat()
    guard fstat(дескриптор, &сведения) == 0 else { throw ОшибкаКонтейнера.система(errno) }
    guard сведения.st_mode & S_IFMT == S_IFREG, сведения.st_nlink == 1,
          сведения.st_uid == geteuid(), сведения.st_mode & 0o022 == 0 else {
        throw ОшибкаКонтейнера.небезопасныйПуть
    }
    guard сведения.st_size >= 0, сведения.st_size <= Пределы.сегмент else { throw ОшибкаКонтейнера.предел }
    return сведения
}

func прочитать(_ дескриптор: Int32, _ смещение: Int, _ длина: Int) throws -> Data {
    guard длина >= 0, длина <= Пределы.фрагмент, смещение >= 0,
          смещение <= Пределы.сегмент - длина else { throw ОшибкаКонтейнера.предел }
    var данные = Data(count: длина)
    try данные.withUnsafeMutableBytes { (буфер: UnsafeMutableRawBufferPointer) in
        var прочитано = 0
        while прочитано < длина {
            let число = pread(дескриптор, буфер.baseAddress!.advanced(by: прочитано), длина - прочитано, off_t(смещение + прочитано))
            if число < 0 {
                if errno == EINTR { continue }
                throw ОшибкаКонтейнера.система(errno)
            }
            guard число > 0 else { throw ОшибкаКонтейнера.повреждение }
            прочитано += число
        }
    }
    return данные
}

/// Атомарно переносит запись каталога с отказом при занятом назначении.
/// При возврате −1 причина доступна через errno вызывающего потока.
public func переименоватьБезЗамены(из источник: Int32, _ имяИсточника: String,
                                   в назначение: Int32, _ имяНазначения: String) -> Int32 {
    fum_archive_rename_exclusive(источник, имяИсточника, назначение, имяНазначения)
}
