import CryptoKit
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
struct ОболочкаРепетиции: Codable {
    let данные, сумма: Data

    static func упаковать<T: Encodable>(_ значение: T) throws -> Data {
        let данные = try PropertyListEncoder().encode(значение)
        return try PropertyListEncoder().encode(Self(данные: данные, сумма: Data(SHA256.hash(data: данные))))
    }

    static func распаковать<T: Decodable>(_ данные: Data) throws -> T {
        let файл = try PropertyListDecoder().decode(Self.self, from: данные)
        guard Data(SHA256.hash(data: файл.данные)) == файл.сумма else { throw CocoaError(.fileReadCorruptFile) }
        return try PropertyListDecoder().decode(T.self, from: файл.данные)
    }
}


public struct АрхивРепетиции: Codable, Sendable {
    public let ширина, высота, частота: Int
    public let формат: String
    let отсчёты: [Int]
    let шкала: Data
    public let пакеты: Data

    public struct Пакет: Sendable {
        public let метка, длительность: CMTime
        public let кадр, звук: Data
    }

    public func воспроизвести(выпускШкалы: Data, выпускРазмера: Data,
                              приём: (Пакет) throws -> Void) throws -> [ПереходСцены] {
        try воспроизвести(ВыпускЭфира(выпуск: выпускШкалы), ВыпускЭфира(выпуск: выпускРазмера), приём: приём)
    }

    func воспроизвести(_ граф: ВыпускЭфира, _ размер: ВыпускЭфира,
                        приём: (Пакет) throws -> Void) throws -> [ПереходСцены] {
        guard формат == "BGRA-PCM16LE-mono-2", ширина > 0, высота > 0,
              let шкалаВремени = CMTimeScale(exactly: частота), шкалаВремени > 0,
              ширина <= пакеты.count / 4 / высота,
              let поля = try JSONSerialization.jsonObject(with: шкала) as? [Any],
              поля.count == 3, let конец = поля[1] as? Int64
        else { throw CocoaError(.coderInvalidValue) }
        let кадр = ширина * высота * 4
        let вход: [Any] = [кадр, пакеты.count, конец, отсчёты]
        let верно: Bool = try размер.исполнить(JSONSerialization.data(withJSONObject: вход))
        guard верно else { throw CocoaError(.coderInvalidValue) }
        let сцены = try переходы(граф)
        var позиция = пакеты.startIndex
        var время: Int64 = 0
        for длина in отсчёты {
            guard длина > 0, кадр <= пакеты.endIndex - позиция,
                  длина <= (пакеты.endIndex - позиция - кадр) / 2 else { throw CocoaError(.coderInvalidValue) }
            let звук = позиция + кадр
            let следующий = звук + длина * 2
            try приём(Пакет(метка: CMTime(value: время, timescale: шкалаВремени),
                            длительность: CMTime(value: Int64(длина), timescale: шкалаВремени),
                            кадр: пакеты[позиция..<звук], звук: пакеты[звук..<следующий]))
            время += Int64(длина)
            позиция = следующий
        }
        return сцены
    }

    func упаковать() throws -> Data { try ОболочкаРепетиции.упаковать(self) }

    public func записать(в адрес: URL) throws {
        guard адрес.isFileURL else { throw CocoaError(.fileWriteUnsupportedScheme) }
        try упаковать().write(to: адрес, options: .withoutOverwriting)
    }

    public static func прочитать(из адрес: URL) throws -> Self {
        guard адрес.isFileURL else { throw CocoaError(.fileReadUnsupportedScheme) }
        return try ОболочкаРепетиции.распаковать(Data(contentsOf: адрес))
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
    private var длины = [Int]()
    private var герцы: CMTimeScale?
    public init() {}

    public mutating func добавить(_ срез: СрезПотока, метка: CMTime, частота: CMTimeScale, отсчётов: Int) throws {
        guard частота > 0, метка.isNumeric, метка.epoch == 0, метка >= .zero,
              срез.интервалы.last?.до == Int64(отсчётов) else { throw ЗаписьЭфира.Ошибка.формат }
        let от = CMTimeConvertScale(метка, timescale: частота, method: .default)
        guard от == метка, от.value <= Int64.max - Int64(отсчётов) else { throw ЗаписьЭфира.Ошибка.формат }
        guard герцы == nil || герцы == частота else { throw ЗаписьЭфира.Ошибка.формат }
        герцы = частота
        длины.append(отсчётов)
        for часть in срез.интервалы where часть.от < часть.до {
            интервалы.append([от.value + часть.от, от.value + часть.до, часть.сцена])
        }
    }

    public func архив(ширина: Int, высота: Int, частота: Int, конец: Int64, пакеты: Data) throws -> АрхивРепетиции {
        guard let герцы, частота == Int(герцы) else { throw ЗаписьЭфира.Ошибка.формат }
        let шкала = try JSONSerialization.data(withJSONObject: [[], конец, интервалы] as [Any])
        return АрхивРепетиции(ширина: ширина, высота: высота, частота: частота,
                              формат: "BGRA-PCM16LE-mono-2", отсчёты: длины, шкала: шкала, пакеты: пакеты)
    }
}
