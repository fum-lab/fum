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
        let итог: AVAudioPCMBuffer
        if let выход, !формат.isEqual(выход) {
            guard формат.sampleRate == выход.sampleRate, формат.channelCount == выход.channelCount,
                  let конвертер = AVAudioConverter(from: формат, to: выход),
                  let новое = AVAudioPCMBuffer(pcmFormat: выход, frameCapacity: b.frameLength)
            else { throw ЗаписьЭфира.Ошибка.формат }
            конвертер.dither = false
            try конвертер.convert(to: новое, from: b)
            guard новое.frameLength == b.frameLength else { throw ЗаписьЭфира.Ошибка.формат }
            итог = новое
        } else {
            итог = b
        }
        var результат: CMSampleBuffer?
        guard CMAudioSampleBufferCreateWithPacketDescriptions(allocator: nil, dataBuffer: nil,
            dataReady: false, makeDataReadyCallback: nil, refcon: nil, formatDescription: итог.format.formatDescription,
            sampleCount: длина, presentationTimeStamp: позиция, packetDescriptions: nil,
            sampleBufferOut: &результат) == noErr, let готов = результат
        else { throw ЗаписьЭфира.Ошибка.формат }
        try готов.setDataBuffer(fromAudioBufferList: итог.audioBufferList)
        try готов.makeDataReady()
        return .init(unsafeBuffer: готов)
    }
}
