import AppKit
import AVFoundation

@MainActor
public final class ПроигрывательАрхива {
    private typealias Показ = @MainActor (NSImageView) throws -> Void
    private let кадры: [Показ]

    private var чтение: Чтение?
    var чтенийПриПоказе: Int { чтение?.число ?? 0 }

    @MainActor
    private final class Чтение {
        var число = 0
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

        func получить(_ путь: URL, _ открыть: () throws -> АрхивРепетиции) throws -> АрхивРепетиции {
            let до = try Версия(путь)
            if let текущая, текущая.0 == до { return текущая.1 }
            очистить()
            число += 1
            let архив = try открыть()
            guard try Версия(путь) == до else { throw CocoaError(.fileReadCorruptFile) }
            текущая = (до, архив)
            return архив
        }
    }
    private struct Задание {
        let метка, длительность: CMTime
        let звук: Data
        let показ: Показ

        init(_ пакет: АрхивРепетиции.Пакет, _ открыть: @escaping @MainActor () throws -> АрхивРепетиции) {
            метка = пакет.метка
            длительность = пакет.длительность
            звук = пакет.звук.withUnsafeBytes { Data($0) }
            let диапазон = пакет.кадр.indices
            показ = { [метка, длительность] холст in
                let архив = try открыть()
                guard диапазон.lowerBound >= архив.пакеты.startIndex,
                      диапазон.upperBound <= архив.пакеты.endIndex else { throw CocoaError(.fileReadCorruptFile) }
                let кадр = АрхивРепетиции.Пакет(метка: метка, длительность: длительность,
                                                кадр: архив.пакеты[диапазон], звук: Data())
                try архив.показать(кадр, на: холст)
            }
        }
    }
    private let концы: [Int64]
    private let выбор: ВыпускЭфира
    private let узел = AVAudioPlayerNode()
    private let формат: AVAudioFormat

    public convenience init(архив: АрхивРепетиции, двигатель: AVAudioEngine,
                            шкала: Data, размер: Data, позиция: Data) throws {
        try self.init(архив: архив, двигатель: двигатель, граф: ВыпускЭфира(выпуск: шкала),
                      размер: ВыпускЭфира(выпуск: размер), выбор: ВыпускЭфира(выпуск: позиция))
    }

    convenience init(архив: АрхивРепетиции, двигатель: AVAudioEngine, граф: ВыпускЭфира,
         размер: ВыпускЭфира, выбор: ВыпускЭфира) throws {
        var блоки = [Задание]()
        _ = try архив.воспроизвести(граф, размер) { пакет in
            блоки.append(Задание(пакет) { архив })
        }
        try self.init(блоки: блоки, двигатель: двигатель, выбор: выбор)
    }

    public convenience init(каталог: URL, двигатель: AVAudioEngine, стыки: Data,
                            шкала: Data, размер: Data, позиция: Data) throws {
        try self.init(каталог: каталог, двигатель: двигатель, стыки: стыки, шкала: шкала,
                      размер: размер, выбор: ВыпускЭфира(выпуск: позиция))
    }

    convenience init(каталог: URL, двигатель: AVAudioEngine, стыки: Data,
                     шкала: Data, размер: Data, выбор: ВыпускЭфира) throws {
        var блоки = [Задание]()
        let чтение = Чтение()
        try ЧастиРепетиции.перебрать(из: каталог, стыки: стыки, шкала: шкала, размер: размер) { пакет, путь, открыть in
            блоки.append(Задание(пакет) { try чтение.получить(путь, открыть) })
        }
        try self.init(блоки: блоки, двигатель: двигатель, выбор: выбор)
        self.чтение = чтение
    }

    private init(блоки: [Задание], двигатель: AVAudioEngine, выбор: ВыпускЭфира) throws {
        self.выбор = выбор
        кадры = блоки.map(\.показ)
        концы = блоки.map { $0.метка.value + $0.длительность.value }
        guard let первый = блоки.first else { throw CocoaError(.coderInvalidValue) }
        let частота = Double(первый.метка.timescale)
        guard let вход = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: частота,
                                       channels: 1, interleaved: true),
              let выход = AVAudioFormat(standardFormatWithSampleRate: частота, channels: 1),
              let перевод = AVAudioConverter(from: вход, to: выход)
        else { throw CocoaError(.coderInvalidValue) }
        формат = выход
        двигатель.attach(узел)
        двигатель.connect(узел, to: двигатель.mainMixerNode, format: выход)
        do {
            for блок in блоки {
                guard let длина = AVAudioFrameCount(exactly: блок.длительность.value),
                      let pcm = AVAudioPCMBuffer(pcmFormat: вход, frameCapacity: длина),
                      let канал = pcm.int16ChannelData?[0],
                      let звук = AVAudioPCMBuffer(pcmFormat: выход, frameCapacity: длина)
                else { throw CocoaError(.coderInvalidValue) }
                pcm.frameLength = длина
                блок.звук.copyBytes(to: UnsafeMutableRawPointer(канал).assumingMemoryBound(to: UInt8.self), count: блок.звук.count)
                try перевод.convert(to: звук, from: pcm)
                guard звук.frameLength == длина else { throw CocoaError(.coderInvalidValue) }
                узел.scheduleBuffer(звук, at: AVAudioTime(sampleTime: блок.метка.value, atRate: частота))
            }
        } catch {
            двигатель.detach(узел)
            throw error
        }
    }

    public func начать() { узел.play() }

    public func остановить(на холсте: NSImageView) {
        узел.stop()
        узел.engine?.detach(узел)
        чтение?.очистить()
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
    public func обновить(на холсте: NSImageView) throws -> Int? {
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
            try кадры[ответ.индекс](холсте)
            return ответ.индекс
        } catch {
            остановить(на: холсте)
            throw error
        }
    }
}
