import AVFoundation

@available(macOS 26, *)
public struct СрезПотока: Decodable, Sendable {
    let номерКадра: Int64
    public let звук: СрезЗвука
    let интервалы: [ИнтервалСцены]

    public init(from decoder: Decoder) throws {
        var поля = try decoder.unkeyedContainer()
        номерКадра = try поля.decode(Int64.self)
        звук = try поля.decode(СрезЗвука.self)
        интервалы = try поля.decode([ИнтервалСцены].self)
        guard интервалы.count == 2, интервалы[0].от == 0, интервалы[0].до == интервалы[1].от,
              интервалы[1].сцена == "пауза" else { throw ЗаписьЭфира.Ошибка.формат }
        guard поля.isAtEnd, номерКадра >= 0 else { throw ЗаписьЭфира.Ошибка.формат }
    }

    static func кадр(_ источник: CVPixelBuffer?, ширина: Int, высота: Int,
                     позиция: CMTime, длительность: CMTime) throws -> CMReadySampleBuffer<CMSampleBuffer.DynamicContent> {
        guard ширина > 0, высота > 0, ширина <= Int.max / 4 / высота,
              позиция.isNumeric, позиция >= .zero, длительность.isNumeric, длительность > .zero
        else { throw ЗаписьЭфира.Ошибка.формат }
        var данные: Data?
        if let источник {
            guard CVPixelBufferGetWidth(источник) == ширина, CVPixelBufferGetHeight(источник) == высота,
                  CVPixelBufferGetPixelFormatType(источник) == kCVPixelFormatType_32BGRA,
                  CVPixelBufferLockBaseAddress(источник, .readOnly) == kCVReturnSuccess
            else { throw ЗаписьЭфира.Ошибка.формат }
            defer { CVPixelBufferUnlockBaseAddress(источник, .readOnly) }
            guard let откуда = CVPixelBufferGetBaseAddress(источник) else { throw ЗаписьЭфира.Ошибка.формат }
            let ряд = CVPixelBufferGetBytesPerRow(источник)
            var пиксели = Data(capacity: ширина * 4 * высота)
            for y in 0..<высота {
                пиксели.append(откуда.advanced(by: ряд * y).assumingMemoryBound(to: UInt8.self), count: ширина * 4)
            }
            данные = пиксели
        }
        return try упаковать(данные, ширина, высота, позиция, длительность)
    }

    private static func упаковать(_ данные: Data?, _ ширина: Int, _ высота: Int, _ позиция: CMTime,
                                  _ длительность: CMTime) throws -> CMReadySampleBuffer<CMSampleBuffer.DynamicContent> {
        var копия: CVPixelBuffer?
        guard CVPixelBufferCreate(nil, ширина, высота, kCVPixelFormatType_32BGRA, nil, &копия) == kCVReturnSuccess,
              let b = копия else { throw ЗаписьЭфира.Ошибка.формат }
        do {
            guard CVPixelBufferLockBaseAddress(b, []) == kCVReturnSuccess else { throw ЗаписьЭфира.Ошибка.формат }
            defer { CVPixelBufferUnlockBaseAddress(b, []) }
            guard let база = CVPixelBufferGetBaseAddress(b) else { throw ЗаписьЭфира.Ошибка.формат }
            let шаг = CVPixelBufferGetBytesPerRow(b)
            if let данные {
                данные.withUnsafeBytes { байты in
                    for y in 0..<высота {
                        memcpy(база.advanced(by: шаг * y), байты.baseAddress!.advanced(by: ширина * 4 * y), ширина * 4)
                    }
                }
            } else {
                for y in 0..<высота {
                    база.advanced(by: шаг * y).assumingMemoryBound(to: UInt32.self)
                        .update(repeating: 0xff000000, count: ширина)
                }
            }
        }
        var описание: CMVideoFormatDescription?
        guard CMVideoFormatDescriptionCreateForImageBuffer(allocator: nil, imageBuffer: b,
            formatDescriptionOut: &описание) == noErr, let описание else { throw ЗаписьЭфира.Ошибка.формат }
        let s = try CMSampleBuffer(imageBuffer: b, formatDescription: описание,
            sampleTiming: .init(duration: длительность, presentationTimeStamp: позиция, decodeTimeStamp: .invalid))
        return .init(unsafeBuffer: s)
    }
}

@available(macOS 26, *)
public struct РасчётСреза: Sendable {
    private let граф: ВыпускЭфира

    public init(выпуск: Data) throws {
        граф = try ВыпускЭфира(выпуск: выпуск)
    }

    public typealias ВходКанала = (память: БуферыЭфира, ссылка: ПорцияЭфира.Ссылка)

    public func выполнить(начало: Int64, выбор: СнимокУправления.Открытие, сцена: String,
                          кадр: ВходКанала, звук: ВходКанала, отсчётов: Int,
                          подтверждено: Int64, события: [(Int64, String)]) throws -> СрезПотока {
        try выполнить(начало: начало, выбор: выбор, сцена: сцена,
                      кадр: кадр.память.актуальная(кадр.ссылка, канал: .кадр),
                      звук: звук.память.актуальная(звук.ссылка, канал: .микрофон),
                      отсчётов: отсчётов, подтверждено: подтверждено, события: события)
    }

    func выполнить(начало: Int64, выбор: СнимокУправления.Открытие, сцена: String,
                          кадр: ПорцияЭфира.Ссылка, звук: ПорцияЭфира.Ссылка, отсчётов: Int,
                          подтверждено: Int64, события: [(Int64, String)]) throws -> СрезПотока {
        let вход = Вход(начало: начало, выбор: выбор, сцена: сцена, кадр: кадр, звук: звук,
                        отсчётов: отсчётов, подтверждено: подтверждено, события: события)
        return try граф.исполнить(JSONEncoder().encode(вход))
    }

    private struct Вход: Encodable {
        let начало: Int64
        let выбор: СнимокУправления.Открытие
        let сцена: String
        let кадр, звук: ПорцияЭфира.Ссылка
        let отсчётов: Int
        let подтверждено: Int64
        let события: [(Int64, String)]

        func encode(to encoder: Encoder) throws {
            var поля = encoder.unkeyedContainer()
            var состояние = поля.nestedUnkeyedContainer()
            try состояние.encode(начало)
            try состояние.encode(выбор.0)
            try состояние.encode(сцена)
            try состояние.encode(выбор.1)
            try поля.encode(кадр)
            try поля.encode(звук)
            try поля.encode(отсчётов)
            try поля.encode(подтверждено)
            var команды = поля.nestedUnkeyedContainer()
            for (время, имя) in события {
                var пара = команды.nestedUnkeyedContainer()
                try пара.encode(время)
                try пара.encode(имя)
            }
        }
    }
}
