import os
import AppKit
import ScreenCaptureKit
import AVFoundation
import Testing
@testable import FUMRehearsal

@available(macOS 26, *)
private func растр(_ цвет: UInt8, _ время: CMTime, ширина: Int = 64, высота: Int = 64, срок: CMTime = CMTime(value: 1, timescale: 30), узор: Data = Data()) throws -> CMReadySampleBuffer<CMSampleBuffer.DynamicContent> {
    var p: CVPixelBuffer?
    try #require(CVPixelBufferCreate(nil, ширина, высота, kCVPixelFormatType_32BGRA, nil, &p) == 0)
    let b = try #require(p)
    try #require(CVPixelBufferLockBaseAddress(b, []) == 0)
    let пиксель = 0xff000000 | UInt32(цвет) * 0x010101
    let основа = try #require(CVPixelBufferGetBaseAddress(b))
    for y in 0..<высота {
        let ряд = основа.advanced(by: y * CVPixelBufferGetBytesPerRow(b))
        ряд.assumingMemoryBound(to: UInt32.self).update(repeating: пиксель, count: ширина)
    }
    if !узор.isEmpty {
        let шаг = CVPixelBufferGetBytesPerRow(b)
        let ряд = ширина * 4
        try #require(узор.count <= (высота - 1) * ряд)
        узор.withUnsafeBytes { p in
            for i in stride(from: 0, to: p.count, by: ряд) {
                основа.advanced(by: (i / ряд + 1) * шаг).copyMemory(from: p.baseAddress!.advanced(by: i), byteCount: min(ряд, p.count - i))
            }
        }
    }
    CVPixelBufferUnlockBaseAddress(b, [])
    var f: CMVideoFormatDescription?
    try #require(CMVideoFormatDescriptionCreateForImageBuffer(allocator: nil, imageBuffer: b, formatDescriptionOut: &f) == 0)
    let формат = try #require(f)
    let s = try CMSampleBuffer(imageBuffer: b, formatDescription: формат,
        sampleTiming: .init(duration: срок, presentationTimeStamp: время, decodeTimeStamp: .invalid))
    return .init(unsafeBuffer: s)
}

@available(macOS 26, *)
private func блок(_ уровень: Int16, _ время: CMTime, дробный: Bool = false, размер: AVAudioFrameCount = 1600) throws -> CMReadySampleBuffer<CMSampleBuffer.DynamicContent> {
    let f = try #require(AVAudioFormat(commonFormat: дробный ? .pcmFormatFloat32 : .pcmFormatInt16, sampleRate: 48000, channels: 1, interleaved: true))
    let b = try #require(AVAudioPCMBuffer(pcmFormat: f, frameCapacity: размер))
    b.frameLength = размер
    if дробный {
        try #require(b.floatChannelData)[0].update(repeating: Float(уровень) / 32768, count: Int(размер))
    } else {
        try #require(b.int16ChannelData)[0].update(repeating: уровень, count: Int(размер))
    }
    var s: CMSampleBuffer?
    try #require(CMAudioSampleBufferCreateWithPacketDescriptions(allocator: nil, dataBuffer: nil,
        dataReady: false, makeDataReadyCallback: nil, refcon: nil, formatDescription: f.formatDescription,
        sampleCount: Int(размер), presentationTimeStamp: время, packetDescriptions: nil, sampleBufferOut: &s) == 0)
    let готов = try #require(s)
    try готов.setDataBuffer(fromAudioBufferList: b.audioBufferList)
    try готов.makeDataReady()
    return .init(unsafeBuffer: готов)
}

private func отметитьКадр(_ s: CMSampleBuffer, _ статус: SCFrameStatus = .complete) {
    let список = CMSampleBufferGetSampleAttachmentsArray(s, createIfNecessary: true)! as NSArray
    let поля = список[0] as! NSMutableDictionary
    поля[SCStreamFrameInfo.status.rawValue] = статус.rawValue
}

@available(macOS 26, *)
private func получить(_ приём: ПриёмЭфира, _ s: CMSampleBuffer, _ тип: SCStreamOutputType,
                      перегрузка: Bool) throws -> ПорцияЭфира.Ссылка {
    if перегрузка {
        let занято = try приём.буферы.сохранить(#require(приём.порция(s, тип)))
        defer { приём.буферы.освободить(занято) }
        guard case .переполнение(_, let ссылка, let число) = приём.событие(s, тип),
              число == s.numSamples, ссылка.номер == 0 else { throw БуферыЭфира.Ошибка.нетБуфера }
        return ссылка
    }
    if приём.буферы.закрыто {
        #expect(throws: БуферыЭфира.Ошибка.закрыто) {
            _ = try приём.буферы.сохранить(#require(приём.порция(s, тип)))
        }
        guard case .послеОстановки(_, let ссылка, let число) = приём.событие(s, тип),
              число == s.numSamples, ссылка.номер == 0 else { throw БуферыЭфира.Ошибка.нетБуфера }
        return ссылка
    }
    guard case .данные(_, let ссылка, _) = приём.событие(s, тип) else { throw БуферыЭфира.Ошибка.нетБуфера }
    return ссылка
}

@available(macOS 26, *)
enum СценарийЗвука: CaseIterable, Sendable { case полный, пауза, дробнаяПауза, запоздалый, подмена, нетКадра, нетЗвука, отзыв, разрыв, между, остановка, остановкаПослеКадра, послеСреза, междуКопиями }

@available(macOS 26, *)
private let дорожкаРепетиции = Result {
    let путь = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    let граф = try JSONSerialization.jsonObject(with: Data(contentsOf: путь.appendingPathComponent("дорожка.fuma"))) as! [String: Any]
    let пример = (граф["cases"] as! [[String: Any]])[0]
    let исходные = try JSONSerialization.data(withJSONObject: пример["вход"]!)
    return (исходные, try выполнитьГраф("дорожка.fuma", входные: исходные))
}


@available(macOS 26, *)
@Test(.serialized, arguments: СценарийЗвука.allCases) func записьЭфира(вариант: СценарийЗвука) async throws {
    let адрес = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mov")
    try await прогон(вариант, адрес, nil)
}

@available(macOS 26, *)
private func прогон(_ вариант: СценарийЗвука, _ адрес: URL, _ стоп: AsyncStream<Void>?) async throws {
    let сценарий: СценарийЗвука = вариант == .дробнаяПауза ? .пауза : вариант
    let (исходные, данные) = try дорожкаРепетиции.get()
    let входы = (try JSONSerialization.jsonObject(with: исходные) as! [Any])[1] as! [[Any]]
    let шаги = (try JSONSerialization.jsonObject(with: данные) as! [Any])[1] as! [[Any]]
    let архив = адрес.appendingPathExtension("plist")
    defer { try? FileManager.default.removeItem(at: архив) }
    var пакеты = Data()
    let каталогЧастей = адрес.appendingPathExtension("parts")
    var части = try ЧастиРепетиции(каталог: каталогЧастей)
    defer { try? FileManager.default.removeItem(at: каталогЧастей) }
    defer { try? FileManager.default.removeItem(at: адрес) }
    let запись = try ЗаписьЭфира(адрес: адрес, ширина: 64, высота: 64, частота: 48000, каналы: 1)
    #expect(!FileManager.default.fileExists(atPath: адрес.path))
    await #expect(throws: ЗаписьЭфира.Ошибка.запись) { try await запись.завершить() }
    let закрыто = [СценарийЗвука.подмена, .нетКадра, .отзыв, .разрыв, .остановка, .послеСреза, .междуКопиями].contains(сценарий)
    let допуск = try выпускДопуска.get()
    let открытия: [СнимокУправления.Открытие] = [
        (1600,"A"), (0,""), (0,""), (8000,"B"), (8000,"B"), (0,""), (0,""), (14400,"B2")
    ]
    try #require(шаги.count == открытия.count)
    try #require(входы.count == шаги.count)
    func открытие(_ ссылка: [Any]) throws -> СнимокУправления.Открытие {
        let метки: [Int: Int64] = [1: 1600, 4: 8000, 8: 14400]
        return (try #require(метки[ссылка[1] as! Int]), ссылка[2] as! String)
    }
    var потоки: [Int64: [Data: ПриёмЭфира]] = [:]
    defer {
        for группа in потоки.values {
            for поток in группа.values { поток.буферы.закрыть() }
        }
    }
    func источник(_ ключ: СнимокУправления.Открытие) throws -> ПриёмЭфира {
        let имя = Data(ключ.1.utf8)
        if let ранее = потоки[ключ.0]?[имя] { return ранее }
        let данные = try JSONSerialization.data(withJSONObject: [true,31,42,ключ.1,"fixture",64,64,30] as [Any])
        let окно = try JSONDecoder().decode(ИсточникЭфира.self, from: данные)
        let поток = try ПриёмЭфира(источник: окно, открытие: ключ.0, шкала: 48000, глубина: 1) { _ in }
        потоки[ключ.0, default: [:]][имя] = поток
        return поток
    }
    var прошлыйЭкран: ПриёмЭфира?
    var шкалаАрхива = ШкалаАрхива()
    for (i, шаг) in шаги.enumerated() {
        let t = CMTime(value: Int64(i), timescale: 30)
        let сценарий: СценарийЗвука = i == 0 ? сценарий : .полный
        let начало = Int64(3200 + 1600 * i)
        let время = CMTime(value: начало, timescale: 48000)
        let выбор = открытия[i]
        let изображениеВхода = входы[i][3] as! [Any]
        let звукВхода = входы[i][4] as! [Any]
        let исходноеОкно = try открытие(изображениеВхода)
        let приём = try источник(сценарий == .запоздалый ? (1599,"A") : открытие(звукВхода))
        let экран = try источник(сценарий == .подмена ? (1600,"B") : исходноеОкно)
        if [2, 4, 5].contains(i) { #expect(прошлыйЭкран === экран) }
        if i == 3 {
            #expect(приём === прошлыйЭкран)
            #expect(приём !== экран)
        }
        if i == 6 || i == 7 { #expect(прошлыйЭкран !== экран) }
        прошлыйЭкран = экран
        let видео = try растр(изображениеВхода[3] as! UInt8, время)
        let ключКадра = try видео.withUnsafeSampleBuffer { s -> ПорцияЭфира.Ссылка in
            отметитьКадр(s)
            return try получить(экран, s, .screen, перегрузка: сценарий == .нетКадра)
        }
        defer { экран.буферы.освободить(ключКадра) }
        let вход = try блок(звукВхода[3] as! Int16, время, дробный: вариант == .дробнаяПауза)
        let часть = try вход.withUnsafeSampleBuffer { s in
            let p = try #require(приём.порция(s, .microphone))
            let память = приём.буферы
            let ключ = try получить(приём, s, .microphone, перегрузка: сценарий == .нетЗвука)
            let события: [(Int64, String)] = сценарий == .пауза ? [(4100, "диалог"), (3933, "пауза")] : []
            let решение = try выпускСреза.get().выполнить(
                начало: начало, выбор: выбор, сцена: шаг[0] as! String, кадр: (экран.буферы, ключКадра), звук: (память, ключ),
                отсчётов: s.numSamples, подтверждено: начало + 1600, события: события)
            if i > 0 {
                #expect((решение.номерКадра != 0) == ((шаг[1] as! UInt8) != 0))
            }
            let срез = решение.звук
            let интервал = CMTime(value: 1, timescale: 30)
            if сценарий == .послеСреза { экран.остановка(CocoaError(.userCancelled)) }
            let изображение = try экран.буферы.кадр(решение, ширина: 64, высота: 64, позиция: t, длительность: интервал)
            if решение.номерКадра != 0 && !экран.буферы.закрыто {
                #expect(throws: БуферыЭфира.Ошибка.нетБуфера) {
                    _ = try экран.буферы.кадр(решение, ширина: 64, высота: 64, позиция: t, длительность: интервал)
                }
            }
            #expect(throws: ЗаписьЭфира.Ошибка.формат) {
                _ = try срез.подготовить(p, адрес: ключ.номер + 1, позиция: t)
            }
            let формат = try #require(AVAudioFormat(commonFormat: .pcmFormatInt16,
                sampleRate: 48000, channels: 1, interleaved: true))
            if i == 0 && (сценарий == .полный || сценарий == .пауза) {
                let граф = try СтыкМикрофона(выпуск: кодМикрофона.get())
                let итог = try память.звукКадра(граф: граф, формат: формат, начало: начало,
                    длина: 1600, ноль: .zero, пауза: CMTime(value: сценарий == .пауза ? 3933 : 4800,
                    timescale: 48000), позиция: t)
                #expect(try память.актуальная(ключ, канал: .микрофон).номер == 0)
                return (изображение, итог, решение)
            }
            if срез.ссылка.номер == 0 {
                #expect(throws: ЗаписьЭфира.Ошибка.формат) {
                    _ = try срез.тишина(для: ключ, отсчётов: 1599, формат: формат, позиция: t)
                }
                return (изображение, try срез.тишина(для: ключ, отсчётов: 1600, формат: формат, позиция: t), решение)
            }
            if сценарий == .междуКопиями { приём.остановка(CocoaError(.userCancelled)) }
            let результат = try память.звук(срез, позиция: t, формат: формат)
            if память.закрыто {
                try проверитьТишину(результат, позиция: t)
                return (изображение, результат, решение)
            }
            #expect(throws: БуферыЭфира.Ошибка.нетБуфера) { _ = try память.звук(срез, позиция: t, формат: формат) }
            let замена = try память.сохранить(p)
            #expect(замена.номер != ключ.номер)
            #expect(throws: БуферыЭфира.Ошибка.нетБуфера) { _ = try память.звук(срез, позиция: t, формат: формат) }
            память.освободить(замена)
            return (изображение, результат, решение)
        }
        let снимок = СнимокУправления(выбор: сценарий == .подмена ? выбор : исходноеОкно,
                                     сейчас: выбор, начало: начало, конец: начало + 1600,
                                     подтверждено: начало + 1600, учтено: 3, издано: сценарий == .разрыв ? 4 : 3,
                                     изменения: [])
        if сценарий == .подмена {
            #expect(throws: ИсточникЭфира.Ошибка.подмена) { _ = try экран.журнал(снимок) }
        }
        if сценарий == .запоздалый {
            #expect(throws: ИсточникЭфира.Ошибка.подмена) { _ = try приём.журнал(снимок) }
        }
        let журнал = try (сценарий == .подмена ? приём : экран).журнал(снимок)
        if сценарий == .остановка { экран.остановка(CocoaError(.userCancelled)) }
        if сценарий == .отзыв { журнал.команды.опубликовать(номер: 4, время: 3500, сейчас: выбор) }
        let принято = try await запись.записать(кадр: часть.0, звук: часть.1,
                                  срез: часть.2, допуск: допуск, журнал: журнал) {
            if сценарий == .остановкаПослеКадра { экран.остановка(CocoaError(.userCancelled)) }
            if сценарий == .между { журнал.команды.опубликовать(номер: 4, время: 3500, сейчас: выбор) }
        }
        let смещение = пакеты.count
        #expect(throws: ЗаписьЭфира.Ошибка.self) {
            _ = try принято.копияДляАрхива(ширина: 64, высота: 64, частота: 44100)
        }
        #expect(throws: ЗаписьЭфира.Ошибка.self) {
            _ = try принято.копияДляАрхива(ширина: 63, высота: 64, частота: 48000)
        }
        if i == 7 {
            await #expect(throws: ЗаписьЭфира.Ошибка.формат) {
                try await запись.записать(кадр: часть.0, звук: часть.1, срез: часть.2,
                                           допуск: допуск, журнал: журнал)
            }
        }
        let принятыйПакет = try принято.копияДляАрхива(ширина: 64, высота: 64, частота: 48000)
        try #require(принятыйПакет.метка == t && принятыйПакет.отсчётов == 1600)
        пакеты.append(принятыйПакет.данные)
        try шкалаАрхива.добавить(часть.2, метка: принятыйПакет.метка, частота: 48000, отсчётов: принятыйПакет.отсчётов)
        do {
            var локальная = ШкалаАрхива()
            try локальная.добавить(часть.2, метка: .zero, частота: 48000, отсчётов: 1600)
            let кусок = try локальная.архив(ширина: 64, высота: 64, частота: 48000,
                                            конец: 1600, пакеты: Data(пакеты[смещение...]))
            try части.записать(кусок, от: Int64(i * 1600), до: Int64((i + 1) * 1600))
        }
    }
    do {
        let файл = try шкалаАрхива.архив(ширина: 64, высота: 64, частота: 48000,
                                      конец: Int64(шаги.count * 1600), пакеты: пакеты)
        try файл.записать(в: архив)
        #expect(throws: (any Error).self) { try файл.записать(в: архив) }
    }
    шкалаАрхива = ШкалаАрхива()
    пакеты.removeAll()
    if let стоп {
        for await _ in стоп {}
    }
    let конецЗаписи = try await запись.завершить()
    #expect(конецЗаписи == CMTime(value: 12800, timescale: 48000))
    await #expect(throws: ЗаписьЭфира.Ошибка.запись) { try await запись.завершить() }
    let файл = AVURLAsset(url: адрес)
    let (v, a, длительностьВидео, длительностьЗвука) = try await дорожкиЗаписи(файл, конецЗаписи)
    #expect(конецЗаписи == CMTime(value: 8, timescale: 30))
    if сценарий == .пауза {
        let сроки: [Int64] = [733,867,1600,1600,1600,1600,1600,1600,1600]
        try await проверитьДлительности(файл, v[0], сроки)
    }
    let чтение = try AVAssetReader(asset: файл)
    let кадры = чтение.outputProvider(for: AVAssetReaderTrackOutput(track: v[0],
        outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]))
    let звук = чтение.outputProvider(for: AVAssetReaderTrackOutput(track: a[0], outputSettings: nil))
    try чтение.start()
    var яркость = [Int](), pcm = [Int16]()
    var временаВидео = Array(stride(from: 0, to: 12800, by: 1600))
    if сценарий == .пауза { временаВидео.insert(733, at: 1) }
    var метки = [[Int64]]()
    func измерить(_ время: CMTime, _ эталон: Int) throws {
        let точка = время.convertScale(48000, method: .default)
        try #require(точка.isNumeric && точка.epoch == 0 && точка == время)
        метки.append([Int64(эталон), точка.value])
    }
    while let кадр = try await кадры.next() {
        try кадр.withUnsafeSampleBuffer { s in
            try #require(временаВидео.indices.contains(яркость.count))
            #expect(s.presentationTimeStamp == CMTime(value: Int64(временаВидео[яркость.count]), timescale: 48000))
            try измерить(s.presentationTimeStamp, временаВидео[яркость.count])
            let p = try #require(s.imageBuffer)
            let (значение, разброс) = try измеритьЦвет(p)
            if [733,1600,3200,8000,9600].contains(временаВидео[яркость.count]) || (яркость.isEmpty && закрыто) {
                #expect(значение == 0 && разброс == 0)
            }
            #expect(разброс <= 1)
            яркость.append(значение)
        }
    }
    try измерить(длительностьВидео.end, 12800)
    try измерить(длительностьЗвука.end, 12800)
    while let пакет = try await звук.next() {
        try пакет.withUnsafeSampleBuffer { s in
            if s.numSamples == 0 {
                #expect(s.dataBuffer == nil && s.duration == .zero)
                return
            }
            #expect(s.presentationTimeStamp == CMTime(value: Int64(pcm.count), timescale: 48000))
            try измерить(s.presentationTimeStamp, pcm.count)
            let b = try #require(s.dataBuffer)
            var часть = [Int16](repeating: 0, count: s.numSamples)
            try часть.withUnsafeMutableBytes { try b.copyDataBytes(to: $0) }
            pcm += часть
        }
    }
    #expect(чтение.status == .completed)
    #expect(яркость.count == временаВидео.count)
    let цвета = [закрыто ? 0 : 211,0,0,51,52,0,0,55]
    var цветаMOV = цвета
    if сценарий == .пауза { цветаMOV.insert(0, at: 1) }
    for (x,y) in zip(яркость,цветаMOV) { #expect(abs(x-y) <= 3) }
    let эталон: [Int16] = [77,0,0,0,81,0,0,84]
    #expect(pcm.count == 12800)
    var ожидание = эталон.flatMap { Array(repeating: $0, count: 1600) }
    if сценарий == .пауза { ожидание.replaceSubrange(733..<1600, with: repeatElement(Int16(0), count: 867)) }
    if закрыто || сценарий == .остановкаПослеКадра || сценарий == .между || сценарий == .запоздалый || сценарий == .подмена || сценарий == .нетКадра || сценарий == .нетЗвука { ожидание.replaceSubrange(0..<1600, with: repeatElement(Int16(0), count: 1600)) }
    #expect(pcm.elementsEqual(ожидание))
    let копия = try АрхивРепетиции.прочитать(из: архив)
    var повтор = Data()
    try #require(копия.ширина == 64 && копия.высота == 64 && копия.частота == 48000)
    try #require(копия.формат == "BGRA-PCM16LE-mono-2")
    var номер = 0
    let граф = try выпускШкалы.get()
    let размер = try выпускРазмера.get()
    var дляХолста = [АрхивРепетиции.Пакет]()
    let границы = try копия.воспроизвести(граф, размер) { пакет in
        if сценарий == .полный { дляХолста.append(пакет) }
        #expect(пакет.метка == CMTime(value: Int64(номер), timescale: 30))
        #expect(пакет.длительность == CMTime(value: 1, timescale: 30))
        #expect(пакет.кадр.count == 16384 && пакет.звук.count == 3200)
        повтор.append(пакет.кадр)
        повтор.append(пакет.звук)
        номер += 1
    }
    if сценарий == .полный {
        try await проверитьХолст(копия, дляХолста, цвета)
    }
    if сценарий == .полный || сценарий == .пауза {
        try await проверитьЧасы(копия, ожидание, цвета)
    }
    #expect(номер == 8)
    if сценарий == .полный {
        for байты in [копия.пакеты.dropLast(), копия.пакеты + Data([1])] {
            let сбой = АрхивРепетиции(ширина: 64, высота: 64, частота: 48000, формат: копия.формат,
                                       отсчёты: копия.отсчёты, шкала: копия.шкала, пакеты: байты)
            #expect(throws: CocoaError.self) {
                _ = try сбой.воспроизвести(граф, размер) { _ in Issue.record("Выдан повреждённый пакет") }
            }
        }
        let путь = архив.appendingPathExtension("bad")
        defer { try? FileManager.default.removeItem(at: путь) }
        var файл = try Data(contentsOf: архив)
        let место = try #require(файл.range(of: копия.пакеты))
        файл[место.lowerBound] ^= 1
        try файл.write(to: путь, options: .withoutOverwriting)
        #expect(throws: CocoaError(.fileReadCorruptFile)) { _ = try АрхивРепетиции.прочитать(из: путь) }
    }
    #expect(границы.map(\.время) == [0,сценарий == .пауза ? 733 : 1600,4800,8000,11200])
    #expect(границы.map(\.сцена) == ["диалог","пауза","холст","пауза","холст"])
    let эталонЗвука = ожидание.withUnsafeBytes { Data($0) }
    var контроль = Data()
    for (i, цвет) in цвета.enumerated() {
        let c = UInt8(цвет)
        for _ in 0..<4096 { контроль.append(contentsOf: [c,c,c,255]) }
        контроль.append(эталонЗвука[(3200*i)..<(3200*(i+1))])
    }
    #expect(повтор.elementsEqual(контроль))
    do {
        try части.завершить(конец: 12800, выпуск: кодСтыков.get())
        if сценарий == .полный || сценарий == .пауза {
            if сценарий == .полный { try await проверитьМеню(архив, каталогЧастей) }
            try await проверитьОтмену(каталогЧастей)
            try await проверитьЧасы(копия, ожидание, цвета, каталог: каталогЧастей)
        }
        var собранные = Data()
        var времена = [Int64]()
        var получено = 0
        func прочитатьЧасти() throws {
            try ЧастиРепетиции.воспроизвести(из: каталогЧастей, стыки: кодСтыков.get(),
                шкала: кодШкалы.get(), размер: кодРазмера.get(), переходы: { общие in
                    #expect(времена.isEmpty)
                    #expect(общие.map(\.время) == границы.map(\.время))
                    #expect(общие.map(\.сцена) == границы.map(\.сцена))
                    получено += 1
                }) { пакет in
                времена.append(пакет.метка.value)
                собранные.append(пакет.кадр)
                собранные.append(пакет.звук)
            }
        }
        try прочитатьЧасти()
        #expect(получено == 1)
        #expect(собранные.elementsEqual(контроль))
        #expect(времена == [0,1600,3200,4800,6400,8000,9600,11200])
        времена.removeAll()
        if сценарий == .полный {
            let конец = каталогЧастей.appendingPathComponent("7.plist")
            let другой = каталогЧастей.appendingPathComponent("6.plist")
            try FileManager.default.removeItem(at: конец)
            #expect(throws: (any Error).self) { try прочитатьЧасти() }
            #expect(времена.isEmpty)
            try FileManager.default.copyItem(at: другой, to: конец)
            #expect(throws: CocoaError(.fileReadCorruptFile)) { try прочитатьЧасти() }
            #expect(времена.isEmpty)
            #expect(получено == 1)
        }
    }
    let отчёт: [Int64] = try выпускМеток.get().исполнить(JSONEncoder().encode(метки))
    #expect(отчёт == [0, 0])
    print("MOV timeline", вариант, метки.count, отчёт)
    print("MOV", try адрес.resourceValues(forKeys: [.fileSizeKey]).fileSize!, яркость, pcm.count)
}

@available(macOS 26, *)
@Test func ссылкиЭфира() throws {
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let первый = try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000) { _ in }
    let второй = try ПриёмЭфира(источник: источник, открытие: 3200, шкала: 48000) { _ in }
    let t = CMTime(value: 2, timescale: 30)
    let видео = try растр(55, t)
    let округлено = CMTime(value: 3_200_001, timescale: 48_000_000).convertScale(48000, method: .default)
    try #require(округлено.hasBeenRounded && округлено == t)
    try блок(84, округлено).withUnsafeSampleBuffer { s in
        try #require(s.presentationTimeStamp.hasBeenRounded)
        guard case .пропуск(.microphone, _) = второй.событие(s, .microphone) else {
            Issue.record("Округлённое время получило точную ссылку")
            return
        }
    }
    let звук = try блок(84, t)
    let кадр = try видео.withUnsafeSampleBuffer { s -> ПорцияЭфира.Ссылка in
        #expect(второй.порция(s, .screen) == nil)
        let список = CMSampleBufferGetSampleAttachmentsArray(s, createIfNecessary: true)! as NSArray
        let поля = список[0] as! NSMutableDictionary
        поля[SCStreamFrameInfo.status.rawValue] = SCFrameStatus.blank.rawValue
        #expect(второй.порция(s, .screen) == nil)
        поля[SCStreamFrameInfo.status.rawValue] = SCFrameStatus.complete.rawValue
        let p = try #require(второй.порция(s, .screen))
        #expect(p.буфер === s)
        #expect(второй.порция(s, .microphone) == nil)
        return try p.ссылка(11)
    }
    try звук.withUnsafeSampleBuffer { s in
        #expect(первый.порция(s, .audio) == nil)
        #expect(второй.порция(s, .screen) == nil)
        let грубый = try ПриёмЭфира(источник: источник, открытие: 1, шкала: 10) { _ in }
        let неточный = try #require(грубый.порция(s, .microphone))
        #expect(throws: ИсточникЭфира.Ошибка.отказ) { try неточный.ссылка(12) }
        let старый = try #require(первый.порция(s, .microphone))
        let новый = try #require(второй.порция(s, .microphone))
        #expect(throws: ИсточникЭфира.Ошибка.отказ) { try новый.ссылка(0) }
        func решение(_ звук: ПорцияЭфира) throws -> [Any] {
            let ссылки = try JSONEncoder().encode([кадр, звук.ссылка(12)])
            let пара = try JSONSerialization.jsonObject(with: ссылки) as! [Any]
            let вход = [[3200,3200,"диалог","A"] as [Any]] + пара
            let выход = try выполнитьГраф("отсчёт-записи.fuma", входные: JSONSerialization.data(withJSONObject: вход))
            return try JSONSerialization.jsonObject(with: выход) as! [Any]
        }
        let позднее = try решение(старый)
        let текущее = try решение(новый)
        #expect(позднее[1] as? Int == 11)
        #expect(позднее[2] as? Int == 0)
        #expect(текущее[1] as? Int == 11)
        #expect(текущее[2] as? Int == 12)
    }
}

@available(macOS 26, *)
@MainActor @Test func очередьЭфира() throws {
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",1920,1080,30]"#.utf8))
    let глубина = источник.настройки().queueDepth
    try #require(глубина > 0)
    let приём = try ПриёмЭфира(источник: источник, открытие: 1, шкала: 48000) { _ in }
    let память = приём.буферы
    let шаг = CMTime(value: 1, timescale: 30)
    let звук = try блок(84, шаг)
    let видео = try растр(55, шаг, ширина: 1920, высота: 1080)
    try видео.withUnsafeSampleBuffer { s in
        отметитьКадр(s)
        let кадр = try #require(приём.порция(s, .screen))
        var очередь = try (0..<глубина).map { _ in try память.сохранить(кадр) }
        guard case .переполнение(.кадр, let время, let число) = приём.событие(s, .screen)
        else { Issue.record("Потеря кадра не отмечена"); return }
        #expect(время.время == 1600 && время.номер == 0 && число == 1)
        try звук.withUnsafeSampleBuffer { a in
            let p = try #require(приём.порция(a, .microphone))
            let ссылки = try (0..<глубина).map { _ in try память.сохранить(p) }
            guard case .переполнение(.микрофон, let время, let число) = приём.событие(a, .microphone)
            else { Issue.record("Потеря звука не отмечена"); return }
            #expect(время.время == 1600 && время.номер == 0 && число == 1600)
            ссылки.forEach(память.освободить)
        }
        let старый = очередь.removeFirst()
        let подмены: [ПорцияЭфира.Ссылка] = [
            .init(время: 1601, открытие: 1, экземпляр: "A", номер: старый.номер),
            .init(время: 1600, открытие: 2, экземпляр: "A", номер: старый.номер),
            .init(время: 1600, открытие: 1, экземпляр: "B", номер: старый.номер)
        ]
        for подмена in подмены {
            #expect(throws: БуферыЭфира.Ошибка.нетБуфера) {
                _ = try память.актуальная(подмена, канал: .кадр)
            }
        }
        подмены.forEach(память.освободить)
        let действующая = try память.актуальная(старый, канал: .кадр)
        #expect(действующая.номер == старый.номер)
        память.освободить(старый)
        память.освободить(старый)
        очередь.append(try память.сохранить(кадр))
        #expect(throws: БуферыЭфира.Ошибка.переполнение) { _ = try память.сохранить(кадр) }
        очередь.forEach(память.освободить)
        var замеры = [Duration]()
        for i in 0..<60 {
            let ключ = try память.сохранить(кадр)
            let ответ = Data("[\(ключ.номер),[[1600,1,\"A\",1],1600,0],[[0,1600,\"холст\"],[1600,1600,\"пауза\"]]]".utf8)
            let решение = try JSONDecoder().decode(СрезПотока.self, from: ответ)
            let t = CMTime(value: Int64(i), timescale: 30)
            let начало = ContinuousClock.now
            let копия = try память.кадр(решение, ширина: 1920, высота: 1080, позиция: t, длительность: шаг)
            замеры.append(начало.duration(to: .now))
            try копия.withUnsafeSampleBuffer { b in
                #expect(b.presentationTimeStamp == t)
                let пиксели = try #require(b.imageBuffer)
                try #require(CVPixelBufferLockBaseAddress(пиксели, .readOnly) == 0)
                defer { CVPixelBufferUnlockBaseAddress(пиксели, .readOnly) }
                let конец = 1079 * CVPixelBufferGetBytesPerRow(пиксели) + 1919 * 4
                #expect(CVPixelBufferGetBaseAddress(пиксели)!.load(fromByteOffset: конец, as: UInt32.self) == 0xff373737)
            }
        }
        замеры.sort()
        print("MOV 1080p depth", глубина, "median", замеры[29], "p95", замеры[56], "max", замеры[59])
    }
}

enum ПорядокДоставки: CaseIterable, Sendable { case кадрПервым, звукПервым, одновременно }

@available(macOS 26, *)
@Test(arguments: ПорядокДоставки.allCases, [false, true])
func доставкаЭфира(порядок: ПорядокДоставки, остановка: Bool) async throws {
    let (события, выход) = AsyncStream<ПриёмЭфира.Событие>.makeStream()
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let приём = try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000, глубина: 1) {
        выход.yield($0)
    }
    let время = CMTime(value: 3200, timescale: 48000)
    @Sendable func отправить(_ видео: Bool) throws {
        if видео {
            try растр(211, время).withUnsafeSampleBuffer { s in
                отметитьКадр(s)
                приём.доставить(s, .screen)
            }
        } else {
            try блок(77, время).withUnsafeSampleBuffer { приём.доставить($0, .microphone) }
        }
    }
    if порядок == .одновременно {
        async let кадр: Void = отправить(true)
        async let звук: Void = отправить(false)
        _ = try await (кадр, звук)
        if остановка { приём.остановка(CocoaError(.userCancelled)) }
    } else {
        try await Task { try отправить(порядок == .кадрПервым) }.value
        if остановка { приём.остановка(CocoaError(.userCancelled)) }
        try await Task { try отправить(порядок == .звукПервым) }.value
    }
    выход.finish()
    var видео, звук: ПорцияЭфира.Ссылка?
    var история = try ДоставкаКадра(выпуск: кодДоставки.get(), начало: 3200)
    let готовность = try ГотовностьКадра(выпуск: кодГотовности.get())
    let снимокКаналов = СнимокУправления(выбор: (1600,"A"), сейчас: (1600,"A"), начало: 3200, конец: 4800,
        подтверждено: 4800, учтено: 1, издано: 1, изменения: [])
    var остановки = 0
    for await событие in события {
        if !остановка {
            try приём.буферы.подтвердить(событие, в: &история, шкала: 48000)
            let итог = try история.решить(готовность, снимокКаналов, приём.буферы)
            #expect(итог == (видео == nil && звук == nil ? .ожидание : .сборка))
        }
        switch событие {
        case .данные(let канал, let ключ, let число), .послеОстановки(let канал, let ключ, let число):
            #expect(ключ.время == 3200)
            if канал == .кадр {
                #expect(число == 1 && видео == nil)
                видео = ключ
            } else {
                #expect(число == 1600 && звук == nil)
                звук = ключ
            }
        case .остановка: остановки += 1
        default: Issue.record("Неожиданное событие")
        }
    }
    #expect(остановки == (остановка ? 1 : 0))
    let v = try #require(видео), a = try #require(звук)
    if остановка {
        #expect(throws: БуферыЭфира.Ошибка.закрыто) {
            try приём.буферы.подтвердить(.данные(.кадр, v, 1), в: &история, шкала: 48000)
        }
    } else {
        var пустая = try ДоставкаКадра(выпуск: кодДоставки.get(), начало: 3200)
        #expect(throws: БуферыЭфира.Ошибка.нетБуфера) {
            try приём.буферы.подтвердить(.данные(.кадр, v, 1), в: &пустая, шкала: 96000)
        }
        #expect(throws: БуферыЭфира.Ошибка.нетБуфера) {
            try приём.буферы.подтвердить(.пропуск(.screen, время), в: &пустая, шкала: 48000)
        }
        #expect(throws: БуферыЭфира.Ошибка.нетБуфера) {
            try приём.буферы.подтвердить(.данные(.микрофон, a, 1), в: &пустая, шкала: 48000)
        }
    }
    let срез = try выпускСреза.get().выполнить(начало: 3200, выбор: (1600,"A"), сцена: "диалог",
        кадр: (приём.буферы, v), звук: (приём.буферы, a), отсчётов: 1600, подтверждено: 4800, события: [])
    #expect(срез.номерКадра == (остановка ? 0 : v.номер))
    #expect(срез.звук.номер == (остановка ? 0 : a.номер))
    #expect(срез.звук.ссылка.время == a.время)
    if !остановка {
        #expect(throws: БуферыЭфира.Ошибка.нетБуфера) {
            _ = try приём.буферы.актуальная(a, канал: .кадр)
        }
    }
    if остановка {
        let формат = try #require(AVAudioFormat(commonFormat: .pcmFormatInt16,
            sampleRate: 48000, channels: 1, interleaved: true))
        let тишина = try срез.звук.тишина(для: срез.звук.ссылка, отсчётов: 1600, формат: формат, позиция: .zero)
        try проверитьТишину(тишина, позиция: .zero)
        let кадр = try приём.буферы.кадр(срез, ширина: 64, высота: 64, позиция: .zero,
                                        длительность: CMTime(value: 1, timescale: 30))
        try кадр.withUnsafeSampleBuffer { s in
            let p = try #require(s.imageBuffer)
            try #require(CVPixelBufferLockBaseAddress(p, .readOnly) == 0)
            defer { CVPixelBufferUnlockBaseAddress(p, .readOnly) }
            let база = try #require(CVPixelBufferGetBaseAddress(p))
            #expect(база.load(as: UInt8.self) == 0)
        }
    }
    приём.буферы.закрыть()
}

@available(macOS 26, *)
private func проверитьТишину(_ блок: ЗаписьЭфира.Порция, позиция: CMTime) throws {
    try блок.withUnsafeSampleBuffer { s in
        #expect(s.presentationTimeStamp == позиция)
        #expect(s.numSamples == 1600)
        let данные = try #require(s.dataBuffer)
        var pcm = [Int16](repeating: 1, count: 1600)
        try pcm.withUnsafeMutableBytes { try данные.copyDataBytes(to: $0) }
        #expect(pcm.allSatisfy { $0 == 0 })
    }
}

@MainActor
private func проверитьХолст(_ архив: АрхивРепетиции, _ кадры: [АрхивРепетиции.Пакет], _ цвета: [Int]) throws {
    _ = NSApplication.shared
    let окно = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 64, height: 64),
                        styleMask: [.borderless], backing: .buffered, defer: false)
    окно.colorSpace = .sRGB
    let холст = NSImageView(frame: окно.contentLayoutRect)
    окно.contentView = холст
    try #require(кадры.count == цвета.count)
    func проверить(_ пакет: АрхивРепетиции.Пакет, _ цвет: [Int]) throws {
        try архив.показать(пакет, на: холст)
        let снимок = try #require(холст.bitmapImageRepForCachingDisplay(in: холст.bounds))
        холст.cacheDisplay(in: холст.bounds, to: снимок)
        let изображение = try #require(снимок.cgImage)
        let пространство = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let контекст = try #require(CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8,
            bytesPerRow: 4, space: пространство, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        контекст.draw(изображение, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        let данные = try #require(контекст.data).assumingMemoryBound(to: UInt8.self)
        for канал in 0..<3 { #expect(Int(данные[канал]) == цвет[канал]) }
        #expect(данные[3] == 255)
    }
    for (пакет, цвет) in zip(кадры, цвета) {
        try проверить(пакет, [цвет, цвет, цвет])
    }
    #expect(!окно.isVisible)
    let пакет = try #require(кадры.last)
    var растр = Data()
    for _ in 0..<4096 { растр.append(contentsOf: [17, 83, 211, 255]) }
    try проверить(.init(метка: пакет.метка, длительность: пакет.длительность,
                        кадр: растр, звук: пакет.звук), [211, 83, 17])
    let сбой = АрхивРепетиции.Пакет(метка: пакет.метка, длительность: пакет.длительность,
                                      кадр: пакет.кадр.dropLast(), звук: пакет.звук)
    #expect(throws: CocoaError.self) { try архив.показать(сбой, на: холст) }
    #expect(холст.image == nil)
}

@MainActor
private func проверитьЧасы(_ архив: АрхивРепетиции, _ ожидание: [Int16], _ цвета: [Int], каталог: URL? = nil) async throws {
    let двигатель = AVAudioEngine()
    let формат = try #require(AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1))
    try двигатель.enableManualRenderingMode(.offline, format: формат, maximumFrameCount: 4096)
    let плеер: ПроигрывательАрхива
    if let каталог {
        плеер = try await ПроигрывательАрхива(каталог: каталог, двигатель: двигатель,
            стыки: кодСтыков.get(), шкала: кодШкалы.get(), размер: кодРазмера.get(), выбор: выпускЧасов.get())
    } else {
        плеер = try await ПроигрывательАрхива(архив: архив, двигатель: двигатель,
            граф: выпускШкалы.get(), размер: выпускРазмера.get(), выбор: выпускЧасов.get())
    }
    let холст = NSImageView(frame: NSRect(x: 0, y: 0, width: 64, height: 64))
    let выход = try #require(AVAudioPCMBuffer(pcmFormat: формат, frameCapacity: 4096))
    try двигатель.start()
    defer { плеер.остановить(на: холст); двигатель.stop() }
    плеер.начать()
    var данные = [Int16]()
    let внутри = ожидание[733] == 0
    let шаги: [(Int, Int?, String?)] = [
        (732,0,"диалог"), (1,0,внутри ? "пауза" : "диалог"), (866,0,внутри ? "пауза" : "диалог"),
        (1,1,"пауза"), (3200,3,"холст"), (3200,5,"пауза"), (3200,7,"холст"), (1600,nil,nil)
    ]
    for (шаг, номер, сцена) in шаги {
        let статус = try двигатель.renderOffline(AVAudioFrameCount(шаг), to: выход)
        try #require(статус == .success)
        let канал = try #require(выход.floatChannelData?[0])
        for i in 0..<Int(выход.frameLength) {
            данные.append(Int16((канал[i] * 32768).rounded()))
        }
        let выбран = try await плеер.обновить(на: холст)
        print("clock", двигатель.manualRenderingSampleTime, выбран as Any)
        #expect(выбран == номер)
        #expect(плеер.текущаяСцена == сцена)
        #expect((холст.image == nil) == (номер == nil))
        if let номер {
            let изображение = try #require(холст.image?.cgImage(forProposedRect: nil, context: nil, hints: nil))
            let данные = try #require(изображение.dataProvider?.data) as Data
            let яркость = UInt8(сцена == "пауза" ? 0 : цвета[номер])
            let центр = 32 * изображение.bytesPerRow + 32 * 4
            try #require(данные.count >= центр + 4)
            #expect(Array(данные[центр..<(центр + 3)]) == [яркость, яркость, яркость])
            #expect(изображение.alphaInfo == .noneSkipFirst)
        }
    }
    #expect(данные.elementsEqual(ожидание))
    if каталог == nil {
        let двигатель = AVAudioEngine()
        try двигатель.enableManualRenderingMode(.offline, format: формат, maximumFrameCount: 4096)
        let короткий = try await ПроигрывательАрхива(архив: архив, двигатель: двигатель,
            граф: выпускШкалы.get(), размер: выпускРазмера.get(), выбор: выпускЧасов.get())
        try двигатель.start()
        defer { короткий.остановить(на: холст); двигатель.stop() }
        let такты = короткий.такты.stream
        короткий.начать()
        try #require(try двигатель.renderOffline(внутри ? 732 : 1599, to: выход) == .success)
        #expect(try await короткий.обновить(на: холст) == 0)
        var перешли = false
        let поздний = try await короткий.обновить(на: холст) {
            перешли = (try? двигатель.renderOffline(1, to: выход)) == .success
        }
        try #require(перешли)
        #expect(поздний == nil)
        #expect(холст.image == nil)
        #expect(короткий.текущаяСцена == nil)
        #expect(try await короткий.обновить(на: холст) == (внутри ? 0 : 1))
        #expect(короткий.текущаяСцена == "пауза")
        for _ in 0..<5 {
            try #require(try двигатель.renderOffline(4096, to: выход) == .success)
        }
        let завершён = await withTaskGroup(of: Bool.self) { группа in
            группа.addTask {
                for await _ in такты { return false }
                return true
            }
            группа.addTask {
                try? await Task.sleep(for: .seconds(3))
                return false
            }
            let итог = await группа.next()
            группа.cancelAll()
            return итог
        }
        #expect(завершён == true)
    }
}

enum ИсходПоказа: CaseIterable, Sendable { case удаление, замена, остановка, подменаЗапаса }

private func подменить(_ путь: URL) throws {
    var файл = try Data(contentsOf: путь)
    файл[файл.count / 2] ^= 1
    try файл.write(to: путь, options: .atomic)
}

@MainActor
@Test(.serialized, arguments: ИсходПоказа.allCases) func памятьПроигрывателя(исход: ИсходПоказа) async throws {
    func пик() throws -> Int64 {
        var учёт = rusage()
        try #require(getrusage(RUSAGE_SELF, &учёт) == 0)
        return Int64(учёт.ru_maxrss)
    }
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    var части = try ЧастиРепетиции(каталог: каталог)
    defer { try? FileManager.default.removeItem(at: каталог) }
    let стыки = try кодСтыков.get()
    let шкала = try кодШкалы.get()
    let размер = try кодРазмера.get()
    let выбор = try выпускЧасов.get()
    let байтов = 8 * 512 * 512 * 4 + 96000
    var образец = Data()
    for номер in 1...8 {
        образец.append(Data(count: 512 * 512 * 4))
        образец.append(Data(repeating: UInt8(номер), count: 12000))
    }
    let часть = АрхивРепетиции(ширина: 512, высота: 512, частота: 48000, формат: "BGRA-PCM16LE-mono-2",
        отсчёты: Array(repeating: 6000, count: 8),
        шкала: Data(#"[[],48000,[[0,48000,"холст"]]]"#.utf8), пакеты: образец)
    for i in 0..<16 {
        try autoreleasepool { try части.записать(часть, от: Int64(i * 48000), до: Int64((i + 1) * 48000)) }
    }
    try части.завершить(конец: 768000, выпуск: стыки)
    let двигатель = AVAudioEngine()
    let формат = try #require(AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1))
    try двигатель.enableManualRenderingMode(.offline, format: формат, maximumFrameCount: 6000)
    let до = try пик()
    let плеер = try await ПроигрывательАрхива(каталог: каталог, двигатель: двигатель, стыки: стыки,
                                       шкала: шкала, размер: размер, выбор: выбор)
    #expect(плеер.назначений == 1)
    let адресЗвука = try #require(плеер.адресЗвука)
    #expect(!FileManager.default.fileExists(atPath: адресЗвука.path))
    #expect(!FileManager.default.fileExists(atPath: адресЗвука.deletingLastPathComponent().path))
    let после = try пик()
    let холст = NSImageView(frame: NSRect(x: 0, y: 0, width: 512, height: 512))
    let выход = try #require(AVAudioPCMBuffer(pcmFormat: формат, frameCapacity: 6000))
    try двигатель.start()
    defer { двигатель.stop() }
    плеер.начать()
    let начало = ContinuousClock.now
    var стыкиВремени = [Duration]()
    for i in 1...126 {
        try #require(try двигатель.renderOffline(6000, to: выход) == .success)
        let канал = try #require(выход.floatChannelData?[0])
        let эталон = Float(((i - 1) % 8 + 1) * 257) / 32768
        let блок = UnsafeBufferPointer(start: канал, count: Int(выход.frameLength))
        try #require(блок.count == 6000 && блок.allSatisfy { $0 == эталон })
        let от = ContinuousClock.now
        let индекс = try await плеер.обновить(на: холст)
        if i.isMultiple(of: 8) { стыкиВремени.append(от.duration(to: .now)) }
        if i % 8 == 7 { await плеер.дождатьсяЗапаса() }
        if i == 7 {
            let заранее = await плеер.чтенийПриПоказе
            #expect(заранее == 2)
            if исход == .подменаЗапаса {
                try подменить(каталог.appendingPathComponent("1.plist"))
                try #require(try двигатель.renderOffline(6000, to: выход) == .success)
                await #expect(throws: CocoaError(.fileReadCorruptFile)) { _ = try await плеер.обновить(на: холст) }
                #expect(холст.image == nil)
                #expect(плеер.адресЗвука == nil)
                return
            }
        }
        #expect(индекс == i)
    }
    print("peak boundary median", стыкиВремени.sorted()[7])
    print("peak display", начало.duration(to: .now))
    let чтения = await плеер.чтенийПриПоказе
    let заранееПрочитано = await плеер.попаданий
    #expect(заранееПрочитано == 15)
    print("peak reads", чтения)
    #expect(чтения == 16)
    let наГлавном = await плеер.чтенийНаГлавном
    print("peak main", наГлавном)
    #expect(наГлавном == 0)
    print("peak bytes", байтов * 16, до, после, try пик())
    let последний = каталог.appendingPathComponent("15.plist")
    if исход == .остановка {
        var остановлен = false
        let итог = try await плеер.обновить(на: холст) {
            плеер.остановить(на: холст)
            остановлен = true
        }
        #expect(остановлен)
        #expect(итог == nil)
        #expect(холст.image == nil)
        #expect(плеер.адресЗвука == nil)
        return
    }
    if исход == .замена {
        try подменить(последний)
    } else {
        try FileManager.default.removeItem(at: последний)
    }
    try #require(try двигатель.renderOffline(6000, to: выход) == .success)
    await #expect(throws: (any Error).self) { _ = try await плеер.обновить(на: холст) }
    #expect(холст.image == nil)
    #expect(плеер.адресЗвука == nil)
}

@MainActor
private func проверитьОтмену(_ каталог: URL) async throws {
    let двигатель = AVAudioEngine()
    let до = двигатель.attachedNodes
    let запись = OSAllocatedUnfairLock(initialState: [URL]())
    let задача = Task { @MainActor in
        try await ПроигрывательАрхива(каталог: каталог, двигатель: двигатель,
            стыки: кодСтыков.get(), шкала: кодШкалы.get(), размер: кодРазмера.get(),
            выбор: выпускЧасов.get()) { путь in
                #expect(!Thread.isMainThread)
                #expect(FileManager.default.fileExists(atPath: путь.path))
                запись.withLock { $0.append(путь) }
                withUnsafeCurrentTask { $0?.cancel() }
            }
    }
    do {
        _ = try await задача.value
        Issue.record("Подключён проигрыватель после отмены")
    } catch is CancellationError {}
    let пути = запись.withLock { $0 }
    try #require(пути.count == 1)
    #expect(!FileManager.default.fileExists(atPath: пути[0].deletingLastPathComponent().path))
    #expect(двигатель.attachedNodes == до)
}

@available(macOS 26, *)
@MainActor
private func проверитьМеню(_ архив: URL, _ каталог: URL) async throws {
    _ = NSApplication.shared
    var выбор: URL? = архив
    let команда = ОкноРепетиции(выбрать: { выбор }, показать: { _ in })
    let меню = NSMenu()
    команда.подключить(в: меню, русский: true)
    let пункт = try #require(меню.items.first)
    #expect(пункт.title == "Открыть репетицию…")
    меню.performActionForItem(at: 0)
    let первое = try #require(команда.окно)
    let первый = try #require(команда.показ)
    #expect(первое.title == архив.lastPathComponent)
    выбор = nil
    меню.performActionForItem(at: 0)
    #expect(команда.окно === первое && !первый.isCancelled)
    выбор = каталог
    меню.performActionForItem(at: 0)
    let второе = try #require(команда.окно)
    let второй = try #require(команда.показ)
    #expect(первое !== второе && первый.isCancelled)
    #expect(второе.title == каталог.lastPathComponent)
    второе.close()
    #expect(второй.isCancelled && команда.окно == nil && команда.показ == nil)
    await первый.value
    await второй.value
}

@available(macOS 26, *)
@Test func стыкМикрофона() throws {
    let граф = try СтыкМикрофона(выпуск: кодМикрофона.get())
    let формат = try #require(AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 48000, channels: 1, interleaved: true))
    func блок(_ начало: Int) throws -> (CMTime, AVAudioPCMBuffer) {
        let b = try #require(AVAudioPCMBuffer(pcmFormat: формат, frameCapacity: 1024))
        b.frameLength = 1024
        let p = try #require(b.int16ChannelData)[0]
        for i in 0..<1024 { p[i] = Int16(начало + i + 1) }
        return (CMTime(value: Int64(начало * 2), timescale: 96000), b)
    }
    let вход = try [блок(0), блок(1024), блок(2100), блок(3124)]
    func собрать(_ начало: Int64, _ блоки: [(CMTime, AVAudioPCMBuffer)]) throws -> [Int16] {
        let b = try граф.собрать(блоки, формат: формат, начало: начало, длина: 1600, отзыв: 2333)
        return Array(UnsafeBufferPointer(start: try #require(b.int16ChannelData)[0], count: Int(b.frameLength)))
    }
    let итог = try собрать(0, вход) + собрать(1600, вход)
    let эталон: [Int16] = (0..<3200).map { (2048..<2100).contains($0) || $0 >= 2333 ? 0 : Int16($0 + 1) }
    #expect(итог == эталон)
    #expect(try собрать(0, []) == Array(repeating: Int16.zero, count: 1600))
    #expect(throws: ЗаписьЭфира.Ошибка.формат) { _ = try собрать(0, [вход[0], вход[0]]) }
    #expect(throws: ЗаписьЭфира.Ошибка.формат) {
        _ = try собрать(0, [(CMTime(value: 1, timescale: 96000), вход[0].1)])
    }
    let ноль = CMTime(value: 96001, timescale: 96000)
    let сдвиг = вход.map { (CMTimeAdd($0.0, ноль), $0.1) }
    let пауза = CMTime(value: 100668, timescale: 96000)
    var повтор = [Int16]()
    for старт: Int64 in [0, 1600] {
        let b = try граф.собрать(сдвиг, формат: формат, начало: старт, длина: 1600, ноль: ноль, пауза: пауза)
        повтор.append(contentsOf: UnsafeBufferPointer(start: try #require(b.int16ChannelData)[0], count: Int(b.frameLength)))
    }
    #expect(повтор == эталон)
    #expect(throws: ЗаписьЭфира.Ошибка.формат) {
        _ = try граф.собрать(сдвиг, формат: формат, начало: 0, длина: 1600, ноль: ноль, пауза: .zero)
    }
    #expect(throws: ЗаписьЭфира.Ошибка.формат) {
        _ = try граф.собрать(вход, формат: формат, начало: 0, длина: 1600, ноль: ноль, пауза: пауза)
    }
    let наносекунды = CMTime(value: 1_000_000_001, timescale: 1_000_000_000)
    let край = CMTime(value: 1_000_125_001, timescale: 1_000_000_000)
    let шесть = try граф.собрать([(наносекунды, вход[0].1)], формат: формат, начало: 0,
                                  длина: 8, ноль: наносекунды, пауза: край)
    #expect(Array(UnsafeBufferPointer(start: try #require(шесть.int16ChannelData)[0], count: 8)) == [1,2,3,4,5,6,0,0])
    let округлено = ноль.convertScale(48000, method: .default)
    #expect(throws: ЗаписьЭфира.Ошибка.формат) {
        _ = try граф.собрать(сдвиг, формат: формат, начало: 0, длина: 1600, ноль: округлено, пауза: пауза)
    }
    func аппаратный(_ метки: [Int64]) throws -> [Int16] {
        let пакеты = try метки.enumerated().map { i, нс in
            (CMTime(value: нс, timescale: 1_000_000_000), try блок(i * 1024).1)
        }
        let b = try граф.собрать(пакеты, формат: формат, начало: 1020, длина: 1034,
                                 ноль: .zero, пауза: CMTime(value: 42_750_000, timescale: 1_000_000_000))
        return Array(UnsafeBufferPointer(start: try #require(b.int16ChannelData)[0], count: 1034))
    }
    let поздний = try аппаратный([0, 21_333_333, 42_666_667])
    #expect(поздний == Array(Int16(1021)...2051) + [0,0,0])
    let ранний = try аппаратный([0, 21_333_334, 42_666_666])
    #expect(ранний == Array(Int16(1021)...2052) + [0,0])
    let пропуск = try аппаратный([0, 21_354_167])
    #expect(пропуск == [1021,1022,1023,1024,0] + Array(Int16(1025)...2048) + [0,0,0,0,0])
    #expect(throws: ЗаписьЭфира.Ошибка.формат) { _ = try аппаратный([0, 21_333_335]) }
    #expect(throws: ЗаписьЭфира.Ошибка.формат) {
        _ = try граф.собрать([(CMTime(value: 1, timescale: 96000), вход[0].1)], формат: формат,
                             начало: 0, длина: 1600, ноль: .zero, пауза: край)
    }
}

@available(macOS 26, *)
@Test func звукПриёмника() throws {
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",640,360,30]"#.utf8))
    let приём = try ПриёмЭфира(источник: источник, открытие: 1, шкала: 1_000_000_000) { _ in }
    let граф = try СтыкМикрофона(выпуск: кодМикрофона.get())
    let формат = try #require(AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 48000, channels: 1, interleaved: true))
    let ноль = CMTime(value: 1_000_000_001, timescale: 1_000_000_000)
    func получить(_ число: Int16, _ нс: Int64) throws -> ПорцияЭфира.Ссылка {
        let b = try блок(число, CMTime(value: нс, timescale: 1_000_000_000), дробный: число == 25)
        return try b.withUnsafeSampleBuffer { s in
            guard case .данные(.микрофон, let ключ, 1600) = приём.событие(s, .microphone)
            else { throw ЗаписьЭфира.Ошибка.формат }
            return ключ
        }
    }
    let a = try получить(11, 1_000_000_001), b = try получить(25, 1_033_333_334)
    func кадр(_ ключи: [ПорцияЭфира.Ссылка]) throws -> [Int16] {
        let звук = try приём.буферы.собратьМикрофон(ключи, граф: граф, формат: формат,
            начало: 1598, длина: 6, ноль: ноль, пауза: CMTime(value: 1_033_375_001, timescale: 1_000_000_000))
        return Array(UnsafeBufferPointer(start: try #require(звук.int16ChannelData)[0], count: 6))
    }
    let подмена = ПорцияЭфира.Ссылка(время: b.время + 1, открытие: b.открытие, экземпляр: b.экземпляр, номер: b.номер)
    #expect(throws: БуферыЭфира.Ошибка.нетБуфера) { _ = try кадр([a, подмена]) }
    #expect(try кадр([a, b]) == [11,11,25,25,0,0])
    let авто = try приём.буферы.звукКадра(граф: граф, формат: формат, начало: 1598, длина: 6,
        ноль: ноль, пауза: CMTime(value: 1_033_375_001, timescale: 1_000_000_000), позиция: .zero)
    try авто.withUnsafeSampleBuffer { s in
        var значения = [Int16](repeating: 0, count: 6)
        let данные = try #require(s.dataBuffer)
        try значения.withUnsafeMutableBytes { try данные.copyDataBytes(to: $0) }
        #expect(значения == [11,11,25,25,0,0])
    }
    #expect(try приём.буферы.актуальная(b, канал: .микрофон).номер == b.номер)
    #expect(throws: БуферыЭфира.Ошибка.нетБуфера) { _ = try кадр([a]) }
    приём.остановка(CocoaError(.userCancelled))
    #expect(throws: БуферыЭфира.Ошибка.закрыто) { _ = try кадр([b]) }
}

@available(macOS 26, *)
@Test func кадрБезСрока() throws {
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",640,360,30]"#.utf8))
    let приём = try ПриёмЭфира(источник: источник, открытие: 1, шкала: 48000, глубина: 5) { _ in }
    let память = приём.буферы
    func кадр(_ t: Int64, полный: Bool = true) throws -> ПриёмЭфира.Событие {
        try растр(44, CMTime(value: t, timescale: 48000), срок: .invalid).withUnsafeSampleBuffer { s in
            if полный { отметитьКадр(s) }
            return приём.событие(s, .screen)
        }
    }
    var история = try ДоставкаКадра(выпуск: кодДоставки.get(), начало: 1600)
    let первый = try кадр(1600)
    #expect(throws: БуферыЭфира.Ошибка.нетБуфера) { try память.подтвердить(первый, в: &история, шкала: 48000) }
    let второй = try кадр(3200)
    try память.подтвердить(первый, в: &история, шкала: 48000)
    try история.принять(окно: [], звук: [.данные(1600..<3200)])
    let снимок = СнимокУправления(выбор: (1,"A"), сейчас: (1,"A"), начало: 1600, конец: 3200,
        подтверждено: 3200, учтено: 1, издано: 1, изменения: [])
    let граф = try ГотовностьКадра(выпуск: кодГотовности.get())
    #expect(try история.решить(граф, снимок, память) == .сборка)
    _ = try кадр(4000, полный: false)
    _ = try кадр(4800)
    #expect(throws: БуферыЭфира.Ошибка.нетБуфера) { try память.подтвердить(второй, в: &история, шкала: 48000) }
    guard case .данные(_, let старый, _) = первый else { throw БуферыЭфира.Ошибка.нетБуфера }
    let передСменой = try кадр(6400)
    try растр(99, CMTime(value: 8000, timescale: 48000), срок: .invalid).withUnsafeSampleBuffer { s in
        _ = try память.сохранить(.init(канал: .кадр, буфер: s, время: s.presentationTimeStamp,
            открытие: 2, экземпляр: "B", шкала: 48000))
    }
    var смена = try ДоставкаКадра(выпуск: кодДоставки.get(), начало: 6400)
    #expect(throws: БуферыЭфира.Ошибка.нетБуфера) { try память.подтвердить(передСменой, в: &смена, шкала: 48000) }
    память.освободить(старый)
    let передПотерей = try кадр(9600)
    guard case .переполнение = try кадр(11200) else { throw БуферыЭфира.Ошибка.нетБуфера }
    guard case .данные(_, let второйКлюч, _) = второй else { throw БуферыЭфира.Ошибка.нетБуфера }
    память.освободить(второйКлюч)
    _ = try кадр(12800)
    var потеря = try ДоставкаКадра(выпуск: кодДоставки.get(), начало: 9600)
    #expect(throws: БуферыЭфира.Ошибка.нетБуфера) { try память.подтвердить(передПотерей, в: &потеря, шкала: 48000) }
}

@available(macOS 26, *)
@MainActor @Test func назначениеРепетиции() throws {
    _ = NSApplication.shared
    let папка = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: папка, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: папка) }
    var ответ: URL? = папка
    let окно = ОкноРепетиции(выбрать: { nil }, показать: { _ in }, папка: { ответ })
    let меню = NSMenu()
    окно.подключить(в: меню, русский: true)
    let пункт = меню.indexOfItem(withTitle: "Папка для записи…")
    try #require(пункт >= 0)
    меню.performActionForItem(at: пункт)
    ответ = nil
    меню.performActionForItem(at: пункт)
    let адрес = try окно.новаяЗапись()
    #expect(адрес.deletingLastPathComponent().path == папка.path)
    #expect(адрес.pathExtension == "mov")
    #expect(try окно.новаяЗапись() != адрес)
    let файл = try ФайлРепетиции(адрес)
    try Data([1]).write(to: файл.черновик)
    try Data([2]).write(to: адрес)
    #expect(throws: POSIXError.self) { try файл.сохранить() }
    файл.очистить()
    #expect(try Data(contentsOf: адрес) == Data([2]))
    #expect(try FileManager.default.contentsOfDirectory(atPath: папка.path) == [адрес.lastPathComponent])
    #expect(throws: CocoaError.self) { _ = try ФайлРепетиции(адрес) }
}

@available(macOS 26, *)
@MainActor @Test(arguments: [true, false]) func паузаИзМеню(_ продолжить: Bool) async throws {
    _ = NSApplication.shared
    let окно = ОкноРепетиции(выбрать: { nil }, показать: { _ in }, папка: { FileManager.default.temporaryDirectory })
    let меню = NSMenu()
    окно.подключить(в: меню, русский: true)
    окно.ошибкаЗаписи = { _ in }
    var адреса = Set<URL>()
    окно.добавитьЗапись(в: меню, русский: true) { адрес, стоп in
        адреса.insert(адрес)
        окно.принятьПару()
        let пауза = try #require(меню.item(withTitle: "Приостановить запись"))
        let далее = try #require(меню.item(withTitle: "Продолжить запись"))
        let конец = try #require(меню.item(withTitle: "Остановить запись"))
        #expect(окно.validateMenuItem(пауза))
        #expect(!окно.validateMenuItem(далее))
        if адреса.count == 1 {
            меню.performActionForItem(at: меню.index(of: пауза))
            #expect(!окно.validateMenuItem(пауза))
            #expect(окно.validateMenuItem(далее))
            Task { @MainActor in
                меню.performActionForItem(at: меню.index(of: продолжить ? далее : конец))
            }
        } else {
            меню.performActionForItem(at: меню.index(of: конец))
        }
        for await _ in стоп {}
    }
    меню.performActionForItem(at: меню.indexOfItem(withTitle: "Папка для записи…"))
    меню.performActionForItem(at: меню.indexOfItem(withTitle: "Начать запись"))
    let задача = try #require(окно.запись)
    try await задача.value
    #expect(адреса.count == (продолжить ? 2 : 1))
}

@available(macOS 26, *)
@MainActor @Test func записьИзМеню() async throws {
    _ = NSApplication.shared
    let окно = ОкноРепетиции(выбрать: { nil }, показать: { _ in }, папка: { FileManager.default.temporaryDirectory })
    let меню = NSMenu()
    окно.подключить(в: меню, русский: true)
    var запусков = 0
    окно.добавитьЗапись(в: меню, русский: true) { адрес, стоп in
        запусков += 1
        try await прогон(.пауза, адрес, стоп)
    }
    let диалог = try #require(меню.item(withTitle: "Сцена «Диалог»"))
    let холст = try #require(меню.item(withTitle: "Сцена «Холст»"))
    #expect(окно.validateMenuItem(диалог) && диалог.state == .on)
    меню.performActionForItem(at: меню.index(of: холст))
    #expect(окно.validateMenuItem(холст) && холст.state == .on)
    let старт = меню.indexOfItem(withTitle: "Начать запись")
    let конец = меню.indexOfItem(withTitle: "Остановить запись")
    try #require(старт >= 0 && конец >= 0)
    #expect(!окно.validateMenuItem(меню.items[старт]))
    меню.performActionForItem(at: меню.indexOfItem(withTitle: "Папка для записи…"))
    меню.performActionForItem(at: старт)
    let задача = try #require(окно.запись)
    #expect(!окно.validateMenuItem(диалог))
    меню.performActionForItem(at: меню.index(of: диалог))
    меню.performActionForItem(at: старт)
    #expect(окно.validateMenuItem(меню.items[конец]))
    меню.performActionForItem(at: конец)
    #expect(!окно.validateMenuItem(меню.items[конец]))
    #expect(!окно.validateMenuItem(меню.items[старт]))
    try await задача.value
    #expect(запусков == 1)
    #expect(окно.validateMenuItem(холст) && холст.state == .on)
    #expect(окно.validateMenuItem(меню.items[старт]))
}

@available(macOS 26, *)
private let графыПары = Result {
    try ГрафыЗаписи(открытие: 1600) { try вызватьКонструктор("выпустить-план", $0 + ".fuma", Data()) }
}

@available(macOS 26, *)
@Test(.serialized, arguments: [true, false], [-240, 0, 240]) func параИзПотока(сначалаЗвук: Bool, сдвиг: Int) async throws {
    try await проверитьПару(сначалаЗвук, сдвиг, полный: true)
}

@available(macOS 26, *)
@Test(arguments: [true, false]) func обрывПары(сначалаЗвук: Bool) async throws {
    try await проверитьПару(сначалаЗвук, 0, полный: false)
}

@available(macOS 26, *)
private func проверитьПару(_ сначалаЗвук: Bool, _ сдвиг: Int, полный: Bool) async throws {
    let адрес = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mov")
    defer { try? FileManager.default.removeItem(at: адрес) }
    let запись = try ЗаписьЭфира(адрес: адрес, ширина: 64, высота: 64, частота: 48000, каналы: 1)
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let (события, подача) = AsyncStream<ПриёмЭфира.Событие>.makeStream()
    let приём = try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000) { подача.yield($0) }
    let петля = try ПетляЭфира()
    if полный {
        try запись.подключить(.init(графы: графыВыдачи.get(), сцена: .диалог, версия: 2, подключение: 3,
            живойЭфир: true, разрешено: true, кодировать: ПетляЭфира.кодировать, приём: петля.отправить))
    }
    let время = CMTime(value: 3200, timescale: 48000)
    func изображение() throws {
        try растр(77, время).withUnsafeSampleBuffer { s in
            отметитьКадр(s)
            приём.доставить(s, .screen)
        }
        if полный {
            try растр(93, CMTime(value: 4800, timescale: 48000)).withUnsafeSampleBuffer { s in
                отметитьКадр(s)
                приём.доставить(s, .screen)
            }
        }
    }
    if !сначалаЗвук { try изображение() }
    let старт = CMTime(value: Int64(3200 + сдвиг), timescale: 48000)
    try блок(11, старт, размер: AVAudioFrameCount(1024 - сдвиг)).withUnsafeSampleBuffer {
        приём.доставить($0, .microphone)
    }
    if полный {
        try блок(25, CMTime(value: 4224, timescale: 48000), размер: 1024).withUnsafeSampleBuffer {
            приём.доставить($0, .microphone)
        }
        try блок(31, CMTime(value: 5248, timescale: 48000), размер: 1152).withUnsafeSampleBuffer {
            приём.доставить($0, .microphone)
        }
    }
    if сначалаЗвук { try изображение() }
    подача.finish()
    let снимок = СнимокУправления(выбор: (1600,"A"), сейчас: (1600,"A"), начало: 3200, конец: 4800,
        подтверждено: 4800, учтено: 1, издано: 1, изменения: [])
    var поток = события.makeAsyncIterator()
    let графы = try графыПары.get()
    if !полный {
        do {
            _ = try await запись.принять(из: приём, события: &поток, снимок: снимок,
                                         сцена: "диалог", графы: графы)
            Issue.record("Принята неполная дорожка")
        } catch БуферыЭфира.Ошибка.нетБуфера {}
        запись.отменить()
        #expect(!FileManager.default.fileExists(atPath: адрес.path))
        return
    }
    let началоПетли = ContinuousClock.now
    let пара = try await запись.принять(из: приём, события: &поток, снимок: снимок,
                                       сцена: "диалог", графы: графы)
    let копия = try пара.копияДляАрхива(ширина: 64, высота: 64, частота: 48000)
    if let ошибка = запись.ошибкаВыхода { throw ошибка }
    let а = try петля.прочитать(байтов: 64 * 64 * 4 + 3200, ожиданиеМС: 1000)
    let задержка = началоПетли.duration(to: .now)
    #expect(а.начало == 3200 && а.данные == копия.данные)
    #expect(копия.данные.first == 77)
    let pcm = копия.данные.suffix(3200).withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
    let нули = [Int16](repeating: 0, count: max(0, сдвиг))
    let первый = [Int16](repeating: 11, count: 1024 - нули.count)
    #expect(pcm == нули + первый + [Int16](repeating: 25, count: 576))
    do {
        _ = try await запись.принять(из: приём, события: &поток, снимок: снимок,
                                     сцена: "диалог", графы: графы)
        Issue.record("Повторно записан первый интервал")
    } catch ЗаписьЭфира.Ошибка.формат {}
    let второй = СнимокУправления(выбор: (1600,"A"), сейчас: (1600,"A"), начало: 4800, конец: 6400,
        подтверждено: 6400, учтено: 1, издано: 1, изменения: [])
    let продолжение = try await запись.принять(из: приём, события: &поток, снимок: второй,
                                              сцена: "диалог", графы: графы)
    let следующая = try продолжение.копияДляАрхива(ширина: 64, высота: 64, частота: 48000)
    #expect(запись.ошибкаВыхода == nil)
    let б = try петля.прочитать(байтов: 64 * 64 * 4 + 3200, ожиданиеМС: 1000)
    #expect(б.начало == 4800 && б.данные == следующая.данные)
    #expect(б.начало - а.начало == 1600)
    print("loopback", сдвиг, сначалаЗвук, а.размер, б.размер, задержка)
    #expect(следующая.данные.first == 93)
    let хвост = следующая.данные.suffix(3200).withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
    #expect(хвост == Array(repeating: Int16(25), count: 448) + Array(repeating: Int16(31), count: 1152))
    let конец = try await запись.завершить()
    #expect(конец == CMTime(value: 2, timescale: 30))
    let файл = AVURLAsset(url: адрес)
    let (_, дорожки, _, _) = try await дорожкиЗаписи(файл, конец)
    let данные = try await прочитатьPCM(файл, дорожки[0])
    #expect(данные == копия.данные.suffix(3200) + следующая.данные.suffix(3200))
}

@available(macOS 26, *)
private func прочитатьPCM(_ файл: AVURLAsset, _ дорожка: AVAssetTrack) async throws -> Data {
    let чтение = try AVAssetReader(asset: файл)
    let канал = чтение.outputProvider(for: AVAssetReaderTrackOutput(track: дорожка, outputSettings: nil))
    try чтение.start()
    var данные = Data()
    while let часть = try await канал.next() {
        try часть.withUnsafeSampleBuffer { s in
            if s.numSamples == 0 {
                #expect(s.dataBuffer == nil && s.duration == .zero)
                return
            }
            #expect(s.presentationTimeStamp == CMTime(value: Int64(данные.count / 2), timescale: 48000))
            var байты = Data(count: s.numSamples * 2)
            let буфер = try #require(s.dataBuffer)
            try байты.withUnsafeMutableBytes { try буфер.copyDataBytes(to: $0) }
            данные.append(байты)
        }
    }
    #expect(чтение.status == .completed)
    return данные
}

@available(macOS 26, *)
private func проверитьКонецОкна(_ файл: AVURLAsset, _ дорожка: AVAssetTrack) async throws {
    try await проверитьДлительности(файл, дорожка, [1600, 1600])
    let чтение = try AVAssetReader(asset: файл)
    let кадры = чтение.outputProvider(for: AVAssetReaderTrackOutput(track: дорожка,
        outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]))
    try чтение.start()
    var номер = 0
    while let кадр = try await кадры.next() {
        try кадр.withUnsafeSampleBuffer { s in
            try #require(номер < 2)
            #expect(s.presentationTimeStamp == CMTime(value: Int64(номер), timescale: 30))
            if s.duration.isValid { #expect(s.duration == CMTime(value: 1, timescale: 30)) }
            let p = try #require(s.imageBuffer)
            #expect(CVPixelBufferGetWidth(p) == 64 && CVPixelBufferGetHeight(p) == 64)
            let (уровень, разброс) = try измеритьЦвет(p)
            if номер == 0 {
                #expect(abs(уровень - 77) <= 3 && разброс <= 1)
            } else {
                #expect(уровень == 0 && разброс == 0)
            }
            номер += 1
        }
    }
    #expect(номер == 2 && чтение.status == .completed)
}

@available(macOS 26, *)
private func дорожкиЗаписи(_ файл: AVURLAsset, _ конецЗаписи: CMTime) async throws
    -> ([AVAssetTrack], [AVAssetTrack], CMTimeRange, CMTimeRange) {
    let v = try await файл.loadTracks(withMediaType: .video)
    let a = try await файл.loadTracks(withMediaType: .audio)
    try #require(v.count == 1 && a.count == 1)
    let длительностьВидео = try await v[0].load(.timeRange)
    let длительностьЗвука = try await a[0].load(.timeRange)
    #expect(длительностьЗвука.duration == конецЗаписи)
    #expect(длительностьВидео == длительностьЗвука)
    return (v, a, длительностьВидео, длительностьЗвука)
}

@available(macOS 26, *)
@Test(.serialized, arguments: [false, true]) func записьБезСрока(fullHD: Bool) async throws {
    let ширина = fullHD ? 1920 : 64
    let высота = fullHD ? 1080 : 64
    let адрес = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mov")
    defer { try? FileManager.default.removeItem(at: адрес) }
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: JSONSerialization.data(withJSONObject: [true,31,42,"A","fixture",ширина,высота,30] as [Any]))
    let поЧасам = fullHD && ProcessInfo.processInfo.environment["FUMA_REHEARSAL_CLOCK"] == "1"
    let канал = AsyncStream<ПриёмЭфира.Событие>.makeStream()
    let mp4 = поЧасам && ProcessInfo.processInfo.environment["FUMA_REHEARSAL_MP4"] == "1"
    let ключСтенда = mp4 || поЧасам && ProcessInfo.processInfo.environment["FUMA_REHEARSAL_STREAM"] == "1"
        ? ПриёмЭфира.КлючСтенда(открытие: 1600, сцена: 2, профиль: mp4 ? 2 : 1, попытка: 3) : nil
    let приём = try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000, глубина: поЧасам ? SCStreamConfiguration().queueDepth : 2, стенд: ключСтенда) { канал.continuation.yield($0) }
    let индекс = OSAllocatedUnfairLock(initialState: 0)
    let секунд = fullHD && ProcessInfo.processInfo.environment["FUMA_REHEARSAL_LONG"] == "1" ? 180 : 10
    let число = секунд * 30
    @Sendable func амплитуда(_ i: Int) -> Int16 {
        mp4 ? (i == 6 || i == число - 1 ? 16000 : 0) : Int16(i + 1)
    }
    let события = AsyncStream<ПриёмЭфира.Событие>(unfolding: {
        let i = индекс.withLock { n in defer { n += 1 }; return n }
        guard i < (число + 1) * 2 else { return nil }
        let t = CMTime(value: Int64(i / 2 + 2), timescale: 30)
        do {
            if i.isMultiple(of: 2) {
                return try растр(UInt8(truncatingIfNeeded: i / 2 + 1), t, ширина: ширина, высота: высота, срок: .invalid).withUnsafeSampleBuffer { s in
                    отметитьКадр(s)
                    return приём.событие(s, .screen)
                }
            }
            return try блок(Int16(i / 2 + 1), t).withUnsafeSampleBuffer { приём.событие($0, .microphone) }
        } catch { return .остановка(error) }
    })
    let графы = try графыПары.get()
    let петля: ПетляЭфира?
    let стенд: ПриёмЭфира.СтендСегментов?
    if let ключСтенда, mp4 {
        let части = try частиСегмента.get()
        let профиль = ПетляЭфира.Фрагменты(порция: части.порция, стык: части.стык, ёмкость: части.ёмкость,
            пределБлока: Int64(ширина * высота * 4 + 3200))
        let открытый = try приём.открытьСегменты(планСтенда.get(), части: профиль, запрос: ключСтенда, разрешение: ключСтенда)
        стенд = try #require(открытый)
        петля = nil
    } else if let ключСтенда {
        стенд = nil
        let открытая = try приём.открытьСтенд(планСтенда.get(), запрос: ключСтенда, разрешение: ключСтенда)
        петля = try #require(открытая)
    } else { петля = nil; стенд = nil }
    let части = try петля.map { _ in
        ПетляЭфира.Фрагменты(порция: графы.порцияПаузы,
            стык: try ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "стык-датаграмм.fuma", Data())),
            ёмкость: ПетляЭфира.ёмкостьIPv4, пределБлока: Int64(ширина * высота * 4 + 3200))
    }
    let узор: Data = петля != nil && ProcessInfo.processInfo.environment["FUMA_REHEARSAL_DENSE"] == "1"
        ? (0..<262144).map { 0xff000000 | UInt32($0) }.withUnsafeBytes { Data($0) } : Data()
    let выдача = try ключСтенда.map { _ in try графыВыдачи.get() }
    if mp4 { _ = try графПоказа.get() }
    let показ = mp4 ? try await СтендПоказа() : nil
    defer { if let показ { Task { await показ.остановить() } } }
    let старт = ContinuousClock.now
    let замер = OSAllocatedUnfairLock(initialState: (число: 0, до: Duration.zero, пакет: Duration.zero))
    defer { if петля != nil { print("profile", замер.withLock { $0 }) } }
    let выход: ЗаписьЭфира.Выход?
    let окончено = OSAllocatedUnfairLock(initialState: false)
    let чтениеMP4 = Task.detached {
        guard let стенд else { return }
        var окно: ОкноДекодирования?
        var всего = 0, максимум = 0, размер = 0, доЗакрытия = 0
        var время = Duration.zero
        var n = 0
        while !окончено.withLock({ $0 }) || n < стенд.число {
            try Task.checkCancellation()
            guard n < стенд.число else {
                try await Task.sleep(for: .milliseconds(2))
                continue
            }
            let часть = try стенд.прочитать()
            всего += часть.count
            n += 1
            if n == 1 {
                окно = ОкноДекодирования(часть, сохранить: true)
                continue
            }
            let t = ContinuousClock.now
            try await окно?.принять(часть, шкала: true)
            if let окно { try await показ?.добавить(окно.итог, всего: число) }
            время = max(время, t.duration(to: .now))
            максимум = max(максимум, размер + часть.count + (окно?.заголовок.count ?? 0))
            размер = часть.count
            if !окончено.withLock({ $0 }) { доЗакрытия += 1 }
            if n == 2 {
                try #require(окно?.итог.кадры == 15)
                try #require(окно?.готово == окно.map { min($0.итог.кадры, $0.итог.звук / 1600) })
                print("fMP4 ready", окно?.готово ?? 0)
                let прошло = старт.duration(to: .now)
                print("fMP4 first", прошло)
                try #require(прошло < .seconds(секунд))
            }
        }
        try #require(n >= 2)
        try окно?.разрешить(закрыто: true)
        try #require(окно?.готово == число)
        try await показ?.завершить(число)
        let итог = try #require(окно?.итог)
        print("fMP4 packets", n, всего, "window", максимум, "decode max", время, "before finish", доЗакрытия)
        try #require(доЗакрытия > 1)
        итог.проверить(число)
    }
    defer { чтениеMP4.cancel() }
    if let стенд, let выдача {
        выход = .init(графы: выдача, сцена: .диалог, версия: 2, подключение: 3,
            живойЭфир: true, разрешено: true, кодировать: { _, _ in throw POSIXError(.EINVAL) },
            приём: { _ in .отказ }, стенд: стенд)
    } else if let петля, let части, let выдача {
        выход = .init(графы: выдача, сцена: .диалог, версия: 2, подключение: 3,
            живойЭфир: true, разрешено: true, кодировать: { данные, метка in
                let t = ContinuousClock.now
                let блок = try петля.подготовить(части, данные: данные, начало: метка)
                let срок = Duration.nanoseconds((метка / 1600 - 1) * 1_000_000_000 / 30)
                замер.withLock { m in
                    m.число += 1
                    m.до = max(m.до, старт.duration(to: t) - срок)
                    m.пакет = max(m.пакет, t.duration(to: .now))
                }
                return блок
            },
            приём: { try петля.отправитьЧасти($0, ёмкость: части.ёмкость) })
    } else { выход = nil }
    let чтениеПетли = Task.detached {
        guard let петля, let части else { return }
        var максимум = Duration.zero
        for i in 0..<число {
            let пара = try петля.собрать(части, метка: Int64(i + 2) * 1600, байтов: Int(части.пределБлока), ожиданиеМС: 1000)
            let прошло = старт.duration(to: .now)
            if i == 0 { try #require(прошло < .seconds(секунд)) }
            максимум = max(максимум, прошло - .nanoseconds(Int64(i + 1) * 1_000_000_000 / 30))
            try #require(пара.first == UInt8(truncatingIfNeeded: i + 1))
            if !узор.isEmpty {
                try #require(пара[ширина * 4..<(ширина * 4 + узор.count)] == узор)
            }
            let звук = пара.suffix(3200).withUnsafeBytes { $0.bindMemory(to: Int16.self).allSatisfy { $0 == Int16(i + 1) } }
            try #require(звук)
        }
        print("loopback", число, максимум)
    }
    defer { чтениеПетли.cancel() }
    let источникПоЧасам: Task<Void, Error>? = поЧасам ? Task.detached {
        defer { канал.continuation.finish() }
        for номер in 0...число {
            try await Task.sleep(until: старт + .nanoseconds(Int64(номер) * 1_000_000_000 / 30), clock: .continuous)
            let t = CMTime(value: Int64(номер + 2), timescale: 30)
            try растр(UInt8(truncatingIfNeeded: номер + 1), t, ширина: ширина, высота: высота, срок: .invalid, узор: узор).withUnsafeSampleBuffer { s in
                отметитьКадр(s)
                приём.доставить(s, .screen)
            }
            try блок(амплитуда(номер), t).withUnsafeSampleBuffer { приём.доставить($0, .microphone) }
        }
    } : nil
    defer { источникПоЧасам?.cancel() }
    let конец = CMTime(value: Int64(секунд), timescale: 1)
    if поЧасам {
        let принято = OSAllocatedUnfairLock(initialState: 0)
        try await ЗаписьЭфира.вести(адрес, ширина: ширина, высота: высота, графы: графы,
            сцена: .диалог, приём: приём, события: канал.stream, архив: nil, выход: выход) {
            принято.withLock { $0 += 1 }
        }
        try await источникПоЧасам?.value
        try await чтениеПетли.value
        окончено.withLock { $0 = true }
        try await чтениеMP4.value
        #expect(принято.withLock { $0 } == число)
    } else {
        let запись = try ЗаписьЭфира(адрес: адрес, ширина: ширина, высота: высота, частота: 48000, каналы: 1)
        var поток = события.makeAsyncIterator()
        var i = 0
        while let пара = try await запись.следующий(из: приём, события: &поток, сцена: "диалог", графы: графы,
            управление: { от, до in
                СнимокУправления(выбор: (1600,"A"), сейчас: (1600,"A"), начало: от, конец: до,
                    подтверждено: до, учтено: 1, издано: 1, изменения: [])
            }) {
            try #require(i < число)
            let копия = try пара.копияДляАрхива(ширина: ширина, высота: высота, частота: 48000)
            #expect(копия.данные.first == UInt8(truncatingIfNeeded: i + 1))
            #expect(копия.метка == CMTime(value: Int64(i), timescale: 30))
            i += 1
        }
        #expect(i == число)
        #expect(try await запись.завершить() == конец)
    }
    print("peak", число, "frames", ширина, высота, старт.duration(to: .now))
    if поЧасам {
        let размер = try адрес.resourceValues(forKeys: [.fileSizeKey]).fileSize
        print("peak MOV bytes", try #require(размер))
    }
    let файл = AVURLAsset(url: адрес)
    let (видео, аудио, _, _) = try await дорожкиЗаписи(файл, конец)
    let чтение = try AVAssetReader(asset: файл)
    let кадры = чтение.outputProvider(for: AVAssetReaderTrackOutput(track: видео[0],
        outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]))
    let звук = чтение.outputProvider(for: AVAssetReaderTrackOutput(track: аудио[0], outputSettings: nil))
    try чтение.start()
    var номер = 0
    while let кадр = try await кадры.next() {
        try кадр.withUnsafeSampleBuffer { s in
            let пиксели = try #require(s.imageBuffer)
            try #require(CVPixelBufferGetWidth(пиксели) == ширина && CVPixelBufferGetHeight(пиксели) == высота)
            try #require(s.presentationTimeStamp == CMTime(value: Int64(номер), timescale: 30))
            try #require(CVPixelBufferLockBaseAddress(пиксели, .readOnly) == 0)
            defer { CVPixelBufferUnlockBaseAddress(пиксели, .readOnly) }
            let база = try #require(CVPixelBufferGetBaseAddress(пиксели))
            let уровень = Int(база.load(as: UInt8.self))
            try #require(abs(уровень - Int(UInt8(truncatingIfNeeded: номер + 1))) <= 3)
            номер += 1
        }
    }
    var отсчёты = 0
    while let часть = try await звук.next() {
        try часть.withUnsafeSampleBuffer { s in
            if s.numSamples == 0 {
                #expect(s.dataBuffer == nil && s.duration == .zero)
                return
            }
            try #require(s.presentationTimeStamp == CMTime(value: Int64(отсчёты), timescale: 48000))
            let данные = try #require(s.dataBuffer)
            var pcm = [Int16](repeating: 0, count: s.numSamples)
            try pcm.withUnsafeMutableBytes { try данные.copyDataBytes(to: $0) }
            let совпало = pcm.enumerated().allSatisfy { $0.element == амплитуда((отсчёты + $0.offset) / 1600) }
            try #require(совпало)
            отсчёты += s.numSamples
        }
    }
    #expect(отсчёты == секунд * 48000)
    #expect(чтение.status == .completed)
    #expect(номер == число)
}

@available(macOS 26, *)
@Test func единственноеНачалоМикрофона() throws {
    var история = try ДоставкаКадра(выпуск: кодДоставки.get(), начало: 3200)
    try история.началоМикрофона(3440)
    try история.принять(окно: [], звук: [.данные(3440..<4224)])
    #expect(throws: ДоставкаКадра.Ошибка.разрыв) { try история.началоМикрофона(4464) }
    #expect(throws: ДоставкаКадра.Ошибка.разрыв) {
        try история.принять(окно: [], звук: [.данные(4464..<4800)])
    }
    try история.принять(окно: [], звук: [.данные(4224..<4800)])
}

@available(macOS 26, *)
@Test func переменныйШагОкна() async throws {
    let адрес = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mov")
    defer { try? FileManager.default.removeItem(at: адрес) }
    let запись = try ЗаписьЭфира(адрес: адрес, ширина: 64, высота: 64, частота: 48000, каналы: 1)
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let (события, подача) = AsyncStream<ПриёмЭфира.Событие>.makeStream()
    let приём = try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000, глубина: 4) { подача.yield($0) }
    for t: Int64 in [3200, 4800, 6400] {
        try блок(11, CMTime(value: t, timescale: 48000)).withUnsafeSampleBuffer { приём.доставить($0, .microphone) }
    }
    for t: Int64 in [3200, 4639, 6400, 8000] {
        try растр(77, CMTime(value: t, timescale: 48000), срок: .invalid).withUnsafeSampleBuffer { s in
            отметитьКадр(s)
            приём.доставить(s, .screen)
        }
    }
    подача.finish()
    var поток = события.makeAsyncIterator()
    let графы = try графыПары.get()
    var начала: [Int64] = []
    while let пара = try await запись.следующий(из: приём, события: &поток, сцена: "диалог", графы: графы,
        управление: { от, до in
            СнимокУправления(выбор: (1600,"A"), сейчас: (1600,"A"), начало: от, конец: до,
                подтверждено: до, учтено: 1, издано: 1, изменения: [])
        }) {
        let копия = try пара.копияДляАрхива(ширина: 64, высота: 64, частота: 48000)
        начала.append(копия.метка.convertScale(48000, method: .default).value)
    }
    #expect(начала == [0,1439,3200])
    let конец = try await запись.завершить()
    #expect(конец == CMTime(value: 1, timescale: 10))
    let файл = AVURLAsset(url: адрес)
    let (видео, _, _, _) = try await дорожкиЗаписи(файл, конец)
    let чтение = try AVAssetReader(asset: файл)
    let кадры = чтение.outputProvider(for: AVAssetReaderTrackOutput(track: видео[0],
        outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]))
    try чтение.start()
    var метки: [CMTime] = []
    while let кадр = try await кадры.next() { метки.append(кадр.presentationTimeStamp) }
    #expect(чтение.status == .completed)
    #expect(метки == [CMTime.zero, CMTime(value: 1439, timescale: 48000), CMTime(value: 1, timescale: 15)])
}

enum ОстановкаПотока: CaseIterable { case безАрхива, скрыто, пусто, закрыто, меню, тишина, нетХвоста, безКадров, безЗвука, пауза, сразу, приОжидании, смена, отменаСмены, сбойАрхива }

@available(macOS 26, *)
@MainActor @Test(arguments: ОстановкаПотока.allCases) func сеансИзМеню(_ режим: ОстановкаПотока) async throws {
    _ = NSApplication.shared
    let графы = try графыПары.get()
    let окно = ОкноРепетиции(выбрать: { nil }, показать: { _ in }, папка: { FileManager.default.temporaryDirectory })
    var ошибки: [Int] = []
    окно.ошибкаЗаписи = { ошибки.append(($0 as NSError).code) }
    let меню = NSMenu()
    окно.подключить(в: меню, русский: true)
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    окно.кодСтыков = { try кодСтыков.get() }
    let потеря: SCFrameStatus? = switch режим {
    case .безАрхива, .скрыто: .suspended
    case .пусто: .blank
    case .закрыто: .stopped
    default: nil
    }
    let двеЧасти = режим == .смена || режим == .пауза
    let сАрхивом = (потеря != nil && режим != .безАрхива) || двеЧасти || режим == .приОжидании || режим == .безКадров || режим == .безЗвука || режим == .тишина || режим == .нетХвоста
    var каталогМеню: URL?
    defer { if let каталогМеню { try? FileManager.default.removeItem(at: каталогМеню) } }
    let архив = режим == .сбойАрхива ? try СборкаРепетиции(каталог: каталог) : nil
    defer { if архив != nil { try? FileManager.default.removeItem(at: каталог) } }
    var принято = 0
    let занято = каталог.appendingPathComponent("0.plist")
    if режим == .сбойАрхива { try Data([77]).write(to: занято, options: .withoutOverwriting) }
    var файлы: [URL] = []
    var сцены: [ЗаписьЭфира.Сцена] = []
    defer { for файл in файлы { try? FileManager.default.removeItem(at: файл) } }
    var остановок = 0
    окно.добавитьЗапись(в: меню, русский: true) { адрес, стоп in
        файлы.append(адрес)
        #expect((окно.архивЗаписи != nil) == сАрхивом)
        if файлы.count == 1, сАрхивом { каталогМеню = адрес.deletingPathExtension() }
        сцены.append(окно.сценаЗаписи)
        let источник = try JSONDecoder().decode(ИсточникЭфира.self,
            from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
        let канал = AsyncStream<ПриёмЭфира.Событие>.makeStream()
        let приём = try ПриёмЭфира(источник: источник, открытие: Int64(сцены.count * 1600), шкала: 48000, глубина: 3) {
            канал.continuation.yield($0)
        }
        let сдвиг: Int64 = сцены.count == 2 ? 50_000_000 : 0
        let новый = режим == .пауза && сцены.count == 2
        let сеанс = СеансЭфира(приём: приём, пуск: {
            var времена: [Int64] = [1_000_000_001,1_033_333_334]
            if режим == .сбойАрхива || режим == .нетХвоста { времена.append(1_066_666_667) }
            for t in времена {
                let время = CMTime(value: t + сдвиг, timescale: 1_000_000_000)
                try растр(новый ? 99 : 77, время, срок: .invalid).withUnsafeSampleBuffer { s in
                    отметитьКадр(s)
                    приём.доставить(s, .screen)
                }
                if режим == .нетХвоста && t != времена.first { continue }
                try блок(новый ? 22 : 11, время).withUnsafeSampleBuffer { приём.доставить($0, .microphone) }
            }
        }, стоп: { остановок += 1 })
        try await окно.вести(сеанс, адрес, ширина: 64, высота: 64, графы: графы, канал: канал, стоп: стоп, архив: архив) {
            switch режим {
            case .пауза:
                if сцены.count == 1 {
                    let пункт = меню.item(withTitle: "Приостановить запись")!
                    let действие = пункт.action!
                    let начало = ContinuousClock.now
                    let отправлено = NSApp.sendAction(действие, to: пункт.target, from: пункт)
                    let закрыто = приём.буферы.закрыто
                    print("пауза меню", начало.duration(to: .now), закрыто)
                    #expect(отправлено)
                    #expect(закрыто)
                    меню.performActionForItem(at: меню.indexOfItem(withTitle: "Продолжить запись"))
                } else {
                    меню.performActionForItem(at: меню.indexOfItem(withTitle: "Остановить запись"))
                }
            case .сбойАрхива:
                принято += 1
                if принято == 2 { меню.performActionForItem(at: меню.indexOfItem(withTitle: "Остановить запись")) }
            case .смена, .отменаСмены:
                if сцены.count == 1 {
                    let пункт = меню.item(withTitle: "Сцена «Холст»")!
                    let доступно = окно.validateMenuItem(пункт)
                    #expect(доступно)
                    меню.performActionForItem(at: доступно ? меню.index(of: пункт) : меню.indexOfItem(withTitle: "Остановить запись"))
                    if режим == .отменаСмены {
                        меню.performActionForItem(at: меню.indexOfItem(withTitle: "Остановить запись"))
                    }
                } else {
                    меню.performActionForItem(at: меню.indexOfItem(withTitle: "Остановить запись"))
                }
            case .меню: меню.performActionForItem(at: меню.indexOfItem(withTitle: "Остановить запись"))
            case .безАрхива, .скрыто, .пусто, .закрыто:
                do {
                    let t = CMTime(value: 32, timescale: 30)
                    try растр(99, t).withUnsafeSampleBuffer {
                        отметитьКадр($0, try #require(потеря))
                        приём.доставить($0, .screen)
                    }
                } catch { Issue.record(error); приём.остановка(error) }
            case .сразу: приём.остановка(CocoaError(.fileReadUnknown))
            case .тишина, .нетХвоста:
                Task { @MainActor in
                    try await Task.sleep(for: .seconds(2))
                    if !приём.буферы.закрыто { приём.остановка(CocoaError(.fileReadUnknown)) }
                }
            case .безКадров, .безЗвука:
                do {
                    for i in 2..<6 {
                        let t = CMTime(value: Int64(30 + i), timescale: 30)
                        if режим == .безКадров {
                            try блок(22, t).withUnsafeSampleBuffer { приём.доставить($0, .microphone) }
                        } else {
                            try растр(99, t).withUnsafeSampleBuffer {
                                отметитьКадр($0)
                                приём.доставить($0, .screen)
                            }
                        }
                    }
                    #expect(приём.буферы.закрыто)
                    #expect(приём.буферы.причинаОстановки as? БуферыЭфира.Ошибка == .переполнение)
                } catch {
                    Issue.record(error)
                    приём.остановка(error)
                }
            case .приОжидании:
                Task.detached {
                    await Task.yield()
                    приём.остановка(CocoaError(.fileReadUnknown))
                }
            }
        }
    }
    меню.performActionForItem(at: меню.indexOfItem(withTitle: "Папка для записи…"))
    let включатель = try #require(меню.item(withTitle: "Сохранять архив без потерь"))
    #expect(окно.validateMenuItem(включатель) && включатель.state == .off)
    if сАрхивом {
        меню.performActionForItem(at: меню.index(of: включатель))
        #expect(окно.validateMenuItem(включатель) && включатель.state == .on)
    }
    if режим == .сразу {
        меню.performActionForItem(at: меню.indexOfItem(withTitle: "Сцена «Холст»"))
        #expect(окно.сценаЗаписи == .холст)
    }
    меню.performActionForItem(at: меню.indexOfItem(withTitle: "Начать запись"))
    let задача = try #require(окно.запись)
    if режим == .меню || двеЧасти || режим == .отменаСмены {
        try await задача.value
        #expect(ошибки.isEmpty)
    } else if потеря != nil {
        await #expect(throws: ИсточникЭфира.Ошибка.отказ) { try await задача.value }
        #expect(ошибки == [(ИсточникЭфира.Ошибка.отказ as NSError).code])
    } else if режим == .сбойАрхива {
        await #expect(throws: CocoaError.self) { try await задача.value }
        #expect(ошибки == [CocoaError.fileWriteFileExists.rawValue])
        #expect(try Data(contentsOf: занято) == Data([77]))
        #expect(!FileManager.default.fileExists(atPath: каталог.appendingPathComponent("1.plist").path))
        #expect(принято == 2)
    } else if режим == .тишина || режим == .нетХвоста {
        await #expect(throws: POSIXError.self) { try await задача.value }
        #expect(ошибки == [Int(POSIXErrorCode.ETIMEDOUT.rawValue)])
    } else if режим == .безКадров || режим == .безЗвука {
        await #expect(throws: БуферыЭфира.Ошибка.переполнение) { try await задача.value }
        #expect(ошибки == [(БуферыЭфира.Ошибка.переполнение as NSError).code])
    } else {
        await #expect(throws: CocoaError.self) { try await задача.value }
        #expect(ошибки == [CocoaError.fileReadUnknown.rawValue])
    }
    #expect(остановок == (двеЧасти ? 2 : 1))
    if режим == .смена { #expect(сцены == [.диалог, .холст]) }
    if режим == .отменаСмены { #expect(сцены == [.диалог]) }
    #expect(Set(файлы).count == остановок)
    if сАрхивом {
        let каталог = try #require(файлы.first?.deletingPathExtension())
        var метки = [Int64]()
        try ЧастиРепетиции.воспроизвести(из: каталог, стыки: кодСтыков.get(), шкала: кодШкалы.get(),
            размер: кодРазмера.get(), переходы: { смены in
                let конец = режим == .смена ? "холст" : "диалог"
                #expect(смены.map(\.сцена) == (двеЧасти ? ["диалог", "пауза", конец] : потеря != nil ? ["диалог", "пауза"] : ["диалог"]))
            }) { пакет in
                метки.append(пакет.метка.value)
                if пакет.метка.value == 1600 {
                    #expect(пакет.кадр == Data(Array(repeating: [UInt8(0),0,0,255], count: 4096).joined()))
                    #expect(пакет.звук == Data(count: потеря != nil ? 3200 : 1600))
                } else {
                    let после = режим == .пауза && пакет.метка.value == 2400
                    #expect(пакет.кадр.first == (после ? 99 : 77))
                    #expect(пакет.звук.first == (после ? 22 : 11))
                }
            }
        #expect(метки == (двеЧасти ? [0,1600,2400] : потеря != nil ? [0,1600] : [0]))
    }
    for адрес in файлы {
        let файл = AVURLAsset(url: адрес)
        let срок = CMTime(value: (режим == .сбойАрхива || потеря != nil) ? 2 : 1, timescale: 30)
        let (видео, звук, _, _) = try await дорожкиЗаписи(файл, срок)
        if потеря != nil {
            try await проверитьКонецОкна(файл, видео[0])
            let pcm = try await прочитатьPCM(файл, звук[0])
            let речь = [Int16](repeating: 11, count: 1600).withUnsafeBytes { Data($0) }
            #expect(pcm == речь + Data(count: 3200))
        }
    }
}

@available(macOS 26, *)
@Test func разрывНаносекунд() throws {
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let выход = OSAllocatedUnfairLock(initialState: [ПриёмЭфира.Событие]())
    let приём = try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000, глубина: 4) { событие in
        выход.withLock { $0.append(событие) }
    }
    for нс: Int64 in [1_000_000_001, 1_033_354_167, 1_033_333_334] {
        let t = CMTime(value: нс, timescale: 1_000_000_000)
        try блок(11, t).withUnsafeSampleBuffer { s in
            приём.доставить(s, .microphone)
            #expect(s.presentationTimeStamp == t)
        }
    }
    let неточно = CMTime(value: 1_000_000_001, timescale: 1_000_000_000).convertScale(48000, method: .default)
    try блок(11, неточно).withUnsafeSampleBuffer { приём.доставить($0, .microphone) }
    let события = выход.withLock { $0 }
    try #require(события.count == 4)
    guard case .пропуск(.microphone, _) = события[3] else {
        Issue.record("Принята ранее округлённая метка")
        return
    }
    var история = try ДоставкаКадра(выпуск: кодДоставки.get(), начало: 48000)
    try приём.буферы.подтвердить(события[0], в: &история, шкала: 48000)
    #expect(throws: ДоставкаКадра.Ошибка.разрыв) {
        try приём.буферы.подтвердить(события[1], в: &история, шкала: 48000)
    }
    try приём.буферы.подтвердить(события[2], в: &история, шкала: 48000)
}

@available(macOS 26, *)
@Test(arguments: [SCFrameStatus.suspended, .blank, .stopped]) func неподвижноеОкно(_ потеря: SCFrameStatus) throws {
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let выход = OSAllocatedUnfairLock(initialState: [ПриёмЭфира.Событие]())
    let приём = try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000, глубина: 4) { событие in
        выход.withLock { $0.append(событие) }
    }
    let статусы: [SCFrameStatus] = [.idle, .complete, .idle, .idle, потеря, .idle, .complete]
    for (i, статус) in статусы.enumerated() {
        let t = CMTime(value: Int64(i + 1), timescale: 30)
        try растр(77, t, срок: .invalid).withUnsafeSampleBuffer { s in
            отметитьКадр(s, статус)
            приём.доставить(s, .screen)
        }
    }
    try блок(11, CMTime(value: 8, timescale: 30)).withUnsafeSampleBuffer {
        приём.доставить($0, .microphone)
    }
    #expect(приём.буферы.закрыто)
    #expect(приём.буферы.причинаОстановки != nil)
    let события = выход.withLock { $0 }
    try #require(события.count == 8)
    guard case .остановка = события[4], case .послеОстановки = события[6],
          case .послеОстановки = события[7] else {
        Issue.record("Источник должен закрыться до следующей доставки")
        return
    }
    let принято = события.map { событие in
        if case .данные(.кадр, _, 1) = событие { return true }
        return false
    }
    #expect(принято == [false, true, true, true, false, false, false, false])
}

@available(macOS 26, *)
@MainActor @Test func ошибкаЗаписиИзМеню() async throws {
    _ = NSApplication.shared
    var ошибки: [Int] = []
    let окно = ОкноРепетиции(выбрать: { nil }, показать: { _ in },
        папка: { FileManager.default.temporaryDirectory })
    окно.ошибкаЗаписи = { ошибки.append(($0 as NSError).code) }
    let меню = NSMenu()
    окно.подключить(в: меню, русский: true)
    окно.добавитьЗапись(в: меню, русский: true) { _, _ in throw CocoaError(.fileWriteOutOfSpace) }
    меню.performActionForItem(at: меню.indexOfItem(withTitle: "Папка для записи…"))
    let пуск = меню.indexOfItem(withTitle: "Начать запись")
    меню.performActionForItem(at: пуск)
    let задача = try #require(окно.запись)
    await #expect(throws: CocoaError.self) { try await задача.value }
    #expect(ошибки == [CocoaError.fileWriteOutOfSpace.rawValue])
    #expect(окно.validateMenuItem(меню.items[пуск]))
    окно.добавитьЗапись(в: меню, русский: true) { _, _ in throw CancellationError() }
    меню.performActionForItem(at: пуск)
    let отмена = try #require(окно.запись)
    await #expect(throws: CancellationError.self) { try await отмена.value }
    #expect(ошибки.count == 1)
}

@available(macOS 26, *)
@Test func заставкаСтыка() throws {
    let графы = try графыПары.get()
    let стык = try графы.совместить(ноль: 3200, было: 4800, от: 5533, до: 7133)
    let адрес = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: адрес) }
    let архив = try графы.заставка(стык.пауза, ширина: 64, высота: 64, частота: 48000)
    try архив.записать(в: адрес)
    let копия = try АрхивРепетиции.прочитать(из: адрес)
    var число = 0
    let переходы = try копия.воспроизвести(выпускШкалы.get(), выпускРазмера.get()) { пакет in
        число += 1
        #expect(пакет.метка == .zero)
        #expect(пакет.длительность == CMTime(value: 733, timescale: 48000))
        #expect(пакет.звук == Data(count: 1466))
        #expect(пакет.кадр == Data(Array(repeating: [UInt8(0),0,0,255], count: 4096).joined()))
    }
    #expect(число == 1 && переходы.count == 1 && переходы.first?.сцена == "пауза")
    #expect(throws: ЗаписьЭфира.Ошибка.self) {
        _ = try графы.заставка(0..<0, ширина: 64, высота: 64, частота: 48000)
    }
}

@available(macOS 26, *)
@Test func общийАрхивСцен() throws {
    let графы = try графыПары.get()
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    var части = try ЧастиРепетиции(каталог: каталог)
    defer { try? FileManager.default.removeItem(at: каталог) }
    let диалог = АрхивРепетиции(ширина: 2, высота: 2, частота: 48000, формат: "BGRA-PCM16LE-mono-2",
        отсчёты: [1600], шкала: Data(#"[[],1600,[[0,1600,"диалог"]]]"#.utf8), пакеты: Data(repeating: 77, count: 3216))
    let холст = АрхивРепетиции(ширина: 2, высота: 2, частота: 48000, формат: "BGRA-PCM16LE-mono-2",
        отсчёты: [1600], шкала: Data(#"[[],1600,[[0,1600,"холст"]]]"#.utf8), пакеты: Data(repeating: 88, count: 3216))
    try части.добавитьСцену(диалог, ноль: 3200, от: 3200, до: 4800, графы: графы)
    #expect(throws: CocoaError.self) {
        try части.добавитьСцену(холст, ноль: 3201, от: 5533, до: 7133, графы: графы)
    }
    #expect(throws: CocoaError.self) {
        try части.добавитьСцену(холст, ноль: 3200, от: 4799, до: 6399, графы: графы)
    }
    try части.добавитьСцену(холст, ноль: 3200, от: 5533, до: 7133, графы: графы)
    try части.завершить(конец: 3933, выпуск: кодСтыков.get())
    var время = [Int64]()
    var данные = Data()
    try ЧастиРепетиции.воспроизвести(из: каталог, стыки: кодСтыков.get(), шкала: кодШкалы.get(),
        размер: кодРазмера.get(), переходы: { границы in
            #expect(границы.map(\.время) == [0,1600,2333])
            #expect(границы.map(\.сцена) == ["диалог","пауза","холст"])
        }) { пакет in
            время.append(пакет.метка.value)
            данные.append(пакет.кадр)
            данные.append(пакет.звук)
        }
    #expect(время == [0,1600,2333])
    let чёрный = Data(Array(repeating: [UInt8(0),0,0,255], count: 4).joined())
    #expect(данные == диалог.пакеты + чёрный + Data(count: 1466) + холст.пакеты)
}

@available(macOS 26, *)
@Test func сжатиеЧастиFullHD() throws {
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    var части = try ЧастиРепетиции(каталог: каталог)
    defer { try? FileManager.default.removeItem(at: каталог) }
    var кадр = Data(repeating: 77, count: 1920 * 1080 * 4)
    кадр[кадр.count / 2] = 123
    let звук = Data(repeating: 11, count: 3200)
    let часть = АрхивРепетиции(ширина: 1920, высота: 1080, частота: 48000, формат: "BGRA-PCM16LE-mono-2",
        отсчёты: [1600], шкала: Data(#"[[],1600,[[0,1600,"диалог"]]]"#.utf8), пакеты: кадр + звук)
    let исходный = try часть.упаковать()
    let старт = ContinuousClock.now
    try части.записать(часть, от: 0, до: 1600)
    let время = старт.duration(to: .now)
    try части.завершить(конец: 1600, выпуск: кодСтыков.get())
    let путь = каталог.appendingPathComponent("0.plist")
    let размер = try Data(contentsOf: путь).count
    print("peak FullHD archive", исходный.count, размер, время)
    #expect(размер < исходный.count)
    func проверить() throws {
        var число = 0
        try ЧастиРепетиции.воспроизвести(из: каталог, стыки: кодСтыков.get(), шкала: кодШкалы.get(),
            размер: кодРазмера.get()) { пакет in
            число += 1
            #expect(пакет.кадр == кадр && пакет.звук == звук)
        }
        #expect(число == 1)
    }
    try проверить()
    try подменить(путь)
    #expect(throws: CocoaError(.fileReadCorruptFile)) { try проверить() }
}

@available(macOS 26, *)
@Test func частьБезСжатия() throws {
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    var части = try ЧастиРепетиции(каталог: каталог)
    defer { try? FileManager.default.removeItem(at: каталог) }
    let часть = АрхивРепетиции(ширина: 1, высота: 1, частота: 48000, формат: "BGRA-PCM16LE-mono-2",
        отсчёты: [1], шкала: Data(#"[[],1,[[0,1,"холст"]]]"#.utf8), пакеты: Data([1,2,3,255,4,5]))
    try части.записать(часть, от: 0, до: 1)
    try части.завершить(конец: 1, выпуск: кодСтыков.get())
    let файл = try Data(contentsOf: каталог.appendingPathComponent("0.plist"))
    #expect(файл == (try часть.упаковать()))
    var итог = Data()
    try ЧастиРепетиции.воспроизвести(из: каталог, стыки: кодСтыков.get(), шкала: кодШкалы.get(),
        размер: кодРазмера.get()) { пакет in
        итог.append(пакет.кадр)
        итог.append(пакет.звук)
    }
    #expect(итог == часть.пакеты)
}

@available(macOS 26, *)
private func измеритьЦвет(_ p: CVPixelBuffer) throws -> (Int, Int) {
    try #require(CVPixelBufferLockBaseAddress(p, .readOnly) == 0)
    defer { CVPixelBufferUnlockBaseAddress(p, .readOnly) }
    let база = try #require(CVPixelBufferGetBaseAddress(p))
    let значение = Int(база.load(as: UInt8.self))
    var разброс = 0
    for y in 0..<CVPixelBufferGetHeight(p) {
        let строка = база.advanced(by: y * CVPixelBufferGetBytesPerRow(p))
        for x in 0..<CVPixelBufferGetWidth(p) {
            for канал in 0..<3 {
                let цвет = строка.load(fromByteOffset: x * 4 + канал, as: UInt8.self)
                разброс = max(разброс, abs(Int(цвет) - значение))
            }
        }
    }
    return (значение, разброс)
}

@available(macOS 26, *)
private func проверитьДлительности(_ файл: AVURLAsset, _ дорожка: AVAssetTrack, _ сроки: [Int64]) async throws {
    let поток = try AVAssetReader(asset: файл)
    let пакеты = поток.outputProvider(for: AVAssetReaderTrackOutput(track: дорожка, outputSettings: nil))
    try поток.start()
    var длительности = [CMTime]()
    while let пакет = try await пакеты.next() {
        пакет.withUnsafeSampleBuffer { s in
            if s.numSamples == 0 {
                #expect(s.dataBuffer == nil && s.duration == .zero)
            } else {
                длительности.append(s.duration)
            }
        }
    }
    #expect(поток.status == .completed)
    #expect(длительности == сроки.map { CMTime(value: $0, timescale: 48000) })
}

@available(macOS 26, *)
@Test func отказДатаграммы() throws {
    let петля = try ПетляЭфира()
    #expect(throws: POSIXError(.EMSGSIZE)) { try петля.отправить(Data(count: 65536)) }
    #expect(throws: POSIXError(.ETIMEDOUT)) { try петля.прочитать(байтов: 1, ожиданиеМС: 0) }
    let блок = try ПетляЭфира.кодировать(Data(repeating: 77, count: 32), 1600)
    for размер in [31,33] {
        #expect(try петля.отправить(блок) == .принято)
        #expect(throws: POSIXError(.EBADMSG)) { try петля.прочитать(байтов: размер, ожиданиеМС: 1000) }
    }
}

@available(macOS 26, *)
@Test func сборкаПары1080() throws {
    let графы = try ПетляЭфира.Фрагменты(порция: графыПары.get().порцияПаузы,
        стык: ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "стык-датаграмм.fuma", Data())), ёмкость: 8192, пределБлока: 1920 * 1080 * 4 + 3200)
    var образец = Data(repeating: 77, count: 1920 * 1080 * 4)
    образец.append(Data(repeating: 11, count: 3200))
    let пакет = try ПетляЭфира.кодировать(образец, 3200)
    let части = try графы.разделить(пакет)
    try #require(части.count >= 3)
    let петля = try ПетляЭфира()
    for часть in части { try #require(петля.отправить(часть) == .принято) }
    let итог = try петля.собрать(графы, метка: 3200, байтов: образец.count, ожиданиеМС: 1000)
    #expect(итог == образец)
    print("loopback HD", образец.count, пакет.count, части.count)
    var подмена = части[0]
    withUnsafeBytes(of: Int64.max.bigEndian) { подмена.replaceSubrange(8..<16, with: $0) }
    try #require(петля.отправить(подмена) == .принято)
    #expect(throws: POSIXError(.EMSGSIZE)) {
        try петля.собрать(графы, метка: 3200, байтов: образец.count, ожиданиеМС: 1000)
    }
    for вариант in [[части[0], части[2]], [части[0], части[0]], [части[1]]] {
        let канал = try ПетляЭфира()
        for часть in вариант { try #require(канал.отправить(часть) == .принято) }
        #expect(throws: POSIXError(.EBADMSG)) {
            try канал.собрать(графы, метка: 3200, байтов: образец.count, ожиданиеМС: 1000)
        }
    }
    try #require(петля.отправить(части[0]) == .принято)
    #expect(throws: POSIXError(.ETIMEDOUT)) {
        try петля.собрать(графы, метка: 3200, байтов: образец.count, ожиданиеМС: 100)
    }
}

@available(macOS 26, *)
@Test func отзывПлотногоКадра() async throws {
    let части = try ПетляЭфира.Фрагменты(порция: графыПары.get().порцияПаузы,
        стык: ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "стык-датаграмм.fuma", Data())),
        ёмкость: 8192, пределБлока: 1920 * 1080 * 4 + 3200)
    var кадр = Data(repeating: 77, count: Int(части.пределБлока))
    кадр.withUnsafeMutableBytes { p in
        let пиксели = p.bindMemory(to: UInt32.self)
        for i in 0..<262144 { пиксели[i] = 0xff000000 | UInt32(i) }
    }
    let петля = try ПетляЭфира()
    let блок = try петля.подготовить(части, данные: кадр, начало: 2)
    try #require(блок.count > 1048576)
    let снимок = СнимокУправления(выбор: (1,"A"), сейчас: (1,"A"), начало: 2, конец: 8,
                                  подтверждено: 8, учтено: 3, издано: 3, изменения: [])
    let журнал = try ЖурналВыдачи(снимок, буферы: БуферыЭфира(глубина: 1), команды: КомандыЭфира())
    let очередь = try ГоловаЭфира(журнал: журнал, графы: графыВыдачи.get(), сцена: 2, подключение: 3,
        номер: 4, данные: блок, живойЭфир: true, разрешено: true)
    let ключ: [Int64] = [1,2,3,4,2,8]
    let отзыв = AsyncStream<Duration>.makeStream()
    let вызван = OSAllocatedUnfairLock(initialState: false)
    try await очередь.передать(ключ, попытка: 1) { данные in
        вызван.withLock { $0 = true }
        let старт = ContinuousClock.now
        DispatchQueue.global().async {
            очередь.отозватьВыход()
            отзыв.continuation.yield(старт.duration(to: .now))
            отзыв.continuation.finish()
        }
        let ответ = try петля.отправитьЧасти(данные, ёмкость: части.ёмкость)
        print("dense send", данные.count, старт.duration(to: .now))
        return ответ
    }
    try #require(вызван.withLock { $0 })
    var время = отзыв.stream.makeAsyncIterator()
    let задержка = await время.next()
    print("dense revoke", try #require(задержка))
    try await очередь.передать(ключ, попытка: 2) { _ in
        Issue.record("Повторная выдача после отзыва")
        return .принято
    }
    let итог = try петля.собрать(части, метка: 2, байтов: кадр.count, ожиданиеМС: 1000)
    #expect(итог == кадр)
}

enum ИсходПередачи: CaseIterable, Sendable { case частично, отказ, обрыв, сегменты, переполнение, запрет, подмена }

@available(macOS 26, *)
@Test(.serialized, arguments: ИсходПередачи.allCases) func обрывВыхода(исход: ИсходПередачи) async throws {
    let адрес = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mov")
    defer { try? FileManager.default.removeItem(at: адрес) }
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let канал = AsyncStream<ПриёмЭфира.Событие>.makeStream()
    let ключ = ПриёмЭфира.КлючСтенда(открытие: 1600, сцена: 2, профиль: 2, попытка: 3)
    let приём = try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000, глубина: 4, стенд: ключ) {
        канал.continuation.yield($0)
    }
    for i in 0...3 {
        let t = CMTime(value: Int64(i + 2), timescale: 30)
        try растр(UInt8(i + 1), t, срок: .invalid).withUnsafeSampleBuffer { s in
            отметитьКадр(s)
            приём.доставить(s, .screen)
        }
        try блок(Int16(i + 1), t).withUnsafeSampleBuffer { приём.доставить($0, .microphone) }
    }
    канал.continuation.finish()
    let вызовы = OSAllocatedUnfairLock(initialState: 0)
    var выход = try ЗаписьЭфира.Выход(графы: графыВыдачи.get(), сцена: .диалог, версия: 2, подключение: 3,
        живойЭфир: true, разрешено: исход != .запрет, кодировать: ПетляЭфира.кодировать, приём: { _ in
            let номер = вызовы.withLock { n in n += 1; return n }
            guard номер == (исход == .отказ ? 1 : 3) else { return .принято }
            if исход == .обрыв { throw POSIXError(.EPIPE) }
            return исход == .отказ ? .отказ : .частично
        })
    let проверка = исход == .сегменты || исход == .переполнение || исход == .запрет || исход == .подмена
    if проверка {
        let части = try частиСегмента.get()
        let профиль = ПетляЭфира.Фрагменты(порция: части.порция, стык: части.стык, ёмкость: части.ёмкость,
            пределБлока: исход == .переполнение ? 1 : части.пределБлока)
        let владелец = исход == .подмена
            ? try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000, стенд: ключ) { _ in }
            : приём
        let разрешённый = try владелец.открытьСегменты(планСтенда.get(), части: профиль, запрос: ключ, разрешение: ключ)
        выход.стенд = try #require(разрешённый)
    }
    do {
        try await ЗаписьЭфира.вести(адрес, ширина: 64, высота: 64, графы: графыПары.get(),
            сцена: .диалог, приём: приём, события: канал.stream, архив: nil, выход: выход) {}
        #expect(исход == .сегменты)
    } catch let ошибка as POSIXError {
        #expect(ошибка.code == .EPIPE && исход == .обрыв || ошибка.code == .EMSGSIZE && исход == .переполнение)
    } catch ЗаписьЭфира.Ошибка.запись {
        #expect(исход == .запрет || исход == .подмена || исход == .частично || исход == .отказ)
    }
    #expect(вызовы.withLock { $0 } == (проверка ? 0 : (исход == .отказ ? 1 : 3)))
    if let стенд = выход.стенд {
        if исход == .сегменты {
            try #require(стенд.число >= 2)
            var данные = Data()
            for _ in 0..<стенд.число { данные.append(try стенд.прочитать()) }
            let копия = адрес.deletingPathExtension().appendingPathExtension("mp4")
            defer { try? FileManager.default.removeItem(at: копия) }
            try данные.write(to: копия, options: .withoutOverwriting)
            let видео = try await AVURLAsset(url: копия).loadTracks(withMediaType: .video)
            let дорожка = try #require(видео.first)
            let диапазон = try await дорожка.load(.timeRange)
            #expect(диапазон.duration == CMTime(value: 3, timescale: 30))
        } else { #expect(стенд.число == 0) }
    }
    let файл = AVURLAsset(url: адрес)
    let (_, звук, _, _) = try await дорожкиЗаписи(файл, CMTime(value: 3, timescale: 30))
    let pcm = try await прочитатьPCM(файл, звук[0])
    let образец: [Int16] = (1...3).flatMap { Array(repeating: Int16($0), count: 1600) }
    #expect(pcm == образец.withUnsafeBytes { Data($0) })
}

private let планСтенда = Result {
    try ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "план-подключения.fuma", Data()))
}

@available(macOS 26, *)
@Test func однократноеОткрытие() async throws {
    let граф = try планСтенда.get()
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let ключ = ПриёмЭфира.КлючСтенда(открытие: 1600, сцена: 2, профиль: 1, попытка: 3)
    func канал(_ пример: Bool = true) throws -> ПриёмЭфира {
        try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000, стенд: пример ? ключ : nil) { _ in }
    }
    let чужой = ПриёмЭфира.КлючСтенда(открытие: 1601, сцена: 2, профиль: 1, попытка: 3)
    let приём = try канал()
    let замена = ПриёмЭфира.КлючСтенда(открытие: 1600, сцена: 8, профиль: 1, попытка: 3)
    #expect(try приём.открытьСтенд(граф, запрос: замена, разрешение: замена) == nil)
    #expect(try приём.открытьСтенд(граф, запрос: чужой, разрешение: чужой) == nil)
    #expect(try приём.открытьСтенд(граф, запрос: ключ, разрешение: чужой) == nil)
    let закрытый = try канал()
    закрытый.буферы.закрыть()
    let смена = try канал()
    смена.команды.опубликовать(номер: 2, время: 1700, сейчас: (1600,"B"))
    for отказ in [закрытый, смена, try канал(false)] {
        #expect(try отказ.открытьСтенд(граф, запрос: ключ, разрешение: ключ) == nil)
    }
    let число = try await withThrowingTaskGroup(of: Bool.self) { группа in
        for _ in 0..<2 {
            группа.addTask { try приём.открытьСтенд(граф, запрос: ключ, разрешение: ключ) != nil }
        }
        var n = 0
        for try await открыт in группа where открыт { n += 1 }
        return n
    }
    #expect(число == 1)
    #expect(try приём.открытьСтенд(граф, запрос: ключ, разрешение: ключ) == nil)
}

@available(macOS 26, *)
private let частиСегмента = Result {
    try ПетляЭфира.Фрагменты(порция: графыПары.get().порцияПаузы,
        стык: ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "стык-датаграмм.fuma", Data())),
        ёмкость: 8192, пределБлока: 131077)
}

@available(macOS 26, *)
@Test func крупныйСегмент() throws {
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let ключ = ПриёмЭфира.КлючСтенда(открытие: 1600, сцена: 2, профиль: 2, попытка: 3)
    let приём = try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000, стенд: ключ) { _ in }
    let выход = try приём.открытьСегменты(планСтенда.get(), части: частиСегмента.get(), запрос: ключ, разрешение: ключ)
    let стенд = try #require(выход)
    for n in [65508, 131077] {
        let данные = Data((0..<n).map { UInt8(truncatingIfNeeded: $0 ^ ($0 >> 8)) })
        стенд.отправить(данные)
        try стенд.проверить()
        let копия = try стенд.прочитать()
        #expect(копия == данные)
    }
    #expect(стенд.число == 2)
    стенд.отправить(Data(repeating: 0, count: 131078))
    #expect(throws: POSIXError(.EMSGSIZE)) { try стенд.проверить() }
    стенд.отправить(Data([1]))
    #expect(стенд.число == 2)
}

enum ОтзывСегмента: CaseIterable, Sendable { case нет, стоп, смена }

@available(macOS 26, *)
@Test(.serialized, arguments: ОтзывСегмента.allCases) func сегментДоЗавершения(_ отзыв: ОтзывСегмента) async throws {
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let ключ = ПриёмЭфира.КлючСтенда(открытие: 1600, сцена: 2, профиль: 2, попытка: 3)
    let приём = try ПриёмЭфира(источник: источник, открытие: 1600, шкала: 48000, стенд: ключ) { _ in }
    let выход = try приём.открытьСегменты(планСтенда.get(), части: частиСегмента.get(), запрос: ключ, разрешение: ключ)
    let стенд = try #require(выход)
    let поток = try СегментыЭфира(ширина: 64, высота: 64, частота: 48000, стенд: стенд)
    var принято = [Data]()
    func получить() throws -> [Data] {
        let число = стенд.число
        while принято.count < число { принято.append(try стенд.прочитать()) }
        return принято
    }
    defer { поток.отменить() }
    for i in 0..<90 {
        let t = CMTime(value: Int64(i), timescale: 30)
        try await поток.добавить(растр(UInt8(77 + i), t), блок(i == 6 || i == 89 ? 16000 : 0, t))
    }
    let снимок = try получить()
    print("fMP4", снимок.map(\.count))
    try #require(снимок.count >= 2)
    try await проверитьСегменты(снимок[0] + снимок[1], кадров: 15)
    if отзыв == .смена { приём.команды.опубликовать(номер: 2, время: 145600, сейчас: (1600,"B")) }
    if отзыв == .стоп { приём.буферы.закрыть() }
    let доЗавершения = стенд.число
    try await поток.завершить()
    let весь = try получить()
    if отзыв != .нет {
        #expect(весь.count == доЗавершения)
        #expect(throws: POSIXError(.ETIMEDOUT)) { try стенд.прочитать(ожиданиеМС: 30) }
        return
    }
    try #require(весь.count > снимок.count)
    try await проверитьСегменты(весь.reduce(into: Data()) { $0.append($1) }, кадров: 90)
    try await проверитьПоказ(весь)
}

@available(macOS 26, *)
private func проверитьСегменты(_ пакет: Data, кадров ожидается: Int, шкала: Bool = false) async throws {
    let итог = try await декодироватьЧасть(пакет, от: ШкалаПриёма(), шкала: шкала)
    итог.проверить(ожидается)
}

private struct ШкалаПриёма {
    var сохранить = false
    var растр = [Data]()
    var pcm = Data()
    var кадры = 0, звук = 0
    var первый, последний: Int?

    func проверить(_ ожидается: Int) {
        print("fMP4 decoded", кадры, звук, первый ?? -1, последний ?? -1)
        #expect(кадры == ожидается)
        #expect(первый == 9600)
        if ожидается >= 90 { #expect(последний == ожидается * 1600 - 1) }
    }
}

@available(macOS 26, *)
private let границаПоказа = Result {
    try ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "граница-показа.fuma", Data()))
}

@available(macOS 26, *)
private let графПоказа = Result {
    try ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "готовность-показа.fuma", Data()))
}

@available(macOS 26, *)
private struct ОкноДекодирования {
    private(set) var готово = 0

    mutating func разрешить(закрыто: Bool) throws {
        let концы = (готово..<итог.кадры).map { Int64($0 + 1) * 1600 }
        let решение = try ГотовностьПоказа.получить(графПоказа.get(), от: Int64(готово) * 1600,
            концы: концы, звук: Int64(итог.звук), закрыто: закрыто)
        готово += решение.кадров
    }
    let заголовок: Data
    private var предыдущая = Data()
    private(set) var итог = ШкалаПриёма()

    init(_ заголовок: Data, сохранить: Bool = false) {
        self.заголовок = заголовок
        итог.сохранить = сохранить
    }

    mutating func принять(_ часть: Data, шкала: Bool) async throws {
        let префикс = заголовок + предыдущая
        var пропуск = ШкалаПриёма()
        if !предыдущая.isEmpty {
            let адрес = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mp4")
            defer { try? FileManager.default.removeItem(at: адрес) }
            try префикс.write(to: адрес, options: .withoutOverwriting)
            let файл = AVURLAsset(url: адрес)
            func длина(_ тип: AVMediaType, _ частота: CMTimeScale) async throws -> Int {
                let дорожки = try await файл.loadTracks(withMediaType: тип)
                let дорожка = try #require(дорожки.first)
                let время = try await дорожка.load(.timeRange).duration
                let метка = время.convertScale(частота, method: .default)
                try #require(метка.isNumeric && метка == время && метка.value >= 0)
                return Int(метка.value)
            }
            пропуск.кадры = try await длина(.video, 30)
            пропуск.звук = try await длина(.audio, 48000)
        }
        итог = try await декодироватьЧасть(префикс + часть, от: итог, шкала: шкала, пропуск: пропуск)
        предыдущая = часть
        try разрешить(закрыто: false)
    }
}

@available(macOS 26, *)
private func декодироватьЧасть(_ пакет: Data, от начало: ШкалаПриёма, шкала: Bool, пропуск: ШкалаПриёма = .init()) async throws -> ШкалаПриёма {
    let адрес = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mp4")
    defer { try? FileManager.default.removeItem(at: адрес) }
    try пакет.write(to: адрес, options: .withoutOverwriting)
    let файл = AVURLAsset(url: адрес)
    let видео = try await файл.loadTracks(withMediaType: .video)
    let аудио = try await файл.loadTracks(withMediaType: .audio)
    try #require(видео.count == 1 && аудио.count == 1)
    let v = try await видео[0].load(.formatDescriptions)
    let a = try await аудио[0].load(.formatDescriptions)
    #expect(v.first?.mediaSubType.rawValue == kCMVideoCodecType_H264)
    #expect(a.first?.mediaSubType.rawValue == kAudioFormatMPEG4AAC)
    let чтение = try AVAssetReader(asset: файл)
    let кадры = чтение.outputProvider(for: AVAssetReaderTrackOutput(track: видео[0],
        outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]))
    let звук = чтение.outputProvider(for: AVAssetReaderTrackOutput(track: аудио[0],
        outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM, AVLinearPCMBitDepthKey: 16,
                         AVLinearPCMIsFloatKey: false, AVLinearPCMIsNonInterleaved: false]))
    try чтение.start()
    var итог = начало
    итог.растр = []
    итог.pcm = Data()
    var кадров = 0, отсчётов = 0
    while let кадр = try await кадры.next() {
        try кадр.withUnsafeSampleBuffer { s in
            try #require(s.presentationTimeStamp == CMTime(value: Int64(кадров), timescale: 30))
            кадров += 1
            if кадров <= пропуск.кадры { return }
            let b = try #require(s.imageBuffer)
            try #require(CVPixelBufferLockBaseAddress(b, .readOnly) == 0)
            defer { CVPixelBufferUnlockBaseAddress(b, .readOnly) }
            let p = try #require(CVPixelBufferGetBaseAddress(b))
            try #require(abs(Int(p.load(as: UInt8.self)) - (шкала ? Int(UInt8(truncatingIfNeeded: итог.кадры + 1)) : 77 + итог.кадры)) <= 3)
            if итог.сохранить {
                let строка = CVPixelBufferGetWidth(b) * 4
                let высота = CVPixelBufferGetHeight(b)
                var данные = Data(capacity: строка * высота)
                for y in 0..<высота {
                    данные.append(p.advanced(by: y * CVPixelBufferGetBytesPerRow(b)).assumingMemoryBound(to: UInt8.self), count: строка)
                }
                итог.растр.append(данные)
            }
            итог.кадры += 1
        }
    }
    while let часть = try await звук.next() {
        try часть.withUnsafeSampleBuffer { s in
            guard let b = s.dataBuffer else { return }
            try #require(s.presentationTimeStamp == CMTime(value: Int64(отсчётов), timescale: 48000))
            var блок = Data(count: b.dataLength)
            try блок.withUnsafeMutableBytes { try b.copyDataBytes(to: $0) }
            let пропустить = max(0, пропуск.звук - отсчётов)
            отсчётов += s.numSamples
            блок.withUnsafeBytes { p in
                let samples = p.bindMemory(to: Int16.self).dropFirst(пропустить)
                if итог.сохранить { итог.pcm.append(contentsOf: UnsafeRawBufferPointer(rebasing: p.dropFirst(min(p.count, пропустить * 2)))) }
                if итог.первый == nil, let i = samples.firstIndex(where: { $0 > 8000 }) {
                    итог.первый = итог.звук + i - samples.startIndex
                }
                if let i = samples.lastIndex(where: { $0 > 8000 }) { итог.последний = итог.звук + i - samples.startIndex }
                итог.звук += samples.count
            }
        }
    }
    try #require(кадров >= пропуск.кадры && отсчётов >= пропуск.звук)
    try #require(чтение.status == .completed)
    return итог
}

@available(macOS 26, *)
@MainActor
private func проверитьТакт(_ двигатель: AVAudioEngine, _ плеер: ПроигрывательПотока,
    _ холст: NSImageView, _ выход: AVAudioPCMBuffer, _ показано: Int, _ цвет: Int,
    _ отдано: inout [Int16], _ импульсы: inout [Int]) throws {
    try #require(try двигатель.renderOffline(1, to: выход) == .success)
    let номер = try плеер.обновить(на: холст)
    try #require(номер == показано)
    let изображение = try #require(холст.image?.cgImage(forProposedRect: nil, context: nil, hints: nil))
    let данные = try #require(изображение.dataProvider?.data) as Data
    try #require(abs(Int(данные[0]) - цвет) <= 3)
    let канал = try #require(выход.floatChannelData?[0])
    отдано.append(Int16(clamping: Int((канал[0] * 32768).rounded())))
    if канал[0] * 32768 > 8000 { импульсы.append(показано) }
    try #require(try двигатель.renderOffline(1599, to: выход) == .success)
    let хвост = try #require(выход.floatChannelData?[0])
    for i in 0..<1599 { отдано.append(Int16(clamping: Int((хвост[i] * 32768).rounded()))) }
}

@available(macOS 26, *)
@MainActor
private final class СтендПоказа {
    let двигатель = AVAudioEngine()
    let запас: ВыпускЭфира
    var сбой = false
    let плеер: ПроигрывательПотока
    let выход: AVAudioPCMBuffer
    let холст = NSImageView(frame: NSRect(x: 0, y: 0, width: 1920, height: 1080))
    var задача: Task<Void, Error>?
    var готово = 0, показано = 0, максимум = 0
    var pcm = Data()

    init() throws {
        запас = try ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "запас-показа.fuma", Data()))
        let формат = try #require(AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1))
        try двигатель.enableManualRenderingMode(.offline, format: формат, maximumFrameCount: 1600)
        выход = try #require(AVAudioPCMBuffer(pcmFormat: формат, frameCapacity: 1600))
        плеер = try ПроигрывательПотока(двигатель, ширина: 1920, высота: 1080,
            готовность: графПоказа.get(), выбор: выпускЧасов.get(),
            граница: границаПоказа.get(), мест: 45, срок: 72000)
        try двигатель.start()
    }

    func добавить(_ итог: ШкалаПриёма, всего: Int) async throws {
        if сбой { try await задача?.value }
        let концы = ((итог.кадры - итог.растр.count)..<итог.кадры).map { Int64($0 + 1) * 1600 }
        let до = try плеер.добавить(итог.растр, концы: концы, звук: итог.pcm, конец: false)
        готово = Int(до / 1600)
        максимум = max(максимум, итог.кадры - показано)
        pcm.append(итог.pcm)
        try запустить(всего)
    }

    private func запустить(_ всего: Int) throws {
        guard задача == nil, try плеер.можноНачать(запас, интервал: СегментыЭфира.интервал) else { return }
        print("fMP4 start frames", готово)
        задача = Task {
            let старт = ContinuousClock.now
            плеер.начать()
            var импульсы = [Int]()
            var задержка = Duration.zero
            for i in 0..<всего {
                let срок = старт + .nanoseconds(Int64(i) * 1_000_000_000 / 30)
                try await Task.sleep(until: срок, clock: .continuous)
                if i >= готово { сбой = true; print("fMP4 starvation", i, готово) }
                try #require(i < готово)
                var звук = [Int16]()
                try проверитьТакт(двигатель, плеер, холст, выход, i, Int(UInt8(truncatingIfNeeded: i + 1)), &звук, &импульсы)
                try #require(звук.withUnsafeBytes { pcm.prefix(3200).elementsEqual($0) })
                pcm.removeFirst(3200)
                показано += 1
                задержка = max(задержка, срок.duration(to: .now))
            }
            print("fMP4 played", показано, максимум, задержка, импульсы)
            #expect(импульсы == [6, всего - 1])
        }
    }

    func завершить(_ число: Int) async throws {
        _ = try плеер.добавить([], концы: [], звук: Data(), конец: true)
        try запустить(число)
        try await задача?.value
        #expect(показано == число)
        #expect(try плеер.обновить(на: холст) == nil)
    }

    func остановить() {
        задача?.cancel()
        плеер.остановить(на: холст)
        двигатель.stop()
    }
}

@available(macOS 26, *)
@MainActor
private func проверитьПоказ(_ части: [Data]) async throws {
    let двигатель = AVAudioEngine()
    let формат = try #require(AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1))
    try двигатель.enableManualRenderingMode(.offline, format: формат, maximumFrameCount: 1600)
    let холст = NSImageView(frame: NSRect(x: 0, y: 0, width: 64, height: 64))
    let выход = try #require(AVAudioPCMBuffer(pcmFormat: формат, frameCapacity: 1600))
    var окно = ОкноДекодирования(части[0], сохранить: true)
    let плеер = try ПроигрывательПотока(двигатель, ширина: 64, высота: 64,
        готовность: графПоказа.get(), выбор: выпускЧасов.get(),
        граница: границаПоказа.get(), мест: 45, срок: 72000)
    try двигатель.start()
    defer { плеер.остановить(на: холст); двигатель.stop() }
    var показано = 0
    var импульсы = [Int]()
    var отдано = [Int16]()
    var исходный = Data()
    for часть in части.dropFirst() {
        try await окно.принять(часть, шкала: false)
        let итог = окно.итог
        исходный.append(итог.pcm)
        let концы = ((итог.кадры - итог.растр.count)..<итог.кадры).map { Int64($0 + 1) * 1600 }
        let до = try плеер.добавить(итог.растр, концы: концы, звук: итог.pcm, конец: false)
        try #require(до == Int64(окно.готово) * 1600)
        if показано == 0 { плеер.начать() }
        while показано < окно.готово {
            try проверитьТакт(двигатель, плеер, холст, выход, показано, 77 + показано, &отдано, &импульсы)
            показано += 1
        }
        try #require(показано == окно.готово)
    }
    try окно.разрешить(закрыто: true)
    #expect(окно.готово == 90)
    окно.итог.проверить(90)
    _ = try плеер.добавить([], концы: [], звук: Data(), конец: true)
    #expect(try плеер.обновить(на: холст) == nil)
    #expect(показано == 90)
    let эталон = исходный.withUnsafeBytes { Array($0.bindMemory(to: Int16.self).prefix(144000)) }
    print("fMP4 impulses", импульсы, "PCM", отдано.count)
    #expect(отдано.elementsEqual(эталон))
    #expect(импульсы == [6, 89])
    #expect(холст.image == nil)
    #expect(throws: CocoaError.self) { try плеер.добавить([], концы: [], звук: Data(), конец: true) }
}

enum СрывПоказа: CaseIterable, Sendable { case кадры, звук, такт, опоздание }

@available(macOS 26, *)
@MainActor
@Test(.serialized, arguments: СрывПоказа.allCases)
func границыПроигрывателя(_ случай: СрывПоказа) throws {
    let двигатель = AVAudioEngine()
    let формат = try #require(AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1))
    try двигатель.enableManualRenderingMode(.offline, format: формат, maximumFrameCount: 1601)
    let холст = NSImageView()
    let выход = try #require(AVAudioPCMBuffer(pcmFormat: формат, frameCapacity: 1601))
    let плеер = try ПроигрывательПотока(двигатель, ширина: 1, высота: 1,
        готовность: графПоказа.get(), выбор: выпускЧасов.get(),
        граница: границаПоказа.get(), мест: 2, срок: 3200)
    try двигатель.start()
    defer { плеер.остановить(на: холст); двигатель.stop() }
    let кадр = Data(repeating: 77, count: 4)
    let звук = Data(count: 3200)
    _ = try плеер.добавить([кадр], концы: [1600], звук: звук, конец: false)
    плеер.начать()
    try #require(try двигатель.renderOffline(1, to: выход) == .success)
    try #require(try плеер.обновить(на: холст) == 0)
    if случай == .кадры || случай == .звук {
        let n = случай == .кадры ? 2 : 0
        #expect(throws: POSIXError(.ENOBUFS)) {
            try плеер.добавить(Array(repeating: кадр, count: n), концы: n == 0 ? [] : [1601, 1602],
                звук: n == 0 ? Data(count: 3204) : Data(count: 4), конец: false)
        }
    } else {
        try #require(try двигатель.renderOffline(случай == .такт ? 1599 : 1600, to: выход) == .success)
        if случай == .такт {
            #expect(throws: POSIXError(.EPIPE)) { try плеер.обновить(на: холст) }
        } else {
            #expect(throws: POSIXError(.EPIPE)) { try плеер.добавить([кадр], концы: [3200], звук: звук, конец: false) }
        }
    }
    #expect(холст.image == nil)
    #expect(throws: CocoaError.self) { try плеер.добавить([], концы: [], звук: Data(), конец: true) }
}
