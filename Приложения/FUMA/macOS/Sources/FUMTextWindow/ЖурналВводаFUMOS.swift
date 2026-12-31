import FUMPureModelStep
import CryptoKit
import Darwin
import Foundation

/// Один файл на подтверждённую порцию. Предыдущий снимок задаёт основание повтора.
final class ЖурналВводаFUMOS {
    private let каталог: URL
    private let замок: Int32
    private var номер: Int
    var количествоЗаписей: Int { номер }

    init(каталог: URL) throws {
        self.каталог = каталог
        let замок = open(каталог.appending(path: ".fumos-unix-lock").path, O_CREAT | O_RDWR | O_NOFOLLOW, 0o600)
        guard замок >= 0 else { throw POSIXError(.EIO) }
        guard flock(замок, LOCK_EX | LOCK_NB) == 0 else {
            close(замок)
            throw POSIXError(.EWOULDBLOCK)
        }
        do {
            номер = try Self.числоЗаписей(в: каталог)
            self.замок = замок
        } catch {
            close(замок)
            throw error
        }
    }

    deinit { close(замок) }

    func скопировать(в назначение: URL, холст: (ЖурналВводаFUMOS) throws -> Void) throws {
        let файлы = FileManager.default
        let родитель = назначение.deletingLastPathComponent().resolvingSymlinksInPath()
        let цель = родитель.appending(path: назначение.lastPathComponent, directoryHint: .isDirectory)
        let источник = каталог.resolvingSymlinksInPath().standardizedFileURL.path
        guard родитель.path != источник, !родитель.path.hasPrefix(источник + "/") else {
            throw ПотокВводаFUMOS.Отказ.неверныйЗапрос
        }
        let черновик = родитель.appending(path: ".копия-fumos-\(UUID().uuidString)", directoryHint: .isDirectory)
        try файлы.createDirectory(at: черновик, withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700])
        defer { try? файлы.removeItem(at: черновик) }

        let копия = try ЖурналВводаFUMOS(каталог: черновик)
        for индекс in 0..<количествоЗаписей {
            let запись = try прочитать(индекс + 1)
            try копия.добавить(ввод: Data(запись.prefix(512)), снимок: Data(запись.suffix(512)))
        }
        try холст(копия)
        guard renamex_np(черновик.path, цель.path, UInt32(RENAME_EXCL)) == 0 else {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
        }
    }

    func скопироватьРесурс(адрес: String, в копию: ЖурналВводаFUMOS, предел: Int = ЖурналВводаFUMOS.пределРесурса) throws {
        let байты = try ресурсХолста(адрес: адрес, предел: предел)
        _ = try Self.сохранитьРесурсХолста(байты, каталог: копию.каталог)
    }

    func прочитать(_ номер: Int) throws -> Data {
        guard номер > 0, номер <= количествоЗаписей else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
        return try Self.прочитатьФайл(номер, в: каталог)
    }

    private static func числоЗаписей(в каталог: URL) throws -> Int {
        let имена = try FileManager.default.contentsOfDirectory(atPath: каталог.path)
            .filter { $0.hasPrefix("ввод-") && $0.hasSuffix(".fum") }.sorted()
        guard имена.enumerated().allSatisfy({ (индекс, имя) in имя == Self.имя(индекс + 1) })
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return имена.count
    }

    private static func прочитатьФайл(_ номер: Int, в каталог: URL) throws -> Data {
        let файл = каталог.appending(path: имя(номер))
        let байты = try прочитатьБайты(файл, предел: 1024)
        guard байты.count == 1024 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return байты
    }

    private static func прочитатьБайты(_ файл: URL, предел: Int) throws -> Data {
        let дескриптор = open(файл.path, O_RDONLY | O_NOFOLLOW | O_NONBLOCK)
        guard дескриптор >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let канал = FileHandle(fileDescriptor: дескриптор, closeOnDealloc: true)
        defer { try? канал.close() }
        var свойства = stat()
        guard fstat(дескриптор, &свойства) == 0, свойства.st_mode & S_IFMT == S_IFREG,
              let байты = try канал.read(upToCount: предел + 1), байты.count <= предел
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return байты
    }

    @MainActor static func редакцияТекста(_ снимок: Data, номер: Int, в каталог: URL) throws -> Int {
        let текст = Data(try ОкноВводаFUMOS.прочитатьСнимок(снимок).текст.utf8)
        var редакция = номер
        while редакция > 0 {
            let предыдущий = редакция == 1 ? ОкноВводаFUMOS.пустойСнимок :
                try Self.снимок(редакция - 1, в: каталог)
            let байты = Data(try ОкноВводаFUMOS.прочитатьСнимок(предыдущий).текст.utf8)
            guard байты == текст else { break }
            редакция -= 1
        }
        return редакция
    }

    @MainActor func редакцияТекста(_ снимок: Data, запись: Int? = nil) throws -> Int {
        try Self.редакцияТекста(снимок, номер: запись ?? номер, в: каталог)
    }

    /// Начальное состояние и новые подтверждённые версии поля запроса.
    /// Уведомления лишь пробуждают чтение, порядок определяется журналом.
    @MainActor static func наблюдатьЗапрос(каталог: URL) async throws {
        struct ВерсияЗапроса: Encodable {
            let версия: Int
            let текст: String
        }
        let fd = open(каталог.path, O_EVTONLY | O_DIRECTORY | O_NOFOLLOW)
        guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let наблюдение = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd,
            eventMask: [.write, .delete, .rename, .revoke], queue: .main)
        let (события, приёмник) = AsyncThrowingStream<Void, Error>.makeStream(bufferingPolicy: .bufferingNewest(1))
        наблюдение.setCancelHandler { close(fd) }
        наблюдение.setEventHandler { [weak наблюдение] in
            guard let флаги = наблюдение?.data else { return }
            if флаги.intersection([.delete, .rename, .revoke]).isEmpty {
                приёмник.yield(())
            } else {
                приёмник.finish(throwing: POSIXError(.ESTALE))
            }
        }
        наблюдение.activate()
        defer { наблюдение.cancel() }

        let кодировщик = JSONEncoder()
        let вывод = FileHandle.standardOutput
        var последнийТекст: Data?
        func передать(_ версия: Int, снимок: Data) throws {
            let вид = try ОкноВводаFUMOS.прочитатьСнимок(снимок)
            let байты = Data(вид.текст.utf8)
            guard байты != последнийТекст else { return }
            try вывод.write(contentsOf: кодировщик.encode(ВерсияЗапроса(версия: версия, текст: вид.текст)) + Data([10]))
            последнийТекст = байты
        }

        var версия = try числоЗаписей(в: каталог)
        if версия == 0 {
            try передать(0, снимок: ОкноВводаFUMOS.пустойСнимок)
        } else {
            let снимок = try Self.снимок(версия, в: каталог)
            try передать(редакцияТекста(снимок, номер: версия, в: каталог), снимок: снимок)
        }

        for try await _ in события {
            while FileManager.default.fileExists(atPath: каталог.appending(path: имя(версия + 1)).path) {
                версия += 1
                try передать(версия, снимок: Self.снимок(версия, в: каталог))
            }
        }
    }

    func добавить(ввод: Data, снимок: Data) throws {
        guard ввод.count == 512, снимок.count == 512 else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
        let следующий = номер + 1
        let файл = каталог.appending(path: Self.имя(следующий))
        try Self.опубликовать(ввод + снимок, в: файл)
        номер = следующий
    }

    func результатХолста(_ редакция: Int) throws -> Data {
        try Self.прочитатьБайты(каталог.appending(path: Self.имяРезультата(редакция)), предел: 16_384)
    }

    func редакцииХолста() throws -> Int {
        let имена = try FileManager.default.contentsOfDirectory(atPath: каталог.path)
            .filter { $0.hasPrefix("холст-") && $0.hasSuffix(".json") }.sorted()
        guard имена.enumerated().allSatisfy({ (индекс, имя) in имя == Self.имяРезультата(индекс + 1) })
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return имена.count
    }

    private func файлПоказа(_ редакция: Int) -> URL {
        каталог.appending(path: String(format: "показ-%020lld.json", Int64(редакция)))
    }

    func сохранитьПоказ(_ данные: Data, редакция: Int) throws {
        try Self.опубликовать(данные, в: файлПоказа(редакция))
    }

    func показ(_ редакция: Int) throws -> Data? {
        do { return try Self.прочитатьБайты(файлПоказа(редакция), предел: 4096) }
        catch let ошибка as POSIXError where ошибка.code == .ENOENT { return nil }
    }

    func сохранитьРезультатХолста(_ данные: Data, редакция: Int) throws {
        let файл = каталог.appending(path: Self.имяРезультата(редакция))
        try Self.опубликовать(данные, в: файл)
    }

    func графХолста(отпечаток: String) throws -> Data {
        guard отпечаток.utf8.count == 64,
              отпечаток.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) })
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return try Self.прочитатьБайты(каталог.appending(path: "граф-холста-\(отпечаток).json"), предел: 65_536)
    }

    func сохранитьГрафХолста(_ данные: Data, отпечаток: String) throws {
        do {
            guard try графХолста(отпечаток: отпечаток) == данные
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        } catch let ошибка as POSIXError where ошибка.code == .ENOENT {
            let файл = каталог.appending(path: "граф-холста-\(отпечаток).json")
            try Self.опубликовать(данные, в: файл, пределПовтора: 65_536)
        }
    }

    private static let пределРесурса = 64 * 1024 * 1024

    static func адресРесурса(_ данные: Data) -> String {
        "sha256:" + отпечаток(данные)
    }

    static func отпечаток(_ данные: Data) -> String {
        SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined()
    }

    private static func имяРесурса(_ адрес: String) throws -> String {
        let префикс = "sha256:"
        let отпечаток = адрес.dropFirst(префикс.count)
        guard адрес.hasPrefix(префикс), отпечаток.utf8.count == 64,
              отпечаток.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) })
        else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
        return "ресурс-холста-\(отпечаток)"
    }

    /// Независимые импортеры публикуют один неизменяемый файл по хешу.
    /// Журнал редакций доступен отдельно под уже существующим замком.
    static func импортироватьРесурсХолста(_ источник: URL, каталог: URL) throws -> String {
        try сохранитьРесурсХолста(прочитатьБайты(источник, предел: пределРесурса), каталог: каталог)
    }

    private static func сохранитьРесурсХолста(_ данные: Data, каталог: URL) throws -> String {
        let адрес = адресРесурса(данные)
        let цель = каталог.appending(path: try имяРесурса(адрес))
        try опубликовать(данные, в: цель, пределПовтора: пределРесурса)
        return адрес
    }

    /// Публикация целого файла по свободному имени. Для адреса по содержимому
    /// допустим повтор только при побайтном совпадении.
    private static func опубликовать(_ данные: Data, в цель: URL, пределПовтора: Int? = nil) throws {
        let черновик = цель.deletingLastPathComponent().appending(path: ".запись-\(UUID().uuidString)")
        try данные.write(to: черновик, options: .withoutOverwriting)
        defer { try? FileManager.default.removeItem(at: черновик) }
        guard link(черновик.path, цель.path) != 0 else { return }
        let код = errno
        guard код == EEXIST, let пределПовтора else { throw POSIXError(POSIXErrorCode(rawValue: код) ?? .EIO) }
        guard try прочитатьБайты(цель, предел: пределПовтора) == данные
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
    }

    func сохранитьВходМодели(_ данные: Data) throws -> String {
        guard данные.count <= ModelStepJSON.maximumEnvelopeBytes else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return try Self.сохранитьРесурсХолста(данные, каталог: каталог)
    }

    static let пределСцены = 65_536

    func сохранитьСцену(_ данные: Data) throws -> String {
        guard данные.count <= Self.пределСцены else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return try Self.сохранитьРесурсХолста(данные, каталог: каталог)
    }

    func ресурсХолста(адрес: String, предел: Int = ЖурналВводаFUMOS.пределРесурса) throws -> Data {
        let файл = каталог.appending(path: try Self.имяРесурса(адрес))
        let данные = try Self.прочитатьБайты(файл, предел: предел)
        guard Self.адресРесурса(данные) == адрес else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return данные
    }

    private static func имяРезультата(_ редакция: Int) -> String {
        String(format: "холст-%020lld.json", Int64(редакция))
    }

    private static func имя(_ номер: Int) -> String {
        String(format: "ввод-%020lld.fum", Int64(номер))
    }
}

extension Data {
    func слово(_ смещение: Int) -> UInt64 {
        UInt64(littleEndian: withUnsafeBytes { $0.loadUnaligned(fromByteOffset: смещение, as: UInt64.self) })
    }
}

extension ЖурналВводаFUMOS {
    func снимок(_ версия: Int) throws -> Data {
        guard версия > 0, версия <= номер else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
        return try Self.снимок(версия, в: каталог)
    }

    private static func снимок(_ версия: Int, в каталог: URL) throws -> Data {
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        var индекс = версия
        var кадр = Data(try прочитатьФайл(индекс, в: каталог).suffix(512))
        guard кадр[470] == 2 else { return кадр }
        while кадр[470] == 2 {
            guard индекс > 1 else { throw отказ }
            индекс -= 1
            кадр = Data(try прочитатьФайл(индекс, в: каталог).suffix(512))
        }
        guard кадр[470] <= 1, кадр[24] <= (кадр[470] == 0 ? 60 : 254) else { throw отказ }
        var текст = кадр.subdata(in: 25..<25+Int(кадр[24]))
        for шаг in (индекс+1)...версия {
            кадр = Data(try прочитатьФайл(шаг, в: каталог).suffix(512))
            let лево = Int(clamping: кадр.слово(32)), право = Int(clamping: кадр.слово(40))
            let длина = Int(clamping: кадр.слово(48))
            guard кадр[470] == 2, лево <= право, право <= текст.count, длина <= 120 else { throw отказ }
            текст.replaceSubrange(лево..<право, with: кадр[56..<56+длина])
            guard кадр[176..<208].elementsEqual(SHA256.hash(data: текст)) else { throw отказ }
        }
        кадр.append(текст)
        return кадр
    }
}

extension ЖурналВводаFUMOS {
    static func проверитьНеизменяемость() throws {
        let файлы = FileManager.default
        let каталог = файлы.temporaryDirectory.appending(path: UUID().uuidString)
        try файлы.createDirectory(at: каталог, withIntermediateDirectories: false)
        defer { try? файлы.removeItem(at: каталог) }
        let журнал = try ЖурналВводаFUMOS(каталог: каталог)
        let место = каталог.appending(path: "копия")
        try файлы.createDirectory(at: место, withIntermediateDirectories: false)
        let копия = try ЖурналВводаFUMOS(каталог: место)
        let предел = ModelStepJSON.maximumEnvelopeBytes
        let вход = Data(repeating: 97, count: предел)
        let адрес = try журнал.сохранитьВходМодели(вход)
        try журнал.скопироватьРесурс(адрес: адрес, в: копия, предел: предел)
        guard try копия.ресурсХолста(адрес: адрес, предел: предел) == вход else { throw POSIXError(.EIO) }
        do {
            _ = try журнал.сохранитьВходМодели(вход + Data([98]))
            throw POSIXError(.EIO)
        } catch ПотокВводаFUMOS.Отказ.неверныйОтвет {}
        let блок = Data(repeating: 1, count: 512)
        let запись = каталог.appending(path: имя(1))
        let холст = каталог.appending(path: имяРезультата(1))
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        func занято(_ действие: () throws -> Void) throws {
            do {
                try действие()
                throw отказ
            } catch let ошибка as POSIXError where ошибка.code == .EEXIST {}
        }
        for файл in [запись, холст] {
            try файлы.createSymbolicLink(atPath: файл.path, withDestinationPath: "нет-цели")
        }
        try занято { try журнал.добавить(ввод: блок, снимок: блок) }
        try занято { try журнал.сохранитьРезультатХолста(блок, редакция: 1) }
        guard журнал.количествоЗаписей == 0 else { throw отказ }
        for файл in [запись, холст] {
            guard try файлы.destinationOfSymbolicLink(atPath: файл.path) == "нет-цели" else { throw отказ }
        }
        let цель = каталог.appending(path: "готово")
        try опубликовать(блок, в: цель)
        try занято { try опубликовать(блок, в: цель) }
        try опубликовать(блок, в: цель, пределПовтора: 512)
        do {
            try опубликовать(Data([2]), в: цель, пределПовтора: 512)
            throw POSIXError(.EIO)
        } catch ПотокВводаFUMOS.Отказ.неверныйОтвет {}
        guard try прочитатьБайты(цель, предел: 512) == блок,
              try !файлы.contentsOfDirectory(atPath: каталог.path).contains(where: { $0.hasPrefix(".запись-") })
        else { throw отказ }
    }
}
