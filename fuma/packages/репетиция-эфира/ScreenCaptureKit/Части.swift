import Darwin
import CoreMedia
import CryptoKit
import Foundation

private extension АрхивРепетиции {
    static let сжатый = "BGRA-PCM16LE-mono-2-LZ4"

    func заменитьПакеты(_ данные: Data, формат: String) -> Self {
        Self(ширина: ширина, высота: высота, частота: частота, формат: формат,
             отсчёты: отсчёты, шкала: шкала, пакеты: данные)
    }

    func сжатьЧасть() throws -> Self {
        guard формат == "BGRA-PCM16LE-mono-2", !пакеты.isEmpty else { return self }
        let данные = try (пакеты as NSData).compressed(using: .lz4) as Data
        guard данные.count + Self.сжатый.utf8.count - формат.utf8.count < пакеты.count else { return self }
        return заменитьПакеты(данные, формат: Self.сжатый)
    }

    func раскрытьЧасть() throws -> Self {
        guard формат == Self.сжатый else { return self }
        let данные = try (пакеты as NSData).decompressed(using: .lz4) as Data
        return заменитьПакеты(данные, формат: "BGRA-PCM16LE-mono-2")
    }
}

public struct ЧастиРепетиции: Sendable {
    private struct Часть: Codable {
        let начало, конец: Int64
        let сумма: Data

        static let размер = 16 + 2 * SHA256.byteCount
        var запись: Data {
            var данные = withUnsafeBytes(of: начало.littleEndian) { Data($0) }
            withUnsafeBytes(of: конец.littleEndian) { данные.append(contentsOf: $0) }
            данные.append(сумма)
            данные.append(contentsOf: SHA256.hash(data: данные))
            return данные
        }
    }

    private struct Опись: Codable {
        let конец: Int64
        let части: [Часть]
    }

    private var журнал: FileHandle?

    fileprivate mutating func начатьЖурнал() throws {
        let путь = каталог.appendingPathComponent("части.bin")
        let дескриптор = путь.withUnsafeFileSystemRepresentation { имя in
            guard let имя else { return Int32(-1) }
            return open(имя, O_WRONLY | O_CREAT | O_EXCL | O_APPEND | O_CLOEXEC, 0o600)
        }
        guard дескриптор >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        журнал = FileHandle(fileDescriptor: дескриптор, closeOnDealloc: true)
    }

    private static func прочитатьЖурнал(_ каталог: URL) throws -> Опись {
        let данные = try Data(contentsOf: каталог.appendingPathComponent("части.bin"))
        var части = [Часть]()
        for номер in 0..<(данные.count / Часть.размер) {
            try Task.checkCancellation()
            let от = номер * Часть.размер
            let запись = данные[от..<(от + Часть.размер)]
            let тело = запись.dropLast(SHA256.byteCount)
            guard SHA256.hash(data: тело).elementsEqual(запись.suffix(SHA256.byteCount))
            else { throw CocoaError(.fileReadCorruptFile) }
            let начало = тело.withUnsafeBytes { $0.loadUnaligned(as: Int64.self).littleEndian }
            let конец = тело.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 8, as: Int64.self).littleEndian }
            части.append(Часть(начало: начало, конец: конец, сумма: Data(тело.suffix(SHA256.byteCount))))
        }
        guard let конец = части.last?.конец else { throw CocoaError(.fileReadCorruptFile) }
        return Опись(конец: конец, части: части)
    }

    private let каталог: URL
    var свободно: @Sendable (URL) throws -> Int64 = { адрес in
        guard let байты = try адрес.resourceValues(forKeys: [.volumeAvailableCapacityKey]).volumeAvailableCapacity
        else { throw CocoaError(.fileReadUnknown) }
        return Int64(байты)
    }
    private var части = [Часть]()
    fileprivate private(set) var началоШкалы: Int64?
    fileprivate var записанныйКонец: Int64? { части.last?.конец }

    public init(каталог: URL) throws {
        guard каталог.isFileURL else { throw CocoaError(.fileWriteUnsupportedScheme) }
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
        self.каталог = каталог
    }

    private static func путь(_ каталог: URL, _ номер: Int) -> URL {
        каталог.appendingPathComponent("\(номер).plist")
    }

    public mutating func записать(_ архив: АрхивРепетиции, от начало: Int64, до конец: Int64) throws {
        try записать(архив, от: начало, до: конец, место: nil)
    }

    private mutating func записать(_ архив: АрхивРепетиции, от начало: Int64, до конец: Int64,
                                   место: ВыпускЭфира?) throws {
        let данные = try архив.сжатьЧасть().упаковать()
        if let место {
            let вход = [try свободно(каталог), Int64(данные.count), Int64(архив.пакеты.count)]
            let разрешено: Bool = try место.исполнить(JSONEncoder().encode(вход))
            guard разрешено else { throw CocoaError(.fileWriteOutOfSpace) }
        }
        try данные.write(to: Self.путь(каталог, части.count), options: .withoutOverwriting)
        let часть = Часть(начало: начало, конец: конец, сумма: Data(SHA256.hash(data: данные)))
        try журнал?.write(contentsOf: часть.запись)
        части.append(часть)
    }

    public func завершить(конец: Int64, выпуск: Data) throws {
        let опись = Опись(конец: конец, части: части)
        try Self.проверить(опись, выпуск)
        let файл = try ФайлРепетиции(каталог.appendingPathComponent("опись.plist"))
        defer { файл.очистить() }
        try ОболочкаРепетиции.упаковать(опись).write(to: файл.черновик, options: .withoutOverwriting)
        try файл.сохранить()
    }

    private static func проверить(_ опись: Опись, _ выпуск: Data) throws {
        let вход: [Any] = [опись.конец, опись.части.map { [$0.начало, $0.конец] }]
        let верно: Bool = try ВыпускЭфира(выпуск: выпуск).исполнить(JSONSerialization.data(withJSONObject: вход))
        guard верно else { throw CocoaError(.fileReadCorruptFile) }
    }

    public static func воспроизвести(из каталог: URL, стыки: Data, шкала: Data, размер: Data,
                                     переходы: (([ПереходСцены]) throws -> Void)? = nil,
                                     приём: (АрхивРепетиции.Пакет) throws -> Void) throws {
        try перебрать(из: каталог, стыки: стыки, шкала: шкала, размер: размер, переходы: переходы) { пакет, _, _ in
            try приём(пакет)
        }
    }

    struct ИсточникЧасти: Sendable {
        let путь: URL
        let открыть: @Sendable () throws -> АрхивРепетиции
    }

    static func перебрать(из каталог: URL, стыки: Data, шкала: Data, размер: Data,
                           переходы: (([ПереходСцены]) throws -> Void)? = nil,
                           приём: (АрхивРепетиции.Пакет, ИсточникЧасти, ИсточникЧасти?) throws -> Void) throws {
        guard каталог.isFileURL else { throw CocoaError(.fileReadUnsupportedScheme) }
        let опись: Опись
        do {
            let данные = try Data(contentsOf: каталог.appendingPathComponent("опись.plist"))
            опись = try ОболочкаРепетиции.распаковать(данные)
        } catch CocoaError.fileReadNoSuchFile {
            опись = try прочитатьЖурнал(каталог)
        }
        try проверить(опись, стыки)
        let сцены = try ВыпускЭфира(выпуск: шкала)
        let длины = try ВыпускЭфира(выпуск: размер)
        var формат: [Int]?
        var интервалы = [[Any]]()
        @Sendable func читать(_ номер: Int, _ часть: Часть) throws -> АрхивРепетиции {
            let файл = try Data(contentsOf: путь(каталог, номер))
            guard Data(SHA256.hash(data: файл)) == часть.сумма else { throw CocoaError(.fileReadCorruptFile) }
            let архив: АрхивРепетиции = try ОболочкаРепетиции.распаковать(файл)
            return try архив.раскрытьЧасть()
        }
        for (номер, часть) in опись.части.enumerated() {
            try Task.checkCancellation()
            try autoreleasepool {
                let архив = try читать(номер, часть)
                let поля = [архив.ширина, архив.высота, архив.частота]
                guard формат == nil || формат == поля else { throw CocoaError(.fileReadCorruptFile) }
                формат = поля
                var конец: Int64 = 0
                let локальные = try архив.воспроизвести(сцены, длины) { конец = $0.метка.value + $0.длительность.value }
                guard конец == часть.конец - часть.начало else { throw CocoaError(.fileReadCorruptFile) }
                if переходы != nil {
                    var до = часть.конец
                    var блок = [[Any]]()
                    for смена in локальные.reversed() {
                        guard смена.время >= 0, смена.время < конец else { throw CocoaError(.fileReadCorruptFile) }
                        let от = часть.начало + смена.время
                        блок.append([от, до, смена.сцена])
                        до = от
                    }
                    интервалы.append(contentsOf: блок.reversed())
                }
            }
        }
        if let переходы {
            let вход: [Any] = [[], опись.конец, интервалы]
            let общие: [ПереходСцены] = try сцены.исполнить(JSONSerialization.data(withJSONObject: вход))
            guard !общие.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
            try переходы(общие)
        }
        func источник(_ номер: Int) -> ИсточникЧасти {
            let часть = опись.части[номер]
            return ИсточникЧасти(путь: путь(каталог, номер)) { try читать(номер, часть) }
        }
        for (номер, часть) in опись.части.enumerated() {
            try Task.checkCancellation()
            try autoreleasepool {
                let архив = try читать(номер, часть)
                let следующий = номер + 1 < опись.части.count ? источник(номер + 1) : nil
                _ = try архив.воспроизвести(сцены, длины) { пакет in
                    let метка = CMTime(value: часть.начало + пакет.метка.value, timescale: пакет.метка.timescale)
                    let общий = АрхивРепетиции.Пакет(метка: метка, длительность: пакет.длительность,
                                                       кадр: пакет.кадр, звук: пакет.звук)
                    try приём(общий, источник(номер), следующий)
                }
            }
        }
    }
}

@available(macOS 26, *)
extension ЧастиРепетиции {
    mutating func добавитьСцену(_ архив: АрхивРепетиции, ноль: Int64, от: Int64, до: Int64,
                                 графы: ГрафыЗаписи) throws {
        guard началоШкалы == ноль || части.isEmpty else { throw CocoaError(.coderInvalidValue) }
        let (было, переполнение) = ноль.addingReportingOverflow(части.last?.конец ?? 0)
        guard !переполнение, let частота = CMTimeScale(exactly: архив.частота), частота > 0 else {
            throw CocoaError(.coderInvalidValue)
        }
        let стык = try графы.совместить(ноль: ноль, было: было, от: от, до: до)
        var отступ = стык.пауза.lowerBound
        while отступ < стык.пауза.upperBound {
            try Task.checkCancellation()
            guard архив.ширина > 0, архив.высота > 0,
                  архив.ширина <= архив.пакеты.count / 4 / архив.высота else { throw CocoaError(.coderInvalidValue) }
            let байты = архив.ширина * архив.высота * 4
            let ёмкость = min(max(Int64(частота), Int64(байты / MemoryLayout<Int16>.stride)), Int64(UInt32.max))
            let вход = [отступ, стык.пауза.upperBound, ёмкость]
            let край: Int64 = try графы.порцияПаузы.исполнить(JSONEncoder().encode(вход))
            guard край > отступ, край <= стык.пауза.upperBound else { throw CocoaError(.coderInvalidValue) }
            try autoreleasepool {
                let заставка = try графы.заставка(отступ..<край, ширина: архив.ширина, высота: архив.высота, частота: частота)
                try записать(заставка, от: отступ, до: край, место: графы.место)
            }
            отступ = край
        }
        try записать(архив, от: стык.часть.lowerBound, до: стык.часть.upperBound, место: графы.место)
        началоШкалы = ноль
    }
}

@available(macOS 26, *)
actor СборкаРепетиции {
    private var части: ЧастиРепетиции

    init(каталог: URL) throws {
        части = try ЧастиРепетиции(каталог: каталог)
        try части.начатьЖурнал()
    }

    func добавить(_ архив: АрхивРепетиции, от: Int64, до: Int64, графы: ГрафыЗаписи) throws {
        let начало = части.началоШкалы ?? от
        try части.добавитьСцену(архив, ноль: начало, от: от, до: до, графы: графы)
    }

    var естьЗапись: Bool { части.записанныйКонец != nil }

    func завершить(_ выпуск: Data) throws {
        guard let конец = части.записанныйКонец else { throw CocoaError(.coderInvalidValue) }
        try части.завершить(конец: конец, выпуск: выпуск)
    }
}
