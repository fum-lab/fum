import AppKit
import AVFoundation

@MainActor
public final class ПроигрывательАрхива {
    private final class Запрос {}
    private var запрос: Запрос?
    private typealias Показ = @MainActor () async throws -> (@MainActor (NSImageView) throws -> Void)
    private var кадры: [Показ]

    private var чтение: Чтение?
    var чтенийПриПоказе: Int { get async { await чтение?.число ?? 0 } }
    var чтенийНаГлавном: Int { get async { await чтение?.наГлавном ?? 0 } }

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

        private var текущая: (Версия, АрхивРепетиции)?
        func очистить() { текущая = nil }

        func получить(_ путь: URL, _ открыть: @Sendable () throws -> АрхивРепетиции) throws -> АрхивРепетиции {
            let до = try Версия(путь)
            if let текущая, текущая.0 == до { return текущая.1 }
            очистить()
            число += 1
            if Thread.isMainThread { наГлавном += 1 }
            let архив = try открыть()
            guard try Версия(путь) == до else { throw CocoaError(.fileReadCorruptFile) }
            текущая = (до, архив)
            return архив
        }
    }
    private final class Дорожка {
        private let каталог: URL
        private let путь: URL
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
                return { холст in try архив.показать(кадр, на: холст) }
            }
        }
    }
    private let концы: [Int64]
    private let выбор: ВыпускЭфира
    private let узел = AVAudioPlayerNode()
    private let формат: AVAudioFormat
    private(set) var назначений = 0

    public convenience init(архив: АрхивРепетиции, двигатель: AVAudioEngine,
                            шкала: Data, размер: Data, позиция: Data) throws {
        try self.init(архив: архив, двигатель: двигатель, граф: ВыпускЭфира(выпуск: шкала),
                      размер: ВыпускЭфира(выпуск: размер), выбор: ВыпускЭфира(выпуск: позиция))
    }

    convenience init(архив: АрхивРепетиции, двигатель: AVAudioEngine, граф: ВыпускЭфира,
         размер: ВыпускЭфира, выбор: ВыпускЭфира) throws {
        let звук = try Дорожка()
        var блоки = [Задание]()
        _ = try архив.воспроизвести(граф, размер) { пакет in
            try звук.добавить(пакет)
            блоки.append(Задание(пакет) { архив })
        }
        try self.init(блоки: блоки, двигатель: двигатель, выбор: выбор, файл: звук.завершить())
    }

    public convenience init(каталог: URL, двигатель: AVAudioEngine, стыки: Data,
                            шкала: Data, размер: Data, позиция: Data) throws {
        try self.init(каталог: каталог, двигатель: двигатель, стыки: стыки, шкала: шкала,
                      размер: размер, выбор: ВыпускЭфира(выпуск: позиция))
    }

    convenience init(каталог: URL, двигатель: AVAudioEngine, стыки: Data,
                     шкала: Data, размер: Data, выбор: ВыпускЭфира) throws {
        let звук = try Дорожка()
        var блоки = [Задание]()
        let чтение = Чтение()
        try ЧастиРепетиции.перебрать(из: каталог, стыки: стыки, шкала: шкала, размер: размер) { пакет, путь, открыть in
            try звук.добавить(пакет)
            блоки.append(Задание(пакет) { try await чтение.получить(путь, открыть) })
        }
        try self.init(блоки: блоки, двигатель: двигатель, выбор: выбор, файл: звук.завершить())
        self.чтение = чтение
    }

    private var дорожка: AVAudioFile?
    var адресЗвука: URL? { дорожка?.url }

    private init(блоки: [Задание], двигатель: AVAudioEngine, выбор: ВыпускЭфира, файл: AVAudioFile) throws {
        self.выбор = выбор
        кадры = блоки.map(\.показ)
        концы = блоки.map { $0.метка.value + $0.длительность.value }
        guard концы.last == файл.length, файл.length > 0 else { throw CocoaError(.coderInvalidValue) }
        формат = файл.processingFormat
        дорожка = файл
        двигатель.attach(узел)
        двигатель.connect(узел, to: двигатель.mainMixerNode, format: формат)
        узел.scheduleFile(файл, at: nil, completionHandler: nil)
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
        guard узел.isPlaying, let время = узел.lastRenderTime,
              let позиция = узел.playerTime(forNodeTime: время),
              позиция.isSampleTimeValid, позиция.sampleRate == формат.sampleRate else {
            холсте.image = nil
            return nil
        }
        do {
            let вход = try JSONSerialization.data(withJSONObject: [позиция.sampleTime, концы] as [Any])
            let ответ: Выбор = try выбор.исполнить(вход)
            guard ответ.есть, кадры.indices.contains(ответ.индекс) else {
                холсте.image = nil
                return nil
            }
            let показать = try await кадры[ответ.индекс]()
            передПоказом()
            guard запрос === текущий, узел.isPlaying, !Task.isCancelled else { return nil }
            try показать(холсте)
            return ответ.индекс
        } catch {
            guard запрос === текущий else { return nil }
            остановить(на: холсте)
            throw error
        }
    }
}
