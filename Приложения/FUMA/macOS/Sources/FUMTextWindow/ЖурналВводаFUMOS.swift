import Darwin
import Foundation

/// Один файл на подтверждённую порцию. Предыдущий снимок задаёт основание повтора.
final class ЖурналВводаFUMOS {
    private let каталог: URL
    private let замок: Int32
    private var номер: Int
    let запись: Data?
    let основание: Data?

    init(каталог: URL) throws {
        self.каталог = каталог
        let замок = open(каталог.appending(path: ".fumos-unix-lock").path, O_CREAT | O_RDWR | O_NOFOLLOW, 0o600)
        guard замок >= 0 else { throw POSIXError(.EIO) }
        guard flock(замок, LOCK_EX | LOCK_NB) == 0 else {
            close(замок)
            throw POSIXError(.EWOULDBLOCK)
        }
        do {
            let имена = try FileManager.default.contentsOfDirectory(atPath: каталог.path)
                .filter { $0.hasPrefix("ввод-") && $0.hasSuffix(".fum") }.sorted()
            guard имена.enumerated().allSatisfy({ (индекс, имя) in имя == Self.имя(индекс + 1) })
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            func прочитать(_ имя: String) throws -> Data {
                let файл = каталог.appending(path: имя)
                let свойства = try файл.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
                guard свойства.isRegularFile == true, свойства.isSymbolicLink != true
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                let канал = try FileHandle(forReadingFrom: файл)
                defer { try? канал.close() }
                guard let байты = try канал.read(upToCount: 1025), байты.count == 1024
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                return байты
            }
            запись = try имена.last.map(прочитать)
            основание = try имена.dropLast().last.map { try прочитать($0).suffix(512) }
            номер = имена.count
            self.замок = замок
        } catch {
            close(замок)
            throw error
        }
    }

    deinit { close(замок) }

    func добавить(ввод: Data, снимок: Data) throws {
        guard ввод.count == 512, снимок.count == 512 else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
        let следующий = номер + 1
        let файл = каталог.appending(path: Self.имя(следующий))
        guard !FileManager.default.fileExists(atPath: файл.path) else { throw POSIXError(.EEXIST) }
        try (ввод + снимок).write(to: файл, options: .atomic)
        номер = следующий
    }

    private static func имя(_ номер: Int) -> String {
        String(format: "ввод-%020lld.fum", Int64(номер))
    }
}
