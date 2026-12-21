import CryptoKit
import Foundation
import FUMStructuringOperatorMemory
import ИсторияВерсий
import КонтейнерНаблюдений

typealias Объект = [String: Any]

enum ОтказПроверки: Error {
    case аргументы, каталог, ответ(Int), результат(String), квитанцияКадра(Int)
    case ожиданиеКадра(ожидался: Int, подготовлен: Int?, предъявлен: Int?,
                       поверхностьПодключена: Bool?, поколениеРазмера: Int?)
    case ожиданиеРазмера(после: Int, получено: Int?, поверхностьПодключена: Bool?)
}

func открытьИсторию(_ корень: URL, каталог: URL, толькоЧтение: Bool = false, текст: String = "x") throws
    -> ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA> {
    let данные = try Data(contentsOf: корень.appending(path: "fuma/packages/история-версий/переход.json"))
    let основа = СнимокТекстовогоРедактораFUMA(.init(текст: .init(номер: 0, текст: текст, начало: min(1, текст.count), конец: min(1, текст.count))))
    return try .init(программа: .разобрать(данные), основание: основа,
        профиль: "текстовый-буфер.1", каталог: каталог, толькоЧтение: толькоЧтение)
}

func открытьВвод(_ корень: URL) throws -> ВводРедактораFUMA {
    func данные(_ путь: String) throws -> Data {
        try Data(contentsOf: корень.appending(path: "fuma/packages/" + путь))
    }
    func программа(_ путь: String) throws -> ОпределениеОператора {
        try .разобрать(данные(путь))
    }
    return try ВводРедактораFUMA(
        ввод: .init(назначение: программа("раскладка-клавиатуры/определение.json"),
                    переход: программа("текстовый-буфер/переход.json")),
        маршрут: программа("текстовый-буфер/маршрут-клавиши.json"),
        поиск: программа("текстовый-буфер/поиск-leap.json"),
        команды: .init(данные("раскладка-клавиатуры/команды-leap.json")))
}

func подготовить(_ корень: URL, каталог: URL) throws -> UUID {
    let история = try открытьИсторию(корень, каталог: каталог)
    let редактор = try РедакторСИсториейFUMA(ввод: открытьВвод(корень), история: история)
    let таблица = try ТаблицаКлавишFUMA(Data(#"{"вниз":{"0":{"4":{"операция":"вставить","текст":"ab"}}}}"#.utf8))
    try редактор.принять(.init(номер: 1, клавиша: 4, фаза: .вниз, модификаторы: 0), раскладка: таблица)
    guard редактор.номерВерсии == 1, редактор.память.текст.текст == "xab"
    else { throw ОтказПроверки.результат("подготовка архива") }
    let сеанс = UUID()
    let показ = ЖурналПредъявленияFUMA(каталог: каталог, сеанс: сеанс)
    let размеры = try ЖурналРазмеровFUMA(
        программа: Data(contentsOf: корень.appending(path: "fuma/packages/граница-записи/размер-поверхности.json")),
        каталог: ЖурналРазмеровFUMA.каталог(в: каталог, сеанс: сеанс))
    let размер = try размеры.подтвердить(ширина: 100, высота: 100, масштаб: 1)
    _ = try размеры.подтвердить(ширина: 120, высота: 100, масштаб: 1)
    let определение = try ОпределениеОператора.разобрать(Data(contentsOf:
        корень.appending(path: "fuma/packages/текстовый-буфер/выбор-указателем.json")))
    guard let версия = история.ссылкаНаВерсию,
          let геометрия = ГеометрияПредъявленияFUMA.вписать(исходник: .init(100, 100), текстура: .init(100, 100))
    else { throw ОтказПроверки.результат("подготовка сцены") }
    try показ.записать(кадр: 1, версия: версия, ширина: 100, высота: 100, масштаб: 1,
        времяMetalСекунды: 1, сборка: "синтетическая-проверка", поколениеРазмера: размер.поколение,
        сцена: .init(геометрия: геометрия, строка: .init(границыГрафем: [0, 20, 60, 100], полоса: 0..<100),
            отпечатокВыбора: ПредъявлениеFUMA.СценаСтроки.отпечаток(определение),
            определениеВыбора: определение.данные()), позицияИстории: редактор.последняяЗаписьИстории)
    return сеанс
}

func проверитьПриёмкуПерераскладки(_ корень: URL) throws {
    struct Случай: Decodable {
        let имя: String
        let вход: [String: Int]
        let ожидание: Int
    }
    func определить(_ пакет: String) throws -> ОпределениеОператора {
        let адрес = корень.appending(path: "fuma/packages/\(пакет)/определение.json")
        return try ОпределениеОператора.разобрать(Data(contentsOf: адрес))
    }
    func результат(_ оператор: ОпределениеОператора, _ вход: [String: Int]) throws -> Int {
        let данные = try JSONEncoder().encode(вход)
        let исполнение = try AutomationExecutor.выполнить(оператор,
            вход: .текст(String(decoding: данные, as: UTF8.self)))
        guard case .текст(let ответ) = исполнение.результат, let число = Int(ответ)
        else { throw ОтказПроверки.результат("тип результата приёмки FUMA") }
        return число
    }

    let адрес = корень.appending(path: "fuma/packages/приёмка-перераскладки/примеры-проверок.json")
    let случаи = try JSONDecoder().decode([Случай].self, from: Data(contentsOf: адрес))
    guard !случаи.isEmpty else { throw ОтказПроверки.результат("нет примеров приёмки") }
    let приёмка = try определить("приёмка-перераскладки")
    let сверка = try определить("сверка-результата-теста")
    for случай in случаи {
        let факт = try результат(приёмка, случай.вход)
        let пара = ["ожидание": случай.ожидание, "наблюдение": факт]
        guard try результат(сверка, пара) == 1 else {
            throw ОтказПроверки.результат("\(случай.имя): ожидалось \(случай.ожидание), получено \(факт)")
        }
    }
    guard try результат(сверка, ["ожидание": 0, "наблюдение": 1]) == 0 else {
        throw ОтказПроверки.результат("FUMA не обнаружила намеренное расхождение")
    }
    print("FUMA сверила \(случаи.count) случаев приёмки и обнаружила намеренное расхождение.")
}

struct СеансПроверки {
    private let вход: FileHandle
    private let выход: FileHandle
    private var следующий = 0
    private let приёмкаПерераскладки: ОпределениеОператора

    init(вход: FileHandle, выход: FileHandle, приёмкаПерераскладки: ОпределениеОператора) {
        self.вход = вход
        self.выход = выход
        self.приёмкаПерераскладки = приёмкаПерераскладки
    }

    private func записать(_ сообщение: Объект) throws {
        try вход.write(contentsOf: JSONSerialization.data(withJSONObject: сообщение) + Data([10]))
    }

    mutating func запрос(_ метод: String, параметры: Объект = [:]) throws -> Объект {
        let номер = следующий
        следующий += 1
        try записать(["jsonrpc": "2.0", "id": номер, "method": метод, "params": параметры])
        var строка = Data()
        // Объединённый срез лент кадра и версий может превышать 16 КиБ.
        let пределОтвета = 1024 * 1024
        while строка.count <= пределОтвета, let байт = try выход.read(upToCount: 1)?.first {
            if байт == 10 {
                guard let ответ = try JSONSerialization.jsonObject(with: строка) as? Объект,
                      ответ["id"] as? Int == номер, let итог = ответ["result"] as? Объект
                else { throw ОтказПроверки.ответ(номер) }
                return итог
            }
            строка.append(байт)
        }
        throw ОтказПроверки.результат("ответ \(номер) \(параметры["name"] ?? метод), байтов \(строка.count)")
    }

    mutating func начать() throws {
        _ = try запрос("initialize", параметры: [
            "protocolVersion": "2025-06-18", "capabilities": [:],
            "clientInfo": ["name": "fuma-selection-check", "version": "1"],
        ])
        try записать(["jsonrpc": "2.0", "method": "notifications/initialized"])
        let список = try запрос("tools/list")
        let имена = (список["tools"] as? [Объект] ?? []).compactMap { $0["name"] as? String }
        guard Set(имена) == ["editor_layout", "editor_viewport", "editor_test_scroll", "editor_test_key", "editor_measure_test_queue", "editor_test_history_move", "editor_selection", "editor_restore_selection", "editor_search_history", "editor_preview_selective_undo", "editor_apply_selective_undo",
            "editor_read_board", "editor_read_board_feed", "editor_read_frame_episode", "editor_read_frame_feed", "editor_read_version_feed", "editor_read_history_slice", "editor_replay_input",
            "editor_replay_input_record", "editor_read_size_feed", "editor_replay_scroll", "editor_replay_layout", "editor_measure_input",
            "editor_test_surface", "editor_test_attention", "editor_test_attention_context", "editor_test_delayed_pointer",
            "editor_test_pixels", "editor_test_restore_pointer", "editor_test_arm_physical_pointer", "editor_test_current_pointer",
            "editor_test_physical_pointer", "editor_snapshot_history", "editor_test_continue_history",
            "editor_scene_state", "editor_scene_press", "editor_test_scene_click", "editor_test_scene_accessibility"]
        else { throw ОтказПроверки.результат("список инструментов") }
    }

    mutating func инструмент(_ имя: String, _ вход: Объект, ожидаетсяОтказ: Bool = false) throws -> Объект {
        let ответ = try запрос("tools/call", параметры: ["name": имя, "arguments": вход])
        guard ответ["isError"] as? Bool == ожидаетсяОтказ else {
            let сообщение = (ответ["content"] as? [Объект])?.first?["text"] as? String ?? имя
            throw ОтказПроверки.результат(сообщение)
        }
        if ожидаетсяОтказ { return ответ }
        guard let данные = ответ["structuredContent"] as? Объект else { throw ОтказПроверки.результат(имя) }
        return данные
    }

    mutating func ждатьПоверхность(подключена: Bool) throws {
        let предел = ContinuousClock.now.advanced(by: .seconds(3))
        repeat {
            let состояние = try инструмент("editor_test_surface", [:])
            if состояние["surfaceAttached"] as? Bool == подключена { return }
            Thread.sleep(forTimeInterval: 0.05)
        } while ContinuousClock.now < предел
        throw ОтказПроверки.результат("состояние поверхности при изменении доступа: \(подключена)")
    }

    mutating func ждатьКадр(_ номер: Int) throws {
        let предел = ContinuousClock.now.advanced(by: .seconds(5))
        var подготовлен: Int?
        var предъявлен: Int?
        repeat {
            let состояние = try инструмент("editor_selection", ["start": 0, "end": 0])
            подготовлен = состояние["frame"] as? Int
            предъявлен = состояние["presentedFrame"] as? Int
            if предъявлен == номер { return }
            Thread.sleep(forTimeInterval: 0.05)
        } while ContinuousClock.now < предел
        let поверхность = try? инструмент("editor_test_surface", [:])
        throw ОтказПроверки.ожиданиеКадра(ожидался: номер, подготовлен: подготовлен, предъявлен: предъявлен,
            поверхностьПодключена: поверхность?["surfaceAttached"] as? Bool,
            поколениеРазмера: (поверхность?["size"] as? Объект)?["поколение"] as? Int)
    }

    mutating func ждатьПерераскладку(ширина: Int, прежняяВысота: Int, высотаМеняется: Bool, нуженПоказ: Bool)
        throws -> (кадр: Int, высота: Int) {
        let предел = ContinuousClock.now.advanced(by: .seconds(5))
        repeat {
            let состояние = try инструмент("editor_selection", ["start": 0, "end": 0])
            if let текущаяШирина = состояние["layoutWidth"] as? Int,
               let высота = состояние["layoutHeight"] as? Int,
               let кадр = состояние["frame"] as? Int {
                var вход = ["ширина": текущаяШирина, "высота": высота, "кадр": кадр]
                вход["показан"] = (состояние["presentedFrame"] as? Int) ?? 0
                вход["ожидаемаяШирина"] = ширина
                вход["прежняяВысота"] = прежняяВысота
                вход["высотаМеняется"] = высотаМеняется ? 1 : 0
                вход["нуженПоказ"] = нуженПоказ ? 1 : 0
                let данные = try JSONSerialization.data(withJSONObject: вход)
                let итог = try AutomationExecutor.выполнить(приёмкаПерераскладки,
                    вход: .текст(String(decoding: данные, as: UTF8.self))).результат
                guard case .текст(let ответ) = итог, ["0", "1"].contains(ответ)
                else { throw ОтказПроверки.результат("ответ FUMA о перераскладке") }
                if ответ == "1" { return (кадр, высота) }
            }
            Thread.sleep(forTimeInterval: 0.05)
        } while ContinuousClock.now < предел
        throw ОтказПроверки.результат("перераскладка при ширине \(ширина)")
    }

    mutating func ждатьРазмер(после поколения: Int) throws -> РазмерПоверхностиFUMA {
        let предел = ContinuousClock.now.advanced(by: .seconds(5))
        var получено: Int?
        var поверхностьПодключена: Bool?
        repeat {
            let состояние = try инструмент("editor_test_surface", [:])
            поверхностьПодключена = состояние["surfaceAttached"] as? Bool
            получено = nil
            if let поля = состояние["size"] as? Объект {
                let данные = try JSONSerialization.data(withJSONObject: поля)
                let размер = try JSONDecoder().decode(РазмерПоверхностиFUMA.self, from: данные)
                получено = размер.поколение
                if размер.поколение > поколения { return размер }
            }
            Thread.sleep(forTimeInterval: 0.05)
        } while ContinuousClock.now < предел
        throw ОтказПроверки.ожиданиеРазмера(после: поколения, получено: получено,
                                           поверхностьПодключена: поверхностьПодключена)
    }
}

func сОкном<Итог>(_ программа: URL, корень: URL, каталог: URL, аргументыОкна: [String] = [],
                  пределСекунд: Int = 20, потоковыйUnicode: Bool = false, бюджетОтветов: String? = nil,
                  _ проверить: (inout СеансПроверки) throws -> Итог) throws -> Итог {
    let окно = Process()
    let вход = Pipe()
    let выход = Pipe()
    окно.executableURL = программа
    let профиль = потоковыйUnicode ? ["--потоковый-ввод-unicode"] : []
    окно.arguments = ["--проверка-отладочного-mcp"] + профиль + [корень.path, "--история", каталог.path] + аргументыОкна
    if ProcessInfo.processInfo.environment["FUMA_POINTER_BACKGROUND"] == "1" {
        окно.arguments?.append("--без-активации")
    }
    var среда = ["PATH": "/usr/bin:/bin", "LC_ALL": "C"]
    среда["FUMA_POINTER_RESPONSE_LIMIT"] = бюджетОтветов
    среда["FUMA_MEASURE_USER_ACTIVITY"] = ProcessInfo.processInfo.environment["FUMA_MEASURE_USER_ACTIVITY"]
    окно.environment = среда
    окно.standardInput = вход
    окно.standardOutput = выход
    try окно.run()
    defer {
        try? вход.fileHandleForWriting.close()
        if окно.isRunning { окно.terminate() }
        окно.waitUntilExit()
    }
    DispatchQueue.global().asyncAfter(deadline: .now() + .seconds(пределСекунд)) {
        if окно.isRunning { окно.terminate() }
    }

    let определение = корень.appending(path: "fuma/packages/приёмка-перераскладки/определение.json")
    let приёмка = try ОпределениеОператора.разобрать(Data(contentsOf: определение))
    var сеанс = СеансПроверки(вход: вход.fileHandleForWriting, выход: выход.fileHandleForReading,
        приёмкаПерераскладки: приёмка)
    try сеанс.начать()
    let итог = try проверить(&сеанс)
    try вход.fileHandleForWriting.close()
    окно.waitUntilExit()
    guard окно.terminationReason == .exit, окно.terminationStatus == 0
    else { throw ОтказПроверки.результат("закрытие окна") }
    return итог
}

func проверитьОкно(_ программа: URL, корень: URL, каталог: URL, архивныйСеанс: UUID,
                  нуженПоказ: Bool, физическоеУказание: Bool) throws
    -> (сеанс: UUID, кадр: Int, версия: СсылкаНаВерсиюFUMA, размеры: [РазмерПоверхностиFUMA],
        снимок: (запись: Int, отпечаток: String, ширина: Int, высота: Int)?,
        указание: (ревизия: РевизияРедактораFUMA, свидетельство: Объект, причины: [String: [String]])?) {
    try сОкном(программа, корень: корень, каталог: каталог) { сеанс in
        try проверитьРедактор(&сеанс, архивныйСеанс: архивныйСеанс, нуженПоказ: нуженПоказ,
                              физическоеУказание: физическоеУказание)
    }
}

/// Подаёт только пакет синтетического редактора в явно выбранный профиль модельного шага.
func проверитьМодельныйВход(_ байтыПакета: Data, отпечаток: String, проба: String) throws {
    guard проба.hasPrefix("/") else { throw ОтказПроверки.аргументы }
    let среда = ProcessInfo.processInfo.environment
    let codex = среда["FUMA_TEST_CONTEXT_CODEX"]
    let каталог = среда["FUMA_TEST_CONTEXT_CODEX_CATALOG"]
    guard (codex == nil && каталог == nil) ||
        (codex?.hasPrefix("/") == true && каталог?.hasPrefix("/") == true)
    else { throw ОтказПроверки.аргументы }
    let ввод = String(decoding: байтыПакета, as: UTF8.self)
    let провайдер: [String: String]
    let сообщения: [[String: String]]
    let аргументы: [String]
    if let codex, let каталог {
        провайдер = ["kind": "codex-cli", "id": "fum.codex-cli.model-only.v1",
                     "model": "gpt-6.2-sol", "runtime": "codex-cli/0.174.0"]
        сообщения = [
            ["role": "system", "content": "Из синтетического JSON-пакета возьми целое поле обращение и верни только его десятичную запись."],
            ["role": "user", "content": ввод],
        ]
        аргументы = ["codex-step", codex, каталог]
    } else {
        провайдер = ["kind": "stub", "id": "fum.deterministic-echo.v1",
                     "model": "deterministic-echo", "runtime": "FUMPureModelStep/1"]
        сообщения = [["role": "user", "content": ввод]]
        аргументы = ["stdin"]
    }
    let запрос: Объект = [
        "schema_version": 1, "invocation_id": "fixture-attention-context",
        "provider": провайдер,
        "messages": сообщения,
        "response_format": "text",
        "limits": ["max_output_bytes": codex == nil ? 8192 : 64, "timeout_milliseconds": codex == nil ? 1000 : 60000],
        "capabilities": ["tools": false, "files": false, "network": false],
    ]
    let процесс = Process()
    let вход = Pipe()
    let выход = Pipe()
    процесс.executableURL = URL(filePath: проба)
    процесс.arguments = аргументы
    if codex == nil { процесс.environment = ["PATH": "/usr/bin:/bin", "LC_ALL": "C"] }
    процесс.standardInput = вход
    процесс.standardOutput = выход
    try процесс.run()
    defer {
        try? вход.fileHandleForWriting.close()
        if процесс.isRunning { процесс.terminate() }
        процесс.waitUntilExit()
    }
    DispatchQueue.global().asyncAfter(deadline: .now() + .seconds(codex == nil ? 5 : 70)) {
        if процесс.isRunning { процесс.terminate() }
    }
    let байтыЗапроса = try JSONSerialization.data(withJSONObject: запрос, options: [.sortedKeys, .withoutEscapingSlashes])
    let хэшЗапроса = "sha256:" + SHA256.hash(data: байтыЗапроса).map { String(format: "%02x", $0) }.joined()
    try вход.fileHandleForWriting.write(contentsOf: байтыЗапроса)
    try вход.fileHandleForWriting.close()
    let ответ = try выход.fileHandleForReading.readToEnd() ?? Data()
    процесс.waitUntilExit()
    guard процесс.terminationStatus == 0,
          let результат = try JSONSerialization.jsonObject(with: ответ) as? Объект,
          результат["invocation_id"] as? String == "fixture-attention-context",
          результат["status"] as? String == "completed",
          результат["provider"] as? [String: String] == провайдер,
          let вывод = результат["output"] as? Объект,
          вывод["finish_reason"] as? String == "stop",
          let текст = вывод["content"] as? String,
          (codex == nil ? Data(текст.utf8) == байтыПакета : текст.trimmingCharacters(in: .whitespacesAndNewlines) == "0")
    else { throw ОтказПроверки.результат("модельный вход контекста") }
    guard результат["input_sha256"] as? String == хэшЗапроса else {
        throw ОтказПроверки.результат("отпечаток модельного запроса контекста")
    }
    let профиль = codex == nil ? "локальный echo" : "Codex CLI"
    print("Контекст синтетического редактора принят (\(профиль)): SHA-256 пакета \(отпечаток), SHA-256 входа \(хэшЗапроса).")
}

func проверитьРедактор(_ сеанс: inout СеансПроверки, архивныйСеанс: UUID,
                       нуженПоказ: Bool, физическоеУказание: Bool) throws
    -> (сеанс: UUID, кадр: Int, версия: СсылкаНаВерсиюFUMA, размеры: [РазмерПоверхностиFUMA],
        снимок: (запись: Int, отпечаток: String, ширина: Int, высота: Int)?,
        указание: (ревизия: РевизияРедактораFUMA, свидетельство: Объект, причины: [String: [String]])?) {
    func причины(_ действие: String) throws -> String {
        let ответ = try сеанс.инструмент("editor_test_attention", ["action": действие])
        guard let строка = ответ["status"] as? String else { throw ОтказПроверки.результат("нет состояния") }
        return строка
    }
    guard try причины("read") == "Обращений пока нет",
          try причины("view") == "Обращение 0 · достигнуто 3 · недоступно 0"
    else { throw ОтказПроверки.результат("первое обращение") }
    let наблюдение = try сеанс.инструмент("editor_selection", ["start": 0, "end": 1])
    guard let ревизияКонтекста = наблюдение["revision"] as? Объект else {
        throw ОтказПроверки.результат("нет ревизии контекста")
    }
    let запросКонтекста: Объект = ["revision": ревизияКонтекста]
    let контекст = try сеанс.инструмент("editor_test_attention_context", запросКонтекста)
    let повторКонтекста = try сеанс.инструмент("editor_test_attention_context", запросКонтекста)
    guard let base64 = контекст["context"] as? String, повторКонтекста["context"] as? String == base64,
          let байты = Data(base64Encoded: base64) else { throw ОтказПроверки.результат("байты контекста") }
    let sha256 = SHA256.hash(data: байты).map { String(format: "%02x", $0) }.joined()
    guard контекст["sha256"] as? String == sha256, повторКонтекста["sha256"] as? String == sha256 else {
        throw ОтказПроверки.результат("отпечаток контекста")
    }
    let пакет = try JSONDecoder().decode(ПодготовленныйКонтекстВниманияFUMA.self, from: байты)
    let ожидаемая = try JSONDecoder().decode(РевизияРедактораFUMA.self,
        from: JSONSerialization.data(withJSONObject: ревизияКонтекста))
    guard пакет.ревизия == ожидаемая, пакет.обращение == 0,
          пакет.внешниеКаналы == .неПодключены,
          пакет.ответы.map(\.раздел) == [.обращение, .причины, .снимок] else {
        throw ОтказПроверки.результат("метаданные контекста")
    }
    var чужаяРевизия = ревизияКонтекста
    чужаяРевизия["сеанс"] = UUID().uuidString
    _ = try сеанс.инструмент("editor_test_attention_context", ["revision": чужаяРевизия], ожидаетсяОтказ: true)
    struct КвитанцияКонтекста: Encodable {
        let тип = "fum.проверка-получения-контекста.1"
        let ревизия: РевизияРедактораFUMA
        let обращение: Int
        let sha256: String
        let байтов: Int
        let повторСовпал = true
        let чужаяРевизияОтклонена = true
    }
    let квитанция = КвитанцияКонтекста(ревизия: пакет.ревизия, обращение: 0, sha256: sha256, байтов: байты.count)
    print(String(decoding: try каноническиеДанные(квитанция), as: UTF8.self))
    print("Контекст внимания повторён побайтно. Чужая ревизия отклонена.")
    if let проба = ProcessInfo.processInfo.environment["FUMA_TEST_MODEL_STEP_PROBE"] {
        try проверитьМодельныйВход(байты, отпечаток: sha256, проба: проба)
    }
    let раскладка = try сеанс.инструмент("editor_layout", ["layout": "qwerty"])
    let возврат = try сеанс.инструмент("editor_layout", ["layout": "dvorak"])
    guard раскладка["layout"] as? String == "qwerty", возврат["previous"] as? String == "qwerty"
    else { throw ОтказПроверки.результат("раскладка") }
    if !нуженПоказ {
        let поверхность = try сеанс.инструмент("editor_test_surface", [:])
        if поверхность["size"] is NSNull {
            _ = try сеанс.инструмент("editor_test_surface", ["width": 800, "height": 300])
        }
    }
    let первыйРазмер = try сеанс.ждатьРазмер(после: 0)
    guard let масштаб = первыйРазмер.масштаб else { throw ОтказПроверки.результат("масштаб поверхности") }
    let ширинаВПунктах = Double(первыйРазмер.ширина) / масштаб
    let цельШирины = (640...944).contains(ширинаВПунктах) ? Int(ширинаВПунктах.rounded(.up)) + 80 : 640
    let высотаВПунктах = Double(первыйРазмер.высота) / масштаб
    let цельВысоты = высотаВПунктах <= 360 ? Int(высотаВПунктах.rounded(.up)) + 80 : 200
    _ = try сеанс.инструмент("editor_test_surface", ["width": цельШирины, "height": цельВысоты])
    let второйРазмер = try сеанс.ждатьРазмер(после: первыйРазмер.поколение)
    guard второйРазмер.ширина != первыйРазмер.ширина else { throw ОтказПроверки.результат("изменение ширины") }
    guard второйРазмер.высота != первыйРазмер.высота else { throw ОтказПроверки.результат("изменение высоты") }
    let перваяВысота = Int((Double(первыйРазмер.высота) / масштаб).rounded())
    let послеРазмера = try сеанс.ждатьПерераскладку(
        ширина: цельШирины, прежняяВысота: перваяВысота, высотаМеняется: true, нуженПоказ: нуженПоказ)
    let кадрДоПравки = послеРазмера.кадр
    var размеры = [первыйРазмер, второйРазмер]
    if нуженПоказ {
        for ширина in [720, 880, 680] {
            let прежний = размеры[размеры.count - 1]
            _ = try сеанс.инструмент("editor_test_surface", ["width": ширина])
            let новый = try сеанс.ждатьРазмер(после: прежний.поколение)
            guard новый.ширина != прежний.ширина else {
                throw ОтказПроверки.результат("горизонтальное изменение размера")
            }
            _ = try сеанс.ждатьПерераскладку(
                ширина: ширина, прежняяВысота: послеРазмера.высота, высотаМеняется: false, нуженПоказ: true)
            размеры.append(новый)
        }
    }
    let источник = try сеанс.инструмент("editor_selection", ["start": 0, "end": 1, "version": 0])
    let цель = try сеанс.инструмент("editor_selection", ["start": 1, "end": 2])
    guard let адресИсточника = источник["selection"] as? Объект, let адресЦели = цель["selection"],
          let ревизия = цель["revision"] as? Объект, let идентификатор = ревизия["сеанс"] as? String,
          let uuid = UUID(uuidString: идентификатор) else { throw ОтказПроверки.результат("адрес цели") }
    _ = try сеанс.инструмент("editor_selection", ["start": 2, "end": 1], ожидаетсяОтказ: true)
    var неверныйИсточник = адресИсточника
    неверныйИсточник["end"] = -1
    _ = try сеанс.инструмент("editor_restore_selection",
        ["source": неверныйИсточник, "target": адресЦели, "revision": ревизия], ожидаетсяОтказ: true)
    let замена: Объект = ["source": адресИсточника, "target": адресЦели, "revision": ревизия]
    if !нуженПоказ {
        _ = try сеанс.инструмент("editor_test_arm_physical_pointer", замена, ожидаетсяОтказ: true)
        let состояние = try сеанс.инструмент("editor_test_physical_pointer", ["action": "read"])
        guard состояние["holding"] as? Bool == false, состояние["pointerSelection"] == nil
        else { throw ОтказПроверки.результат("кадр удержан без квитанции") }
    }
    let прежниеПиксели = нуженПоказ ? try сеанс.инструмент("editor_test_pixels", [:]) : nil
    let инструментЗамены = физическоеУказание ? "editor_test_arm_physical_pointer"
        : (нуженПоказ ? "editor_test_restore_pointer" : "editor_restore_selection")
    var итог = try сеанс.инструмент(инструментЗамены, замена)
    if физическоеУказание {
        guard let точка = итог["target"] as? Объект,
              let x = точка["windowX"] as? Int, let y = точка["windowY"] as? Int
        else { throw ОтказПроверки.результат("цель физического щелчка") }
        FileHandle.standardError.write(Data(
            "Щёлкните мышью или трекпадом по «a» в прежнем кадре. Точка (\(x), \(y)) в пунктах от нижнего левого угла окна.\n".utf8))
        let предел = ContinuousClock.now.advanced(by: .seconds(120))
        while true {
            let ответ = try сеанс.инструмент("editor_test_physical_pointer", ["action": "read"])
            if ответ["pointerSelection"] != nil {
                итог.merge(ответ) { прежнее, _ in прежнее }
                break
            }
            guard ответ["holding"] as? Bool == true, ContinuousClock.now < предел else {
                _ = try? сеанс.инструмент("editor_test_physical_pointer", ["action": "cancel"])
                throw ОтказПроверки.результат("физический щелчок не подтверждён")
            }
            Thread.sleep(forTimeInterval: 0.2)
        }
    }
    guard итог["outcome"] as? String == "сохранено", let кадрПослеПравки = итог["frame"] as? Int, кадрПослеПравки > кадрДоПравки,
          let запись = итог["version"] else { throw ОтказПроверки.результат("восстановление: до \(кадрДоПравки), после \(итог["frame"] ?? "нет кадра"), исход \(итог["outcome"] ?? "нет исхода")") }
    let версия = try JSONDecoder().decode(СсылкаНаВерсиюFUMA.self, from: JSONSerialization.data(withJSONObject: запись))
    _ = try сеанс.инструмент("editor_restore_selection", замена, ожидаетсяОтказ: true)
    let устаревшийКонтекст = try сеанс.инструмент("editor_test_attention_context", запросКонтекста, ожидаетсяОтказ: true)
    guard устаревшийКонтекст["structuredContent"] == nil,
          (устаревшийКонтекст["content"] as? [Объект])?.first?["text"] as? String == "Контекст по указанной ревизии недоступен",
          let новаяРевизия = итог["revision"] as? Объект else {
        throw ОтказПроверки.результат("устаревшая ревизия контекста после правки")
    }
    let новая = try JSONDecoder().decode(РевизияРедактораFUMA.self,
        from: JSONSerialization.data(withJSONObject: новаяРевизия))
    let новыйКонтекст = try сеанс.инструмент("editor_test_attention_context", ["revision": новаяРевизия])
    guard новая != ожидаемая, новая.сеанс == ожидаемая.сеанс,
          let новыйBase64 = новыйКонтекст["context"] as? String,
          let новыеБайты = Data(base64Encoded: новыйBase64),
          новыеБайты != байты else { throw ОтказПроверки.результат("новая ревизия контекста") }
    let новыйПакет = try JSONDecoder().decode(ПодготовленныйКонтекстВниманияFUMA.self, from: новыеБайты)
    let новыйSHA256 = SHA256.hash(data: новыеБайты).map { String(format: "%02x", $0) }.joined()
    guard новыйПакет.ревизия == новая, новыйКонтекст["sha256"] as? String == новыйSHA256,
          новыйПакет.ответы.map(\.раздел) == пакет.ответы.map(\.раздел),
          новыйПакет.внешниеКаналы == .неПодключены else { throw ОтказПроверки.результат("границы нового контекста") }
    print("Контекст прежней ревизии отклонён после правки. Контекст новой ревизии прочитан.")
    var свидетельство: (Int, String, Int, Int)?
    var указаниеИзОкна: (РевизияРедактораFUMA, Объект, [String: [String]])?
    if нуженПоказ {
        if ProcessInfo.processInfo.environment["FUMA_POINTER_BACKGROUND"] == "1",
           итог["pointerRecordingResumed"] as? Bool != true {
            throw ОтказПроверки.результат("нет подтверждения переключения наблюдения")
        }
        guard итог["pointerSelection"] as? String == "a",
              let прежнееСвидетельство = итог["pointerSnapshot"] as? Объект,
              let кадрУказания = прежнееСвидетельство["кадр"] as? Int,
              кадрУказания == прежниеПиксели?["frame"] as? Int,
              прежнееСвидетельство["запись"] as? Int == прежниеПиксели?["record"] as? Int,
              let данные = прежнееСвидетельство["свидетельство"] as? Объект,
              данные["sha256"] as? String == прежниеПиксели?["sha256"] as? String,
              let ревизияПослеПравки = итог["revision"],
              let причины = итог["pointerCauses"] as? [String: [String]]
        else { throw ОтказПроверки.результат("указание по предыдущему показу") }
        указаниеИзОкна = (try JSONDecoder().decode(РевизияРедактораFUMA.self,
            from: JSONSerialization.data(withJSONObject: ревизияПослеПравки)), прежнееСвидетельство, причины)
        print("Событие AppKit после правки: FUMA прочитала прежнюю графему и свидетельство кадра \(кадрУказания).")
        try сеанс.ждатьКадр(кадрПослеПравки)
        let снимок = try сеанс.инструмент("editor_test_pixels", [:])
        guard снимок["source"] as? String == "текстураMetal", снимок["frame"] as? Int == кадрПослеПравки,
              let ширина = снимок["width"] as? Int, let высота = снимок["height"] as? Int,
              снимок["firstPixelBGRA"] as? [Int] == [255, 255, 255, 255],
              let хэш = снимок["sha256"] as? String, хэш.utf8.count == 64,
              let запись = снимок["record"] as? Int else {
            let поля = ["source", "frame", "width", "height", "firstPixelBGRA", "record"]
                .map { "\($0)=\(String(describing: снимок[$0]))" }.joined(separator: ", ")
            throw ОтказПроверки.результат("снимок текстуры: \(поля)")
        }
        свидетельство = (запись, хэш, ширина, высота)
    }
    guard try (нуженПоказ ? причины("read").hasPrefix("Обращение 1 ·") :
        причины("read") == "Обращение 0 · достигнуто 3 · недоступно 0")
    else { throw ОтказПроверки.результат("причины после изменения текста") }
    let указание: Объект = ["session": архивныйСеанс.uuidString, "record": 0, "frame": 1, "x": 30, "y": 25]
    let задержанное = try сеанс.инструмент("editor_test_delayed_pointer", указание)
    guard задержанное["значение"] as? String == "a" else {
        throw ОтказПроверки.результат("задержанное указание")
    }
    var внеКадра = указание
    внеКадра["record"] = 1
    _ = try сеанс.инструмент("editor_test_delayed_pointer", внеКадра, ожидаетсяОтказ: true)
    return (uuid, кадрПослеПравки, версия, размеры, свидетельство, указаниеИзОкна)
}

func записатьАктивныйLEAP(_ корень: URL, каталог: URL, повторов: Int) throws {
    var отношение: FileManager.URLRelationship = .other
    let файлы = FileManager.default
    try файлы.getRelationship(&отношение, ofDirectoryAt: корень, toItemAt: каталог)
    guard отношение == .other, try файлы.contentsOfDirectory(atPath: каталог.path).isEmpty
    else { throw ОтказПроверки.каталог }
    let история = try открытьИсторию(корень, каталог: каталог)
    let редактор = try РедакторСИсториейFUMA(ввод: открытьВвод(корень), история: история)
    let таблица = try ТаблицаКлавишFUMA(Data(#"{"вниз":{"1":{"4":{"операция":"вставить","текст":"x"}}}}"#.utf8))
    try редактор.принять(.init(номер: 1, клавиша: 227, фаза: .вниз, модификаторы: 8), раскладка: таблица)
    for _ in 0..<повторов {
        let номер = редактор.память.текст.номер + 1
        try редактор.принять(.init(номер: номер, клавиша: 4, фаза: .вниз, модификаторы: 9), раскладка: таблица)
    }
    guard редактор.память.поиск?.шаблон == String(repeating: "x", count: повторов), редактор.номерВерсии == 0
    else { throw ОтказПроверки.результат("подготовка активного LEAP") }
    try Data().write(to: каталог.appending(path: "готово"), options: .withoutOverwriting)
    withExtendedLifetime(редактор) { _ = try? FileHandle.standardInput.read(upToCount: 1) }
}

func размерыФайлаАрхива(_ файл: URL) throws -> (логических: Int, выделено: Int) {
    // Новый URL получает свежие значения даже при повторном замере во время записи.
    let сведения = try URL(filePath: файл.path).resourceValues(forKeys: [.fileSizeKey, .fileAllocatedSizeKey])
    guard let логических = сведения.fileSize, let выделено = сведения.fileAllocatedSize else {
        throw ОтказПроверки.результат("размер файла архива")
    }
    return (логических, выделено)
}

struct ЗамерФайловСеанса {
    let файлы: [String: (логических: Int, выделено: Int)]
    let доступноНаТоме: Int

    init(каталог: URL) throws {
        var файлы: [String: (логических: Int, выделено: Int)] = [:]
        for путь in try FileManager.default.subpathsOfDirectory(atPath: каталог.path) {
            let файл = каталог.appending(path: путь)
            let сведения = try файл.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
            if сведения.isRegularFile == true, сведения.isSymbolicLink != true {
                файлы[путь] = try размерыФайлаАрхива(файл)
            }
        }
        let том = try URL(filePath: каталог.path).resourceValues(forKeys: [.volumeAvailableCapacityKey])
        guard let доступно = том.volumeAvailableCapacity else {
            throw ОтказПроверки.результат("доступное место тома")
        }
        self.файлы = файлы
        доступноНаТоме = доступно
    }

    var логических: Int { файлы.values.reduce(0) { $0 + $1.логических } }

    func разность(с прежним: Self) -> String {
        let группы = ["сегмент.fumobs", "Размеры", "Предъявление"]
        func сумма(_ замер: Self, группа: String) -> (Int, Int) {
            замер.файлы.reduce(into: (0, 0)) { итог, файл in
                let верх = String(файл.key.split(separator: "/").first ?? "")
                let входит = группа == "прочее" ? !группы.contains(верх) : верх == группа
                if входит {
                    итог.0 += файл.value.логических
                    итог.1 += файл.value.выделено
                }
            }
        }
        return (группы + ["прочее"]).map { группа in
            let до = сумма(прежним, группа: группа)
            let после = сумма(self, группа: группа)
            return "\(группа): \(после.0 - до.0) / \(после.1 - до.1) байт"
        }.joined(separator: ", ")
    }

    func прочитатьФайлы(в каталоге: URL) throws -> [String: Data] {
        try Dictionary(uniqueKeysWithValues: файлы.keys.map { путь in
            (путь, try Data(contentsOf: каталоге.appending(path: путь)))
        })
    }
}

func проверитьСтрелкуНаГраницеAppKit(_ программа: URL, корень: URL, каталог: URL) throws {
    let (длина, позиция) = try сОкном(программа, корень: корень, каталог: каталог, пределСекунд: 90) { сеанс in
        _ = try сеанс.ждатьРазмер(после: 0)
        let начальное = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])
        guard let начальныйКадр = начальное["frame"] as? Int else { throw ОтказПроверки.результат("начальный кадр") }
        try сеанс.ждатьКадр(начальныйКадр)
        func строки(_ сеанс: inout СеансПроверки) throws -> [[Int]] {
            let область = try сеанс.инструмент("editor_viewport", [:])
            guard let показ = область["presented"] as? Объект,
                  let строки = показ["visibleRows"] as? [[Int]]
            else { throw ОтказПроверки.результат("строки кадра AppKit") }
            return строки
        }
        var длина = 0
        var диапазоны: [[Int]] = []
        for _ in 0..<12 {
            let пакет = try сеанс.инструмент("editor_test_key", ["count": 8, "queued": true, "coalesced": true])
            guard let кадр = пакет["frame"] as? Int else { throw ОтказПроверки.результат("кадр наполнения строки") }
            try сеанс.ждатьКадр(кадр)
            длина += 8
            диапазоны = try строки(&сеанс)
            if диапазоны.count > 1 { break }
        }
        guard диапазоны.count == 2, диапазоны[1].count == 2,
              let граница = диапазоны[1].first, граница > 1, граница < длина
        else { throw ОтказПроверки.результат("первая мягкая граница строки") }
        while длина > граница {
            let отмена = try сеанс.инструмент("editor_test_history_move", ["command": "отменить"])
            guard let кадр = отмена["frame"] as? Int else { throw ОтказПроверки.результат("кадр отмены") }
            try сеанс.ждатьКадр(кадр)
            длина -= 1
        }
        guard try строки(&сеанс) == [[0, граница]] else {
            throw ОтказПроверки.результат("текст непосредственно перед переносом")
        }
        let пакет = try сеанс.инструмент("editor_test_key",
            ["count": 1, "queued": true, "coalesced": true, "boundary": "up"])
        guard let кадр = пакет["frame"] as? Int else { throw ОтказПроверки.результат("кадр стрелки вверх") }
        try сеанс.ждатьКадр(кадр)
        guard try строки(&сеанс) == [[0, граница], [граница, граница + 1]] else {
            throw ОтказПроверки.результат("строки после переноса и стрелки")
        }
        return (граница + 1, 1)
    }
    let история = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: каталог)
    let текст = история.снимок.открыть(номер: история.текущая).текст
    guard текст.текст == String(repeating: "p", count: длина),
          текст.начало == позиция, текст.конец == позиция
    else { throw ОтказПроверки.результат("стрелка не использовала новую мягкую границу") }
    print("Стрелка вверх после мягкого переноса: \(длина) графем, курсор \(позиция), версия \(история.текущая).")
}

func проверитьГраницыСерииAppKit(_ программа: URL, корень: URL, каталог: URL) throws {
    try сОкном(программа, корень: корень, каталог: каталог) { сеанс in
        _ = try сеанс.ждатьРазмер(после: 0)
        let начальное = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])
        guard let начальныйКадр = начальное["frame"] as? Int else { throw ОтказПроверки.результат("начальный кадр") }
        try сеанс.ждатьКадр(начальныйКадр)

        let переносСтроки = try сеанс.инструмент("editor_test_key",
            ["count": 3, "queued": true, "coalesced": true, "boundary": "enter"])
        guard let кадрПереноса = переносСтроки["frame"] as? Int, кадрПереноса == начальныйКадр + 4
        else { throw ОтказПроверки.результат("граница Enter") }
        try сеанс.ждатьКадр(кадрПереноса)
        let доскаПереноса = try сеанс.инструмент("editor_read_board", [:])
        let поверхностьПереноса = try сеанс.инструмент("editor_viewport", [:])
        guard доскаПереноса["text"] as? String == "ppp\n",
              (доскаПереноса["version"] as? Объект)?["номер"] as? Int == 4,
              ((поверхностьПереноса["presented"] as? Объект)?["version"] as? Объект)?["номер"] as? Int == 4
        else { throw ОтказПроверки.результат("Enter не вставил перенос строки") }

        let холст = try сеанс.инструмент("editor_test_key",
            ["count": 2, "queued": true, "coalesced": true, "boundary": "escape"])
        guard let кадрХолста = холст["frame"] as? Int, кадрХолста == кадрПереноса + 3
        else { throw ОтказПроверки.результат("граница Esc") }
        try сеанс.ждатьКадр(кадрХолста)
        let доскаХолста = try сеанс.инструмент("editor_read_board", [:])
        let поверхностьХолста = try сеанс.инструмент("editor_viewport", [:])
        guard доскаХолста["text"] as? String == "",
              (доскаХолста["version"] as? Объект)?["номер"] as? Int == 6,
              let показ = поверхностьХолста["presented"] as? Объект, показ["frame"] as? Int == кадрХолста,
              показ["version"] == nil || показ["version"] is NSNull
        else { throw ОтказПроверки.результат("Esc не предъявил фоновый холст") }
        _ = try сеанс.инструмент("editor_test_key", ["count": 1, "queued": true, "coalesced": true],
            ожидаетсяОтказ: true)
    }
    let история = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: каталог)
    let переходы = try история.лентаПереходов(сЗаписи: 1, предел: 32).переходы
    for (номер, текст) in [(1, "p"), (2, "pp"), (3, "ppp"), (4, "ppp\n"), (5, "ppp\np"), (6, "ppp\npp")] {
        guard let адрес = переходы.first(where: { $0.в.номер == номер })?.в,
              try история.прочитатьВерсию(адрес).снимок.открыть(номер: номер).текст.текст == текст
        else { throw ОтказПроверки.результат("текст сохранённой версии \(номер)") }
    }
    guard история.текущая == 6 else { throw ОтказПроверки.результат("Esc изменил версию истории") }
    print("Enter и Esc прошли в хвосте пачек AppKit. Подтверждены перенос строки, холст и все шесть версий.")
}

func проверитьРостИстории(_ программа: URL, корень: URL, каталог: URL,
                          окон: Int, нуженПоказ: Bool, очередьAppKit: Bool, объединитьКадры: Bool,
                          штатнаяОчередь: Bool, потоковыйUnicode: Bool, переменныйНабор: Bool) throws {
    let клавишВОкне = 16
    let клавиш = клавишВОкне * окон
    let фраза = Array("trn trrrt rn tr nrr ttrn rrntr ")
    let текст = (0..<клавиш).map { переменныйНабор ? фраза[$0 % фраза.count] : "p" }
    let началоЗамера = ContinuousClock.now
    func сообщить(_ состояние: String) {
        try? FileHandle.standardError.write(contentsOf: Data((состояние + "\n").utf8))
    }
    func вывестиСерии(_ подтверждено: Int) {
        let заполнено = подтверждено * 16 / окон
        let полоса = String(repeating: "#", count: заполнено) + String(repeating: "-", count: 16 - заполнено)
        сообщить("Подтверждённые серии [\(полоса)] \(подтверждено)/\(окон)")
    }
    вывестиСерии(0)
    // Длинная серия тратит время на ввод, сверку доски и ожидание последнего кадра.
    let пределСекунд = 20 + окон * (нуженПоказ ? 8 : 3)
    let замеры = try сОкном(программа, корень: корень, каталог: каталог, пределСекунд: пределСекунд,
        потоковыйUnicode: потоковыйUnicode) { сеанс in
        var кадры: Set<Int> = []
        if переменныйНабор {
            _ = try сеанс.инструмент("editor_layout", ["layout": "qwerty"])
            _ = try сеанс.инструмент("editor_test_key", ["queued": true, "keys": "rx"], ожидаетсяОтказ: true)
        }
        if нуженПоказ {
            _ = try сеанс.ждатьРазмер(после: 0)
            let состояние = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])
            guard let кадр = состояние["frame"] as? Int else { throw ОтказПроверки.результат("начальный кадр") }
            try сеанс.ждатьКадр(кадр)
        }
        let основа = try ЗамерФайловСеанса(каталог: каталог)
        var предыдущий = основа
        var строки: [String] = []
        var квитанцииНс: [Int] = []
        var очередиНс: [Int] = []
        var полныеИнтервалыНс: [Int] = []
        var обработкаКлавишиНс: [Int] = []
        var послеОбработкиНс: [Int] = []
        for индекс in 1...окон {
            let начало = ContinuousClock.now
            var обработка = 0
            var маска = 0
            var запись = 0
            var синхронизация = 0
            var синхронизаций = 0
            var последнийКадр: Int?
            for пачка in 0..<(клавишВОкне / 8) {
                if очередьAppKit {
                    let начало = (индекс - 1) * клавишВОкне + пачка * 8
                    var аргументы: Объект = ["queued": true, "coalesced": объединитьКадры, "adaptive": штатнаяОчередь]
                    if переменныйНабор { аргументы["keys"] = String(текст[начало..<начало + 8]) }
                    else { аргументы["count"] = 8 }
                    let задержать = ProcessInfo.processInfo.environment["FUMA_TEST_SLOW_PRESENTATION"] == "1"
                        && индекс == 1 && пачка == 0 && штатнаяОчередь
                    if задержать { аргументы["slowPresentation"] = true }
                    let ответ = try сеанс.инструмент("editor_test_key", аргументы)
                    guard let кадр = ответ["frame"] as? Int else { throw ОтказПроверки.результат("кадр серии AppKit") }
                    try сеанс.ждатьКадр(кадр)
                    let замер = try сеанс.инструмент("editor_measure_test_queue", ["frame": кадр])
                    if задержать {
                        guard замер["typedDuringWrite"] as? Bool == true else {
                            throw ОтказПроверки.результат("клавиша во время задержанной записи показа")
                        }
                        сообщить("Во время задержанной записи показа принята следующая клавиша.")
                    }
                    guard замер["measuredKeys"] as? Int == 8,
                          let раскладкаНс = замер["maskNs"] as? Int, раскладкаНс > 0,
                          let записьНс = замер["writeNs"] as? Int, записьНс > 0,
                          let синхронизацияНс = замер["syncNs"] as? Int, синхронизацияНс > 0,
                          let числоСинхронизаций = замер["syncCount"] as? Int, числоСинхронизаций >= 8 else {
                        throw ОтказПроверки.результат("замер раскладки и записи всей пачки AppKit")
                    }
                    guard let возраст = замер["eventAgeNs"] as? [Int], возраст.count == 16,
                          let приём = замер["handlerNs"] as? [Int], приём.count == 16,
                          возраст.first! >= 0, приём.allSatisfy({ $0 >= 0 }),
                          zip(возраст, возраст.dropFirst()).allSatisfy({ $0 <= $1 }) else {
                        throw ОтказПроверки.результат("16 отметок AppKit и интервалов обработки")
                    }
                    guard let показ = замер["presentationLogNs"] as? [Int], показ.count == 16,
                          показ[0] == 0, показ.allSatisfy({ $0 >= 0 }) else {
                        throw ОтказПроверки.результат("интервалы журнала показа между событиями AppKit")
                    }
                    let журнал = показ.prefix(15).reduce(0, +)
                    let доПоследней = приём.prefix(14).reduce(0, +)
                    let остаток = возраст[14] - возраст[0] - доПоследней
                    строки.append("AppKit окно \(индекс), пачка \(пачка + 1), кадр \(кадр), нс. "
                        + "До первого \(возраст[0]), приём 7 пар \(доПоследней), между вызовами \(остаток), "
                        + "до восьмого нажатия \(возраст[14]), постановка записей показа между вызовами \(журнал), максимум приёма \(приём.max()!).")
                    маска += раскладкаНс
                    запись += записьНс
                    синхронизация += синхронизацияНс
                    синхронизаций += числоСинхронизаций
                    последнийКадр = кадр
                    continue
                }
                let ответ = try сеанс.инструмент("editor_test_key", ["count": 8])
                guard ответ["measuredKeys"] as? Int == 8,
                      let наносекунд = ответ["processingNs"] as? Int,
                      let маскаНс = ответ["maskNs"] as? Int, маскаНс > 0, наносекунд >= маскаНс,
                      let записьНс = ответ["writeNs"] as? Int, записьНс > 0,
                      let синхронизацияНс = ответ["syncNs"] as? Int, синхронизацияНс > 0,
                      let числоСинхронизаций = ответ["syncCount"] as? Int, числоСинхронизаций >= 8 else {
                    throw ОтказПроверки.результат("замеры обработки всех клавиш")
                }
                обработка += наносекунд
                маска += маскаНс
                запись += записьНс
                синхронизация += синхронизацияНс
                синхронизаций += числоСинхронизаций
                последнийКадр = ответ["frame"] as? Int
            }
            if нуженПоказ {
                guard let последнийКадр else { throw ОтказПроверки.результат("последний кадр серии") }
                try сеанс.ждатьКадр(последнийКадр)
                let область = try сеанс.инструмент("editor_viewport", [:])
                guard let показ = область["presented"] as? Объект,
                      let запись = показ["record"] as? Int, показ["frame"] as? Int == последнийКадр,
                      let сеансПоказа = область["session"] as? String else {
                    throw ОтказПроверки.результат("адрес квитанции серии")
                }
                let замер = try сеанс.инструмент("editor_measure_input", ["session": сеансПоказа, "record": запись])
                guard замер["frame"] as? Int == последнийКадр,
                      замер["event"] as? Int == 2 * индекс * клавишВОкне - 1,
                      let квитанция = замер["receiptNs"] as? Int,
                      let обработкаКлавиши = замер["processingNs"] as? Int,
                      let ожиданиеКадра = замер["afterProcessingNs"] as? Int,
                      обработкаКлавиши >= 0, ожиданиеКадра >= 0,
                      квитанция == обработкаКлавиши + ожиданиеКадра else {
                    throw ОтказПроверки.результат("порядок событий и интервалы квитанции серии")
                }
                квитанцииНс.append(квитанция)
                обработкаКлавишиНс.append(обработкаКлавиши)
                послеОбработкиНс.append(ожиданиеКадра)
                if очередьAppKit {
                    guard let очередь = замер["queueNs"] as? Int, очередь > 0,
                          let полный = замер["eventToReceiptNs"] as? Int, полный == очередь + квитанция
                    else { throw ОтказПроверки.результат("временная цепочка события AppKit") }
                    guard let доРисования = замер["beforeDrawNs"] as? Int,
                          let подготовка = замер["prepareSubmitNs"] as? Int,
                          let послеОтправки = замер["afterSubmitNs"] as? Int,
                          доРисования + подготовка + послеОтправки == ожиданиеКадра else {
                        throw ОтказПроверки.результат("интервалы предъявления последней клавиши AppKit")
                    }
                    строки.append("Показ окна \(индекс), кадр \(последнийКадр), нс. "
                        + "До отрисовки \(доРисования), подготовка \(подготовка), "
                        + "после отправки \(послеОтправки), от события до квитанции \(полный).")
                    очередиНс.append(очередь)
                    полныеИнтервалыНс.append(полный)
                }
                кадры.insert(последнийКадр)
            }
            let длительность = начало.duration(to: .now)
            let после = try ЗамерФайловСеанса(каталог: каталог)
            let доска = try сеанс.инструмент("editor_read_board", [:])
            guard доска["text"] as? String == String(текст.prefix(индекс * клавишВОкне)),
                  (после.файлы["сегмент.fumobs"]?.логических ?? 0) > (предыдущий.файлы["сегмент.fumobs"]?.логических ?? 0) else {
                throw ОтказПроверки.результат("подтверждённый рост архива после серии клавиш")
            }
            строки.append("Окно ввода \(индекс): \(клавишВОкне) клавиш, "
                + "\(после.разность(с: предыдущий)), доступно на томе \(после.доступноНаТоме) байт, \(длительность)."
                + (очередьAppKit ? " Подготовка раскладки \(маска) нс, " : " Маска \(маска) нс, обработка \(обработка) нс, ")
                + "запись \(запись) нс, синхронизация \(синхронизация) нс (\(синхронизаций) вызовов).")
            предыдущий = после
            вывестиСерии(индекс)
        }
        return (до: основа, после: предыдущий, строки: строки, кадры: кадры,
                квитанцииНс: квитанцииНс, очередиНс: очередиНс, полныеИнтервалыНс: полныеИнтервалыНс,
                обработкаКлавишиНс: обработкаКлавишиНс, послеОбработкиНс: послеОбработкиНс)
    }
    if переменныйНабор {
        let история = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: каталог)
        let переходы = try история.лентаПереходов(сЗаписи: 1, предел: 2 * клавиш + 1).переходы
        guard переходы.count == клавиш else { throw ОтказПроверки.результат("число переходов переменного набора") }
        for (индекс, переход) in переходы.enumerated() {
            let номер = индекс + 1
            guard переход.в.номер == номер,
                  try история.прочитатьВерсию(переход.в).снимок.открыть(номер: номер).текст.текст == String(текст.prefix(номер))
            else { throw ОтказПроверки.результат("текст и порядок версии переменного набора \(номер)") }
        }
        сообщить("Проверены текст и порядок всех \(клавиш) версий переменного набора.")
    }
    if потоковыйUnicode {
        let ресурс = корень.appending(path: "fuma/packages/правила-unicode")
        let профиль = try ПрофильГрафемFUMA(ресурсы: .init(
            граф: Data(contentsOf: ресурс.appending(path: "поток-графем.json")),
            таблицы: Data(contentsOf: ресурс.appending(path: "таблицы.json"))))
        let история = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: каталог)
        guard история.текущая == клавиш,
              история.снимок.открыть(номер: клавиш).текст.профильГрафем == профиль.идентичность else {
            throw ОтказПроверки.результат("архив не подтвердил потоковый профиль Unicode")
        }
        сообщить("Архив подтвердил потоковый профиль Unicode \(профиль.идентичность.версия).")
    }
    let закрытыйАрхив = try ЗамерФайловСеанса(каталог: каталог)
    let доПовтора = try закрытыйАрхив.прочитатьФайлы(в: каталог)
    if нуженПоказ {
        guard замеры.кадры.count == окон else { throw ОтказПроверки.результат("число подтверждённых серий") }
        сообщить("Проверка квитанций предъявления закрытого архива")
        try повторитьЭпизодMetal(архив: каталог, требуемыеКадры: замеры.кадры)
    }
    сообщить("Холодный повтор закрытого архива: \(клавиш) версий")
    let ответ = try прочитатьАрхив(программа, каталог: каталог,
        ["--проверить-повторы-версий", каталог.path], статус: 0)
    let отчёт = try JSONSerialization.jsonObject(with: ответ) as? Объект
    guard отчёт?["версий"] as? Int == клавиш, отчёт?["совпало"] as? Int == клавиш else {
        throw ОтказПроверки.результат("число совпавших версий при холодном повторе серии ввода")
    }
    guard try ЗамерФайловСеанса(каталог: каталог).прочитатьФайлы(в: каталог) == доПовтора else {
        throw ОтказПроверки.результат("холодный повтор изменил файлы закрытого архива")
    }
    сообщить("Подтверждено \(клавиш)/\(клавиш) версий. Весь замер: \(началоЗамера.duration(to: .now)).")
    for строка in замеры.строки { print(строка) }
    func сводка(_ название: String, _ выборка: [Int]) {
        let сортировка = выборка.sorted()
        guard let первый = выборка.first, let последний = выборка.last, let максимум = сортировка.last else {
            print("\(название): отсчётов нет.")
            return
        }
        let p95 = сортировка[(95 * сортировка.count + 99) / 100 - 1]
        print("\(название): отсчётов \(выборка.count), p95 \(p95) нс, максимум \(максимум) нс, "
              + "первый \(первый) нс, последний \(последний) нс, разность \(последний - первый) нс.")
    }
    if нуженПоказ {
        сводка("Последняя клавиша каждой серии до квитанции", замеры.квитанцииНс)
        сводка("Ожидание до приёма последней клавиши", замеры.очередиНс)
        сводка("Обработка последней клавиши", замеры.обработкаКлавишиНс)
        сводка("От конца обработки последней клавиши до квитанции", замеры.послеОбработкиНс)
        if очередьAppKit { сводка("Последнее событие AppKit до квитанции", замеры.полныеИнтервалыНс) }
    }
    print("Рост файлов сеанса от \(замеры.до.логических) до \(замеры.после.логических) байт. Повторено \(клавиш) версий.")
}

/// Одна трасса с разными исходами. Запись кадров имитирует границу предъявления.
func проверитьАрхивныйЭпизод(_ программа: URL, корень: URL, каталог: URL) throws {
    let сеанс = UUID()
    let файлыИстории = [
        каталог.appending(path: "сегмент.fumobs"),
        ЖурналРазмеровFUMA.каталог(в: каталог, сеанс: сеанс).appending(path: "размер-1.json"),
        каталог.appending(path: "Предъявление/\(сеанс.uuidString)/сегмент.fumobs"),
    ]
    var граница = ContinuousClock.now
    var окна: [(логических: Int, выделено: Int, длительность: Duration)] = []
    func завершитьОкно(_ файл: URL) throws {
        let конец = ContinuousClock.now
        let размеры = try размерыФайлаАрхива(файл)
        окна.append((размеры.логических, размеры.выделено, граница.duration(to: конец)))
        граница = .now
    }
    let исходнаяЛента: ЛентаАрхиваРедактораFUMA
    do {
        let история = try открытьИсторию(корень, каталог: каталог)
        let редактор = try РедакторСИсториейFUMA(ввод: открытьВвод(корень), история: история)
        let таблица = try ТаблицаКлавишFUMA(Data(#"""
            {"вниз":{"0":{"4":{"операция":"вставить","текст":"y"}},"1":{"4":{"операция":"вставить","текст":"x"}}}}
            """#.utf8))
        try редактор.принять(.init(номер: 1, клавиша: 227, фаза: .вниз, модификаторы: 8), раскладка: таблица)
        try редактор.принять(.init(номер: 2, клавиша: 4, фаза: .вниз, модификаторы: 9), раскладка: таблица)
        try редактор.принять(.init(номер: 3, клавиша: 0, фаза: .потеряФокуса, модификаторы: 0), раскладка: таблица)
        try редактор.принять(.init(номер: 4, клавиша: 4, фаза: .вниз, модификаторы: 0), раскладка: таблица)
        guard редактор.память.текст.текст == "xy", let версия = редактор.ссылкаНаВерсию,
              let позиция = редактор.последняяЗаписьИстории else {
            throw ОтказПроверки.результат("текст после прерванного LEAP")
        }

        try завершитьОкно(файлыИстории[0])
        let журнал = ЖурналПредъявленияFUMA(каталог: каталог, сеанс: сеанс)
        let размеры = try ЖурналРазмеровFUMA(
            программа: Data(contentsOf: корень.appending(path: "fuma/packages/граница-записи/размер-поверхности.json")),
            каталог: ЖурналРазмеровFUMA.каталог(в: каталог, сеанс: сеанс))
        let размер = try размеры.подтвердить(ширина: 100, высота: 40, масштаб: 1)
        try завершитьОкно(файлыИстории[1])
        let ответы: [Bool?] = [true, false, nil]
        for (индекс, ответ) in ответы.enumerated() {
            let кадр = индекс + 1
            let подготовка = try журнал.записать(кадр: кадр, версия: версия, ширина: 100, высота: 40,
                масштаб: 1, времяMetalСекунды: 0, сборка: nil, поколениеРазмера: размер.поколение,
                подготовлено: true, позицияИстории: позиция)
            let отправка = try журнал.записать(кадр: кадр, версия: версия, ширина: 100, высота: 40,
                масштаб: 1, времяMetalСекунды: 0, сборка: nil, поколениеРазмера: размер.поколение, подготовка: подготовка,
                отправленоНс: UInt64(кадр), позицияИстории: позиция)
            if let ответ {
                try журнал.записать(кадр: кадр, версия: версия, ширина: 100, высота: 40,
                    масштаб: 1, времяMetalСекунды: ответ ? 1 : 0, сборка: nil, поколениеРазмера: размер.поколение, пропуск: !ответ,
                    подготовка: подготовка, отправка: отправка, позицияИстории: позиция)
            }
        }
        try завершитьОкно(файлыИстории[2])
        исходнаяЛента = try редактор.срезЖурналов(сеансПоказа: сеанс,
            предъявления: (0, 16), версии: (1, 16), журнал: журнал).лента
    }
    let ожидаемыеСобытия = ["активный-227", "активный-4", "прерывание", "переход", "размер-1-100×40",
        "подготовка", "отправка", "подтверждение", "подготовка", "отправка", "пропуск",
        "подготовка", "отправка"]
    let события = исходнаяЛента.события.map { событие in
        switch событие {
        case .активныйВвод(let ввод): return "активный-\(ввод.след.событие.клавиша)"
        case .прерванныйВвод: return "прерывание"
        case .переход: return "переход"
        case .показ(.размер(let поколение, let наблюдение?)):
            return "размер-\(поколение)-\(наблюдение.ширина)×\(наблюдение.высота)"
        case .показ(.подготовка): return "подготовка"
        case .показ(.отправка): return "отправка"
        case .показ(.ответ(.подтверждён)): return "подтверждение"
        case .показ(.ответ(.пропущен)): return "пропуск"
        default: return "неожиданное"
        }
    }
    guard события == ожидаемыеСобытия, исходнаяЛента.отправкиБезОтвета == [7],
          исходнаяЛента.безПозиции.isEmpty, исходнаяЛента.внеСтраницыИстории.isEmpty,
          исходнаяЛента.следующаяЗаписьИстории == nil, исходнаяЛента.следующаяЗаписьПоказа == nil else {
        throw ОтказПроверки.результат("состав и порядок эпизода: \(события)")
    }

    let исходныеБайты = try файлыИстории.map { try Data(contentsOf: $0) }
    let начало = ContinuousClock.now
    let команда = ["--лента-архива-редактора", каталог.path, сеанс.uuidString, "0", "16", "1", "16"]
    let байты = try прочитатьАрхив(программа, каталог: каталог, команда, статус: 0)
    let время = начало.duration(to: .now)
    let лента = try JSONDecoder().decode(ЛентаАрхиваРедактораFUMA.self, from: байты)
    let отчёт = try прочитатьАрхив(программа, каталог: каталог,
        ["--проверить-повторы-версий", каталог.path], статус: 0)
    let повторы = try JSONSerialization.jsonObject(with: отчёт) as? Объект
    let ввод = повторы?["вводБезВерсии"] as? Объект
    guard лента == исходнаяЛента,
          try прочитатьАрхив(программа, каталог: каталог, команда, статус: 0) == байты,
          повторы?["версий"] as? Int == 1, повторы?["совпало"] as? Int == 1,
          ввод?["активныхВосстановлено"] as? Int == 2, ввод?["прерыванийСовпало"] as? Int == 1,
          ввод?["расхождений"] as? Int == 0, ввод?["ошибок"] as? Int == 0,
          try файлыИстории.map({ try Data(contentsOf: $0) }) == исходныеБайты else {
        throw ОтказПроверки.результат("сверка воспроизведённого эпизода")
    }
    guard окна.map({ $0.логических }) == исходныеБайты.map(\.count) else {
        throw ОтказПроверки.результат("размеры файлов на границах окон")
    }
    for (индекс, окно) in окна.enumerated() {
        let источник = ["ввод", "размер", "предъявление"][индекс]
        print("Рост архива \(индекс + 1): \(источник), логических \(окно.логических) байт, "
              + "выделено \(окно.выделено) байт, окно \(окно.длительность).")
    }
    let объём = исходныеБайты.reduce(0) { $0 + $1.count }
    print("Эпизод совпал после закрытия писателя. Событий: \(события.count), байт: \(объём), чтение: \(время).")

    guard case .показ(.отправка(let отправка))? = лента.события.last, отправка.номер == 7,
          let подготовка = отправка.данные.подготовка else {
        throw ОтказПроверки.результат("отправка для позднего ответа")
    }
    let кадр = отправка.данные
    func записатьОтвет(время: Double) throws -> Int {
        let журнал = try ЖурналПредъявленияFUMA(возобновить: каталог, сеанс: сеанс)
        return try журнал.записать(кадр: кадр.кадр, версия: кадр.версия,
            ширина: кадр.ширина, высота: кадр.высота, масштаб: кадр.масштаб, времяMetalСекунды: время,
            сборка: nil, поколениеРазмера: кадр.поколениеРазмера, подготовка: подготовка,
            отправка: отправка.номер, позицияИстории: кадр.позицияИстории)
    }
    let новаяВерсия: СсылкаНаВерсиюFUMA
    do {
        let история = try открытьИсторию(корень, каталог: каталог)
        let редактор = try РедакторСИсториейFUMA(ввод: открытьВвод(корень), история: история)
        let таблица = try ТаблицаКлавишFUMA(Data(#"{"вниз":{"0":{"4":{"операция":"вставить","текст":"z"}}}}"#.utf8))
        try редактор.принять(.init(номер: 5, клавиша: 4, фаза: .вниз, модификаторы: 0), раскладка: таблица)
        guard редактор.память.текст.текст == "xyz", let версия = редактор.ссылкаНаВерсию, версия != кадр.версия
        else { throw ОтказПроверки.результат("правка до позднего ответа") }
        новаяВерсия = версия
    }
    let передОтветом = try файлыИстории.map { try Data(contentsOf: $0) }
    let лентаДоОтвета = try JSONDecoder().decode(ЛентаАрхиваРедактораFUMA.self,
        from: прочитатьАрхив(программа, каталог: каталог, команда, статус: 0))
    guard case .переход(let переход)? = лентаДоОтвета.события.last,
          переход.из == кадр.версия, переход.в == новаяВерсия,
          Array(лентаДоОтвета.события.dropLast()) == лента.события,
          лентаДоОтвета.отправкиБезОтвета == [отправка.номер],
          передОтветом[0].starts(with: исходныеБайты[0]),
          передОтветом[1] == исходныеБайты[1], передОтветом[2] == исходныеБайты[2] else {
        throw ОтказПроверки.результат("архив новой версии перед поздним ответом")
    }
    func страницаПоказа(_ номер: Int) throws -> ЛентаАрхиваРедактораFUMA {
        let порция = ["--лента-архива-редактора", каталог.path, сеанс.uuidString, String(номер), "1", "1", "16"]
        return try JSONDecoder().decode(ЛентаАрхиваРедактораFUMA.self,
            from: прочитатьАрхив(программа, каталог: каталог, порция, статус: 0))
    }
    let страницаДоОтвета = try страницаПоказа(отправка.номер)
    guard страницаДоОтвета.отправкиБезОтвета == [отправка.номер],
          страницаДоОтвета.следующаяЗаписьПоказа == nil,
          страницаДоОтвета.события.contains(.показ(.отправка(отправка))) else {
        throw ОтказПроверки.результат("неизвестный ответ на последней странице показа")
    }
    let записьОтвета = try записатьОтвет(время: 1)
    let послеОтвета = try файлыИстории.map { try Data(contentsOf: $0) }
    guard try записатьОтвет(время: 1) == записьОтвета else {
        throw ОтказПроверки.результат("повтор позднего ответа создал новую запись")
    }
    do {
        _ = try записатьОтвет(время: 2)
        throw ОтказПроверки.результат("принят несовпадающий поздний ответ")
    } catch ОтказИстории.неверныйВход {}
    let новыйОтвет = try прочитатьАрхив(программа, каталог: каталог, команда, статус: 0)
    let новаяЛента = try JSONDecoder().decode(ЛентаАрхиваРедактораFUMA.self, from: новыйОтвет)
    guard case .показ(.ответ(.подтверждён(let подтверждение)))? = новаяЛента.события.dropLast().last,
          подтверждение.номер == записьОтвета, подтверждение.данные.отправка == отправка.номер,
          подтверждение.данные.версия == переход.из,
          подтверждение.данные.позицияИстории == кадр.позицияИстории,
          Array(новаяЛента.события.dropLast(2)) == лента.события,
          новаяЛента.события.last == .переход(переход),
          новаяЛента.отправкиБезОтвета?.isEmpty != false,
          Array(послеОтвета.dropLast()) == Array(передОтветом.dropLast()),
          послеОтвета[2].starts(with: исходныеБайты[2]), послеОтвета[2].count > исходныеБайты[2].count,
          try прочитатьАрхив(программа, каталог: каталог, команда, статус: 0) == новыйОтвет,
          try файлыИстории.map({ try Data(contentsOf: $0) }) == послеОтвета else {
        throw ОтказПроверки.результат("архивный повтор позднего подтверждения")
    }
    print("Позднее подтверждение добавило одно событие к отправке 7. Префикс журнала сохранён.")

    var поСтраницам: [ЛентаАрхиваРедактораFUMA.Событие] = []
    var началоСтраницы = 1
    var страниц = 0
    while true {
        let порция = ["--лента-архива-редактора", каталог.path, сеанс.uuidString, "0", "16",
                     String(началоСтраницы), "2"]
        let байтыСтраницы = try прочитатьАрхив(программа, каталог: каталог, порция, статус: 0)
        let страница = try JSONDecoder().decode(ЛентаАрхиваРедактораFUMA.self, from: байтыСтраницы)
        guard страница.безПозиции.isEmpty, страница.следующаяЗаписьПоказа == nil else {
            throw ОтказПроверки.результат("границы страницы истории")
        }
        страниц += 1
        поСтраницам += страница.события
        guard let дальше = страница.следующаяЗаписьИстории else { break }
        guard дальше == началоСтраницы + 2, страниц < новаяЛента.события.count else {
            throw ОтказПроверки.результат("продолжение страницы истории")
        }
        началоСтраницы = дальше
    }
    guard страниц == 3, поСтраницам == новаяЛента.события,
          try файлыИстории.map({ try Data(contentsOf: $0) }) == послеОтвета else {
        throw ОтказПроверки.результат("постраничный повтор архивного эпизода")
    }
    print("Три страницы истории повторили все 15 событий позднего подтверждения.")

    let страницаОтправки = try страницаПоказа(отправка.номер)
    let страницаОтвета = try страницаПоказа(записьОтвета)
    guard страницаОтправки.следующаяЗаписьПоказа == записьОтвета,
          страницаОтправки.отправкиБезОтвета?.isEmpty != false,
          страницаОтправки.события == страницаДоОтвета.события,
          страницаОтвета.следующаяЗаписьПоказа == nil,
          страницаОтвета.события.contains(.показ(.ответ(.подтверждён(подтверждение)))),
          try файлыИстории.map({ try Data(contentsOf: $0) }) == послеОтвета else {
        throw ОтказПроверки.результат("поздний ответ за границей страницы показа")
    }
    print("Ответ за границей страницы снял признак неизвестного исхода у отправки 7.")
}

func проверитьАварийныйLEAP(_ программа: URL, корень: URL, каталог: URL) throws {
    let архив = каталог.appending(path: "аварийный-LEAP", directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: архив, withIntermediateDirectories: false)
    let процесс = Process()
    let удержание = Pipe()
    процесс.executableURL = URL(filePath: CommandLine.arguments[0])
    процесс.arguments = ["--записать-активный-LEAP", корень.path, архив.path]
    процесс.standardInput = удержание
    try процесс.run()
    defer {
        try? удержание.fileHandleForWriting.close()
        if процесс.isRunning { kill(процесс.processIdentifier, SIGKILL) }
        процесс.waitUntilExit()
    }
    let предел = ContinuousClock.now + .seconds(5)
    let готово = архив.appending(path: "готово").path
    while процесс.isRunning && ContinuousClock.now < предел && !FileManager.default.fileExists(atPath: готово) {
        Thread.sleep(forTimeInterval: 0.02)
    }
    guard процесс.isRunning, FileManager.default.fileExists(atPath: готово),
          kill(процесс.processIdentifier, SIGKILL) == 0
    else { throw ОтказПроверки.результат("остановка писателя LEAP") }
    процесс.waitUntilExit()
    guard процесс.terminationReason == .uncaughtSignal, процесс.terminationStatus == SIGKILL
    else { throw ОтказПроверки.результат("сигнал завершения писателя LEAP") }

    let (записьВвода, снимокMCP) = try сОкном(программа, корень: корень, каталог: архив) { сеанс in
        let ответ = try сеанс.инструмент("editor_read_version_feed", ["start": 1, "limit": 8])
        let страница = try JSONDecoder().decode(СтраницаПереходовFUMA.self,
            from: JSONSerialization.data(withJSONObject: ответ["page"] ?? NSNull(), options: [.fragmentsAllowed]))
        guard let ввод = страница.активныйВвод, ввод.map(\.след.событие.клавиша) == [227, 4],
              !страница.неполныйХвост, страница.прерванныйВвод == nil, страница.переходы.isEmpty,
              let номер = ввод.last?.номер else {
            throw ОтказПроверки.результат("архив после остановки писателя LEAP")
        }
        let повтор = try сеанс.инструмент("editor_replay_input_record", ["record": номер])
        let память = try JSONDecoder().decode(ПамятьРедактораFUMA.self,
            from: JSONSerialization.data(withJSONObject: повтор["state"] ?? NSNull(), options: [.fragmentsAllowed]))
        guard память.поиск?.шаблон == "x", память.текст.начало == 0 else {
            throw ОтказПроверки.результат("повтор активного LEAP после остановки писателя")
        }
        _ = try сеанс.инструмент("editor_replay_input_record", ["record": 0], ожидаетсяОтказ: true)
        let отсутствует = try сеанс.инструмент("editor_replay_input_record", ["record": номер + 1])
        guard отсутствует["state"] is NSNull else {
            throw ОтказПроверки.результат("ввод за границей архива")
        }
        let после = try сеанс.инструмент("editor_read_version_feed", ["start": 1, "limit": 8])
        guard NSDictionary(dictionary: ответ).isEqual(to: после) else {
            throw ОтказПроверки.результат("повтор изменил архив")
        }
        return (номер, память)
    }
    let сегмент = архив.appending(path: "сегмент.fumobs")
    let байты = try Data(contentsOf: сегмент)
    let ответ = try прочитатьАрхив(программа, каталог: архив,
        ["--повтор-записи-ввода", архив.path, String(записьВвода)], статус: 0)
    let безОкна = try JSONDecoder().decode(ПамятьРедактораFUMA.self, from: ответ)
    let отсутствует = try прочитатьАрхив(программа, каталог: архив,
        ["--повтор-записи-ввода", архив.path, String(записьВвода + 1)], статус: 0)
    guard безОкна == снимокMCP,
          try JSONDecoder().decode(ПамятьРедактораFUMA?.self, from: отсутствует) == nil,
          try Data(contentsOf: сегмент) == байты
    else { throw ОтказПроверки.результат("архивный повтор активного ввода без окна") }
    print("После SIGKILL две клавиши активного LEAP повторены в MCP и из архива без окна.")
}

func прочитатьАрхив(_ программа: URL, каталог: URL, _ аргументы: [String], статус: Int32) throws -> Data {
    let процесс = Process()
    процесс.executableURL = программа
    процесс.arguments = аргументы
    процесс.currentDirectoryURL = каталог
    let вывод = Pipe()
    процесс.standardOutput = вывод
    try процесс.run()
    let данные = вывод.fileHandleForReading.readDataToEndOfFile()
    процесс.waitUntilExit()
    guard процесс.terminationReason == .exit, процесс.terminationStatus == статус
    else { throw ОтказПроверки.результат("статус команды закрытого архива") }
    return данные
}


func проверитьКопиюАрхива(_ программа: URL, корень: URL, каталог: URL, сеанс: UUID) throws {
    let запрос: Объект = ["session": сеанс.uuidString, "frames": ["start": 0, "limit": 1],
        "versions": ["start": 1, "limit": 2], "sizes": ["start": 1, "limit": 1],
        "attention": ["start": 0, "limit": 16], "timeline": true]
    let копия = каталог.deletingLastPathComponent().appending(path: "КопияИстории-" + UUID().uuidString,
        directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: копия, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: копия) }
    let исходный = try сОкном(программа, корень: корень, каталог: каталог) {
        let срез = try $0.инструмент("editor_read_history_slice", запрос)
        var безЛенты = запрос
        безЛенты["timeline"] = false
        let обычныйСрез = try $0.инструмент("editor_read_history_slice", безЛенты)
        guard обычныйСрез["timeline"] == nil else {
            throw ОтказПроверки.результат("лента без запроса")
        }
        безЛенты["timeline"] = 1
        _ = try $0.инструмент("editor_read_history_slice", безЛенты, ожидаетсяОтказ: true)
        let квитанция = try $0.инструмент("editor_snapshot_history", ["destination": копия.path])
        guard квитанция["complete"] as? Bool == true else {
            throw ОтказПроверки.результат("квитанция открытого снимка")
        }
        _ = try $0.инструмент("editor_snapshot_history", ["destination": копия.path], ожидаетсяОтказ: true)
        let восстановленный = try сОкном(программа, корень: корень, каталог: копия) {
            try $0.инструмент("editor_read_history_slice", запрос)
        }
        guard NSDictionary(dictionary: срез).isEqual(to: восстановленный) else {
            throw ОтказПроверки.результат("связный срез из копии истории")
        }
        return срез
    }
    print("Копия истории в отдельном процессе вернула тот же срез кадра, версии, размера и внимания.")
    let очередь = каталог.deletingLastPathComponent().appending(
        path: "Резерв-" + каталог.lastPathComponent, directoryHint: .isDirectory)
    let запросРезерва = очередь.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: запросРезерва, withIntermediateDirectories: true,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: очередь) }
    try сОкном(программа, корень: корень, каталог: каталог) { _ in
        let файлы = FileManager.default
        let готово = запросРезерва.appending(path: "готово")
        let предел = ContinuousClock.now + .seconds(5)
        while !файлы.fileExists(atPath: готово.path), ContinuousClock.now < предел {
            Thread.sleep(forTimeInterval: 0.05)
        }
        guard try Data(contentsOf: готово) == Data("fuma.снимок-истории.1\n".utf8) else {
            throw ОтказПроверки.результат("квитанция локального запроса снимка")
        }
        let снимок = запросРезерва.appending(path: "Снимок", directoryHint: .isDirectory)
        let срез = try сОкном(программа, корень: корень, каталог: снимок) {
            try $0.инструмент("editor_read_history_slice", запрос)
        }
        guard NSDictionary(dictionary: исходный).isEqual(to: срез) else {
            throw ОтказПроверки.результат("локальный снимок открытого редактора")
        }
    }
    print("Локальный запрос снимка получил квитанцию, копия прочитана при открытом оригинале.")
    let сегмент = копия.appending(path: "сегмент.fumobs")
    let байты = try Data(contentsOf: сегмент)
    let сХвостом = байты + Data([1])
    try сХвостом.write(to: сегмент)
    let отказЗаписи = try сОкном(программа, корень: корень, каталог: копия) {
        try $0.инструмент("editor_selection", ["start": 0, "end": 0])["historyWriteFailure"] as? String
    }
    guard let отказЗаписи, отказЗаписи.contains("незавершённая запись"),
          отказЗаписи.contains("--скопировать-архив-редактора")
    else { throw ОтказПроверки.результат("сообщение окна о неполной истории") }
    let очищенная = каталог.appending(path: "КопияПослеНеполнойЗаписи", directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: очищенная, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])

    func командаАрхива(_ аргументы: [String], статус: Int32) throws -> Data {
        try прочитатьАрхив(программа, каталог: каталог, аргументы, статус: статус)
    }

    func командаКопирования(в назначение: URL, статус: Int32) throws -> Data {
        try командаАрхива(["--скопировать-архив-редактора", копия.path, назначение.path], статус: статус)
    }

    let вложенная = копия.appending(path: "ВложенноеНазначение", directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: вложенная, withIntermediateDirectories: false)
    _ = try командаКопирования(в: вложенная, статус: 2)
    guard try FileManager.default.contentsOfDirectory(atPath: вложенная.path).isEmpty
    else { throw ОтказПроверки.результат("копирование изменило вложенное назначение") }

    let квитанция = try JSONSerialization.jsonObject(with: командаКопирования(в: очищенная, статус: 0)) as? Объект
    guard квитанция?["байтХвоста"] as? Int == 1, квитанция?["байтКопии"] as? Int == байты.count
    else { throw ОтказПроверки.результат("квитанция копирования закрытого архива") }
    _ = try командаКопирования(в: очищенная, статус: 2)
    guard try Data(contentsOf: сегмент) == сХвостом,
          try Data(contentsOf: очищенная.appending(path: "сегмент.fumobs")) == байты
    else { throw ОтказПроверки.результат("граница скопированного сегмента") }
    let отчётПовторов = try командаАрхива(["--проверить-повторы-версий", очищенная.path], статус: 0)
    guard let повторы = try JSONSerialization.jsonObject(with: отчётПовторов) as? Объект,
          повторы["версий"] as? Int == 3, повторы["совпало"] as? Int == 3,
          повторы["безПовтора"] as? Int == 0, повторы["нетПрофиляВвода"] as? Int == 0,
          повторы["расхождений"] as? Int == 0, повторы["ошибок"] as? Int == 0,
          повторы["неполныйХвост"] as? Bool == false
    else { throw ОтказПроверки.результат("полный повтор подтверждённых версий архивной копии") }
    print("Отдельный процесс побайтно подтвердил повтор трёх версий восстановленной копии.")
    let отчётСреза = try командаАрхива(["--срез-архива-редактора", очищенная.path,
        сеанс.uuidString, "0", "1", "1", "2"], статус: 0)
    let срезБезОкна = try JSONDecoder().decode(СрезЖурналовРедактораFUMA.self, from: отчётСреза)
    let поляАрхива = try JSONSerialization.jsonObject(with: отчётСреза) as? Объект
    for (ключ, поле) in [("frames", "предъявления"), ("versions", "версии"), ("links", "связи")] {
        guard let живое = исходный[ключ], let архивное = поляАрхива?[поле],
              NSDictionary(dictionary: ["значение": живое]).isEqual(to: ["значение": архивное])
        else { throw ОтказПроверки.результат("архивный срез без окна: \(поле)") }
    }
    guard срезБезОкна.сеансПоказа == сеанс,
          срезБезОкна.предъявления.следующаяЗапись == nil,
          let переходБезПоказа = срезБезОкна.версии.переходы.first(where: { переход in
              !срезБезОкна.связи.contains { $0.версия == переход.в }
          })
    else { throw ОтказПроверки.результат("переход без кадра в архивном срезе") }
    let командаЛенты = ["--лента-архива-редактора", очищенная.path, сеанс.uuidString, "0", "1", "1", "2"]
    let данныеЛенты = try командаАрхива(командаЛенты, статус: 0)
    let лента = try JSONDecoder().decode(ЛентаАрхиваРедактораFUMA.self, from: данныеЛенты)
    guard let живаяЛента = исходный["timeline"] as? Объект,
          let архивнаяЛента = try JSONSerialization.jsonObject(with: данныеЛенты) as? Объект,
          NSDictionary(dictionary: живаяЛента).isEqual(to: архивнаяЛента),
          лента.безПозиции.isEmpty, лента.внеСтраницыИстории.isEmpty,
          лента.события.count == 4,
          case .переход(let переходКадра) = лента.события[0],
          case .показ(.размер(let поколение, let размер?)) = лента.события[1],
          case .показ(.ответ(.подтверждён(let кадр))) = лента.события[2],
          case .переход(let позднийПереход) = лента.события[3],
          кадр.данные.поколениеРазмера == поколение, размер.поколение == поколение,
          кадр.данные.версия == переходКадра.в,
          позднийПереход == переходБезПоказа,
          try командаАрхива(командаЛенты, статус: 0) == данныеЛенты
    else { throw ОтказПроверки.результат("архивная лента: переход, кадр, переход без кадра") }

    let адрес = String(decoding: try JSONEncoder().encode(переходБезПоказа.в), as: UTF8.self)
    let повторБезПоказа = try командаАрхива(["--повтор-ввода-версии", очищенная.path, адрес], статус: 0)
    let снимокБезПоказа = try JSONDecoder().decode(СнимокТекстовогоРедактораFUMA.self, from: повторБезПоказа)
    let сохранённыйБезПоказа = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(
        архивРедактора: очищенная).прочитатьВерсию(переходБезПоказа.в).снимок
    guard снимокБезПоказа == сохранённыйБезПоказа,
          try Data(contentsOf: очищенная.appending(path: "сегмент.fumobs")) == байты
    else { throw ОтказПроверки.результат("повтор перехода без кадра") }
    print("Архивная лента дважды вернула переход, квитанцию кадра и поздний переход без кадра. Ввод поздней версии повторён побайтно.")

    let командаТемпа = ["--темп-текстовой-ветви", корень.path, очищенная.path, адрес, "500"]
    let квитанцияТемпа = try командаАрхива([командаТемпа[0], "--квитанция"] + командаТемпа.dropFirst(), статус: 0)
    let путьКвитанции = каталог.appending(path: "темп-ветви.json")
    try квитанцияТемпа.write(to: путьКвитанции)
    let повторТемпа = ["--повторить-квитанцию-темпа", очищенная.path, путьКвитанции.path]
    guard try командаАрхива(повторТемпа, статус: 0) == командаАрхива(командаТемпа, статус: 0)
    else { throw ОтказПроверки.результат("повтор сводки темпа поздней версии") }
    guard var подмена = try JSONSerialization.jsonObject(with: квитанцияТемпа) as? Объект,
          var интервал = подмена["интервал"] as? Объект
    else { throw ОтказПроверки.результат("квитанция темпа поздней версии") }
    интервал["sha256"] = String(repeating: "0", count: 64)
    подмена["интервал"] = интервал
    let путьПодмены = каталог.appending(path: "темп-ветви-подмена.json")
    try JSONSerialization.data(withJSONObject: подмена).write(to: путьПодмены)
    guard try командаАрхива(["--повторить-квитанцию-темпа", очищенная.path, путьПодмены.path], статус: 2).isEmpty,
          try Data(contentsOf: очищенная.appending(path: "сегмент.fumobs")) == байты
    else { throw ОтказПроверки.результат("подмена квитанции темпа или изменение сегмента") }
    print("Квитанция темпа поздней версии повторена отдельным процессом. Подмена хэша отклонена.")

    let срезПослеХвоста = try сОкном(программа, корень: корень, каталог: очищенная) {
        try $0.инструмент("editor_read_history_slice", запрос)
    }
    guard NSDictionary(dictionary: исходный).isEqual(to: срезПослеХвоста)
    else { throw ОтказПроверки.результат("связный срез после неполной записи") }
    print("Копия закрытого архива сохранила связный срез. Хвост остался в источнике, перезапись отклонена.")
}

func проверитьВосстановлениеПрокрутки(_ программа: URL, корень: URL, каталог: URL) throws {
    let архив = каталог.appending(path: "Прокрутка", directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: архив, withIntermediateDirectories: false)
    let текст = String(repeating: "p\n", count: 70) + "p"
    func открыть() throws -> ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA> {
        try открытьИсторию(корень, каталог: архив, текст: текст)
    }
    let версия = try открыть().ссылкаНаВерсию
    func дождаться(_ сеанс: inout СеансПроверки, начало: Int) throws {
        let предел = ContinuousClock.now.advanced(by: .seconds(5))
        repeat {
            let область = try сеанс.инструмент("editor_viewport", [:])
            if let сеансКадра = область["session"] as? String, UUID(uuidString: сеансКадра) != nil,
               let подготовка = область["prepared"] as? Объект,
               let показ = область["presented"] as? Объект,
               let номер = подготовка["frame"] as? Int, показ["frame"] as? Int == номер,
               let адрес = показ["version"] as? Объект,
               адрес["хэшЗаписи"] as? String == версия?.хэшЗаписи,
               let строки = показ["visibleRows"] as? [[Int]], строки.first == [начало, начало + 1],
               строки == подготовка["visibleRows"] as? [[Int]], показ["record"] is Int { return }
            Thread.sleep(forTimeInterval: 0.05)
        } while ContinuousClock.now < предел
        throw ОтказПроверки.результат("подтверждённая область от графемы \(начало)")
    }
    let доВыхода = try сОкном(программа, корень: корень, каталог: архив) { сеанс in
        _ = try сеанс.инструмент("editor_viewport", ["start": 0], ожидаетсяОтказ: true)
        try дождаться(&сеанс, начало: 0)
        _ = try сеанс.инструмент("editor_test_scroll", ["steps": 1])
        try дождаться(&сеанс, начало: 2)
        let область = try сеанс.инструмент("editor_viewport", [:])
        guard let показ = область["presented"] as? Объект,
              let записьПоказа = показ["record"] as? Int, let номерКадра = показ["frame"] as? Int,
              let сеансПоказа = область["session"] as? String else { throw ОтказПроверки.результат("адрес кадра прокрутки") }
        let срез = try сеанс.инструмент("editor_read_history_slice", ["session": сеансПоказа,
            "frames": ["start": записьПоказа, "limit": 1], "versions": ["start": 1, "limit": 1]])
        guard let страница = срез["versions"] as? Объект, let прокрутки = страница["прокрутка"] as? [Объект],
              прокрутки.count == 1, let запись = прокрутки.first, запись["номер"] as? Int == 1,
              let причина = запись["наблюдение"] as? Объект, причина["перваяСтрока"] as? Int == 1,
              причина["запись"] as? Int == записьПоказа, причина["кадр"] as? Int == номерКадра,
              причина["сеанс"] as? String == сеансПоказа,
              let связи = срез["links"] as? [Объект], связи.count == 1,
              связи.first?["записьПрокрутки"] as? Int == 1
        else { throw ОтказПроверки.результат("связь прокрутки со сценой Metal") }
        let эпизод = try сеанс.инструмент("editor_read_frame_episode", ["session": сеансПоказа, "record": записьПоказа])
        guard let строки = эпизод["rows"] as? [Объект],
              let индексВхода = строки.firstIndex(where: { $0["входПрокрутки"] != nil }),
              строки.suffix(4).first?["входПрокрутки"] != nil,
              строки.last?["ответ"] != nil,
              let вход = строки[индексВхода]["входПрокрутки"] as? Объект,
              let переход = вход["_0"] as? Объект, let событие = переход["событие"] as? Объект,
              событие["сдвигСтрок"] as? Int == 1, (событие["дельтаY"] as? Double ?? 0) < 0,
              переход["перваяДо"] as? Int == 0, переход["перваяПосле"] as? Int == 1,
              let лента = срез["frames"] as? Объект,
              let строкиЛенты = лента["строки"] as? [Объект],
              let входЛенты = строкиЛенты.dropLast().last?["входПрокрутки"] as? Объект,
              NSDictionary(dictionary: входЛенты).isEqual(to: вход)
        else { throw ОтказПроверки.результат("вход колеса в эпизоде Metal") }
        let повтор = try сеанс.инструмент("editor_replay_scroll", ["session": сеансПоказа, "record": записьПоказа])
        guard let диапазон = повтор["visibleRows"] as? [Int], диапазон.first == 1, диапазон.count == 2,
              повтор["frame"] as? Int == номерКадра, (повтор["programSha256"] as? String)?.count == 64
        else { throw ОтказПроверки.результат("повтор расчёта прокрутки") }
        let безПрокрутки = try сеанс.инструмент("editor_read_history_slice", ["session": сеансПоказа,
            "frames": ["start": записьПоказа, "limit": 1], "versions": ["start": 2, "limit": 1]])
        guard let связиБезПрокрутки = безПрокрутки["links"] as? [Объект], связиБезПрокрутки.count == 1,
              связиБезПрокрутки.first?["записьПрокрутки"] == nil
        else { throw ОтказПроверки.результат("границы страницы прокрутки") }
        return область
    }
    guard let показ = доВыхода["presented"] as? Объект, показ["requestedFirstRow"] as? Int == 1
    else { throw ОтказПроверки.результат("ручная прокрутка") }
    guard try открыть().перваяСтрокаПредъявленнойПрокрутки == 1
    else { throw ОтказПроверки.результат("сохранённая позиция прокрутки") }
    guard let прежнийСеанс = доВыхода["session"] as? String, let uuid = UUID(uuidString: прежнийСеанс),
          let номерЗаписи = показ["record"] as? Int else { throw ОтказПроверки.результат("адрес разбиения") }
    let кадры = try ЖурналПредъявленияFUMA.прочитать(каталог: архив, сеанс: uuid)
    guard кадры.indices.contains(номерЗаписи),
          try кадры[номерЗаписи].сцена?.повторитьРазбиениеСтрок() == (0..<71).map({ (2 * $0)..<(2 * $0 + 1) })
    else { throw ОтказПроверки.результат("архивное разбиение 71 строки") }
    try сОкном(программа, корень: корень, каталог: архив) { сеанс in
        try дождаться(&сеанс, начало: 2)
        guard let прежнийСеанс = доВыхода["session"] as? String, let прежняяЗапись = показ["record"] as? Int,
              let кадр = показ["frame"] as? Int else { throw ОтказПроверки.результат("архивный адрес прокрутки") }
        let областьДо = try сеанс.инструмент("editor_viewport", [:])
        let повтор = try сеанс.инструмент("editor_replay_scroll", ["session": прежнийСеанс, "record": прежняяЗапись])
        guard повтор["frame"] as? Int == кадр, (повтор["visibleRows"] as? [Int])?.first == 1
        else { throw ОтказПроверки.результат("повтор из закрытого сеанса") }
        _ = try сеанс.инструмент("editor_measure_input", ["session": прежнийСеанс, "record": прежняяЗапись],
            ожидаетсяОтказ: true)
        let раскладка = try сеанс.инструмент("editor_replay_layout", ["session": прежнийСеанс, "record": прежняяЗапись])
        guard раскладка["frame"] as? Int == кадр, раскладка["rows"] as? Int == 71,
              (раскладка["programSha256"] as? String)?.count == 64,
              (раскладка["rangesSha256"] as? String)?.count == 64
        else { throw ОтказПроверки.результат("повтор разбиения через MCP") }
        let областьПосле = try сеанс.инструмент("editor_viewport", [:])
        guard let до = областьДо["prepared"] as? Объект, let после = областьПосле["prepared"] as? Объект,
              до["visibleRows"] as? [[Int]] == после["visibleRows"] as? [[Int]],
              let версияДо = до["version"] as? Объект, let версияПосле = после["version"] as? Объект,
              NSDictionary(dictionary: версияДо).isEqual(to: версияПосле)
        else { throw ОтказПроверки.результат("повтор изменил видимую область") }
    }
    guard try открыть().ссылкаНаВерсию == версия else { throw ОтказПроверки.результат("версия после прокрутки") }
    print("После повторного открытия Metal предъявил сохранённую область от графемы 2 в той же версии.")
}

func проверитьПакетКлавиш(_ программа: URL, корень: URL, каталог: URL, нуженПоказ: Bool) throws {
    let архив = каталог.appending(path: "ПакетКлавиш", directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: архив, withIntermediateDirectories: false)
    try сОкном(программа, корень: корень, каталог: архив) { сеанс in
        if нуженПоказ {
            _ = try сеанс.ждатьРазмер(после: 0)
            let предел = ContinuousClock.now.advanced(by: .seconds(5))
            while true {
                let состояние = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])
                if let кадр = состояние["frame"] as? Int, состояние["presentedFrame"] as? Int == кадр { break }
                guard ContinuousClock.now < предел else { throw ОтказПроверки.результат("начальный кадр пакета") }
                Thread.sleep(forTimeInterval: 0.05)
            }
        }
        let пустаяДоска = try сеанс.инструмент("editor_read_board", [:])
        let началоЛенты = try сеанс.инструмент("editor_read_board_feed", [:])
        guard пустаяДоска["text"] as? String == "",
              let снимок = началоЛенты["snapshot"] as? Объект,
              NSDictionary(dictionary: снимок).isEqual(to: пустаяДоска),
              let началоРевизий = снимок["revision"] as? Объект,
              let начальныйНомер = началоРевизий["номер"] as? Int,
              let UUIDСеанса = началоРевизий["сеанс"] as? String
        else { throw ОтказПроверки.результат("начальный снимок доски") }
        let пакет = try сеанс.инструмент("editor_test_key", ["count": 4])
        let доска = try сеанс.инструмент("editor_read_board", [:])
        let повторДоски = try сеанс.инструмент("editor_read_board", [:])
        guard доска["text"] as? String == "pppp",
              let ревизияДоски = доска["revision"] as? Объект,
              NSDictionary(dictionary: доска).isEqual(to: повторДоски)
        else { throw ОтказПроверки.результат("подтверждённый снимок доски") }
        _ = try сеанс.инструмент("editor_read_board", ["write": true], ожидаетсяОтказ: true)
        let ответЛенты = try сеанс.инструмент("editor_read_board_feed", ["after": началоРевизий])
        guard let события = ответЛенты["events"] as? [Объект], события.count == 4,
              события.compactMap({ ($0["ревизия"] as? Объект)?["номер"] as? Int }) ==
                Array((начальныйНомер + 1)...(начальныйНомер + 4)),
              события.allSatisfy({ ($0["ревизия"] as? Объект)?["сеанс"] as? String == UUIDСеанса })
        else { throw ОтказПроверки.результат("последовательность ленты доски") }
        let переподключение = try сеанс.инструмент("editor_read_board_feed",
            ["after": ["сеанс": UUID().uuidString, "номер": 0]])
        guard let свежийСнимок = переподключение["snapshot"] as? Объект,
              NSDictionary(dictionary: свежийСнимок).isEqual(to: доска)
        else { throw ОтказПроверки.результат("повторная синхронизация доски") }
        guard let кадр = пакет["frame"] as? Int else { throw ОтказПроверки.результат("кадр после пакета клавиш") }
        if нуженПоказ { try сеанс.ждатьКадр(кадр) }
        let область = try сеанс.инструмент("editor_viewport", [:])
        let поле = нуженПоказ ? "presented" : "prepared"
        guard let кадрПакета = область[поле] as? Объект, кадрПакета["frame"] as? Int == кадр,
              let версия = кадрПакета["version"] as? Объект, версия["номер"] as? Int == 4,
              кадрПакета["visibleRows"] as? [[Int]] == [[0, 4]]
        else { throw ОтказПроверки.результат("итоговый кадр пакета клавиш") }
        let до = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0, "version": 3])
        guard let ревизия = до["revision"] as? Объект,
              NSDictionary(dictionary: ревизияДоски).isEqual(to: ревизия),
              let прежняя = (до["selection"] as? Объект)?["version"]
        else { throw ОтказПроверки.результат("адрес для предпросмотра") }
        let готово = try сеанс.инструмент("editor_preview_selective_undo", ["version": версия, "revision": ревизия])
        let конфликт = try сеанс.инструмент("editor_preview_selective_undo", ["version": прежняя, "revision": ревизия])
        var устаревшая = ревизия
        устаревшая["сеанс"] = UUID().uuidString
        _ = try сеанс.инструмент("editor_preview_selective_undo",
            ["version": версия, "revision": устаревшая], ожидаетсяОтказ: true)
        let после = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])
        guard готово["outcome"] as? String == "preview", готово["text"] as? String == "ppp",
              конфликт["outcome"] as? String == "conflict",
              let конфликтная = конфликт["conflictVersion"] as? Объект,
              NSDictionary(dictionary: конфликтная).isEqual(to: версия),
              let ревизияПосле = после["revision"] as? Объект,
              NSDictionary(dictionary: ревизияПосле).isEqual(to: ревизия)
        else { throw ОтказПроверки.результат("предпросмотр выборочной отмены") }
        let apply = "editor_apply_selective_undo"
        let отказ = try сеанс.инструмент(apply, ["version": прежняя, "revision": ревизия])
        guard отказ["outcome"] as? String == "conflict" else { throw ОтказПроверки.результат("сохранён конфликт") }
        let запрос: Объект = ["version": версия, "revision": ревизия]
        let сохранено = try сеанс.инструмент(apply, запрос)
        guard сохранено["outcome"] as? String == "сохранено",
              (сохранено["version"] as? Объект)?["номер"] as? Int == 5,
              let кадрВетви = сохранено["frame"] as? Int, кадрВетви > кадр
        else { throw ОтказПроверки.результат("ветвь выборочной отмены") }
        _ = try сеанс.инструмент(apply, запрос, ожидаетсяОтказ: true)
        if нуженПоказ { try сеанс.ждатьКадр(кадрВетви) }
        let отмена = try сеанс.инструмент("editor_test_history_move", ["command": "отменить"])
        guard (отмена["version"] as? Объект)?["номер"] as? Int == 3 else {
            throw ОтказПроверки.результат("отмена перед перезапуском")
        }
    }
    let (исходная, ветвь) = try { () throws -> (СсылкаНаВерсиюFUMA, СсылкаНаВерсиюFUMA) in
        let история = try открытьИсторию(корень, каталог: архив, толькоЧтение: true, текст: "")
        guard история.текущая == 3, история.снимок.текст == "ppp",
              let исходная = try история.лентаПереходов(сЗаписи: 4, предел: 1).переходы.first?.в,
              let ветвь = try история.лентаПереходов(сЗаписи: 5, предел: 1).переходы.first?.в,
              try история.прочитатьВерсию(исходная).снимок.текст == "pppp",
              try история.прочитатьВерсию(ветвь).родитель == 3 else {
            throw ОтказПроверки.результат("правки пакета клавиш в истории")
        }
        return (исходная, ветвь)
    }()
    try сОкном(программа, корень: корень, каталог: архив) { сеанс in
        let до = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])
        for (версия, ожидаемый) in [(ветвь, "ppp"), (исходная, "pppp")] {
            let адрес: Объект = ["номер": версия.номер, "хэшЗаписи": версия.хэшЗаписи]
            let ответ = try сеанс.инструмент("editor_replay_input", ["version": адрес])
            guard let снимок = ответ["snapshot"] as? Объект, снимок["текст"] as? String == ожидаемый
            else { throw ОтказПроверки.результат("повтор ветви после перезапуска: версия \(версия.номер)") }
        }
        let после = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])
        guard let выборДо = до["selection"] as? Объект, let выборПосле = после["selection"] as? Объект,
              NSDictionary(dictionary: выборДо).isEqual(to: выборПосле),
              let ревизияДо = до["revision"] as? Объект, let ревизияПосле = после["revision"] as? Объект,
              NSDictionary(dictionary: ревизияДо).isEqual(to: ревизияПосле)
        else { throw ОтказПроверки.результат("повтор изменил выбор или ревизию редактора") }
        for (команда, ожидание) in [("повторить", 5), ("отменить", 3), ("отменить", 2),
                                     ("повторить", 3), ("повторить", 5)] {
            let ответ = try сеанс.инструмент("editor_test_history_move", ["command": команда])
            guard (ответ["version"] as? Объект)?["номер"] as? Int == ожидание,
                  let кадр = ответ["frame"] as? Int else { throw ОтказПроверки.результат("переход \(команда) к \(ожидание)") }
            if нуженПоказ { try сеанс.ждатьКадр(кадр) }
        }
    }
    let журнал = try открытьИсторию(корень, каталог: архив, толькоЧтение: true, текст: "")
    let переходы = try журнал.лентаПереходов(сЗаписи: 6, предел: 6).переходы
    guard журнал.ссылкаНаВерсию == ветвь, переходы.map(\.из.номер) == [5, 3, 5, 3, 2, 3],
          переходы.map(\.в.номер) == [3, 5, 3, 2, 3, 5] else {
        throw ОтказПроверки.результат("лента обратных команд после повторного открытия")
    }
    print("После перезапуска MCP повторил обе ветви выборочной отмены: ppp и pppp.")
    print("Отмена и повтор прошли версии 5 → 3 → 5 → 3 → 2 → 3 → 5; архив сохранил шесть переходов.")
}

func проверитьЗамерВвода(_ программа: URL, корень: URL, каталог: URL) throws {
    let архив = каталог.appending(path: "ЗамерВвода", directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: архив, withIntermediateDirectories: false)
    let адреса = try сОкном(программа, корень: корень, каталог: архив) { сеанс in
        _ = try сеанс.ждатьРазмер(после: 0)
        let предел = ContinuousClock.now.advanced(by: .seconds(5))
        while true {
            let состояние = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])
            if let кадр = состояние["frame"] as? Int, состояние["presentedFrame"] as? Int == кадр { break }
            guard ContinuousClock.now < предел else { throw ОтказПроверки.результат("начальный кадр") }
            Thread.sleep(forTimeInterval: 0.05)
        }
        var адреса: [(кадр: Int, запись: Int, сеанс: String)] = []
        for _ in 0..<5 {
            let ввод = try сеанс.инструмент("editor_test_key", [:])
            guard let кадр = ввод["frame"] as? Int else { throw ОтказПроверки.результат("кадр клавиши") }
            try сеанс.ждатьКадр(кадр)
            let область = try сеанс.инструмент("editor_viewport", [:])
            guard let показ = область["presented"] as? Объект, let запись = показ["record"] as? Int,
                  показ["frame"] as? Int == кадр,
                  let сеансПоказа = область["session"] as? String else { throw ОтказПроверки.результат("адрес замера") }
            адреса.append((кадр, запись, сеансПоказа))
        }
        return адреса
    }
    var подготовки: [Int] = []
    var лентыMCP: [ЛентаАрхиваРедактораFUMA] = []
    let интервалы = try сОкном(программа, корень: корень, каталог: архив) { сеанс in
        try адреса.enumerated().map { индекс, адрес -> Int in
            let замер = try сеанс.инструмент("editor_measure_input", ["session": адрес.сеанс, "record": адрес.запись])
            guard замер["frame"] as? Int == адрес.кадр, замер["event"] as? Int == 2 * индекс + 1,
                  let обработка = замер["processingNs"] as? Int, let квитанция = замер["receiptNs"] as? Int,
                  let маска = замер["maskNs"] as? Int, let ожидание = замер["afterProcessingNs"] as? Int,
                  let доОтправки = замер["beforeSubmitNs"] as? Int, let послеОтправки = замер["afterSubmitNs"] as? Int,
                  let доОтрисовки = замер["beforeDrawNs"] as? Int, let подготовка = замер["prepareSubmitNs"] as? Int,
                  доОтправки == доОтрисовки + подготовка,
                  маска > 0, маска <= обработка, квитанция == обработка + ожидание,
                  ожидание == доОтправки + послеОтправки
            else { throw ОтказПроверки.результат("замер клавиши по закрытому архиву") }
            let срез = try сеанс.инструмент("editor_read_history_slice", ["session": адрес.сеанс,
                "frames": ["start": адрес.запись, "limit": 1], "versions": ["start": индекс + 1, "limit": 1], "timeline": true])
            guard let связи = срез["links"] as? [Объект], связи.count == 1,
                  связи[0]["записьВвода"] as? Int == индекс + 1,
                  let подготовкаКадра = связи[0]["записьПодготовки"] as? Int,
                  подготовкаКадра < адрес.запись
            else { throw ОтказПроверки.результат("точная связь ввода с квитанцией кадра") }
            let доПоказа = try сеанс.инструмент("editor_read_history_slice", ["session": адрес.сеанс,
                "frames": ["start": подготовкаКадра, "limit": 1], "versions": ["start": 1, "limit": 16]])
            guard let причины = доПоказа["links"] as? [Объект], причины.count == 1,
                  причины[0]["записьПоказа"] as? Int == подготовкаКадра,
                  причины[0]["записьВвода"] as? Int == индекс + 1,
                  причины[0]["записьПодготовки"] == nil
            else { throw ОтказПроверки.результат("ссылка на подготовку за пределами страницы") }
            guard let ответЛенты = срез["timeline"]
            else { throw ОтказПроверки.результат("нет MCP-ленты реального кадра") }
            лентыMCP.append(try JSONDecoder().decode(ЛентаАрхиваРедактораFUMA.self,
                from: JSONSerialization.data(withJSONObject: ответЛенты)))
            подготовки.append(подготовкаКадра)
            print("Замер \(индекс + 1) из закрытого сеанса: маска \(маска) нс, обработка \(обработка) нс, квитанция Metal \(квитанция) нс.")
            print("Ожидание после обработки: до отправки \(доОтправки) нс, после отправки \(послеОтправки) нс.")
            print("До вызова draw \(доОтрисовки) нс, подготовка отправки \(подготовка) нс.")
            return квитанция
        }
    }
    for (индекс, (адрес, подготовка)) in zip(адреса, подготовки).enumerated() {
        guard let сеанс = UUID(uuidString: адрес.сеанс) else {
            throw ОтказПроверки.результат("сеанс реального кадра")
        }
        let лента = try сверитьКадрИзАрхива(программа, архив: архив, сеанс: сеанс,
            кадр: адрес.кадр, записьКадра: адрес.запись, подготовка: подготовка, позиция: индекс + 1)
        guard лента == лентыMCP[индекс] else {
            throw ОтказПроверки.результат("архивная и MCP-ленты реального кадра")
        }
    }
    print("Пять эпизодов различили подготовку и подтверждённый показ. Ленты MCP и архива сохранили порядок ввода и реальных квитанций.")
    let порядок = интервалы.sorted()
    print("Серия из \(порядок.count) клавиш: минимум \(порядок[0]) нс, медиана \(порядок[порядок.count / 2]) нс, максимум \(порядок[порядок.count - 1]) нс.")

}

func сверитьКадрИзАрхива(_ программа: URL, архив: URL, сеанс: UUID, кадр: Int,
                           записьКадра: Int, подготовка: Int, позиция: Int) throws -> ЛентаАрхиваРедактораFUMA {
    let архивнаяЛента = try прочитатьАрхив(программа, каталог: архив,
        ["--лента-архива-редактора", архив.path, сеанс.uuidString, String(записьКадра), "1", String(позиция), "1"], статус: 0)
    let лента = try JSONDecoder().decode(ЛентаАрхиваРедактораFUMA.self, from: архивнаяЛента)
    func эпизод(_ запись: Int) throws -> [ЖурналПредъявленияFUMA.СтрокаЭпизода] {
        let данные = try прочитатьАрхив(программа, каталог: архив,
            ["--эпизод-предъявления", архив.path, сеанс.uuidString, String(запись)], статус: 0)
        return try JSONDecoder().decode([ЖурналПредъявленияFUMA.СтрокаЭпизода].self, from: данные)
    }
    try проверитьАрхивныйКадр(лента, кадр: кадр, записьКадра: записьКадра,
        подготовка: подготовка, позиция: позиция, эпизод: эпизод)
    return лента
}

func проверитьАрхивныйКадр(_ лента: ЛентаАрхиваРедактораFUMA, кадр: Int, записьКадра: Int,
                          подготовка: Int, позиция: Int,
                          эпизод: (Int) throws -> [ЖурналПредъявленияFUMA.СтрокаЭпизода]) throws {
    guard let кадрВЛенте = лента.события.firstIndex(where: { событие in
              if case .показ(.ответ(.подтверждён(let запись))) = событие {
                  return запись.номер == записьКадра && запись.данные.кадр == кадр
              }
              return false
          }),
          лента.события[..<кадрВЛенте].contains(where: { событие in
              if case .переход(let переход) = событие { return переход.номер == позиция }
              return false
          })
    else { throw ОтказПроверки.результат("переход перед квитанцией в архивной ленте") }
    let до = try эпизод(подготовка)
    let после = try эпизод(записьКадра)
    guard до.last == .ответ(.неизвестен),
          case .ответ(.подтверждён(let запись))? = после.last,
          запись.номер == записьКадра, запись.данные.подготовка == подготовка,
          let отправка = запись.данные.отправка, подготовка < отправка, отправка < записьКадра,
          case .отправка(let факт)? = после.dropLast().last, факт.номер == отправка,
          факт.данные.отправленоНс != nil,
          до.dropLast() == после.dropLast(2)
    else { throw ОтказПроверки.результат("архивный эпизод до и после квитанции") }
}

func повторитьЭпизодMetal(_ программа: URL? = nil, архив: URL, требуемыеКадры: Set<Int> = []) throws {
    let начало = ContinuousClock.now
    let история = try программа == nil
        ? ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: архив) : nil
    let папкаПоказа = архив.appending(path: "Предъявление", directoryHint: .isDirectory)
    let сеансы = try FileManager.default.contentsOfDirectory(atPath: папкаПоказа.path).sorted()
    var проверено = 0
    var кадры: Set<Int> = []
    for имя in сеансы {
        guard let сеанс = UUID(uuidString: имя) else { continue }
        for (номер, кадр) in try ЖурналПредъявленияFUMA.прочитать(каталог: архив, сеанс: сеанс).enumerated() {
            guard требуемыеКадры.isEmpty || требуемыеКадры.contains(кадр.кадр),
                  кадр.подтверждено, кадр.сцена?.полученаКвитанция != nil,
                  let позиция = кадр.позицияИстории?.номер, позиция > 0 else { continue }
            guard let подготовка = кадр.подготовка else { throw ОтказПроверки.результат("нет подготовки кадра") }
            if let программа {
                _ = try сверитьКадрИзАрхива(программа, архив: архив, сеанс: сеанс,
                    кадр: кадр.кадр, записьКадра: номер, подготовка: подготовка, позиция: позиция)
            } else if let история {
                let лента = try РедакторСИсториейFUMA.лентаАрхива(история: история, сеансПоказа: сеанс,
                    предъявления: (номер, 1), версии: (позиция, 1))
                try проверитьАрхивныйКадр(лента, кадр: кадр.кадр, записьКадра: номер,
                    подготовка: подготовка, позиция: позиция) { запись in
                    try ЖурналПредъявленияFUMA.эпизод(сеанс: сеанс, доЗаписи: запись, история: история)
                }
            }
            проверено += 1
            кадры.insert(кадр.кадр)
        }
    }
    guard проверено > 0, требуемыеКадры.isSubset(of: кадры) else {
        throw ОтказПроверки.результат("нет связанных квитанций Metal для всех требуемых кадров")
    }
    print("Архивный повтор Metal: \(проверено) связанных квитанций за \(начало.duration(to: .now)).")
}

func проверитьПоискДвухСлов(_ программа: URL, корень: URL, каталог: URL, нуженПоказ: Bool) throws {
    let каталогСлов = каталог.appending(path: "два-удалённых-слова", directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: каталогСлов, withIntermediateDirectories: false)
    let исходный = "липа клён дуб"
    do {
        let история = try открытьИсторию(корень, каталог: каталогСлов, текст: исходный)
        let редактор = try РедакторСИсториейFUMA(ввод: открытьВвод(корень), история: история)
        let таблица = try ТаблицаКлавишFUMA(Data(#"{"вниз":{"0":{"4":{"операция":"вставить","текст":" ясень"},"42":{"операция":"удалить-назад"}}}}"#.utf8))
        let поверхность = ПоверхностьУказателяFUMA(начало: .init(x: 0, y: 100), справа: .init(x: 100, y: 100),
            снизу: .init(x: 0, y: 0), ширина: 100, высота: 100)
        for (диапазон, клавиша) in [(0..<4, 42), (1..<5, 42), (5..<5, 4)] {
            let номер = редактор.память.текст.номер + 1
            let событие = СобытиеУказателяAppKitFUMA(точкаВОкне: .init(x: 20, y: 80),
                тип: 1, подтип: 0, номер: номер, окно: 1, кнопка: 0, щелчки: 1, модификаторы: 0,
                времяОтЗапуска: Double(номер), давление: 0, coreGraphics: .данные(Data([0x10])))
            let указание = УказаниеВыборкиFUMA(выборка: try редактор.адресВыборки(диапазон),
                кадр: номер, x: 20, y: 20, исходноеСобытие: событие, поверхность: поверхность)
            guard try редактор.выбратьУказателем(указание, номер: номер, по: редактор.ревизия) == .сохранено
            else { throw ОтказПроверки.результат("подготовка выборки двух слов") }
            _ = try редактор.принять(.init(номер: номер + 1, клавиша: клавиша, фаза: .вниз, модификаторы: 0), раскладка: таблица)
            _ = try редактор.принять(.init(номер: номер + 2, клавиша: клавиша, фаза: .вверх, модификаторы: 0), раскладка: таблица)
        }
        guard редактор.память.текст.текст == "  дуб ясень" else {
            throw ОтказПроверки.результат("подготовка истории двух удалений")
        }
    }

    let (липа, клён, версия) = try сОкном(программа, корень: корень, каталог: каталогСлов) { сеанс in
        let место = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])
        guard let цель = место["selection"], let ревизия = место["revision"] as? Объект else {
            throw ОтказПроверки.результат("текущая версия перед поиском двух слов")
        }
        func найти(_ слово: String, в сеанс: inout СеансПроверки) throws -> Объект {
            let текущее = try сеанс.инструмент("editor_search_history", ["query": слово, "depth": 1])
            let история = try сеанс.инструмент("editor_search_history", ["query": слово, "depth": 32])
            guard (текущее["matches"] as? [Объект])?.isEmpty == true,
                  let совпадение = (история["matches"] as? [Объект])?.first,
                  let ревизияПоиска = история["revision"] as? Объект,
                  NSDictionary(dictionary: ревизияПоиска).isEqual(to: ревизия)
            else { throw ОтказПроверки.результат("поиск удалённого слова: \(слово)") }
            return совпадение
        }
        let липа = try найти("липа", в: &сеанс)
        let клён = try найти("клён", в: &сеанс)
        let итог = try сеанс.инструмент("editor_restore_selection", ["source": липа, "target": цель, "revision": ревизия])
        guard итог["outcome"] as? String == "сохранено", let версия = итог["version"]
        else { throw ОтказПроверки.результат("восстановление удалённого слова") }
        if нуженПоказ {
            let текущее = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])
            guard let кадр = текущее["frame"] as? Int else { throw ОтказПроверки.квитанцияКадра(0) }
            try сеанс.ждатьКадр(кадр)
        }
        return (липа, клён, версия)
    }
    let история = try открытьИсторию(корень, каталог: каталогСлов, толькоЧтение: true, текст: исходный)
    let декодер = JSONDecoder()
    func прочитать(_ адрес: Объект) throws -> String {
        guard let версия = адрес["version"], let начало = адрес["start"] as? Int,
              let конец = адрес["end"] as? Int, начало <= конец
        else { throw ОтказПроверки.результат("адрес удалённого слова") }
        let ссылка = try декодер.decode(СсылкаНаВерсиюFUMA.self, from: JSONSerialization.data(withJSONObject: версия))
        return try история.текстВыборки(.init(версия: ссылка, диапазон: начало..<конец))
    }
    let восстановленная = try декодер.decode(СсылкаНаВерсиюFUMA.self, from: JSONSerialization.data(withJSONObject: версия))
    guard try прочитать(липа) == "липа", try прочитать(клён) == "клён",
          история.ссылкаНаВерсию == восстановленная, история.снимок.текст == "липа  дуб ясень"
    else { throw ОтказПроверки.результат("архив после восстановления слова") }
    print("Окно нашло оба удалённых слова после открытия и вернуло «липу», сохранив «ясень».")
}

func проверитьНехваткуМеста(_ программа: URL, корень: URL, каталог: URL, толькоПродолжение: Bool, нуженПоказ: Bool, открытоеОкно: Bool) throws {
    let файлы = FileManager.default
    let том = каталог.appending(path: "том", directoryHint: .isDirectory)
    let копия = каталог.appending(path: "копия", directoryHint: .isDirectory)
    let образ = каталог.appending(path: "носитель.dmg")
    for путь in [том, копия] {
        try файлы.createDirectory(at: путь, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
    }
    func образДиска(_ аргументы: [String]) throws {
        let команда = Process()
        команда.executableURL = URL(filePath: "/usr/bin/hdiutil")
        команда.arguments = аргументы
        команда.standardOutput = FileHandle.standardError
        try команда.run()
        команда.waitUntilExit()
        guard команда.terminationStatus == 0 else { throw ОтказПроверки.результат("образ тестового носителя") }
    }
    try образДиска(["create", "-size", "16m", "-fs", "HFS+", "-volname", "FUM-Runtime-ENOSPC", образ.path])
    try образДиска(["attach", "-nobrowse", "-mountpoint", том.path, образ.path])
    do {
        let архив = том.appending(path: "архив", directoryHint: .isDirectory)
        try файлы.createDirectory(at: архив, withIntermediateDirectories: false)
        func заполнитьТом() throws {
            let наполнитель = том.appending(path: "наполнитель")
            try Data().write(to: наполнитель, options: .withoutOverwriting)
            let файл = try FileHandle(forWritingTo: наполнитель)
            defer { try? файл.close() }
            let блок = Data(repeating: 1, count: 4096)
            for _ in 0..<4096 {
                do { try файл.write(contentsOf: блок) }
                catch { break }
            }
        }
        if открытоеОкно {
            let новыйСегмент = каталог.appending(path: "продолжение-окна", directoryHint: .isDirectory)
            let исходныйФайл = архив.appending(path: "сегмент.fumobs")
            let (адресДо, адресПосле, байты) = try сОкном(программа, корень: корень, каталог: архив) { сеанс in
                let аргументыПерехода = ["destination": новыйСегмент.path]
                _ = try сеанс.инструмент("editor_test_continue_history", аргументыПерехода, ожидаетсяОтказ: true)
                guard !файлы.fileExists(atPath: новыйСегмент.path) else {
                    throw ОтказПроверки.результат("преждевременное создание продолжения")
                }
                _ = try сеанс.инструмент("editor_test_key", [:])
                let доска = try сеанс.инструмент("editor_read_board", [:])
                let до = try сеанс.инструмент("editor_viewport", [:])
                guard доска["text"] as? String == "p", let перваяВерсия = доска["version"],
                      let прежняяРевизия = доска["revision"], let прежнийСеанс = до["session"] as? String
                else { throw ОтказПроверки.результат("окно перед ENOSPC") }
                try заполнитьТом()
                _ = try сеанс.инструмент("editor_test_key", [:], ожидаетсяОтказ: true)
                let ошибка = try сеанс.инструмент("editor_selection", ["start": 1, "end": 1])
                guard (ошибка["historyWriteFailure"] as? String)?.contains("Недостаточно места") == true
                else { throw ОтказПроверки.результат("окно не сообщило ENOSPC") }
                let исходныеБайты = try Data(contentsOf: исходныйФайл)
                let ответ = try сеанс.инструмент("editor_test_continue_history", аргументыПерехода)
                let после = try сеанс.инструмент("editor_read_board_feed", ["after": прежняяРевизия])
                guard let новыйСеанс = ответ["session"] as? String, новыйСеанс != прежнийСеанс,
                      (после["snapshot"] as? Объект)?["text"] as? String == "p"
                else { throw ОтказПроверки.результат("состояние открытого окна после перехода") }
                _ = try сеанс.инструмент("editor_test_key", [:])
                let результат = try сеанс.инструмент("editor_read_board", [:])
                guard результат["text"] as? String == "pp", let втораяВерсия = результат["version"]
                else { throw ОтказПроверки.результат("первый ввод после переключения открытого окна") }
                let снимок = каталог.appending(path: "снимок-открытого-окна", directoryHint: .isDirectory)
                try файлы.createDirectory(at: снимок, withIntermediateDirectories: false,
                    attributes: [.posixPermissions: 0o700])
                let квитанция = try сеанс.инструмент("editor_snapshot_history", ["destination": снимок.path])
                guard квитанция["complete"] as? Bool == true else {
                    throw ОтказПроверки.результат("квитанция копии составной истории")
                }
                let перенесённыйСнимок = каталог.appending(path: "перенесённый-снимок", directoryHint: .isDirectory)
                try файлы.moveItem(at: снимок, to: перенесённыйСнимок)
                let копияДоски = try сОкном(программа, корень: корень, каталог: перенесённыйСнимок) {
                    try $0.инструмент("editor_read_board", [:])
                }
                guard копияДоски["text"] as? String == "pp" else {
                    throw ОтказПроверки.результат("копия составной истории из открытого окна")
                }
                try файлы.removeItem(at: перенесённыйСнимок.appending(path: "Продолжения/полнота"))
                do {
                    _ = try ХранилищеВерсийFUMA(архивРедактора: перенесённыйСнимок)
                    throw ОтказПроверки.результат("открылась неполная составная копия")
                } catch ОтказИстории.несовместимыйСегмент {}
                let декодер = JSONDecoder()
                return (try декодер.decode(СсылкаНаВерсиюFUMA.self, from: JSONSerialization.data(withJSONObject: перваяВерсия)),
                        try декодер.decode(СсылкаНаВерсиюFUMA.self, from: JSONSerialization.data(withJSONObject: втораяВерсия)), исходныеБайты)
            }
            do {
                let история = try ХранилищеВерсийFUMA(архивРедактора: архив, продолжения: [новыйСегмент])
                guard try история.прочитатьВерсию(адресДо).снимок.текст == "p",
                      try история.повторитьВвод(версии: адресПосле)?.текст == "pp",
                      try Data(contentsOf: исходныйФайл) == байты
                else { throw ОтказПроверки.результат("архив после переключения открытого окна") }
            }
            print("То же окно продолжило ввод после ENOSPC. Сеанс сменился, исходный файл совпал побайтно.")
            try образДиска(["detach", том.path])
            return
        }
        if толькоПродолжение {
            let новыйСегмент = каталог.appending(path: "продолжение", directoryHint: .isDirectory)
            let сегмент = архив.appending(path: "сегмент.fumobs")
            let (версияДоСбоя, новаяВерсия, исходныеБайты) = try {
                let история = try открытьИсторию(корень, каталог: архив, текст: "")
                let редактор = РедакторСИсториейFUMA(ввод: try открытьВвод(корень), история: история)
                let клавиши = try ТаблицаКлавишFUMA(Data(#"{"вниз":{"0":{"4":{"операция":"вставить","текст":"p"}}}}"#.utf8))
                try редактор.принять(.init(номер: 1, клавиша: 4, фаза: .вниз, модификаторы: 0), раскладка: клавиши)
                guard let версия = история.ссылкаНаВерсию, история.снимок.текст == "p"
                else { throw ОтказПроверки.результат("версия до заполнения тома") }
                try заполнитьТом()
                do {
                    try редактор.принять(.init(номер: 2, клавиша: 4, фаза: .вниз, модификаторы: 0), раскладка: клавиши)
                    throw ОтказПроверки.результат("ожидался ENOSPC")
                } catch ОшибкаКонтейнера.система(ENOSPC) {
                    guard история.ссылкаНаВерсию == версия else { throw ОтказПроверки.результат("изменился адрес при ENOSPC") }
                }
                let исходныеБайты = try Data(contentsOf: сегмент)
                try история.продолжитьЗапись(в: новыйСегмент)
                guard история.ссылкаНаВерсию == версия, !история.неполныйХвост
                else { throw ОтказПроверки.результат("граница нового сегмента после ENOSPC") }
                try редактор.принять(.init(номер: 3, клавиша: 4, фаза: .вниз, модификаторы: 0), раскладка: клавиши)
                guard let новаяВерсия = история.ссылкаНаВерсию, новаяВерсия.номер == версия.номер + 1,
                      история.снимок.текст == "pp"
                else { throw ОтказПроверки.результат("первый ввод в новый сегмент") }
                return (версия, новаяВерсия, исходныеБайты)
            }()
            do {
                let цепочка = try ХранилищеВерсийFUMA(архивРедактора: архив, продолжения: [новыйСегмент])
                guard try цепочка.повторитьВвод(версии: новаяВерсия)?.текст == "pp",
                      try цепочка.прочитатьВерсию(версияДоСбоя).снимок.текст == "p",
                      try Data(contentsOf: сегмент) == исходныеБайты
                else { throw ОтказПроверки.результат("повтор ввода через физическую границу после ENOSPC") }
            }
            do {
                let цепочка = try ХранилищеВерсийFUMA(архивРедактора: архив,
                    продолжения: [новыйСегмент], записьВПоследнийСегмент: true)
                guard try цепочка.выполнить(.отменить) == .отменено, цепочка.ссылкаНаВерсию == версияДоСбоя,
                      try цепочка.выполнить(.повторить) == .повторено, цепочка.ссылкаНаВерсию == новаяВерсия,
                      try Data(contentsOf: сегмент) == исходныеБайты
                else { throw ОтказПроверки.результат("возобновление записи после открытия продолжения") }
            }
            print("Продолжение на новом сегменте повторило ввод без копирования исходного файла.")
            print("После повторного открытия отмена и повтор записаны в тот же сегмент.")
            let (сеансПоказа, записьПоказа) = try сОкном(программа, корень: корень, каталог: архив,
                аргументыОкна: ["--сегмент-истории", новыйСегмент.path]) { сеанс -> (UUID, Int?) in
                    if нуженПоказ { _ = try сеанс.ждатьРазмер(после: 0) }
                    let доска = try сеанс.инструмент("editor_read_board", [:])
                    guard доска["text"] as? String == "pp"
                    else { throw ОтказПроверки.результат("открытие окна составного архива") }
                    if нуженПоказ {
                        let состояние = try сеанс.инструмент("editor_selection", ["start": 2, "end": 2])
                        guard let кадр = состояние["frame"] as? Int else { throw ОтказПроверки.квитанцияКадра(0) }
                        try сеанс.ждатьКадр(кадр)
                    }
                    let ввод = try сеанс.инструмент("editor_test_key", [:])
                    guard try сеанс.инструмент("editor_read_board", [:])["text"] as? String == "ppp",
                          let кадр = ввод["frame"] as? Int
                    else { throw ОтказПроверки.результат("ввод в окне составного архива") }
                    if нуженПоказ { try сеанс.ждатьКадр(кадр) }
                    let область = try сеанс.инструмент("editor_viewport", [:])
                    guard let домен = область["session"] as? String, let uuid = UUID(uuidString: домен)
                    else { throw ОтказПроверки.результат("сеанс составного архива") }
                    if !нуженПоказ { return (uuid, nil) }
                    guard let показ = область["presented"] as? Объект,
                          let запись = показ["record"] as? Int, показ["frame"] as? Int == кадр
                    else { throw ОтказПроверки.квитанцияКадра(кадр) }
                    return (uuid, запись)
                }
            guard try Data(contentsOf: сегмент) == исходныеБайты
            else { throw ОтказПроверки.результат("оконный ввод изменил исходный сегмент") }
            if let записьПоказа {
                let лента = try РедакторСИсториейFUMA.лентаАрхива(каталог: архив, сеансПоказа: сеансПоказа,
                    предъявления: (записьПоказа, 1), версии: (1, 16), продолжения: [новыйСегмент])
                guard case .показ(.ответ(.подтверждён(let кадр))) = лента.события.last,
                      let поколение = кадр.данные.поколениеРазмера,
                      try ЖурналРазмеровFUMA.лента(в: новыйСегмент, сеанс: сеансПоказа,
                          сПоколения: поколение, предел: 1).записи.first?.размер != nil
                else { throw ОтказПроверки.результат("кадр и размер нового сеанса в архиве") }
            }
            do {
                let история = try ХранилищеВерсийFUMA(архивРедактора: архив, продолжения: [новыйСегмент])
                guard история.снимок.текст == "ppp" else { throw ОтказПроверки.результат("версия после закрытия окна") }
            }
            print("Окно открыло продолжение и сохранило ppp в последнем сегменте.")
            let третий = каталог.appending(path: "продолжение-окна", directoryHint: .isDirectory)
            try сОкном(программа, корень: корень, каталог: архив,
                аргументыОкна: ["--сегмент-истории", новыйСегмент.path, "--новый-сегмент-истории", третий.path]) { сеанс in
                    guard try сеанс.инструмент("editor_read_board", [:])["text"] as? String == "ppp"
                    else { throw ОтказПроверки.результат("открытие окна с новым продолжением") }
                    _ = try сеанс.инструмент("editor_test_key", [:])
                }
            do {
                let история = try ХранилищеВерсийFUMA(архивРедактора: архив, продолжения: [новыйСегмент, третий])
                guard история.снимок.текст == "pppp", try Data(contentsOf: сегмент) == исходныеБайты
                else { throw ОтказПроверки.результат("запись в сегмент, созданный при запуске окна") }
            }
            print("Окно также создало отдельное продолжение и сохранило pppp.")
            try образДиска(["detach", том.path])
            return
        }
        let основание = try сОкном(программа, корень: корень, каталог: архив) { сеанс in
            _ = try сеанс.инструмент("editor_test_key", [:])
            let доска = try сеанс.инструмент("editor_read_board", [:])
            guard доска["text"] as? String == "p", let версия = доска["version"] as? Объект
            else { throw ОтказПроверки.результат("подтверждённая версия перед заполнением") }

            try заполнитьТом()
            _ = try сеанс.инструмент("editor_test_key", [:], ожидаетсяОтказ: true)
            let отказ = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])["historyWriteFailure"] as? String
            guard let отказ, отказ.contains("Недостаточно места"), отказ.contains("--скопировать-архив-редактора")
            else { throw ОтказПроверки.результат("диагностика исчерпания места: \(отказ ?? "нет")") }
            let после = try сеанс.инструмент("editor_read_board", [:])
            guard NSDictionary(dictionary: доска).isEqual(to: после)
            else { throw ОтказПроверки.результат("редактор принял несохранённый ввод") }
            return версия
        }
        let сегмент = архив.appending(path: "сегмент.fumobs")
        let исходныеБайты = try Data(contentsOf: сегмент)
        let данные = try прочитатьАрхив(программа, каталог: каталог,
            ["--скопировать-архив-редактора", архив.path, копия.path], статус: 0)
        guard let квитанция = try JSONSerialization.jsonObject(with: данные) as? Объект,
              квитанция["записей"] as? Int == 2, let хвост = квитанция["байтХвоста"] as? Int,
              try Data(contentsOf: сегмент) == исходныеБайты
        else { throw ОтказПроверки.результат("подтверждённая копия переполненного архива") }
        let продолжение = try сОкном(программа, корень: корень, каталог: копия) { сеанс in
            let доска = try сеанс.инструмент("editor_read_board", [:])
            guard доска["text"] as? String == "p", let версия = доска["version"] as? Объект,
                  NSDictionary(dictionary: версия).isEqual(to: основание)
            else { throw ОтказПроверки.результат("точная версия восстановленной копии") }
            _ = try сеанс.инструмент("editor_test_key", [:])
            let новаяДоска = try сеанс.инструмент("editor_read_board", [:])
            guard новаяДоска["text"] as? String == "pp", let версияПродолжения = новаяДоска["version"] as? Объект
            else { throw ОтказПроверки.результат("продолжение на новом носителе") }
            return версияПродолжения
        }
        try сОкном(программа, корень: корень, каталог: копия) { сеанс in
            for (команда, адрес, текст) in [("отменить", основание, "p"), ("повторить", продолжение, "pp")] {
                let переход = try сеанс.инструмент("editor_test_history_move", ["command": команда])
                let доска = try сеанс.инструмент("editor_read_board", [:])
                guard let версия = переход["version"] as? Объект,
                      NSDictionary(dictionary: версия).isEqual(to: адрес),
                      доска["text"] as? String == текст
                else { throw ОтказПроверки.результат("навигация через границу переноса: \(команда)") }
            }
        }
        let версияДоСбоя = try JSONDecoder().decode(СсылкаНаВерсиюFUMA.self,
            from: JSONSerialization.data(withJSONObject: основание))
        let версияПослеПереноса = try JSONDecoder().decode(СсылкаНаВерсиюFUMA.self,
            from: JSONSerialization.data(withJSONObject: продолжение))
        let история = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: копия)
        guard try история.прочитатьВерсию(версияДоСбоя).снимок.текст == "p",
              try история.прочитатьВерсию(версияПослеПереноса).снимок.текст == "pp",
              try Data(contentsOf: сегмент) == исходныеБайты
        else { throw ОтказПроверки.результат("точные версии после навигации и сохранность исходного сегмента") }
        print("После повторного открытия отмена и повтор прошли по точным адресам с обеих сторон переноса.")
        print("Редактор отклонил ввод при ENOSPC и продолжил с той же версии на новом носителе. Исключено байтов хвоста: \(хвост).")
    } catch {
        try? образДиска(["detach", том.path])
        throw error
    }
    try образДиска(["detach", том.path])
}

func проверитьЗаписьСтраницВAqua(_ программа: URL, корень: URL, каталог: URL, нуженПоказ: Bool) throws {
    do {
        let история = try открытьИсторию(корень, каталог: каталог, текст: "")
        _ = try история.подготовитьСтраницыРедактора(в: каталог)
    }
    let кадр = try сОкном(программа, корень: корень, каталог: каталог,
        аргументыОкна: ["--запись-адресов-страниц"]) { сеанс in
        let ввод = try сеанс.инструмент("editor_test_key", [:])
        guard let кадр = ввод["frame"] as? Int,
              try сеанс.инструмент("editor_read_board", [:])["text"] as? String == "p"
        else { throw ОтказПроверки.результат("правка в окне с записью адресов") }
        if нуженПоказ { try сеанс.ждатьКадр(кадр) }
        return кадр
    }
    try сОкном(программа, корень: корень, каталог: каталог) { сеанс in
        guard try сеанс.инструмент("editor_read_board", [:])["text"] as? String == "p"
        else { throw ОтказПроверки.результат("повторное открытие записанной версии") }
    }
    let история = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: каталог)
    guard let версия = история.ссылкаНаВерсию, let адреса = try история.адресаСтраницЗаписи(версия),
          адреса.count == 1, let адрес = адреса.first
    else { throw ОтказПроверки.результат("адрес страницы записанной версии") }
    let байты = try история.прочитатьСтраницуЗаписи(адрес, версии: версия)
    let снимок = try JSONDecoder().decode(СнимокТекстовогоРедактораFUMA.self,
        from: Data(байты.prefix(while: { $0 != 0 })))
    guard снимок == история.снимок, снимок.текст == "p"
    else { throw ОтказПроверки.результат("чтение страницы записанной версии") }
    let показ = нуженПоказ ? "предъявлен" : "подготовлен"
    print("Кадр \(кадр) \(показ), версия \(версия.номер), страница \(адрес.пространство):\(адрес.смещение), \(байты.count) байт.")
}

func выполнить() throws {
    var аргументы = Array(CommandLine.arguments.dropFirst())
    let физическоеУказание = аргументы.last == "--физическое-указание"
    if физическоеУказание { аргументы.removeLast() }
    if аргументы.first == "--записать-активный-LEAP" {
        guard (3...4).contains(аргументы.count),
              аргументы[1].hasPrefix("/"), аргументы[2].hasPrefix("/"),
              let повторов = Int(аргументы.count == 4 ? аргументы[3] : "1"), повторов > 0 else {
            throw ОтказПроверки.аргументы
        }
        try записатьАктивныйLEAP(URL(filePath: аргументы[1]), каталог: URL(filePath: аргументы[2]), повторов: повторов)
        return
    }
    let проверитьЭпизод = аргументы.last == "--архивный-эпизод"
    let оконРоста: Int?
    if аргументы.last == "--рост-истории" {
        аргументы.removeLast()
        оконРоста = 4
    } else if let режим = аргументы.last, режим.hasPrefix("--рост-истории=") {
        guard let число = Int(режим.dropFirst("--рост-истории=".count)), (1...32).contains(число) else {
            throw ОтказПроверки.аргументы
        }
        аргументы.removeLast()
        оконРоста = число
    } else {
        оконРоста = nil
    }
    let показатьРост = оконРоста != nil && аргументы.last == "--с-предъявлением"
    if показатьРост { аргументы.removeLast() }
    let очередьAppKit = показатьРост && аргументы.last == "--очередь-appkit"
    if очередьAppKit { аргументы.removeLast() }
    let объединитьКадры = очередьAppKit && аргументы.last == "--объединить-кадры"
    if объединитьКадры { аргументы.removeLast() }
    let штатнаяОчередь = очередьAppKit && !объединитьКадры && аргументы.last == "--штатная-очередь"
    if штатнаяОчередь { аргументы.removeLast() }
    let потоковыйUnicode = очередьAppKit && аргументы.last == "--потоковый-ввод-unicode"
    if потоковыйUnicode { аргументы.removeLast() }
    let переменныйНабор = аргументы.last == "--переменный-набор"
    if переменныйНабор {
        guard потоковыйUnicode else { throw ОтказПроверки.аргументы }
        аргументы.removeLast()
    }
    let проверитьПоказЭпизода = аргументы.last == "--эпизод-metal"
    if проверитьЭпизод || проверитьПоказЭпизода { аргументы.removeLast() }
    if аргументы.first == "--повтор-эпизода-metal" {
        let номера = аргументы.dropFirst(3).compactMap(Int.init)
        guard аргументы.count >= 3, аргументы[1].hasPrefix("/"), аргументы[2].hasPrefix("/"),
              номера.count == аргументы.count - 3, номера.allSatisfy({ $0 > 0 })
        else { throw ОтказПроверки.аргументы }
        try повторитьЭпизодMetal(URL(filePath: аргументы[1]), архив: URL(filePath: аргументы[2]),
                               требуемыеКадры: Set(номера))
        return
    }
    var нуженПоказ = аргументы.last != "--без-предъявления"
    if !нуженПоказ { аргументы.removeLast() }
    let толькоПродолжение = аргументы.last == "--продолжение-при-нехватке-места"
    let открытоеОкно = аргументы.last == "--переключить-окно-при-нехватке-места"
    let проверитьМесто = толькоПродолжение || открытоеОкно || аргументы.last == "--нехватка-места"
    if проверитьМесто { аргументы.removeLast() }
    let проверитьОтзыв = аргументы.last == "--отзыв-чтения"
    if проверитьОтзыв { аргументы.removeLast() }
    if аргументы.last == "--без-предъявления" {
        нуженПоказ = false
        аргументы.removeLast()
    }
    let проверитьСлой = аргументы.last == "--слой-сцены"
    if проверитьСлой { аргументы.removeLast() }
    let проверитьСтрелкуAppKit = аргументы.last == "--стрелка-на-границе-appkit"
    if проверитьСтрелкуAppKit { аргументы.removeLast() }
    let проверитьГраницыAppKit = аргументы.last == "--границы-серии-appkit"
    if проверитьГраницыAppKit { аргументы.removeLast() }
    let проверитьСтраницы = аргументы.last == "--запись-страниц-редактора"
    if проверитьСтраницы { аргументы.removeLast() }
    guard аргументы.count == 3, аргументы.allSatisfy({ $0.hasPrefix("/") }) else { throw ОтказПроверки.аргументы }
    let корень = URL(filePath: аргументы[0], directoryHint: .isDirectory)
    let программа = URL(filePath: аргументы[1])
    let каталог = URL(filePath: аргументы[2], directoryHint: .isDirectory)
    let файлы = FileManager.default
    var отношение: FileManager.URLRelationship = .other
    try файлы.getRelationship(&отношение, ofDirectoryAt: корень, toItemAt: каталог)
    guard отношение == .other, try файлы.contentsOfDirectory(atPath: каталог.path).isEmpty
    else { throw ОтказПроверки.каталог }
    if проверитьСтрелкуAppKit {
        try проверитьСтрелкуНаГраницеAppKit(программа, корень: корень, каталог: каталог)
        return
    }
    if проверитьГраницыAppKit {
        try проверитьГраницыСерииAppKit(программа, корень: корень, каталог: каталог)
        return
    }
    if проверитьСтраницы {
        try проверитьЗаписьСтраницВAqua(программа, корень: корень, каталог: каталог, нуженПоказ: нуженПоказ)
        return
    }
    if let оконРоста {
        try проверитьРостИстории(программа, корень: корень, каталог: каталог, окон: оконРоста, нуженПоказ: показатьРост, очередьAppKit: очередьAppKit, объединитьКадры: объединитьКадры, штатнаяОчередь: штатнаяОчередь, потоковыйUnicode: потоковыйUnicode, переменныйНабор: переменныйНабор)
        return
    }
    if проверитьПоказЭпизода {
        try проверитьЗамерВвода(программа, корень: корень, каталог: каталог)
        return
    }
    if проверитьЭпизод {
        try проверитьАрхивныйЭпизод(программа, корень: корень, каталог: каталог)
        return
    }
    if проверитьМесто {
        try проверитьНехваткуМеста(программа, корень: корень, каталог: каталог, толькоПродолжение: толькоПродолжение, нуженПоказ: нуженПоказ, открытоеОкно: открытоеОкно)
        return
    }
    if проверитьОтзыв {
        try сОкном(программа, корень: корень, каталог: каталог) { сеанс in
            try сеанс.ждатьПоверхность(подключена: true)
            let лента = try сеанс.инструмент("editor_read_board_feed", [:])
            guard let снимок = лента["snapshot"] as? Объект,
                  let исходнаяРевизия = снимок["revision"] as? Объект
            else { throw ОтказПроверки.результат("исходная лента доски") }
            let ввод = try сеанс.инструмент("editor_test_key", ["count": 4])
            let исходнаяЗапись: Int?
            if нуженПоказ {
                guard let кадр = ввод["frame"] as? Int else { throw ОтказПроверки.результат("кадр до отзыва чтения") }
                try сеанс.ждатьКадр(кадр)
                let область = try сеанс.инструмент("editor_viewport", [:])
                guard let показ = область["presented"] as? Объект, показ["frame"] as? Int == кадр,
                      let запись = показ["record"] as? Int
                else { throw ОтказПроверки.результат("квитанция до отзыва чтения") }
                исходнаяЗапись = запись
            } else {
                исходнаяЗапись = nil
            }
            let доска = try сеанс.инструмент("editor_read_board", [:])
            let прошлое = try сеанс.инструмент("editor_read_board_feed", ["after": исходнаяРевизия])
            guard доска["text"] as? String == "pppp",
                  (прошлое["events"] as? [Объект])?.count == 4
            else { throw ОтказПроверки.результат("доска перед отзывом чтения") }

            let сегмент = каталог.appending(path: "сегмент.fumobs")
            let байты = try Data(contentsOf: сегмент)
            try файлы.setAttributes([.posixPermissions: 0], ofItemAtPath: сегмент.path)
            defer { try? файлы.setAttributes([.posixPermissions: 0o600], ofItemAtPath: сегмент.path) }
            for (имя, вход) in [("editor_read_board", Объект()),
                               ("editor_read_board_feed", ["after": исходнаяРевизия])] {
                let отказ = try сеанс.инструмент(имя, вход, ожидаетсяОтказ: true)
                guard отказ["structuredContent"] == nil else {
                    throw ОтказПроверки.результат("отказ вернул данные доски")
                }
            }
            try сеанс.ждатьПоверхность(подключена: false)
            try файлы.setAttributes([.posixPermissions: 0o600], ofItemAtPath: сегмент.path)
            try сеанс.ждатьПоверхность(подключена: true)
            if let исходнаяЗапись {
                let предел = ContinuousClock.now + .seconds(5)
                while true {
                    let область = try сеанс.инструмент("editor_viewport", [:])
                    if let показ = область["presented"] as? Объект,
                       let запись = показ["record"] as? Int, запись > исходнаяЗапись {
                        print("После возврата чтения Metal подтвердил новую запись \(запись).")
                        break
                    }
                    guard ContinuousClock.now < предел else {
                        throw ОтказПроверки.результат("новая квитанция Metal после возврата чтения")
                    }
                    Thread.sleep(forTimeInterval: 0.05)
                }
            }
            let снова = try сеанс.инструмент("editor_read_board", [:])
            guard NSDictionary(dictionary: снова).isEqual(to: доска), try Data(contentsOf: сегмент) == байты
            else { throw ОтказПроверки.результат("восстановление права чтения доски") }

            guard let курсор = снова["revision"] as? Объект,
                  let номер = курсор["номер"] as? Int else {
                throw ОтказПроверки.результат("курсор перед переполнением ленты")
            }
            for число in [8, 8, 1] {
                _ = try сеанс.инструмент("editor_test_key", ["count": число])
            }
            let разрыв = try сеанс.инструмент("editor_read_board_feed", ["after": курсор])
            guard (разрыв["events"] as? [Объект])?.isEmpty == true,
                  let свежий = разрыв["snapshot"] as? Объект,
                  свежий["text"] as? String == String(repeating: "p", count: 21),
                  let ревизия = свежий["revision"] as? Объект,
                  ревизия["номер"] as? Int == номер + 17
            else { throw ОтказПроверки.результат("снимок после пропуска 17 ревизий") }

            _ = try сеанс.инструмент("editor_test_key", [:])
            let продолжение = try сеанс.инструмент("editor_read_board_feed", ["after": ревизия])
            guard продолжение["snapshot"] == nil,
                  let события = продолжение["events"] as? [Объект], события.count == 1
            else { throw ОтказПроверки.результат("продолжение после снимка") }
        }
        print("Отзыв чтения закрыл снимок, ленту и полотно доски. После возврата прав полотно подключено.")
        return
    }
    if проверитьСлой {
        let вход = каталог.appending(path: "снимок-сцены.json")
        try Data(#"{"схема":"fum.снимок-кадра-сцены.1","цвет":[1,0.5,0],"кнопка":{"адрес":"signal","подпись":"Сигнал"}}"#.utf8)
            .write(to: вход)
        try сОкном(программа, корень: корень, каталог: каталог, аргументыОкна: ["--снимок-сцены", вход.path]) { сеанс in
            if !нуженПоказ {
                try сеанс.ждатьПоверхность(подключена: true)
                let сцена = try сеанс.инструмент("editor_scene_state", [:])
                guard сцена["revision"] as? Int == 0, let кнопка = сцена["button"] as? Объект,
                      кнопка["address"] as? String == "signal", кнопка["label"] as? String == "Сигнал"
                else { throw ОтказПроверки.результат("адрес и подпись кнопки сцены") }
                _ = try сеанс.инструмент("editor_scene_press", ["address": "outside", "revision": 0], ожидаетсяОтказ: true)
                let нажатие: Объект = ["address": "signal", "revision": 0]
                let ответ = try сеанс.инструмент("editor_scene_press", нажатие)
                guard ответ["revision"] as? Int == 1
                else { throw ОтказПроверки.результат("одно нажатие меняет редакцию сцены") }
                _ = try сеанс.инструмент("editor_scene_press", нажатие, ожидаетсяОтказ: true)
                let состояние = try сеанс.инструмент("editor_scene_state", [:])
                guard состояние["revision"] as? Int == 1
                else { throw ОтказПроверки.результат("повтор не меняет редакцию сцены") }
                _ = try сеанс.инструмент("editor_test_key", [:])
                let доска = try сеанс.инструмент("editor_read_board", [:])
                guard доска["text"] as? String == "p"
                else { throw ОтказПроверки.результат("ввод при загруженном снимке сцены") }
                return
            }
            _ = try сеанс.ждатьРазмер(после: 0)
            let предел = ContinuousClock.now.advanced(by: .seconds(5))
            while true {
                let состояние = try сеанс.инструмент("editor_selection", ["start": 0, "end": 0])
                if let кадр = состояние["frame"] as? Int, состояние["presentedFrame"] as? Int == кадр { break }
                guard ContinuousClock.now < предел else { throw ОтказПроверки.результат("кадр композиции") }
                Thread.sleep(forTimeInterval: 0.05)
            }
            let ввод = try сеанс.инструмент("editor_test_key", [:])
            guard let кадр = ввод["frame"] as? Int else { throw ОтказПроверки.результат("кадр после ввода") }
            try сеанс.ждатьКадр(кадр)
            let снимок = try сеанс.инструмент("editor_test_pixels", [:])
            guard снимок["frame"] as? Int == кадр, снимок["source"] as? String == "текстураMetal",
                  снимок["firstPixelBGRA"] as? [Int] == [255, 255, 255, 255],
                  снимок["lastPixelBGRA"] as? [Int] == [0, 128, 255, 255]
            else { throw ОтказПроверки.результат("углы скомпонованного кадра: \(снимок)") }
            guard let ширина = снимок["width"] as? Int, let высота = снимок["height"] as? Int,
                  let прежнийХэш = снимок["sha256"] as? String, let запись = снимок["record"] as? Int
            else { throw ОтказПроверки.результат("адрес предъявления кнопки") }
            let щелчок = try сеанс.инструмент("editor_test_scene_click", ["x": ширина / 2, "y": высота * 3 / 4])
            guard щелчок["revision"] as? Int == 1, let следующийКадр = щелчок["frame"] as? Int,
                  следующийКадр == кадр + 1
            else { throw ОтказПроверки.результат("щелчок AppKit по кнопке") }
            try сеанс.ждатьКадр(следующийКадр)
            let новый = try сеанс.инструмент("editor_test_pixels", [:])
            guard новый["frame"] as? Int == следующийКадр, новый["source"] as? String == "текстураMetal",
                  let новаяЗапись = новый["record"] as? Int, новаяЗапись > запись,
                  let новыйХэш = новый["sha256"] as? String, новыйХэш != прежнийХэш,
                  новый["firstPixelBGRA"] as? [Int] == снимок["firstPixelBGRA"] as? [Int],
                  новый["lastPixelBGRA"] as? [Int] == снимок["lastPixelBGRA"] as? [Int]
            else { throw ОтказПроверки.результат("щелчок не изменил предъявленный слой") }
            print("Щелчок AppKit: редакция 0 → 1, кадр \(кадр) → \(следующийКадр), текстура Metal изменилась.")
            let доступность = try сеанс.инструмент("editor_test_scene_accessibility", [:])
            guard доступность["label"] as? String == "Сигнал", доступность["revision"] as? Int == 2,
                  let кадрДоступности = доступность["frame"] as? Int, кадрДоступности == следующийКадр + 1
            else { throw ОтказПроверки.результат("действие доступности кнопки") }
            try сеанс.ждатьКадр(кадрДоступности)
            let снимокДоступности = try сеанс.инструмент("editor_test_pixels", [:])
            guard снимокДоступности["frame"] as? Int == кадрДоступности,
                  снимокДоступности["source"] as? String == "текстураMetal",
                  let хэшДоступности = снимокДоступности["sha256"] as? String
            else { throw ОтказПроверки.результат("снимок кадра после действия доступности") }
            print("Кнопка доступности «Сигнал»: редакция 1 → 2, предъявление подтверждено.")
            print("Сцена Metal SHA-256: \(прежнийХэш) \(новыйХэш) \(хэшДоступности)")
        }
        let сегментСцены = каталог.appending(path: "СобытияКнопкиСцены/сегмент.fumobs")
        let записано = try Data(contentsOf: сегментСцены)
        try сОкном(программа, корень: корень, каталог: каталог, аргументыОкна: ["--снимок-сцены", вход.path]) { сеанс in
            let сцена = try сеанс.инструмент("editor_scene_state", [:])
            let ожидалось = нуженПоказ ? 2 : 1
            guard сцена["revision"] as? Int == ожидалось
            else { throw ОтказПроверки.результат("редакция кнопки после перезапуска") }
            _ = try сеанс.инструмент("editor_scene_press",
                ["address": "signal", "revision": ожидалось - 1], ожидаетсяОтказ: true)
        }
        guard try Data(contentsOf: сегментСцены) == записано
        else { throw ОтказПроверки.результат("повтор изменил сегмент сцены") }
        print("Новый процесс восстановил редакцию кнопки, байты сегмента совпали.")
        print(нуженПоказ ? "FUMA: верхний угол белый, нижний показывает сцену."
            : "FUMA: снимок сцены загружен, ввод принят.")
        return
    }
    if нуженПоказ && ProcessInfo.processInfo.environment["FUMA_POINTER_BACKGROUND"] == "1" {
        for (последний, лимит) in [(0, "4"), (1, "4"), (2, "4"), (1, nil), (1, "0"), (1, "-1"), (1, "abc")] {
            let архив = каталог.appendingPathComponent("выбор-\(последний)-\(лимит ?? "нет")")
            var доЗакрытия: String?
            var адресОтвета: Int?
            try файлы.createDirectory(at: архив, withIntermediateDirectories: false)
            try сОкном(программа, корень: корень, каталог: архив, бюджетОтветов: лимит) { сеанс in
                try сеанс.ждатьПоверхность(подключена: true)
                let ввод = try сеанс.инструмент("editor_test_key", ["count": 4])
                guard var кадр = ввод["frame"] as? Int else { throw ОтказПроверки.результат("кадр ввода") }
                for шаг in 0...последний {
                    try сеанс.ждатьКадр(кадр)
                    let команда = ["step": ["off", "on", "full"][шаг]]
                    let ответ = try сеанс.инструмент("editor_test_current_pointer", команда)
                    if шаг == 1 {
                        доЗакрытия = ответ["pointerReceipt"] as? String
                        адресОтвета = ответ["pointerAddress"] as? Int
                    } else if ответ["pointerReceipt"] != nil || ответ["pointerAddress"] != nil {
                        throw ОтказПроверки.результат("лишняя квитанция указателя")
                    }
                    if шаг == 0 {
                        guard let серии = ответ["switchNS"] as? [Int], серии.count == 9, серии.allSatisfy({ $0 > 0 })
                        else { throw ОтказПроверки.результат("замер переключения указателя") }
                        print("Переключение указателя, нс на операцию: \(серии), медиана \(серии.sorted()[4])")
                    }
                    guard let новый = ответ["frame"] as? Int, новый > кадр else { throw ОтказПроверки.результат("кадр выбора") }
                    try сеанс.ждатьКадр(новый)
                    _ = try сеанс.инструмент("editor_test_current_pointer", команда, ожидаетсяОтказ: true)
                    кадр = новый
                }
                try сеанс.ждатьКадр(кадр)
            }
            func продолжить(_ редактор: РедакторСИсториейFUMA) throws -> ИсторияВниманияFUMA.ИтогЗаписиОтвета {
                let поток = try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
                guard let событие = поток.события.first, let кадр = событие.кадр, let показ = кадр.запись
                else { throw ОтказПроверки.результат("нет исходного кадра") }
                return try редактор.записатьОтветУказателя(0, сеанс: кадр.сеанс, показ: показ,
                    версия: событие.адрес.версия, маска: 8, вПределах: 0..<5, отбором: ОтборВниманияFUMA())
            }
            let граф = try Data(contentsOf: корень.appendingPathComponent("fuma/packages/внимание/отобрать.fuma"))
            do {
                let история = try открытьИсторию(корень, каталог: архив, толькоЧтение: true)
                let читатель = try РедакторСИсториейFUMA(ввод: открытьВвод(корень), история: история)
                do {
                    _ = try читатель.восстановитьОтветУказателя(последний == 0 || лимит != "4" ? 3 : 4)
                    throw ОтказПроверки.результат("прочитан незанятый адрес")
                } catch ОтказИстории.неверныйВход {}
                let аудит = try РедакторСИсториейFUMA.проверитьМестноеВнимание(из: история)
                guard история.снимок.начало == последний, история.снимок.конец == последний + 1,
                      аудит.естьЖурнал == (последний > 0), аудит.обращений == последний, аудит.указаний == последний
                else { throw ОтказПроверки.результат("выделение или журнал после закрытия окна, шаг \(последний)") }
                if последний == 0 {
                    guard история.происхождение == nil, доЗакрытия == nil, адресОтвета == nil else { throw ОтказПроверки.результат("лишний след выбора") }
                } else {
                    guard let данные = история.происхождение,
                          try JSONDecoder().decode(СледУказанияFUMA.self, from: данные).связьПоказа?.обращение == последний - 1,
                          аудит.повторУказаний == ["совпало": последний], аудит.выборкаПоПикселю == ["совпало": последний]
                    else { throw ОтказПроверки.результат("повтор выбора по пикселю") }
                    let внимание = try читатель.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
                    if лимит != "4" {
                        guard внимание.ответыУказателя.isEmpty, доЗакрытия == nil, адресОтвета == nil,
                              try внимание.первыйСвободныйАдрес(в: 0..<4) == 0
                        else { throw ОтказПроверки.результат("запись без лимита") }
                        print("Лимит \(лимит ?? "не задан") · выделение сохранено без публикации ответа.")
                        continue
                    }
                    guard try внимание.первыйСвободныйАдрес(в: 0..<4) == nil,
                          try внимание.первыйСвободныйАдрес(в: 0..<5) == 4
                    else { throw ОтказПроверки.результат("утрачен дисковый резерв ввода после закрытия окна") }
                    guard let адресОтвета, адресОтвета == 3, let доЗакрытия, доЗакрытия.hasPrefix("[1,4,[3,")
                    else { throw ОтказПроверки.результат("не выбрана свободная ячейка после резерва ввода") }
                    for данные in [граф, граф + Data([10])] {
                        let отбор = try ОтборВниманияFUMA(данные)
                        guard отбор.используетПеревод == (данные == граф),
                              try читатель.восстановитьОтветУказателя(адресОтвета, отбором: отбор).utf8.elementsEqual(доЗакрытия.utf8)
                        else { throw ОтказПроверки.результат("повтор ответа окна по адресу \(адресОтвета)") }
                    }
                    do {
                        _ = try продолжить(читатель)
                        throw ОтказПроверки.результат("архив только для чтения разрешил запись ответа")
                    } catch ОшибкаКонтейнера.толькоЧтение {}
                    guard try внимание.первыйСвободныйАдрес(в: 0..<5) == 4 else {
                        throw ОтказПроверки.результат("отказ занял ячейку")
                    }
                    print("Ответ окна по адресу \(адресОтвета) совпал побайтно в переводе Swift и интерпретаторе FUMA.")
                }
                print("Текущий кадр после закрытия окна, выделение \(последний)..<\(последний + 1), обращений \(аудит.обращений).")
            }
            if последний == 1, let доЗакрытия {
                do {
                    let запись = try открытьИсторию(корень, каталог: архив)
                    let писатель = try РедакторСИсториейFUMA(ввод: открытьВвод(корень), история: запись)
                    guard try продолжить(писатель) == .записано(4), try продолжить(писатель) == .исчерпан
                    else { throw ОтказПроверки.результат("продолжение после закрытия окна") }
                }
                let архивПовтора = try открытьИсторию(корень, каталог: архив, толькоЧтение: true)
                let повтор = try РедакторСИсториейFUMA(ввод: открытьВвод(корень), история: архивПовтора)
                let ожидание = "[1,5,[4," + доЗакрытия.dropFirst("[1,4,[3,".count)
                for данные in [граф, граф + Data([10])] {
                    let отбор = try ОтборВниманияFUMA(данные)
                    guard try повтор.восстановитьОтветУказателя(3, отбором: отбор).utf8.elementsEqual(доЗакрытия.utf8),
                          try повтор.восстановитьОтветУказателя(4, отбором: отбор).utf8.elementsEqual(ожидание.utf8)
                    else { throw ОтказПроверки.результат("ответы 3 и 4 после продолжения") }
                }
            }
        }
    }
    try проверитьПоискДвухСлов(программа, корень: корень, каталог: каталог, нуженПоказ: нуженПоказ)
    try проверитьПриёмкуПерераскладки(корень)
    try проверитьПакетКлавиш(программа, корень: корень, каталог: каталог, нуженПоказ: нуженПоказ)
    if нуженПоказ {
        try проверитьВосстановлениеПрокрутки(программа, корень: корень, каталог: каталог)
        try проверитьЗамерВвода(программа, корень: корень, каталог: каталог)
    }
    try проверитьАварийныйLEAP(программа, корень: корень, каталог: каталог)
    let архивныйСеанс = try подготовить(корень, каталог: каталог)
    guard !физическоеУказание || нуженПоказ else { throw ОтказПроверки.аргументы }
    let итог = try проверитьОкно(программа, корень: корень, каталог: каталог, архивныйСеанс: архивныйСеанс,
        нуженПоказ: нуженПоказ, физическоеУказание: физическоеУказание)
    let позднее = try сОкном(программа, корень: корень, каталог: каталог) {
        сеанс -> (источник: АдресТекстовойВыборкиFUMA, восстановленная: СсылкаНаВерсиюFUMA,
                  эпизод: [ЖурналПредъявленияFUMA.СтрокаЭпизода]) in
        let страницаРазмеров = try сеанс.инструмент("editor_read_size_feed",
            ["session": архивныйСеанс.uuidString, "start": 1, "limit": 1])
        let непросмотренныйРазмер = try сеанс.инструмент("editor_read_size_feed",
            ["session": архивныйСеанс.uuidString, "start": 2, "limit": 1])
        guard let первая = страницаРазмеров["page"] as? Объект,
              первая["следующееПоколение"] as? Int == 2,
              let вторая = непросмотренныйРазмер["page"] as? Объект,
              вторая["следующееПоколение"] == nil,
              let записи = вторая["записи"] as? [Объект], записи.count == 1,
              записи[0]["поколение"] as? Int == 2,
              let размер = записи[0]["размер"] as? Объект, размер["ширина"] as? Int == 120
        else { throw ОтказПроверки.результат("размер без предъявления") }
        _ = try сеанс.инструмент("editor_read_size_feed",
            ["session": архивныйСеанс.uuidString, "start": 0, "limit": 1], ожидаетсяОтказ: true)
        let ответЭпизода = try сеанс.инструмент("editor_read_frame_episode", ["session": архивныйСеанс.uuidString, "record": 0])
        _ = try сеанс.инструмент("editor_read_frame_episode", ["session": архивныйСеанс.uuidString, "record": 99], ожидаетсяОтказ: true)
        guard let строки = ответЭпизода["rows"] else { throw ОтказПроверки.результат("нет строк эпизода") }
        let эпизод = try JSONDecoder().decode([ЖурналПредъявленияFUMA.СтрокаЭпизода].self,
            from: JSONSerialization.data(withJSONObject: строки))
        let ответЛенты = try сеанс.инструмент("editor_read_frame_feed", ["session": архивныйСеанс.uuidString, "start": 0, "limit": 1])
        guard let страница = ответЛенты["page"] else { throw ОтказПроверки.результат("нет страницы ленты") }
        let лента = try JSONDecoder().decode(ЖурналПредъявленияFUMA.СтраницаЛенты.self,
            from: JSONSerialization.data(withJSONObject: страница))
        guard лента.записи == 0..<1, лента.следующаяЗапись == nil,
              лента.строки == Array(эпизод.prefix(3)) + Array(эпизод.suffix(1))
        else { throw ОтказПроверки.результат("архивная страница ленты") }
        _ = try сеанс.инструмент("editor_read_frame_feed",
            ["session": архивныйСеанс.uuidString, "start": 0, "limit": 17], ожидаетсяОтказ: true)
        let ответПереходов = try сеанс.инструмент("editor_read_version_feed", ["start": 1, "limit": 2])
        guard let страницаПереходов = ответПереходов["page"] else { throw ОтказПроверки.результат("нет страницы переходов") }
        let переходы = try JSONDecoder().decode(СтраницаПереходовFUMA.self,
            from: JSONSerialization.data(withJSONObject: страницаПереходов))
        guard переходы.записи == 1..<3, переходы.переходы.map(\.из.номер) == [0, 1],
              переходы.переходы.map(\.в.номер) == [1, 2], переходы.следующаяЗапись == nil,
              !переходы.неполныйХвост
        else { throw ОтказПроверки.результат("архивная страница переходов") }
        let срез = try сеанс.инструмент("editor_read_history_slice", ["session": архивныйСеанс.uuidString,
            "frames": ["start": 0, "limit": 1], "versions": ["start": 2, "limit": 1]])
        guard let связи = срез["links"] as? [Объект], связи.count == 1,
              let связь = связи.first, связь["записьПоказа"] as? Int == 0,
              связь["записьСоздания"] as? Int == 1,
              связь["поколениеРазмера"] as? Int == 1,
              let размер = связь["размер"] as? Объект,
              размер["ширина"] as? Int == 100, размер["высота"] as? Int == 100,
              let версияПоказа = связь["версия"] as? Объект,
              версияПоказа["номер"] as? Int == 1,
              версияПоказа["хэшЗаписи"] as? String == переходы.переходы[0].в.хэшЗаписи,
              let страницаВерсий = срез["versions"] as? Объект,
              let записиВерсий = страницаВерсий["переходы"] as? [Объект],
              записиВерсий.count == 1, записиВерсий.first?["номер"] as? Int == 2
        else { throw ОтказПроверки.результат("связь показа с версией вне страницы переходов") }
        let адресПовтора: Объект = ["номер": 1, "хэшЗаписи": переходы.переходы[0].в.хэшЗаписи]
        let повтор = try сеанс.инструмент("editor_replay_input", ["version": адресПовтора])
        let снимокПовтора = try JSONDecoder().decode(СнимокТекстовогоРедактораFUMA.self,
            from: JSONSerialization.data(withJSONObject: повтор["snapshot"] ?? NSNull(), options: [.fragmentsAllowed]))
        guard снимокПовтора.текст == "xab", снимокПовтора.начало == 3, снимокПовтора.конец == 3
        else { throw ОтказПроверки.результат("снимок повтора архивной клавиши") }
        let версияВосстановления = переходы.переходы[1].в
        let повторВосстановления = try сеанс.инструмент("editor_replay_input", ["version": [
            "номер": версияВосстановления.номер, "хэшЗаписи": версияВосстановления.хэшЗаписи,
        ]])
        let снимокВосстановления = try JSONDecoder().decode(СнимокТекстовогоРедактораFUMA.self,
            from: JSONSerialization.data(withJSONObject: повторВосстановления["snapshot"] ?? NSNull(), options: [.fragmentsAllowed]))
        guard снимокВосстановления.текст == "xxb", снимокВосстановления.начало == 2, снимокВосстановления.конец == 2
        else { throw ОтказПроверки.результат("снимок повтора адресного восстановления") }
        let подменаАдреса: Объект = ["номер": 1, "хэшЗаписи": String(repeating: "0", count: 64)]
        _ = try сеанс.инструмент("editor_replay_input", ["version": подменаАдреса], ожидаетсяОтказ: true)
        guard срез["sizes"] == nil else { throw ОтказПроверки.результат("не запрошены размеры") }
        var запросСреза: Объект = ["session": архивныйСеанс.uuidString,
            "frames": ["start": 0, "limit": 1], "versions": ["start": 2, "limit": 1],
            "sizes": ["start": 2, "limit": 1]]
        var полныйСрез = try сеанс.инструмент("editor_read_history_slice", запросСреза)
        guard let размерыСреза = полныйСрез.removeValue(forKey: "sizes") as? Объект,
              let отдельныеРазмеры = непросмотренныйРазмер["page"] as? Объект,
              NSDictionary(dictionary: размерыСреза).isEqual(to: отдельныеРазмеры),
              NSDictionary(dictionary: полныйСрез).isEqual(to: срез)
        else { throw ОтказПроверки.результат("размер без кадра в общем срезе") }
        запросСреза["attention"] = ["start": 0, "limit": 1]
        let соВниманием = try сеанс.инструмент("editor_read_history_slice", запросСреза)
        guard let внимание = соВниманием["attention"] as? Объект,
              внимание["следующаяЗапись"] as? Int == 1,
              let события = внимание["события"] as? [Объект], события.count == 1,
              let выборка = события[0]["адрес"] as? Объект,
              let версияВыборки = выборка["версия"] as? Объект, версияВыборки["номер"] as? Int == 0
        else { throw ОтказПроверки.результат("архивное обращение в общем срезе") }
        запросСреза["attention"] = ["start": 1, "limit": 16]
        let продолжениеВнимания = try сеанс.инструмент("editor_read_history_slice", запросСреза)
        guard let страница = продолжениеВнимания["attention"] as? Объект,
              let события = страница["события"] as? [Объект], события.contains(where: {
                  guard let кадр = $0["кадр"] as? Объект else { return false }
                  return кадр["сеанс"] as? String == архивныйСеанс.uuidString && кадр["запись"] as? Int == 0
              })
        else { throw ОтказПроверки.результат("архивное указание в общем срезе") }
        let адресПоказа = "предъявление:\(архивныйСеанс.uuidString):0"
        guard let связиВнимания = страница["связи"] as? [String: [String]],
              let корень = связиВнимания.first(where: { $0.key.hasPrefix("внимание:") && $0.value.contains(адресПоказа) }),
              let адресВыборки = корень.value.first(where: { $0.hasPrefix("выборка:") }),
              связиВнимания[адресВыборки] == [переходы.переходы[0].в.адрес]
        else { throw ОтказПроверки.результат("причины архивного указания вне страницы версий") }
        запросСреза["sizes"] = ["start": 1, "limit": 17]
        _ = try сеанс.инструмент("editor_read_history_slice", запросСреза, ожидаетсяОтказ: true)
        let вход: Объект = ["query": "a", "depth": 3]
        let ответ = try сеанс.инструмент("editor_search_history", вход)
        let толькоТекущая = try сеанс.инструмент("editor_search_history", ["query": "a", "depth": 1])
        _ = try сеанс.инструмент("editor_search_history", ["query": "", "depth": 1], ожидаетсяОтказ: true)
        _ = try сеанс.инструмент("editor_search_history", ["query": "a", "depth": 33], ожидаетсяОтказ: true)
        let цельВставки = try сеанс.инструмент("editor_selection", ["start": 3, "end": 3])
        guard let выборки = ответ["matches"] as? [Объект], выборки.count == 1, let выборка = выборки.first,
              выборка["start"] as? Int == 1, выборка["end"] as? Int == 2, let ссылка = выборка["version"],
              let цель = цельВставки["selection"], let ревизия = цельВставки["revision"] as? Объект,
              let ревизияПоиска = ответ["revision"] as? Объект, NSDictionary(dictionary: ревизия).isEqual(to: ревизияПоиска),
              (толькоТекущая["matches"] as? [Объект])?.isEmpty == true
        else { throw ОтказПроверки.результат("поиск удалённой графемы после перезапуска") }
        let версия = try JSONDecoder().decode(СсылкаНаВерсиюFUMA.self, from: JSONSerialization.data(withJSONObject: ссылка))
        let адресныйПоиск = try сеанс.инструмент("editor_search_history", ["query": "a", "depth": 1, "version": ссылка])
        guard let адресныеСовпадения = адресныйПоиск["matches"] as? [Объект], адресныеСовпадения.count == 1,
              NSDictionary(dictionary: адресныеСовпадения[0]).isEqual(to: выборка)
        else { throw ОтказПроверки.результат("поиск от точного адреса версии") }
        _ = try сеанс.инструмент("editor_search_history", ["query": "a", "depth": 1,
            "version": ["номер": версия.номер, "хэшЗаписи": String(repeating: "0", count: 64)]], ожидаетсяОтказ: true)
        let запрос: Объект = ["source": выборка, "target": цель, "revision": ревизия]
        var подмена = запрос
        var невернаяВыборка = выборка
        невернаяВыборка["version"] = ["номер": версия.номер, "хэшЗаписи": String(repeating: "0", count: 64)]
        подмена["source"] = невернаяВыборка
        _ = try сеанс.инструмент("editor_restore_selection", подмена, ожидаетсяОтказ: true)
        let отказЦели = try сеанс.инструмент("editor_restore_selection",
            ["source": цель, "target": выборка, "revision": ревизия], ожидаетсяОтказ: true)
        let послеОтказа = try сеанс.инструмент("editor_selection", ["start": 3, "end": 3])
        guard let конфликт = отказЦели["structuredContent"] as? Объект,
              конфликт["code"] as? String == "staleSelectionTarget",
              let запрошенная = конфликт["requestedVersion"] as? Объект,
              let текущая = конфликт["currentVersion"] as? Объект,
              let адресЗапрошенной = выборка["version"] as? Объект,
              let адресТекущей = (цель as? Объект)?["version"] as? Объект,
              NSDictionary(dictionary: запрошенная).isEqual(to: адресЗапрошенной),
              NSDictionary(dictionary: текущая).isEqual(to: адресТекущей),
              let ревизияПослеОтказа = послеОтказа["revision"] as? Объект,
              let цельПослеОтказа = послеОтказа["selection"] as? Объект,
              let исходнаяЦель = цель as? Объект,
              NSDictionary(dictionary: ревизияПослеОтказа).isEqual(to: ревизия),
              NSDictionary(dictionary: цельПослеОтказа).isEqual(to: исходнаяЦель)
        else { throw ОтказПроверки.результат("структурированный конфликт цели восстановления") }
        let восстановление = try сеанс.инструмент("editor_restore_selection", запрос)
        guard восстановление["outcome"] as? String == "сохранено", let новаяСсылка = восстановление["version"]
        else { throw ОтказПроверки.результат("позднее восстановление") }
        _ = try сеанс.инструмент("editor_restore_selection", запрос, ожидаетсяОтказ: true)
        let новая = try JSONDecoder().decode(СсылкаНаВерсиюFUMA.self, from: JSONSerialization.data(withJSONObject: новаяСсылка))
        return (.init(версия: версия, диапазон: 1..<2), новая, эпизод)
    }
    let исходныеКадры = try ЖурналПредъявленияFUMA.прочитать(каталог: каталог, сеанс: архивныйСеанс)
    guard исходныеКадры.count == 1 else { throw ОтказПроверки.результат("чтение не создаёт предъявления") }
    print("Задержанное указание: прочитан прежний фрагмент, история показа неизменна.")
    let каталогРазмеров = ЖурналРазмеровFUMA.каталог(в: каталог, сеанс: итог.сеанс)
    for размер in итог.размеры {
        let архивный = try ЖурналРазмеровFUMA.воспроизвести(
            каталогРазмеров.appendingPathComponent("размер-\(размер.поколение).json"))
        guard архивный == размер else { throw ОтказПроверки.результат("запись изменения размера окна") }
        print("Размер окна из записи: \(размер.ширина) × \(размер.высота), поколение \(размер.поколение).")
    }
    try проверитьКопиюАрхива(программа, корень: корень, каталог: каталог, сеанс: архивныйСеанс)
    let история = try открытьИсторию(корень, каталог: каталог, толькоЧтение: true)
    let прежнийПоказ = исходныеКадры[0]
    let прежнийТекст = try история.прочитатьВерсию(прежнийПоказ.версия)
    let эпизод = try ЖурналПредъявленияFUMA.эпизод(сеанс: архивныйСеанс, доЗаписи: 0, история: история)
    let след = try история.следКлавиши(версии: прежнийПоказ.версия)
    let раннийРазмер = try ЖурналРазмеровFUMA.воспроизвести(
        ЖурналРазмеровFUMA.каталог(в: каталог, сеанс: архивныйСеанс).appending(path: "размер-1.json"))
    guard след?.событие == .init(номер: 1, клавиша: 4, фаза: .вниз, модификаторы: 0),
          позднее.эпизод == эпизод, эпизод == [
        .входКлавиши(след), .переход(версия: прежнийПоказ.версия, снимок: прежнийТекст.снимок),
        .размер(поколение: 1, наблюдение: раннийРазмер),
        .подготовка(nil), .ответ(.подтверждён(.init(номер: 0, данные: прежнийПоказ))),
    ] else { throw ОтказПроверки.результат("границы раннего эпизода") }
    guard try история.текстВыборки(позднее.источник) == "a", позднее.источник.версия.номер == 1 else {
        throw ОтказПроверки.результат("чтение найденной графемы")
    }
    print("Поиск после перезапуска нашёл удалённую графему в версии 1.")
    let часть = try история.происхождениеВыборки(1..<2, версия: итог.версия.номер)
    let прежняя = try история.прочитатьВерсию(итог.версия)
    let восстановленная = try история.прочитатьВерсию(позднее.восстановленная)
    let следПереноса = try история.происхождениеВыборки(3..<4)
    guard прежняя.снимок.текст == "xxb", история.ссылкаНаВерсию == позднее.восстановленная,
          восстановленная.родитель == прежняя.номер, восстановленная.снимок.текст == "xxba",
          следПереноса.count == 1, следПереноса.first?.исход == .перенос,
          следПереноса.first?.версия == позднее.источник.версия, следПереноса.first?.началоВИсточникеБайт == 1,
          часть.count == 1, часть.first?.исход == .перенос, часть.first?.версия.номер == 0
    else { throw ОтказПроверки.результат("повторное открытие архива") }
    print("Позднее восстановление: xxb → xxba, источник версии 1 и родитель версии \(прежняя.номер) сохранены.")
    if нуженПоказ {
        let показы = try ЖурналПредъявленияFUMA.прочитать(каталог: каталог, сеанс: итог.сеанс)
        for показ in показы {
            guard let сцена = показ.сцена else { throw ОтказПроверки.результат("кадр без геометрии") }
            let ширина = Int(min(2048, max(16, Double(показ.ширина) / показ.масштаб)))
            let высота = Int(min(2048, max(110, Double(показ.высота) / показ.масштаб)))
            guard let запрос = сцена.разбиениеСтрок, запрос.ширина > 0 else {
                throw ОтказПроверки.результат("кадр без входа разбиения строк")
            }
            let диапазоны = try сцена.повторитьРазбиениеСтрок()
            guard диапазоны.count == 1, диапазоны.first == 0..<запрос.продвижения.count else {
                throw ОтказПроверки.результат("архивное разбиение однострочного текста")
            }
            guard сцена.геометрия.размерИсходника == SIMD2(ширина, высота) else {
                throw ОтказПроверки.результат("маска прежнего размера в кадре \(показ.кадр)")
            }
        }
        guard let свидетельство = итог.снимок, показы.indices.contains(свидетельство.запись) else {
            throw ОтказПроверки.результат("адрес снимка")
        }
        let показ = показы[свидетельство.запись]
        guard let снимок = показ.снимок, снимок.sha256 == свидетельство.отпечаток,
              (показ.ширина, показ.высота) == (свидетельство.ширина, свидетельство.высота),
              снимок.первыйПиксельBGRA == [255, 255, 255, 255],
              снимок.источник == .текстураMetal else { throw ОтказПроверки.результат("архив снимка") }
        guard показ.подтверждено && показ.кадр == итог.кадр && показ.версия == итог.версия,
              показ.сцена != nil, let поколение = показ.поколениеРазмера else { throw ОтказПроверки.квитанцияКадра(итог.кадр) }
        guard let подготовка = показ.подготовка, показы.indices.contains(подготовка),
              показы[подготовка].подготовлено == true,
              показы[подготовка].кадр == показ.кадр,
              показы[подготовка].версия == показ.версия,
              let отправка = показ.отправка, показы.indices.contains(отправка),
              показы[отправка].подготовка == подготовка,
              показы[отправка].отправленоНс != nil else {
            throw ОтказПроверки.результат("подготовка предъявленного кадра")
        }
        let размер = try ЖурналРазмеровFUMA.воспроизвести(каталогРазмеров.appendingPathComponent("размер-\(поколение).json"))
        let живойЭпизод = try ЖурналПредъявленияFUMA.эпизод(сеанс: итог.сеанс,
            доЗаписи: свидетельство.запись, история: история)
        guard живойЭпизод == [
            .восстановлениеВыборки(источник: try история.адресВыборки(0..<1, версия: 0), основание: прежнийПоказ.версия),
            .переход(версия: итог.версия, снимок: прежняя.снимок),
            .размер(поколение: поколение, наблюдение: размер),
            .подготовка(.init(номер: подготовка, данные: показы[подготовка])),
            .отправка(.init(номер: отправка, данные: показы[отправка])),
            .ответ(.подтверждён(.init(номер: свидетельство.запись, данные: показ))),
        ] else { throw ОтказПроверки.результат("эпизод предъявленного кадра") }
        guard размер.поколение == поколение, размер.ширина == показ.ширина, размер.высота == показ.высота,
              размер.масштаб == показ.масштаб else { throw ОтказПроверки.результат("размер предъявленного кадра") }
        guard let указание = итог.указание else { throw ОтказПроверки.результат("ссылка на обращение") }
        let срез = try РедакторСИсториейFUMA.воспроизвестиВнимание(из: история,
            субъект: ИсторияВниманияFUMA.местныйПользователь, номер: 1, ревизия: указание.ревизия)
        let чтение = try ОпределениеОператора.разобрать(Data(contentsOf:
            корень.appending(path: "fuma/packages/история-версий/чтение-состояния.json")))
        let выборка = try срез.прочитать("выборка", программой: чтение, разрешены: [.выборка])
        let получено = try срез.прочитать("снимок", программой: чтение, разрешены: [.снимок])
        let причины = try срез.прочитать("причины", программой: чтение, разрешены: [.причины])
        guard let кадрУказания = срез.обращение.кадр, let номерЗаписи = кадрУказания.запись,
              показы.indices.contains(номерЗаписи), let подготовкаУказания = показы[номерЗаписи].подготовка else {
            throw ОтказПроверки.результат("адрес показа указания")
        }
        guard let пиксель = кадрУказания.пиксель,
              let исходное = кадрУказания.исходноеСобытие, let поверхность = кадрУказания.поверхность,
              поверхность.пиксель(в: исходное.точкаВОкне) == SIMD2(пиксель.x, пиксель.y)
        else { throw ОтказПроверки.результат("пересчёт пикселя из исходной точки") }
        let пересчитаннаяВыборка = try ЖурналПредъявленияFUMA.повторитьУказание(каталог: каталог,
            сеанс: кадрУказания.сеанс, запись: номерЗаписи, x: пиксель.x, y: пиксель.y)
        guard пересчитаннаяВыборка == срез.обращение.адрес
        else { throw ОтказПроверки.результат("пересчёт выборки из сцены архивного кадра") }
        print("Исходная точка вернула сохранённый пиксель, а программа сцены повторила выборку по нему.")
        let адресПоказа = "предъявление:\(кадрУказания.сеанс.uuidString):\(номерЗаписи)"
        let адресПодготовки = "подготовка-показа:\(кадрУказания.сеанс.uuidString):\(подготовкаУказания)"
        guard (try JSONSerialization.jsonObject(with: выборка) as? Объект)?["значение"] as? String == "a",
              let снимок = (try JSONSerialization.jsonObject(with: получено) as? Объект)?["значение"] as? Объект,
              NSDictionary(dictionary: снимок).isEqual(to: указание.свидетельство),
              (try JSONSerialization.jsonObject(with: причины) as? Объект)?["значение"] as? [String: [String]] == указание.причины,
              указание.причины["достигнуты"]?.filter({ $0.hasPrefix("предъявление:") }) == [адресПоказа],
              указание.причины["достигнуты"]?.filter({ $0.hasPrefix("подготовка-показа:") }) == [адресПодготовки],
              указание.причины["достигнуты"]?.contains(срез.корень) == true,
              срез.обращение.кадр?.исходноеСобытие != nil, срез.обращение.кадр?.пиксель != nil,
              try ЖурналПредъявленияFUMA.прочитать(каталог: каталог, сеанс: итог.сеанс) == показы
        else { throw ОтказПроверки.результат("повтор указания из закрытого окна") }
        print("Повтор без окна вернул прежнюю графему, свидетельство и причины. Журнал показа неизменён.")
        print("Снимок текстуры Metal связан с записью \(свидетельство.запись) подтверждённого кадра \(итог.кадр).")
        print("Восстановление выборки: версия \(итог.версия.номер), показан кадр \(итог.кадр).")
    } else {
        print("Восстановление выборки: версия \(итог.версия.номер), подготовлен кадр \(итог.кадр).")
    }
}

do {
    try выполнить()
} catch {
    let сообщение = "Проверка восстановления выборки: \(error)\n"
    try? FileHandle.standardError.write(contentsOf: Data(сообщение.utf8))
    exit(1)
}
