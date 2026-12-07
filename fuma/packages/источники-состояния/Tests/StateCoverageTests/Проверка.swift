import Foundation
import Testing
import StateCoverage

private let корень = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
private let реестр = "fuma/packages/источники-состояния/источники.json"

private func файл(_ путь: String) throws -> Data {
    try Data(contentsOf: корень.appendingPathComponent(путь))
}

@Test func проверяетДействующиеГраницы() throws {
    let итог = try проверить(реестр: файл(реестр), читать: файл)
    #expect(итог.расхождения.isEmpty)
    #expect(итог.границ == 10)
    #expect(итог.членов == 80)
}

@Test func замечаетНовоеХранимоеПолеИсполнения() throws {
    let итог = try проверить(реестр: файл(реестр)) { путь in
        let данные = try файл(путь)
        guard путь.hasSuffix("/ИсполнениеОператоров.swift") else { return данные }
        let код = String(decoding: данные, as: UTF8.self)
        let новый = код.replacingOccurrences(
            of: "public let наносекунды: UInt64",
            with: "public let наносекунды: UInt64\n  public var проверкаВремени = 0"
        )
        #expect(новый != код)
        return Data(новый.utf8)
    }
    #expect(итог.расхождения.contains {
        $0.contains("необъявлено") && $0.contains("ЗамерИсполнения.проверкаВремени")
    })
}

@Test func замечаетРасхождениеСОпределениемFUMA() throws {
    let итог = try проверить(реестр: файл(реестр)) { путь in
        let данные = try файл(путь)
        guard путь.hasSuffix("/чтение-состояния.json") else { return данные }
        let код = String(decoding: данные, as: UTF8.self)
        let новый = код.replacingOccurrences(of: #""снимок""#, with: #""прежний-снимок""#)
        #expect(новый != код)
        return Data(новый.utf8)
    }
    #expect(итог.расхождения.contains { $0.contains("маршрут FUMA расходится") })
}

@Test func пробелТребуетСуществующуюКоманду() throws {
    #expect(throws: (any Error).self) {
        try проверить(реестр: файл(реестр)) { путь in
            guard путь.hasSuffix("/proveryatj-ukazaniye-s-fizicheskogo-ustrojstva.json") else {
                return try файл(путь)
            }
            return Data(#"{"блок":{"номерПроцесса":"proveryatj-ukazaniye-s-fizicheskogo-ustrojstva","команды":[]}}"#.utf8)
        }
    }
}

@Test func замечаетНовыйИсточникВЖивомКонтракте() throws {
    let итог = try проверить(реестр: файл(реестр)) { путь in
        let данные = try файл(путь)
        guard путь.hasSuffix("/РедакторСИсториейFUMA.swift") else { return данные }
        let код = String(decoding: данные, as: UTF8.self)
        let новый = код.replacingOccurrences(
            of: "case обращение, выборка, причины, снимок }",
            with: "case обращение, выборка, причины, снимок, новыйИсточник }"
        )
        #expect(новый != код)
        return Data(новый.utf8)
    }
    #expect(итог.расхождения.contains {
        $0.contains("необъявлено") && $0.contains("СостояниеВниманияFUMA.Раздел.новыйИсточник")
    })
}
