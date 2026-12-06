import Foundation
import Testing
@testable import FUMStructuringOperatorMemory

final class СборкаЯдраДляПроверки {
    let каталог: URL

    init(корень: URL) throws {
        каталог = корень.appendingPathComponent(
            "Прототипы/память-структурирующих-операторов/.build/самосборка-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
    }

    deinit {
        try? FileManager.default.removeItem(at: каталог)
    }

    func собрать(_ имя: String, исходники: [Data]) throws -> URL {
        let файлы = try исходники.enumerated().map { индекс, исходник in
            let файл = каталог.appendingPathComponent("\(имя)-\(индекс).swift")
            try исходник.write(to: файл)
            return файл.path
        }
        let ядро = каталог.appendingPathComponent("\(имя)-ядро")
        #if os(macOS)
        let компилятор = URL(fileURLWithPath: "/usr/bin/xcrun")
        #else
        let компилятор = URL(fileURLWithPath: "/usr/bin/env")
        #endif
        let запуск = try ЗапускПроверки(компилятор, [
            "swiftc", "-swift-version", "6", "-strict-concurrency=complete", "-warnings-as-errors",
            "-package-name", "FUMStructuringOperatorMemory",
            "-parse-as-library", "-j", "1",
        ] + файлы + ["-o", ядро.path], папка: каталог)
        guard запуск.код == 0 else {
            throw ОшибкаИсполнения("самосборка-Swift", String(decoding: запуск.вывод.suffix(6000), as: UTF8.self))
        }
        return ядро
    }

    func выполнить(_ ядро: URL, программа: Data, вход: Data) throws -> ЗапускПроверки {
        let файлПрограммы = каталог.appendingPathComponent("программа.json")
        let файлВхода = каталог.appendingPathComponent("вход.json")
        try программа.write(to: файлПрограммы)
        try вход.write(to: файлВхода)
        return try ЗапускПроверки(ядро, [файлПрограммы.path, файлВхода.path], папка: каталог)
    }
}

extension СборкаЯдраДляПроверки {
    private struct Состав: Decodable {
        let схема: String
        let исходники: [String]
    }

    private struct ВходСборки: Encodable {
        let исходники: [String]
    }

    private struct Выпуск: Decodable {
        let схема: String
        let исходники: [String]
    }

    func выпуститьТекстовыйПрофиль(корень: URL) throws -> (URL, URL) {
        let пакет = корень.appendingPathComponent("fuma/packages/самопоставка-ядра-текстовый-профиль")
        let декодировщик = JSONDecoder()
        let состав = try декодировщик.decode(Состав.self, from: Data(contentsOf: пакет.appendingPathComponent("состав.json")))
        try #require(состав.схема == "fum.состав-самостоятельного-ядра.1")
        let граница = корень.resolvingSymlinksInPath().path + "/"
        let части = try состав.исходники.map { путь in
            let адрес = корень.appendingPathComponent(путь).resolvingSymlinksInPath()
            try #require(адрес.path.hasPrefix(граница))
            return try String(contentsOf: адрес, encoding: .utf8)
        }
        let вход = try каноническиеДанные(ВходСборки(исходники: части))
        let определение = try ОпределениеОператора.разобрать(Data(contentsOf: пакет.appendingPathComponent("определение.json")))
        let выдачаA = try AutomationExecutor.выполнить(
            определение, вход: .текст(String(decoding: вход, as: UTF8.self)))
        guard case .текст(let JSON) = выдачаA.результат else {
            throw ОшибкаИсполнения("самосборка", "Ожидался JSON выпуска ядра")
        }
        func исходники(_ выдача: Data) throws -> [Data] {
            let выпуск = try декодировщик.decode(Выпуск.self, from: выдача)
            try #require(выпуск.схема == "fum.выпуск-самостоятельного-ядра.1")
            try #require(выпуск.исходники.count == состав.исходники.count)
            return выпуск.исходники.map { Data($0.utf8) }
        }
        let начальныйВыпуск = try исходники(Data(JSON.utf8))
        let метка = "// Сгенерировано FUMA. Исходная часть входит в состав пакета.\n"
        #expect(начальныйВыпуск == части.map { Data((метка + $0).utf8) })
        let ядроB = try собрать("B", исходники: начальныйВыпуск)
        let выдачаB = try выполнить(ядроB, программа: определение.данные(), вход: вход)
        try #require(выдачаB.код == 0, "\(String(decoding: выдачаB.вывод.prefix(512), as: UTF8.self))")
        #expect(выдачаB.вывод == Data((JSON + "\n").utf8))
        let ядроC = try собрать("C", исходники: исходники(выдачаB.вывод))
        let выдачаC = try выполнить(ядроC, программа: определение.данные(), вход: вход)
        try #require(выдачаC.код == 0, "\(String(decoding: выдачаC.вывод.prefix(512), as: UTF8.self))")
        #expect(выдачаC.вывод == выдачаB.вывод)

        let уточнение = "// Проверка: изменённый вход сборки.\n"
        let изменённыеЧасти = [уточнение + части[0]] + части.dropFirst()
        let изменённыйВход = try каноническиеДанные(ВходСборки(исходники: изменённыеЧасти))
        let изменённыйВыпуск = try выполнить(ядроC, программа: определение.данные(), вход: изменённыйВход)
        try #require(изменённыйВыпуск.код == 0)
        #expect(try исходники(изменённыйВыпуск.вывод) == изменённыеЧасти.map { Data((метка + $0).utf8) })
        return (ядроB, ядроC)
    }
}
