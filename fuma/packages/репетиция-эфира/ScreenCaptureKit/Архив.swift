import CoreMedia
import Foundation

public struct ИнтервалСцены: Decodable, Sendable {
    let от, до: Int64
    let сцена: String

    public init(from decoder: Decoder) throws {
        var поля = try decoder.unkeyedContainer()
        от = try поля.decode(Int64.self)
        до = try поля.decode(Int64.self)
        сцена = try поля.decode(String.self)
        guard поля.isAtEnd, от >= 0, до >= от else { throw CocoaError(.coderInvalidValue) }
    }
}

public struct ПереходСцены: Decodable, Sendable {
    public let время: Int64
    public let сцена: String

    public init(from decoder: Decoder) throws {
        var поля = try decoder.unkeyedContainer()
        время = try поля.decode(Int64.self)
        сцена = try поля.decode(String.self)
        guard поля.isAtEnd else { throw CocoaError(.coderInvalidValue) }
    }
}

public struct АрхивРепетиции: Codable, Sendable {
    public let ширина, высота, частота: Int
    public let формат: String
    let шкала: Data
    public let пакеты: Data

    public func записать(в адрес: URL) throws {
        guard адрес.isFileURL else { throw CocoaError(.fileWriteUnsupportedScheme) }
        try PropertyListEncoder().encode(self).write(to: адрес, options: .withoutOverwriting)
    }

    public static func прочитать(из адрес: URL) throws -> Self {
        guard адрес.isFileURL else { throw CocoaError(.fileReadUnsupportedScheme) }
        return try PropertyListDecoder().decode(Self.self, from: Data(contentsOf: адрес))
    }

    func переходы(_ граф: ВыпускЭфира) throws -> [ПереходСцены] {
        let результат: [ПереходСцены] = try граф.исполнить(шкала)
        guard !результат.isEmpty else { throw CocoaError(.coderInvalidValue) }
        return результат
    }

    public func переходы(выпуск: Data) throws -> [ПереходСцены] {
        try переходы(ВыпускЭфира(выпуск: выпуск))
    }
}

@available(macOS 26, *)
public struct ШкалаАрхива {
    private var интервалы = [[Any]]()
    public init() {}

    public mutating func добавить(_ срез: СрезПотока, метка: CMTime, частота: CMTimeScale, отсчётов: Int) throws {
        guard частота > 0, метка.isNumeric, метка.epoch == 0, метка >= .zero,
              срез.интервалы.last?.до == Int64(отсчётов) else { throw ЗаписьЭфира.Ошибка.формат }
        let от = CMTimeConvertScale(метка, timescale: частота, method: .default)
        guard от == метка, от.value <= Int64.max - Int64(отсчётов) else { throw ЗаписьЭфира.Ошибка.формат }
        for часть in срез.интервалы where часть.от < часть.до {
            интервалы.append([от.value + часть.от, от.value + часть.до, часть.сцена])
        }
    }

    public func архив(ширина: Int, высота: Int, частота: Int, конец: Int64, пакеты: Data) throws -> АрхивРепетиции {
        let шкала = try JSONSerialization.data(withJSONObject: [[], конец, интервалы] as [Any])
        return АрхивРепетиции(ширина: ширина, высота: высота, частота: частота,
                              формат: "BGRA-PCM16LE-mono-1", шкала: шкала, пакеты: пакеты)
    }
}
