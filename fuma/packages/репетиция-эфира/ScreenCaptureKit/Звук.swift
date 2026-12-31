import AVFoundation

@available(macOS 26, *)
public struct СрезЗвука: Decodable, Sendable {
    private let время, открытие: Int64
    let номер: Int64
    private let экземпляр: String
    let длина: Int
    private let копировать: Int

    public init(from decoder: Decoder) throws {
        var поля = try decoder.unkeyedContainer()
        var ключ = try поля.nestedUnkeyedContainer()
        время = try ключ.decode(Int64.self)
        открытие = try ключ.decode(Int64.self)
        экземпляр = try ключ.decode(String.self)
        номер = try ключ.decode(Int64.self)
        длина = try поля.decode(Int.self)
        копировать = try поля.decode(Int.self)
        guard ключ.isAtEnd, поля.isAtEnd, длина > 0, копировать >= 0, копировать <= длина
        else { throw ЗаписьЭфира.Ошибка.формат }
    }

    func подготовить(_ порция: ПорцияЭфира, адрес: Int64, позиция: CMTime, выход: AVAudioFormat? = nil) throws
        -> CMReadySampleBuffer<CMSampleBuffer.DynamicContent> {
        let ключ = try порция.ссылка(адрес)
        let s = порция.буфер
        guard порция.канал == .микрофон, ключ.номер == номер, ключ.время == время,
              ключ.открытие == открытие, ключ.экземпляр.utf8.elementsEqual(экземпляр.utf8),
              s.numSamples == длина, AVAudioFrameCount(exactly: длина) != nil,
              let описание = s.formatDescription, описание.mediaSubType == .linearPCM,
              позиция.isNumeric, позиция >= .zero else { throw ЗаписьЭфира.Ошибка.формат }
        guard let параметры = описание.audioStreamBasicDescription,
              параметры.mSampleRate == Double(порция.шкала), параметры.mBytesPerFrame > 0,
              параметры.mFormatFlags & (kAudioFormatFlagIsFloat | kAudioFormatFlagIsSignedInteger) != 0
        else { throw ЗаписьЭфира.Ошибка.формат }
        let (байты, переполнение) = Int(параметры.mBytesPerFrame).multipliedReportingOverflow(by: копировать)
        guard !переполнение else { throw ЗаписьЭфира.Ошибка.формат }
        let копии = try s.withAudioBufferList { список, _ in
            try список.map { канал -> Data in
                guard let данные = канал.mData, байты <= Int(канал.mDataByteSize)
                else { throw ЗаписьЭфира.Ошибка.формат }
                return Data(bytes: данные, count: байты)
            }
        }
        return try упаковать(копии, параметры, позиция, выход: выход)
    }

    public var ссылка: ПорцияЭфира.Ссылка {
        .init(время: время, открытие: открытие, экземпляр: экземпляр, номер: номер)
    }

    public func тишина(для пропуска: ПорцияЭфира.Ссылка, отсчётов: Int, формат: AVAudioFormat,
                       позиция: CMTime) throws -> CMReadySampleBuffer<CMSampleBuffer.DynamicContent> {
        guard номер == 0, копировать == 0, пропуска.номер == 0, пропуска.время == время,
              пропуска.открытие == открытие, пропуска.экземпляр.utf8.elementsEqual(экземпляр.utf8),
              отсчётов == длина else { throw ЗаписьЭфира.Ошибка.формат }
        return try замена(формат: формат, позиция: позиция)
    }

    func замена(формат: AVAudioFormat, позиция: CMTime) throws -> ЗаписьЭфира.Порция {
        let параметры = формат.streamDescription.pointee
        guard AVAudioFrameCount(exactly: длина) != nil,
              позиция.isNumeric, позиция >= .zero, параметры.mFormatID == kAudioFormatLinearPCM,
              параметры.mFormatFlags & (kAudioFormatFlagIsFloat | kAudioFormatFlagIsSignedInteger) != 0
        else { throw ЗаписьЭфира.Ошибка.формат }
        let плоскости = формат.isInterleaved ? 1 : Int(формат.channelCount)
        return try упаковать(Array(repeating: Data(), count: плоскости), параметры, позиция)
    }

    static func преобразовать(_ b: AVAudioPCMBuffer, в выход: AVAudioFormat?) throws -> AVAudioPCMBuffer {
        let формат = b.format
        guard let выход, !формат.isEqual(выход) else { return b }
        guard формат.sampleRate == выход.sampleRate, формат.channelCount == выход.channelCount,
              let конвертер = AVAudioConverter(from: формат, to: выход),
              let новое = AVAudioPCMBuffer(pcmFormat: выход, frameCapacity: b.frameLength)
        else { throw ЗаписьЭфира.Ошибка.формат }
        конвертер.dither = false
        try конвертер.convert(to: новое, from: b)
        guard новое.frameLength == b.frameLength else { throw ЗаписьЭфира.Ошибка.формат }
        return новое
    }

    private func упаковать(_ копии: [Data], _ описание: AudioStreamBasicDescription, _ позиция: CMTime, выход: AVAudioFormat? = nil) throws
        -> CMReadySampleBuffer<CMSampleBuffer.DynamicContent> {
        var параметры = описание
        guard let формат = AVAudioFormat(streamDescription: &параметры),
              let b = AVAudioPCMBuffer(pcmFormat: формат, frameCapacity: AVAudioFrameCount(длина))
        else { throw ЗаписьЭфира.Ошибка.формат }
        b.frameLength = AVAudioFrameCount(длина)
        let список = UnsafeMutableAudioBufferListPointer(b.mutableAudioBufferList)
        guard список.count == копии.count else { throw ЗаписьЭфира.Ошибка.формат }
        for (канал, копия) in zip(список, копии) {
            guard let данные = канал.mData, Int(канал.mDataByteSize) >= копия.count
            else { throw ЗаписьЭфира.Ошибка.формат }
            memset(данные, 0, Int(канал.mDataByteSize))
            копия.copyBytes(to: данные.assumingMemoryBound(to: UInt8.self), count: копия.count)
        }
        let итог = try Self.преобразовать(b, в: выход)
        return try Self.порция(итог, позиция: позиция)
    }

    static func порция(_ итог: sending AVAudioPCMBuffer, позиция: CMTime) throws -> ЗаписьЭфира.Порция {
        guard позиция.isNumeric, позиция.epoch == 0, позиция >= .zero else { throw ЗаписьЭфира.Ошибка.формат }
        var результат: CMSampleBuffer?
        guard CMAudioSampleBufferCreateWithPacketDescriptions(allocator: nil, dataBuffer: nil,
            dataReady: false, makeDataReadyCallback: nil, refcon: nil, formatDescription: итог.format.formatDescription,
            sampleCount: Int(итог.frameLength), presentationTimeStamp: позиция, packetDescriptions: nil,
            sampleBufferOut: &результат) == noErr, let готов = результат
        else { throw ЗаписьЭфира.Ошибка.формат }
        try готов.setDataBuffer(fromAudioBufferList: итог.audioBufferList)
        try готов.makeDataReady()
        return .init(unsafeBuffer: готов)
    }
}

@available(macOS 26, *)
struct СтыкМикрофона: Sendable {
    private let граф: ВыпускЭфира

    init(выпуск: Data) throws {
        граф = try ВыпускЭфира(выпуск: выпуск)
    }

    private struct Перенос: Decodable {
        let из, вКадр, число: Int

        init(from decoder: Decoder) throws {
            var поля = try decoder.unkeyedContainer()
            guard try поля.decode(Bool.self) else { throw ЗаписьЭфира.Ошибка.формат }
            из = try поля.decode(Int.self)
            вКадр = try поля.decode(Int.self)
            число = try поля.decode(Int.self)
            guard поля.isAtEnd, из >= 0, вКадр >= 0, число >= 0 else { throw ЗаписьЭфира.Ошибка.формат }
        }
    }

    func собрать(_ блоки: [(CMTime, AVAudioPCMBuffer)], формат: AVAudioFormat,
                 начало: Int64, длина: AVAudioFrameCount, ноль: CMTime, пауза: CMTime, использован: () -> Void = {}) throws -> AVAudioPCMBuffer {
        guard ноль.isNumeric, ноль.epoch == 0, !ноль.hasBeenRounded, ноль >= .zero,
              let шкала = CMTimeScale(exactly: формат.sampleRate), шкала > 0
        else { throw ЗаписьЭфира.Ошибка.формат }
        func отНачала(_ метка: CMTime) throws -> CMTime {
            guard метка.isNumeric, метка.epoch == 0, !метка.hasBeenRounded, метка >= ноль
            else { throw ЗаписьЭфира.Ошибка.формат }
            let разность = CMTimeSubtract(метка, ноль)
            guard разность.isNumeric, !разность.hasBeenRounded else { throw ЗаписьЭфира.Ошибка.формат }
            return разность
        }
        let граница = try отНачала(пауза).convertScale(шкала, method: .roundTowardNegativeInfinity)
        guard граница.isNumeric, граница.timescale == шкала else { throw ЗаписьЭфира.Ошибка.формат }
        return try собрать(блоки, формат: формат, начало: начало, длина: длина, отзыв: граница.value, использован: использован) { метка in
            let время = try отНачала(метка)
            let шаг = время.convertScale(шкала, method: .default)
            guard шаг.isNumeric, шаг.timescale == шкала else { throw ЗаписьЭфира.Ошибка.формат }
            if шаг == время { return (время, граница.value) }
            let сетка = CMTime(value: шаг.value, timescale: шкала)
            let обратно = сетка.convertScale(время.timescale,
                method: сетка < время ? .roundTowardPositiveInfinity : .roundTowardNegativeInfinity)
            guard Int64(время.timescale) > 2 * Int64(шкала), обратно.isNumeric, обратно == время
            else { throw ЗаписьЭфира.Ошибка.формат }
            guard метка < пауза else { return (сетка, 0) }
            let остаток = CMTimeSubtract(пауза, метка)
            let целые = остаток.convertScale(шкала, method: .roundTowardNegativeInfinity)
            let (край, сбой) = шаг.value.addingReportingOverflow(целые.value)
            guard остаток.isNumeric, !остаток.hasBeenRounded, целые.isNumeric,
                  целые.timescale == шкала, !сбой else { throw ЗаписьЭфира.Ошибка.формат }
            return (сетка, min(граница.value, край))
        }
    }

    func собрать(_ блоки: [(CMTime, AVAudioPCMBuffer)], формат: AVAudioFormat,
                 начало: Int64, длина: AVAudioFrameCount, отзыв: Int64) throws -> AVAudioPCMBuffer {
        try собрать(блоки, формат: формат, начало: начало, длина: длина, отзыв: отзыв) { ($0, отзыв) }
    }

    private func собрать(_ блоки: [(CMTime, AVAudioPCMBuffer)], формат: AVAudioFormat,
                         начало: Int64, длина: AVAudioFrameCount, отзыв: Int64,
                         использован: () -> Void = {},
                         привязать: (CMTime) throws -> (CMTime, Int64)) throws -> AVAudioPCMBuffer {
        let (конец, сбой) = начало.addingReportingOverflow(Int64(длина))
        guard !сбой, начало >= 0, отзыв >= 0, длина > 0, длина <= UInt32.max / 2,
              формат.commonFormat == .pcmFormatInt16, формат.channelCount == 1,
              let шкала = CMTimeScale(exactly: формат.sampleRate), шкала > 0,
              let итог = AVAudioPCMBuffer(pcmFormat: формат, frameCapacity: длина)
        else { throw ЗаписьЭфира.Ошибка.формат }
        итог.frameLength = длина
        guard let выход = итог.int16ChannelData?[0] else { throw ЗаписьЭфира.Ошибка.формат }
        выход.update(repeating: 0, count: Int(длина))
        var предыдущий: Int64 = 0
        for (исходная, блок) in блоки {
            let (метка, предел) = try привязать(исходная)
            guard метка.isNumeric, метка.epoch == 0, !метка.hasBeenRounded,
                  блок.format.isEqual(формат), let вход = блок.int16ChannelData?[0]
            else { throw ЗаписьЭфира.Ошибка.формат }
            let t = метка.convertScale(шкала, method: .default)
            let (хвост, переполнение) = t.value.addingReportingOverflow(Int64(блок.frameLength))
            guard t.isNumeric, !t.hasBeenRounded, t == метка, !переполнение
            else { throw ЗаписьЭфира.Ошибка.формат }
            let параметры = [начало, конец, t.value, хвост, предыдущий, предел]
            let шаг: Перенос = try граф.исполнить(JSONEncoder().encode(параметры))
            guard шаг.из <= Int(блок.frameLength) - шаг.число,
                  шаг.вКадр <= Int(длина) - шаг.число else { throw ЗаписьЭфира.Ошибка.формат }
            (выход + шаг.вКадр).update(from: вход + шаг.из, count: шаг.число)
            if хвост <= конец { использован() }
            предыдущий = хвост
        }
        return итог
    }
}
