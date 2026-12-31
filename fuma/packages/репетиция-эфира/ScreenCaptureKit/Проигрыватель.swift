import AppKit
import AVFoundation

@MainActor
public final class ПроигрывательАрхива {
    private final class Запрос {}
    private var запрос: Запрос?
    private typealias Показ = @MainActor () async throws -> (@MainActor (NSImageView, Bool) throws -> Void)
    private var кадры: [Показ]

    private var чтение: Чтение?
    var чтенийПриПоказе: Int { get async { await чтение?.число ?? 0 } }
    var чтенийНаГлавном: Int { get async { await чтение?.наГлавном ?? 0 } }
    func дождатьсяЗапаса() async { await чтение?.дождаться() }
    var попаданий: Int { get async { await чтение?.попадания ?? 0 } }

    private actor Чтение {
        var число = 0
        var наГлавном = 0
        private struct Версия: Equatable {
            let путь: URL
            let устройство: dev_t
            let номер: ino_t
            let размер: off_t
            let секунды, наносекунды: Int

            init(_ путь: URL) throws {
                var файл = stat()
                try путь.withUnsafeFileSystemRepresentation { имя in
                    guard let имя, lstat(имя, &файл) == 0,
                          файл.st_mode & S_IFMT == S_IFREG else { throw CocoaError(.fileReadUnknown) }
                }
                self.путь = путь
                устройство = файл.st_dev
                номер = файл.st_ino
                размер = файл.st_size
                секунды = файл.st_ctimespec.tv_sec
                наносекунды = файл.st_ctimespec.tv_nsec
            }
        }

        private typealias Снимок = (Версия, АрхивРепетиции)
        private var текущая, запас: Снимок?
        private var загрузка: Task<Void, Never>?
        var попадания = 0
        func дождаться() async { await загрузка?.value }

        private func прочитать(_ файл: ЧастиРепетиции.ИсточникЧасти, _ до: Версия) throws -> Снимок {
            число += 1
            if Thread.isMainThread { наГлавном += 1 }
            let архив = try файл.открыть()
            guard try Версия(файл.путь) == до else { throw CocoaError(.fileReadCorruptFile) }
            return (до, архив)
        }

        func получить(_ файл: ЧастиРепетиции.ИсточникЧасти,
                       _ следующий: ЧастиРепетиции.ИсточникЧасти?) throws -> АрхивРепетиции {
            let до = try Версия(файл.путь)
            if let текущая, текущая.0 == до { return текущая.1 }
            загрузка?.cancel()
            текущая = nil
            let снимок: Снимок
            if let запас, запас.0 == до {
                снимок = запас
                попадания += 1
            } else {
                запас = nil
                снимок = try прочитать(файл, до)
            }
            запас = nil
            текущая = снимок
            if let следующий {
                загрузка = Task { [weak self] in
                    guard !Task.isCancelled else { return }
                    await self?.загрузить(следующий)
                }
            }
            return снимок.1
        }

        private func загрузить(_ файл: ЧастиРепетиции.ИсточникЧасти) {
            guard !Task.isCancelled else { return }
            запас = try? прочитать(файл, Версия(файл.путь))
        }
    }
    private final class Дорожка {
        private let каталог: URL
        let путь: URL
        private var запись: AVAudioFile?

        init() throws {
            let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
                                                    attributes: [.posixPermissions: 0o700])
            self.каталог = каталог
            путь = каталог.appendingPathComponent("audio.caf")
        }

        deinit { try? FileManager.default.removeItem(at: каталог) }

        func добавить(_ пакет: АрхивРепетиции.Пакет) throws {
            if запись == nil {
                guard let вход = AVAudioFormat(commonFormat: .pcmFormatInt16,
                    sampleRate: Double(пакет.метка.timescale), channels: 1, interleaved: true)
                else { throw CocoaError(.coderInvalidValue) }
                запись = try AVAudioFile(forWriting: путь, settings: вход.settings,
                                         commonFormat: .pcmFormatInt16, interleaved: true)
            }
            guard let запись, запись.framePosition == пакет.метка.value,
                  let длина = AVAudioFrameCount(exactly: пакет.длительность.value),
                  let pcm = AVAudioPCMBuffer(pcmFormat: запись.processingFormat, frameCapacity: длина),
                  let канал = pcm.int16ChannelData?[0], пакет.звук.count == Int(длина) * 2
            else { throw CocoaError(.coderInvalidValue) }
            pcm.frameLength = длина
            пакет.звук.copyBytes(to: UnsafeMutableRawPointer(канал).assumingMemoryBound(to: UInt8.self), count: пакет.звук.count)
            try запись.write(from: pcm)
        }

        func завершить() throws -> AVAudioFile {
            запись = nil
            let файл = try AVAudioFile(forReading: путь)
            try FileManager.default.removeItem(at: путь)
            return файл
        }
    }

    private struct Задание {
        let метка, длительность: CMTime
        let показ: Показ

        init(_ пакет: АрхивРепетиции.Пакет, _ открыть: @escaping @MainActor () async throws -> АрхивРепетиции) {
            метка = пакет.метка
            длительность = пакет.длительность
            let диапазон = пакет.кадр.indices
            показ = { [метка, длительность] in
                let архив = try await открыть()
                guard диапазон.lowerBound >= архив.пакеты.startIndex,
                      диапазон.upperBound <= архив.пакеты.endIndex else { throw CocoaError(.fileReadCorruptFile) }
                let кадр = АрхивРепетиции.Пакет(метка: метка, длительность: длительность,
                                                кадр: архив.пакеты[диапазон], звук: Data())
                return { холст, пауза in try архив.показать(кадр, на: холст, пауза: пауза) }
            }
        }
    }
    private let концы: [Int64]
    private let переходы: [ПереходСцены]
    private let концыСцен: [Int64]
    public private(set) var текущаяСцена: String?
    private let выбор: ВыпускЭфира
    private let узел = AVAudioPlayerNode()
    let такты = AsyncStream<Void>.makeStream(bufferingPolicy: .bufferingNewest(1))
    private let формат: AVAudioFormat
    private(set) var назначений = 0

    public convenience init(архив: АрхивРепетиции, двигатель: AVAudioEngine,
                            шкала: Data, размер: Data, позиция: Data) async throws {
        try await self.init(архив: архив, двигатель: двигатель, граф: ВыпускЭфира(выпуск: шкала),
                      размер: ВыпускЭфира(выпуск: размер), выбор: ВыпускЭфира(выпуск: позиция))
    }

    convenience init(архив: АрхивРепетиции, двигатель: AVAudioEngine, граф: ВыпускЭфира,
         размер: ВыпускЭфира, выбор: ВыпускЭфира) async throws {
        let итог = try await Self.подготовить(.архив(архив, граф, размер))
        try self.init(блоки: итог.блоки, переходы: итог.переходы, двигатель: двигатель, выбор: выбор, файл: итог.файл)
    }

    public convenience init(каталог: URL, двигатель: AVAudioEngine, стыки: Data,
                            шкала: Data, размер: Data, позиция: Data) async throws {
        try await self.init(каталог: каталог, двигатель: двигатель, стыки: стыки, шкала: шкала,
                      размер: размер, выбор: ВыпускЭфира(выпуск: позиция))
    }

    convenience init(каталог: URL, двигатель: AVAudioEngine, стыки: Data,
                     шкала: Data, размер: Data, выбор: ВыпускЭфира, послеБлока: (@Sendable (URL) -> Void)? = nil) async throws {
        let итог = try await Self.подготовить(.части(каталог, стыки, шкала, размер), послеБлока: послеБлока)
        try self.init(блоки: итог.блоки, переходы: итог.переходы, двигатель: двигатель, выбор: выбор, файл: итог.файл)
        self.чтение = итог.чтение
    }

    private enum Источник: Sendable {
        case архив(АрхивРепетиции, ВыпускЭфира, ВыпускЭфира)
        case части(URL, Data, Data, Data)
    }

    private struct Подготовка {
        let переходы: [ПереходСцены]
        let блоки: [Задание]
        let файл: AVAudioFile
        let чтение: Чтение?
    }

    @concurrent
    private static func подготовить(_ источник: Источник, послеБлока: (@Sendable (URL) -> Void)? = nil) async throws -> sending Подготовка {
        try Task.checkCancellation()
        let звук = try Дорожка()
        var блоки = [Задание]()
        var переходы = [ПереходСцены]()
        let чтение: Чтение?
        switch источник {
        case let .архив(архив, граф, размер):
            чтение = nil
            переходы = try архив.воспроизвести(граф, размер) { пакет in
                try Task.checkCancellation()
                try звук.добавить(пакет)
                блоки.append(Задание(пакет) { архив })
            }
        case let .части(каталог, стыки, шкала, размер):
            let кэш = Чтение()
            чтение = кэш
            try ЧастиРепетиции.перебрать(из: каталог, стыки: стыки, шкала: шкала, размер: размер, переходы: { переходы = $0 }) { пакет, файл, следующий in
                try Task.checkCancellation()
                try звук.добавить(пакет)
                послеБлока?(звук.путь)
                блоки.append(Задание(пакет) { try await кэш.получить(файл, следующий) })
            }
        }
        try Task.checkCancellation()
        return try Подготовка(переходы: переходы, блоки: блоки, файл: звук.завершить(), чтение: чтение)
    }

    private var дорожка: AVAudioFile?
    var адресЗвука: URL? { дорожка?.url }

    private init(блоки: [Задание], переходы: [ПереходСцены], двигатель: AVAudioEngine, выбор: ВыпускЭфира, файл: AVAudioFile) throws {
        guard переходы.first?.время == 0 else { throw CocoaError(.coderInvalidValue) }
        self.переходы = переходы
        концыСцен = переходы.dropFirst().map(\.время) + [файл.length]
        self.выбор = выбор
        кадры = блоки.map(\.показ)
        концы = блоки.map { $0.метка.value + $0.длительность.value }
        guard концы.last == файл.length, файл.length > 0 else { throw CocoaError(.coderInvalidValue) }
        формат = файл.processingFormat
        дорожка = файл
        try Task.checkCancellation()
        двигатель.attach(узел)
        двигатель.connect(узел, to: двигатель.mainMixerNode, format: формат)
        let конец = такты.continuation
        let событие: AVAudioPlayerNodeCompletionCallbackType = двигатель.isInManualRenderingMode
            ? .dataRendered : .dataPlayedBack
        узел.scheduleFile(файл, at: nil, completionCallbackType: событие) { _ in
            конец.finish()
        }
        назначений += 1
    }

    public func начать() { узел.play() }

    public func остановить(на холсте: NSImageView) {
        узел.stop()
        узел.engine?.detach(узел)
        дорожка = nil
        запрос = nil
        кадры.removeAll()
        чтение = nil
        текущаяСцена = nil
        холсте.image = nil
    }

    private struct Выбор: Decodable {
        let есть: Bool
        let индекс: Int
        init(from decoder: Decoder) throws {
            var поля = try decoder.unkeyedContainer()
            есть = try поля.decode(Bool.self)
            индекс = try поля.decode(Int.self)
            guard поля.isAtEnd else { throw CocoaError(.coderInvalidValue) }
        }
    }

    @discardableResult
    public func обновить(на холсте: NSImageView) async throws -> Int? {
        try await обновить(на: холсте, передПоказом: {})
    }

    func обновить(на холсте: NSImageView, передПоказом: () -> Void) async throws -> Int? {
        let текущий = Запрос()
        запрос = текущий
        func отсчёт() -> AVAudioFramePosition? {
            guard узел.isPlaying, let время = узел.lastRenderTime,
                  let позиция = узел.playerTime(forNodeTime: время),
                  позиция.isSampleTimeValid, позиция.sampleRate == формат.sampleRate else { return nil }
            return позиция.sampleTime
        }
        guard let позиция = отсчёт() else {
            текущаяСцена = nil
            холсте.image = nil
            return nil
        }
        do {
            func найти(_ границы: [Int64]) throws -> Выбор {
                let вход = try JSONSerialization.data(withJSONObject: [позиция, границы] as [Any])
                return try выбор.исполнить(вход)
            }
            let ответ = try найти(концы)
            let смена = try найти(концыСцен)
            guard ответ.есть, кадры.indices.contains(ответ.индекс),
                  смена.есть, переходы.indices.contains(смена.индекс) else {
                текущаяСцена = nil
                холсте.image = nil
                return nil
            }
            let показать = try await кадры[ответ.индекс]()
            передПоказом()
            guard запрос === текущий else { return nil }
            guard !Task.isCancelled, let сейчас = отсчёт(), сейчас >= позиция,
                  сейчас < концы[ответ.индекс], сейчас < концыСцен[смена.индекс] else {
                текущаяСцена = nil
                холсте.image = nil
                return nil
            }
            try показать(холсте, переходы[смена.индекс].сцена == "пауза")
            текущаяСцена = переходы[смена.индекс].сцена
            return ответ.индекс
        } catch {
            guard запрос === текущий else { return nil }
            остановить(на: холсте)
            throw error
        }
    }
}
