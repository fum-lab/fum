import AVFoundation
import Darwin
import os

final class ФайлРепетиции {
    let черновик: URL
    private let адрес: URL
    private let каталог: URL
    private var очищено = true

    init(_ адрес: URL) throws {
        guard адрес.isFileURL, !FileManager.default.fileExists(atPath: адрес.path)
        else { throw CocoaError(.fileWriteFileExists) }
        self.адрес = адрес
        каталог = адрес.deletingLastPathComponent().appendingPathComponent(".fum-" + UUID().uuidString, isDirectory: true)
        черновик = каталог.appendingPathComponent("recording.mov")
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
                                                 attributes: [.posixPermissions: 0o700])
        очищено = false
    }

    func сохранить() throws {
        guard !очищено else { throw CocoaError(.fileNoSuchFile) }
        let код = черновик.withUnsafeFileSystemRepresentation { от in
            адрес.withUnsafeFileSystemRepresentation { до in
                guard let от, let до else { return EINVAL }
                return renamex_np(от, до, UInt32(RENAME_EXCL)) == 0 ? 0 : errno
            }
        }
        guard код == 0 else { throw POSIXError(POSIXErrorCode(rawValue: код) ?? .EIO) }
        очистить()
    }

    func очистить() {
        guard !очищено else { return }
        черновик.withUnsafeFileSystemRepresentation { if let путь = $0 { _ = unlink(путь) } }
        каталог.withUnsafeFileSystemRepresentation { if let путь = $0 { _ = rmdir(путь) } }
        очищено = true
    }

    deinit { очистить() }
}

@available(macOS 26, *)
public final class ЗаписьЭфира {
    public enum Ошибка: Error { case формат, запись }
    private let файл: AVAssetWriter
    private let назначение: ФайлРепетиции
    private let видео, звук: AVAssetWriterInput.SampleBufferReceiver
    private let ширина, высота: Int
    private let формат: AVAudioFormat
    private let шкала: CMTimeScale
    private var конец: CMTime = .zero
    struct Выход: Sendable {
        let графы: ГрафыВыдачи
        let сцена: Сцена
        let версия, подключение: Int64
        let живойЭфир, разрешено: Bool
        let кодировать: @Sendable (Data, Int64) throws -> Data
        let приём: @Sendable (Data) throws -> ГоловаЭфира.Ответ
        var стенд: ПриёмЭфира.СтендСегментов? = nil
    }
    private var выход: Выход?
    private var сегменты: СегментыЭфира?
    private(set) var ошибкаВыхода: Error?

    func подключить(_ назначение: Выход) throws {
        guard выход == nil, ошибкаВыхода == nil, конец == .zero else { throw Ошибка.запись }
        выход = назначение
    }
    private var отправитель: ГоловаЭфира?
    private var номерПары: Int64 = 0


    public init(адрес: URL, ширина: Int, высота: Int, частота: Double, каналы: Int) throws {
        guard адрес.isFileURL, ширина > 0, высота > 0, частота.isFinite, частота > 0, каналы > 0
        else { throw Ошибка.формат }
        guard let шкала = CMTimeScale(exactly: частота), let число = AVAudioChannelCount(exactly: каналы),
              let формат = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: частота,
                                         channels: число, interleaved: true) else { throw Ошибка.формат }
        self.формат = формат
        self.шкала = шкала
        self.ширина = ширина
        self.высота = высота
        let назначение = try ФайлРепетиции(адрес)
        self.назначение = назначение
        let файл = try AVAssetWriter(url: назначение.черновик, fileType: .mov)
        let v = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: ширина, AVVideoHeightKey: высота,
            AVVideoCompressionPropertiesKey: [AVVideoAllowFrameReorderingKey: false, AVVideoMaxKeyFrameIntervalKey: 1, AVVideoQualityKey: 1.0]])
        let a = AVAssetWriterInput(mediaType: .audio, outputSettings: [
            AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: частота, AVNumberOfChannelsKey: каналы,
            AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false, AVLinearPCMIsNonInterleaved: false])
        файл.movieTimeScale = шкала
        v.mediaTimeScale = шкала
        v.expectsMediaDataInRealTime = true
        a.expectsMediaDataInRealTime = true
        guard файл.canAdd(v), файл.canAdd(a) else { throw Ошибка.формат }
        self.файл = файл
        видео = файл.inputReceiver(for: v)
        звук = файл.inputReceiver(for: a)
        try файл.start()
        файл.startSession(atSourceTime: .zero)
    }

    public typealias Порция = CMReadySampleBuffer<CMSampleBuffer.DynamicContent>

    public struct Принято {
        fileprivate let кадр, звук: Порция
        fileprivate let срез: СрезПотока
        fileprivate func часть(ширина: Int, высота: Int, частота: CMTimeScale) throws -> АрхивРепетиции {
            let копия = try копияДляАрхива(ширина: ширина, высота: высота, частота: Int(частота))
            guard копия.отсчётов == срез.звук.длина else { throw Ошибка.формат }
            var шкала = ШкалаАрхива()
            try шкала.добавить(срез, метка: .zero, частота: частота, отсчётов: копия.отсчётов)
            return try шкала.архив(ширина: ширина, высота: высота, частота: Int(частота),
                                    конец: Int64(копия.отсчётов), пакеты: копия.данные)
        }


        public func копияДляАрхива(ширина: Int, высота: Int, частота: Int)
            throws -> (метка: CMTime, отсчётов: Int, данные: Data) {
            let метка = кадр.presentationTimeStamp
            guard метка.isNumeric, метка == звук.presentationTimeStamp,
                  ширина > 0, высота > 0, частота > 0 else { throw Ошибка.формат }
            var данные = Data()
            try кадр.withUnsafeSampleBuffer { s in
                guard let p = s.imageBuffer, CVPixelBufferGetWidth(p) == ширина,
                      CVPixelBufferGetHeight(p) == высота,
                      CVPixelBufferGetPixelFormatType(p) == kCVPixelFormatType_32BGRA,
                      CVPixelBufferLockBaseAddress(p, .readOnly) == 0 else { throw Ошибка.формат }
                defer { CVPixelBufferUnlockBaseAddress(p, .readOnly) }
                let шаг = CVPixelBufferGetBytesPerRow(p)
                guard let база = CVPixelBufferGetBaseAddress(p), ширина <= шаг / 4,
                      высота <= Int.max / шаг else { throw Ошибка.формат }
                for y in 0..<высота {
                    данные.append(база.advanced(by: y * шаг).assumingMemoryBound(to: UInt8.self), count: ширина * 4)
                }
            }
            return try звук.withUnsafeSampleBuffer { s in
                let маска = kAudioFormatFlagIsFloat | kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsBigEndian
                guard let f = s.formatDescription?.audioStreamBasicDescription,
                      f.mFormatID == kAudioFormatLinearPCM, f.mSampleRate == Double(частота),
                      f.mChannelsPerFrame == 1, f.mBitsPerChannel == 16, f.mBytesPerFrame == 2,
                      f.mFormatFlags & маска == kAudioFormatFlagIsSignedInteger,
                      let b = s.dataBuffer, s.numSamples > 0, s.numSamples <= Int.max / 2,
                      b.dataLength == 2 * s.numSamples else { throw Ошибка.формат }
                var pcm = Data(count: b.dataLength)
                try pcm.withUnsafeMutableBytes { try b.copyDataBytes(to: $0) }
                данные.append(pcm)
                return (метка, s.numSamples, данные)
            }
        }
    }

    enum Сцена: String, Sendable { case диалог, холст }

    @concurrent
    static func вести(_ адрес: URL, ширина: Int, высота: Int, графы: ГрафыЗаписи, сцена: Сцена,
                      приём: ПриёмЭфира, события: AsyncStream<ПриёмЭфира.Событие>,
                      архив: СборкаРепетиции?, выход: Выход? = nil,
                      принято: @Sendable () async -> Void) async throws {
        let выбор = приём.выбор
        let начало = try графы.перейти(из: nil, время: выбор.0, команды: [сцена.rawValue], окно: выбор.1)
        guard начало.открытие == выбор.0, начало.окно.utf8.elementsEqual(выбор.1.utf8),
              начало.сцена == сцена.rawValue else { throw Ошибка.формат }
        let файл = try ЗаписьЭфира(адрес: адрес, ширина: ширина, высота: высота,
                                  частота: Double(приём.шкала), каналы: 1)
        файл.наблюдение = приём
        if let выход { try файл.подключить(выход) }
        var поток = события.makeAsyncIterator()
        var ошибкаАрхива: Error?
        var последняяДлина: Int64 = 0
        do {
            while !приём.буферы.закрыто {
                let пара = try await файл.следующий(из: приём, события: &поток, сцена: начало.сцена, графы: графы) { от, до in
                    let сейчас = CMClockGetTime(CMClockGetHostTimeClock()).convertScale(приём.шкала, method: .roundTowardNegativeInfinity)
                    guard сейчас.isNumeric, сейчас.value >= до else { throw Ошибка.формат }
                    return СнимокУправления(выбор: выбор, сейчас: выбор, начало: от, конец: до,
                        подтверждено: сейчас.value, учтено: 1, издано: 1, изменения: [])
                }
                guard let пара else { break }
                последняяДлина = Int64(пара.срез.звук.длина)
                if let архив, ошибкаАрхива == nil {
                    do {
                        guard let до = файл.очередь?.начало else { throw Ошибка.формат }
                        let часть = try пара.часть(ширина: ширина, высота: высота, частота: приём.шкала)
                        let длина = последняяДлина
                        guard до >= длина else { throw Ошибка.формат }
                        try await архив.добавить(часть, от: до - длина, до: до, графы: графы)
                    } catch {
                        ошибкаАрхива = error
                    }
                }
                await принято()
            }
        } catch where приём.буферы.причинаОстановки != nil {
            // До завершения файла проверяем, успела ли записаться целая пара.
        } catch БуферыЭфира.Ошибка.закрыто where приём.буферы.закрыто {
        } catch {
            файл.отменить()
            throw error
        }
        let причина = приём.буферы.причинаОстановки
        if let причина, файл.конец == .zero || файл.файл.status != .writing {
            файл.отменить()
            throw причина
        }
        if let отказ = причина as? ИсточникЭфира.Ошибка, отказ == .отказ,
           let от = файл.очередь?.начало, последняяДлина > 0 {
            let пара = try графы.параПаузы(последняяДлина, ширина: ширина, высота: высота,
                                           частота: приём.шкала, позиция: файл.конец)
            let край = CMTimeAdd(файл.конец, пара.кадр.duration)
            guard край.isNumeric, !край.hasBeenRounded, край > файл.конец,
                  пара.кадр.duration == пара.звук.duration else { throw Ошибка.формат }
            try await файл.видео.append(пара.кадр)
            try await файл.звук.append(пара.звук)
            файл.конец = край
            if let архив, ошибкаАрхива == nil {
                do {
                    let (до, переполнение) = от.addingReportingOverflow(последняяДлина)
                    guard !переполнение else { throw Ошибка.формат }
                    let часть = try пара.часть(ширина: ширина, высота: высота, частота: приём.шкала)
                    try await архив.добавить(часть, от: от, до: до, графы: графы)
                } catch { ошибкаАрхива = error }
            }
        }
        _ = try await файл.завершить()
        do { try await файл.сегменты?.завершить() }
        catch { файл.ошибкаВыхода = error }
        if let причина { throw причина }
        if let ошибкаАрхива { throw ошибкаАрхива }
        if let ошибка = файл.ошибкаВыхода { throw ошибка }
    }

    private struct Очередь {
        let память: БуферыЭфира
        var доставка: ДоставкаКадра
        var начало: Int64
        var кадры: [ПорцияЭфира.Ссылка] = []
        var ожидающий: ПриёмЭфира.Событие?
        var звук: [ПорцияЭфира.Ссылка] = []
    }
    private var очередь: Очередь?
    private var прочитано: [ПриёмЭфира.Событие] = []
    private var наблюдение: ПриёмЭфира?

    private func дождаться(_ события: inout AsyncStream<ПриёмЭфира.Событие>.Iterator) async -> ПриёмЭфира.Событие? {
        guard let наблюдение else { return await события.next() }
        let ожидание = OSAllocatedUnfairLock(initialState: true)
        let срок = ContinuousClock.now.advanced(by: наблюдение.срокОжидания)
        let таймер = Task {
            try await Task.sleep(until: срок, clock: .continuous)
            ожидание.withLock { активно in
                if активно { наблюдение.остановка(POSIXError(.ETIMEDOUT)) }
            }
        }
        defer {
            ожидание.withLock { $0 = false }
            таймер.cancel()
        }
        return await события.next()
    }


    func следующий(из приём: ПриёмЭфира, события: inout AsyncStream<ПриёмЭфира.Событие>.Iterator,
                   сцена: String, графы: ГрафыЗаписи,
                   управление: (Int64, Int64) throws -> СнимокУправления) async throws -> Принято? {
        var метки = очередь?.кадры.prefix(2).map(\.время) ?? []
        var индекс = 0
        while метки.count < 2 {
            try Task.checkCancellation()
            if индекс == прочитано.count {
                guard let новое = await дождаться(&события) else {
                    try Task.checkCancellation()
                    return nil
                }
                прочитано.append(новое)
            }
            let событие = прочитано[индекс]
            индекс += 1
            if case .остановка(let ошибка) = событие { throw ошибка }
            guard case .данные(let канал, let ключ, _) = событие else { throw БуферыЭфира.Ошибка.нетБуфера }
            if канал == .кадр { метки.append(ключ.время) }
        }
        guard метки[0] < метки[1] else { throw Ошибка.формат }
        let снимок = try управление(метки[0], метки[1])
        guard снимок.начало == метки[0], снимок.конец == метки[1] else { throw Ошибка.формат }
        return try await принять(из: приём, события: &события, снимок: снимок, сцена: сцена, графы: графы)
    }

    func принять(из приём: ПриёмЭфира, события: inout AsyncStream<ПриёмЭфира.Событие>.Iterator,
                 снимок: СнимокУправления, сцена: String, графы: ГрафыЗаписи) async throws -> Принято {
        let память = приём.буферы
        var вход = try очередь ?? Очередь(память: память, доставка: графы.доставка.от(снимок.начало),
                                          начало: снимок.начало)
        guard вход.память === память, вход.начало == снимок.начало else { throw Ошибка.формат }
        while true {
            try Task.checkCancellation()
            switch try вход.доставка.решить(графы.готовность, снимок, память) {
            case .ожидание:
                let событие: ПриёмЭфира.Событие
                if прочитано.isEmpty {
                    guard let новое = await дождаться(&события) else { throw БуферыЭфира.Ошибка.нетБуфера }
                    событие = новое
                } else {
                    событие = прочитано.removeFirst()
                }
                if case .остановка(let ошибка) = событие { throw ошибка }
                guard case .данные(let канал, let ключ, _) = событие else { throw БуферыЭфира.Ошибка.нетБуфера }
                if канал == .кадр {
                    if let ожидающий = вход.ожидающий {
                        try память.подтвердить(ожидающий, в: &вход.доставка, шкала: шкала, до: ключ.время)
                        вход.ожидающий = nil
                    }
                    if try память.безДлительности(ключ) {
                        вход.ожидающий = событие
                        вход.кадры.append(ключ)
                        continue
                    }
                }
                if канал == .микрофон && вход.звук.isEmpty && очередь == nil {
                    guard ключ.время >= снимок.выбор.0 else { throw Ошибка.формат }
                    try вход.доставка.началоМикрофона(ключ.время)
                }
                try память.подтвердить(событие, в: &вход.доставка, шкала: шкала)
                switch канал {
                case .кадр: вход.кадры.append(ключ)
                case .микрофон: вход.звук.append(ключ)
                }
            case .замена: throw БуферыЭфира.Ошибка.закрыто
            case .ошибка: throw Ошибка.формат
            case .сборка:
                guard let кадр = вход.кадры.first, кадр.время == снимок.начало,
                      let блок = вход.звук.first,
                      try память.актуальная(блок, канал: .микрофон).номер != 0
                else { throw БуферыЭфира.Ошибка.нетБуфера }
                // Метка собранного интервала. Исходный ключ остаётся у блока в памяти.
                let звук = ПорцияЭфира.Ссылка(время: снимок.начало, открытие: блок.открытие,
                                              экземпляр: блок.экземпляр, номер: блок.номер)
                let пара = try await записать(из: приём, снимок: снимок, кадр: кадр, звук: звук,
                    сцена: сцена, расчёт: графы.срез, стык: графы.стык, допуск: графы.допуск)
                вход.кадры.removeFirst()
                while let ключ = вход.звук.first, try память.актуальная(ключ, канал: .микрофон).номер == 0 {
                    вход.звук.removeFirst()
                }
                вход.начало = снимок.конец
                очередь = вход
                return пара
            }
        }
    }


    private func записать(из приём: ПриёмЭфира, снимок: СнимокУправления,
                  кадр: ПорцияЭфира.Ссылка, звук: ПорцияЭфира.Ссылка, сцена: String,
                  расчёт: РасчётСреза, стык: СтыкМикрофона, допуск: ДопускЭфира) async throws -> Принято {
        guard приём.шкала == шкала, снимок.начало >= 0, снимок.конец > снимок.начало,
              let длина = AVAudioFrameCount(exactly: снимок.конец - снимок.начало)
        else { throw Ошибка.формат }
        let журнал = try приём.журнал(снимок)
        let память = приём.буферы
        let срез = try расчёт.выполнить(начало: снимок.начало, выбор: снимок.выбор, сцена: сцена,
            кадр: память.актуальная(кадр, канал: .кадр), звук: звук, отсчётов: Int(длина),
            подтверждено: снимок.подтверждено, события: [])
        guard срез.звук.длина == Int(длина) else { throw Ошибка.формат }
        let позиция = конец
        let видео = try память.кадр(срез, ширина: ширина, высота: высота, позиция: позиция,
                                     длительность: CMTime(value: Int64(длина), timescale: шкала))
        let аудио = try память.звукКадра(граф: стык, формат: формат, начало: снимок.начало,
            длина: длина, ноль: .zero,
            пауза: CMTime(value: снимок.начало + Int64(срез.звук.копировать), timescale: шкала),
            позиция: позиция)
        if let выход {
            do {
                guard сцена == выход.сцена.rawValue, срез.интервалы[0].до == Int64(длина), срез.интервалы[1].до == Int64(длина),
                      видео.presentationTimeStamp == аудио.presentationTimeStamp,
                      видео.duration == аудио.duration, аудио.duration == CMTime(value: Int64(длина), timescale: шкала)
                else { throw Ошибка.формат }
                let блок: Data
                if let стенд = выход.стенд {
                    guard стенд.соответствует(приём, версия: выход.версия, подключение: выход.подключение)
                    else { throw Ошибка.запись }
                    try стенд.проверить()
                    блок = Data()
                } else {
                    let пакет = try Принято(кадр: видео, звук: аудио, срез: срез)
                        .копияДляАрхива(ширина: ширина, высота: высота, частота: Int(шкала))
                    блок = try выход.кодировать(пакет.данные, снимок.начало)
                }
                let (номер, переполнение) = номерПары.addingReportingOverflow(1)
                guard !переполнение else { throw Ошибка.формат }
                if let отправитель {
                    guard try отправитель.продвинуть(журнал, номер: номер, данные: блок)
                    else { throw Ошибка.запись }
                } else {
                    отправитель = try ГоловаЭфира(журнал: журнал, графы: выход.графы, сцена: выход.версия,
                        подключение: выход.подключение, номер: номер, данные: блок,
                        живойЭфир: выход.живойЭфир, разрешено: выход.разрешено)
                }
                номерПары = номер
                let ключ = [снимок.выбор.0, выход.версия, выход.подключение, номер, снимок.начало, снимок.конец]
                var исход: ГоловаЭфира.Ответ?
                var принятоКодировщиком: (Порция, Порция)?
                try await отправитель?.передать(ключ, попытка: 1) { данные in
                    if выход.стенд != nil {
                        принятоКодировщиком = (видео, аудио)
                        исход = .принято
                        return .принято
                    }
                    let ответ = try выход.приём(данные)
                    исход = ответ
                    return ответ
                }
                guard исход == .принято else { throw Ошибка.запись }
                if let стенд = выход.стенд {
                    if сегменты == nil {
                        сегменты = try СегментыЭфира(ширина: ширина, высота: высота, частота: Int(шкала), стенд: стенд)
                    }
                    guard let пара = принятоКодировщиком, let сегменты else { throw Ошибка.запись }
                    try await сегменты.добавить(пара.0, пара.1)
                    try стенд.проверить()
                }
            } catch {
                отправитель?.отозватьВыход()
                сегменты?.отменить()
                сегменты = nil
                ошибкаВыхода = error
                self.выход = nil
            }
        }
        return try await записать(кадр: видео, звук: аудио, срез: срез, допуск: допуск, журнал: журнал)
    }

    @discardableResult
    public func записать(кадр: Порция, звук: Порция, срез: СрезПотока,
                         допуск: ДопускЭфира, журнал: ЖурналВыдачи, послеКадра: () -> Void = {}) async throws -> Принято {
        let позиция = кадр.presentationTimeStamp
        guard файл.status == .writing else { throw Ошибка.запись }
        guard позиция.isNumeric, позиция.epoch == 0, позиция == конец, позиция == звук.presentationTimeStamp,
              !позиция.hasBeenRounded, !звук.presentationTimeStamp.hasBeenRounded,
              !кадр.duration.hasBeenRounded, !звук.duration.hasBeenRounded, кадр.duration.epoch == 0,
              кадр.duration.isNumeric, кадр.duration > .zero, кадр.duration == звук.duration,
              CMTime(value: Int64(срез.звук.длина), timescale: шкала) == звук.duration,
              срез.интервалы.last?.до == Int64(срез.звук.длина) else { throw Ошибка.формат }
        let следующий = CMTimeAdd(позиция, кадр.duration)
        guard следующий.isNumeric, !следующий.hasBeenRounded, следующий > позиция
        else { throw Ошибка.формат }
        defer {
            if конец != следующий { отменить() }
        }
        let срок = CMTime(value: срез.интервалы[0].до, timescale: шкала)
        let разделить = срок > .zero && срок < кадр.duration
        let начало: Порция
        if разделить {
            начало = try кадр.withUnsafeSampleBuffer { буфер in
                guard let источник = буфер.imageBuffer else { throw Ошибка.формат }
                return try СрезПотока.кадр(источник, ширина: ширина, высота: высота,
                                           позиция: позиция, длительность: срок)
            }
        } else {
            начало = кадр
        }
        let принят = try await журнал.передать(допуск) { try принять(начало, в: видео) }
        let изображение: Порция
        if принят {
            изображение = кадр
            if разделить {
                let остаток = CMTimeSubtract(кадр.duration, срок)
                let заставка = try СрезПотока.кадр(nil, ширина: ширина, высота: высота,
                    позиция: CMTimeAdd(позиция, срок), длительность: остаток)
                try await видео.append(заставка)
            }
        } else {
            изображение = try СрезПотока.кадр(nil, ширина: ширина, высота: высота,
                                              позиция: позиция, длительность: кадр.duration)
            try await видео.append(изображение)
        }
        послеКадра()
        if принят, try await журнал.передать(допуск, приём: { try принять(звук, в: self.звук) }) {
            конец = следующий
            return Принято(кадр: изображение, звук: звук, срез: срез)
        }
        let тишина = try срез.звук.замена(формат: формат, позиция: позиция)
        guard тишина.duration == звук.duration else { throw Ошибка.формат }
        try await self.звук.append(тишина)
        конец = следующий
        return Принято(кадр: изображение, звук: тишина, срез: срез)
    }

    private func принять(_ порция: Порция, в канал: AVAssetWriterInput.SampleBufferReceiver) throws -> Bool {
        guard файл.status == .writing else { throw файл.error ?? Ошибка.запись }
        return try канал.appendImmediately(порция)
    }

    public func завершить() async throws -> CMTime {
        guard файл.status == .writing, конец > .zero else { throw Ошибка.запись }
        видео.finish()
        звук.finish()
        файл.endSession(atSourceTime: конец)
        await файл.finishWriting()
        guard файл.status == .completed else { throw файл.error ?? Ошибка.запись }
        try назначение.сохранить()
        return конец
    }

    public func отменить() {
        сегменты?.отменить()
        if файл.status == .writing { файл.cancelWriting() }
        назначение.очистить()
    }
}

@available(macOS 26, *)
extension ГрафыЗаписи {
    fileprivate func параПаузы(_ отсчёты: Int64, ширина: Int, высота: Int, частота: CMTimeScale,
                               позиция: CMTime) throws -> ЗаписьЭфира.Принято {
        guard частота > 0, отсчёты > 0, let длина = AVAudioFrameCount(exactly: отсчёты),
              let формат = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: Double(частота),
                                         channels: 1, interleaved: true) else { throw ЗаписьЭфира.Ошибка.формат }
        let пусто = ПорцияЭфира.Ссылка(время: 0, открытие: 0, экземпляр: "", номер: 0)
        let план = try срез.выполнить(начало: 0, выбор: (0, ""), сцена: "пауза", кадр: пусто, звук: пусто,
                                     отсчётов: Int(длина), подтверждено: Int64(длина), события: [])
        guard план.номерКадра == 0, план.звук.копировать == 0, план.звук.длина == Int(длина)
        else { throw ЗаписьЭфира.Ошибка.формат }
        let кадр = try СрезПотока.кадр(nil, ширина: ширина, высота: высота, позиция: позиция,
                                       длительность: CMTime(value: Int64(длина), timescale: частота))
        let звук = try план.звук.замена(формат: формат, позиция: позиция)
        return ЗаписьЭфира.Принято(кадр: кадр, звук: звук, срез: план)
    }

    func заставка(_ пауза: Range<Int64>, ширина: Int, высота: Int, частота: CMTimeScale) throws -> АрхивРепетиции {
        guard пауза.lowerBound >= 0, !пауза.isEmpty else { throw ЗаписьЭфира.Ошибка.формат }
        let пара = try параПаузы(пауза.upperBound - пауза.lowerBound, ширина: ширина, высота: высота, частота: частота, позиция: .zero)
        return try пара.часть(ширина: ширина, высота: высота, частота: частота)
    }
}

@available(macOS 26, *)
final class СегментыЭфира {
    static let интервал = CMTime(value: 1, timescale: 2)
    private let стенд: ПриёмЭфира.СтендСегментов
    private final class Получатель: NSObject, AVAssetWriterDelegate, Sendable {
        let принять: @Sendable (Data) -> Void
        init(_ принять: @escaping @Sendable (Data) -> Void) { self.принять = принять }
        func assetWriter(_ writer: AVAssetWriter, didOutputSegmentData segmentData: Data,
                         segmentType: AVAssetSegmentType) {
            принять(segmentData)
        }
    }

    private let файл: AVAssetWriter
    private let получатель: Получатель
    private let видео, звук: AVAssetWriterInput.SampleBufferReceiver

    init(ширина: Int, высота: Int, частота: Int, стенд: ПриёмЭфира.СтендСегментов) throws {
        self.стенд = стенд
        guard ширина > 0, высота > 0, частота == 48000 else { throw ЗаписьЭфира.Ошибка.формат }
        let файл = AVAssetWriter(contentType: .mpeg4Movie)
        self.файл = файл
        получатель = Получатель(стенд.отправить)
        файл.delegate = получатель
        файл.outputFileTypeProfile = .mpeg4AppleHLS
        файл.preferredOutputSegmentInterval = Self.интервал
        файл.initialSegmentStartTime = .zero
        let v = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: ширина, AVVideoHeightKey: высота,
            AVVideoCompressionPropertiesKey: [AVVideoAllowFrameReorderingKey: false,
                                             AVVideoMaxKeyFrameIntervalKey: 15]])
        let a = AVAssetWriterInput(mediaType: .audio, outputSettings: [
            AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: частота, AVNumberOfChannelsKey: 1])
        v.expectsMediaDataInRealTime = true
        a.expectsMediaDataInRealTime = true
        guard файл.canAdd(v), файл.canAdd(a) else { throw ЗаписьЭфира.Ошибка.формат }
        видео = файл.inputReceiver(for: v)
        звук = файл.inputReceiver(for: a)
        try файл.start()
        файл.startSession(atSourceTime: .zero)
    }

    func добавить(_ кадр: ЗаписьЭфира.Порция, _ блок: ЗаписьЭфира.Порция) async throws {
        try await видео.append(кадр)
        try await звук.append(блок)
    }

    func завершить() async throws {
        видео.finish()
        звук.finish()
        await файл.finishWriting()
        guard файл.status == .completed else { throw файл.error ?? ЗаписьЭфира.Ошибка.запись }
        try стенд.проверить()
    }

    func отменить() {
        if файл.status == .writing {
            стенд.остановить()
            файл.cancelWriting()
        }
    }
}
