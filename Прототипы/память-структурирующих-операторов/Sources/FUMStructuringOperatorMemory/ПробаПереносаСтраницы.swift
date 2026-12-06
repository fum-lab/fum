import CryptoKit
import Foundation

// Фикстура протокола переноса для модели и файловой пробы.
package struct ПробаПереносаСтраницы {
    package struct АдресВерсии: Codable, Hashable {
        let версия: UInt64
        let адрес: UInt64
    }

    private struct Отображение: Codable {
        let ключ: АдресВерсии
        let блок: Int
        let хэш: Data
    }

    private struct Каталог: Codable {
        let поколение: UInt64
        let страницы: [Отображение]
    }

    private struct ЗаписьКаталога: Codable {
        let данные: Data
        let хэш: Data

        init(_ каталог: Каталог) throws {
            данные = try ПробаПереносаСтраницы.кодировать(каталог)
            хэш = ПробаПереносаСтраницы.отпечаток(данные)
        }
    }

    private static func кодировать(_ значение: some Encodable) throws -> Data {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = .sortedKeys
        return try кодировщик.encode(значение)
    }

    private static func отпечаток(_ данные: Data) -> Data {
        Data(SHA256.hash(data: данные))
    }

    package static let размерБлока = 4096
    package static let числоБлоков = 6
    private static let адрес: UInt64 = 0x0000_1234_5678_9000
    private let первая = АдресВерсии(версия: 1, адрес: адрес)
    private let вторая = АдресВерсии(версия: 2, адрес: адрес)
    private let общая = АдресВерсии(версия: 1, адрес: адрес + UInt64(размерБлока))
    private let общаяВоВторой = АдресВерсии(версия: 2, адрес: адрес + UInt64(размерБлока))
    package let до = Data(repeating: 0x11, count: размерБлока)
    package let после = Data(repeating: 0x22, count: размерБлока)
    package let общиеДанные = Data(repeating: 0x33, count: размерБлока)

    package init() {}

    package var ожидаемые: [АдресВерсии: Data] {
        [первая: до, вторая: после, общая: общиеДанные, общаяВоВторой: общиеДанные]
    }

    package func каталог(_ поколение: UInt64, блокОбщейСтраницы: Int) throws -> Data {
        let отображения = [
            Отображение(ключ: первая, блок: 2, хэш: Self.отпечаток(до)),
            Отображение(ключ: вторая, блок: 3, хэш: Self.отпечаток(после)),
            Отображение(ключ: общая, блок: блокОбщейСтраницы, хэш: Self.отпечаток(общиеДанные)),
            Отображение(ключ: общаяВоВторой, блок: блокОбщейСтраницы, хэш: Self.отпечаток(общиеДанные))
        ]
        return try Self.кодировать(ЗаписьКаталога(
            Каталог(поколение: поколение, страницы: отображения)
        ))
    }

    package func восстановить(слоты: [Int] = [0, 1], читать: (Int) throws -> Data?)
        rethrows -> (поколение: UInt64, страницы: [АдресВерсии: Data])? {
        let каталоги = try слоты.compactMap { слот -> Каталог? in
            guard let данные = try читать(слот),
                  let запись = try? JSONDecoder().decode(ЗаписьКаталога.self, from: данные),
                  Self.отпечаток(запись.данные) == запись.хэш else { return nil }
            return try? JSONDecoder().decode(Каталог.self, from: запись.данные)
        }

        let ключи = Set(ожидаемые.keys)
        for каталог in каталоги.sorted(by: { $0.поколение > $1.поколение }) {
            var страницы: [АдресВерсии: Data] = [:]
            for запись in каталог.страницы {
                guard страницы[запись.ключ] == nil, (2..<Self.числоБлоков).contains(запись.блок),
                      let данные = try читать(запись.блок), Self.отпечаток(данные) == запись.хэш
                else {
                    страницы.removeAll()
                    break
                }
                страницы[запись.ключ] = данные
            }
            if Set(страницы.keys) == ключи { return (каталог.поколение, страницы) }
        }
        return nil
    }
}
