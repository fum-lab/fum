import Foundation
import Testing
@testable import ИсполнениеОператора

private struct ОтветТеста: Decodable {
    let id: String?
    let процесс: Int32
    let результат: String?
    let ошибка: String?
}

private func обмен(_ строки: String, параметры: [String] = ["--поток-нативных-вызовов"]) throws -> [ОтветТеста] {
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: каталог) }
    let источник = каталог.appendingPathComponent("вход")
    let приёмник = каталог.appendingPathComponent("выход")
    try Data(строки.utf8).write(to: источник)
    try Data().write(to: приёмник)
    let вход = try FileHandle(forReadingFrom: источник)
    defer { try? вход.close() }
    let выход = try FileHandle(forWritingTo: приёмник)
    defer { try? выход.close() }
    try ПотокНативныхВызовов.обслужить(аргументы: параметры, вход: вход, выход: выход)
    return try Data(contentsOf: приёмник).split(separator: 10).map {
        try JSONDecoder().decode(ОтветТеста.self, from: Data($0))
    }
}

@Suite struct ПроверкиНативныхВызовов {
    @Test func системныеЧасы() throws {
        let до = mach_continuous_time()
        let ответы = try обмен("""
        {"id":"1","операция":"Darwin.mach_continuous_time()","аргументы":{"1":"0"}}
        {"id":"2","операция":"Darwin.mach_continuous_time()","аргументы":{}}

        """)
        let после = mach_continuous_time()
        #expect(ответы.first?.ошибка == "неверные-аргументы")
        let такты = try #require(UInt64(ответы.last?.результат ?? ""))
        #expect((до...после).contains(такты))
    }

    @Test func каталогИВызовПривязки() throws {
        let ответы = try обмен("""
        {"id":"0","операция":"каталог-функций","аргументы":{"префикс":"simd.dot("}}
        {"id":"1","операция":"simd.dot(SIMD3<Float>,SIMD3<Float>)","аргументы":{"1":"[1,2]","2":"[4,5,6]"}}
        {"id":"2","операция":"simd.dot(SIMD3<Float>,SIMD3<Float>)","аргументы":{"1":"[1,2,3]","2":"[4,5,6]"}}
        {"id":"3","операция":"каталог-функций","аргументы":{"начало":"-1"}}

        """)
        #expect(ответы.map(\.id) == ["0", "1", "2", "3"])
        #expect(ответы.map(\.ошибка) == [nil, "неверные-аргументы", nil, "неверные-аргументы"])
        #expect(ответы.allSatisfy { $0.процесс == getpid() })
        #expect(ответы.first?.результат?.contains("simd.dot(SIMD3<Float>,SIMD3<Float>)") == true)
        #expect(ответы.first { $0.id == "2" }?.результат == "32")
    }

    let первый = #"{"id":"a","операция":"тип-содержимого","аргументы":{"расширение":"png"}}"#
    let второй = #"{"id":"b","операция":"тип-содержимого","аргументы":{"расширение":"jpg"}}"#

    @Test func дваВызоваВОдномПроцессе() throws {
        let ответы = try обмен(первый + "\n" + второй + "\n")
        #expect(ответы.map(\.id) == ["a", "b"])
        #expect(ответы.map(\.результат) == ["image/png", "image/jpeg"])
        #expect(ответы.map(\.процесс) == [getpid(), getpid()])
        #expect(ответы.allSatisfy { $0.ошибка == nil })
    }

    @Test func отказНеПрерываетПоток() throws {
        let неизвестная = #"{"id":"x","операция":"другая","аргументы":{}}"#
        let неверные = #"{"id":"y","операция":"тип-содержимого","аргументы":{"путь":"a.png"}}"#
        let ответы = try обмен([неизвестная, неверные, "{", String(repeating: "a", count: 8000), первый, второй].joined(separator: "\n"))
        #expect(ответы.map(\.id) == ["x", "y", nil, nil, "a", nil])
        #expect(ответы.map(\.ошибка) == ["неизвестная-операция", "неверные-аргументы", "неверный-запрос", "превышен-размер", nil, "незавершённый-запрос"])
        #expect(ответы.compactMap(\.результат) == ["image/png"])
    }

    @Test func пустойПотокИСмешанныеРежимы() throws {
        #expect(try обмен("").isEmpty)
        #expect(throws: ОшибкаКомандногоИсполнения.аргументы) {
            try обмен("", параметры: ["--поток-нативных-вызовов", "--выполнить-оператор"])
        }
    }
}
