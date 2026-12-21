import CoreFoundation
import CryptoKit
import Foundation
import FUMStructuringOperatorMemory
import ИсторияВерсий

/// Локальный отладочный stdio-транспорт одного окна. Обработчик действует на главном акторе редактора.
@MainActor
struct ОтладочныйMCPРедактора {
    private typealias Объект = [String: Any]
    private enum Стадия { case ожидание, объявлен, готов }
    private enum Отказ: Error { case длинноеСообщение, незаконченноеСообщение }

    private struct ЗапросВыборки: Decodable {
        let start, end: Int
        let version: Int?
    }

    private struct ЗапросПоискаИстории: Decodable {
        let query: String
        let depth: Int
        let version: СсылкаНаВерсиюFUMA?
    }

    private struct ЗапросЭпизода: Decodable {
        let session: UUID
        let record: Int
    }

    private struct ЗапросЛенты: Decodable {
        let session: UUID
        let start, limit: Int
    }

    private struct ЗапросЛентыПереходов: Decodable {
        let start, limit: Int
    }

    private struct ЗапросСрезаЖурналов: Decodable {
        let session: UUID
        let frames, versions: ЗапросЛентыПереходов
        let sizes, attention: ЗапросЛентыПереходов?
        let timeline: Bool?
    }

    private struct АдресВыборки: Codable {
        let start, end: Int
        let version: СсылкаНаВерсиюFUMA

        init(_ адрес: АдресТекстовойВыборкиFUMA) {
            start = адрес.диапазон.lowerBound
            end = адрес.диапазон.upperBound
            version = адрес.версия
        }

        func адрес() throws -> АдресТекстовойВыборкиFUMA {
            try .init(версия: version, диапазон: ОтладочныйMCPРедактора.диапазон(start, end))
        }
    }

    private struct ЗапросВыборочнойОтмены: Decodable {
        let version: СсылкаНаВерсиюFUMA
        let revision: РевизияРедактораFUMA
    }

    private struct ЗапросВосстановления: Decodable {
        let target, source: АдресВыборки
        let revision: РевизияРедактораFUMA
    }

    private struct ЗапросЗадержанногоУказания: Decodable {
        let session: UUID
        let record, frame, x, y: Int
    }

    private struct ЗапросПроверочногоРазмера: Decodable {
        let width: Int?
        let height: Int?
    }

    private let сеанс: СеансОкнаТекста
    private let лентаДоски = ЛентаДоски()
    private var стадия = Стадия.ожидание
    private let версия = "2025-06-18"
    private static let пределСтраницыЛенты = 16

    @MainActor private final class ЛентаДоски {
        private(set) var записи: [НаблюдениеРедактораFUMA] = []
        private var задача: Task<Void, Never>?
        var изменение: (() -> Void)?

        func начать(_ сеанс: СеансОкнаТекста) throws {
            guard задача == nil else { return }
            let поток = try сеанс.наблюдатьДоску()
            задача = Task { [weak self] in
                defer { self?.задача = nil }
                do {
                    for try await запись in поток {
                        guard let self, !Task.isCancelled else { return }
                        записи.append(запись)
                        if записи.count > ОтладочныйMCPРедактора.пределСтраницыЛенты {
                            записи.removeFirst()
                        }
                        изменение?()
                    }
                } catch {
                    self?.записи.removeAll()
                }
            }
        }

        func остановить() { задача?.cancel() }
    }

    init(сеанс: СеансОкнаТекста) {
        self.сеанс = сеанс
    }

    func приИзмененииДоски(_ действие: @escaping () -> Void) { лентаДоски.изменение = действие }

    func прочитатьДоску(_ данные: Data, прошлоНс: Int64, отмена: Bool) throws -> Data? {
        guard let запрос = try JSONSerialization.jsonObject(with: данные) as? Объект,
              let имя = запрос["name"] as? String,
              ["editor_read_board", "editor_read_board_feed"].contains(имя),
              let аргументы = запрос["arguments"] as? Объект
        else { throw ОтказИстории.неверныйВход }
        let ждать = имя == "editor_read_board_feed" && запрос["wait"] as? Bool == true
        var результат = отмена ? результатИнструмента(1, "Ожидание отменено", [:])
            : вызвать(1, имя: имя, аргументы: аргументы)
        let ответ = результат["result"] as? Объект
        let содержимое = ответ?["structuredContent"] as? Объект
        let события = содержимое?["events"] as? [Any]
        let вход = try JSONSerialization.data(withJSONObject: [
            "ждать": ждать,
            "готовОтвет": ответ?["isError"] as? Bool != false || содержимое?["snapshot"] != nil || события?.isEmpty != true,
            "прошлоНс": прошлоНс, "отмена": отмена
        ])
        let решение = try AutomationExecutor.выполнить(сеанс.ожиданиеДоски,
            вход: .текст(String(decoding: вход, as: UTF8.self))).результат
        guard case .текст(let значение) = решение else { throw ОтказИстории.неверныйВход }
        let состояние = try JSONDecoder().decode(String.self, from: Data(значение.utf8))
        if состояние == "ждать" { return nil }
        if ждать, var ответ, var содержимое {
            содержимое["wait"] = ["elapsedNs": прошлоНс, "outcome": состояние]
            ответ["structuredContent"] = содержимое
            результат["result"] = ответ
        }
        return try JSONSerialization.data(withJSONObject: результат)
    }

    func остановитьЛентуДоски() { лентаДоски.остановить() }

    mutating func обслужить() async throws {
        defer { лентаДоски.остановить() }
        var строка = Data()
        for try await байт in FileHandle.standardInput.bytes {
            if байт == 10 {
                if !строка.isEmpty, let ответ = обработать(строка) {
                    let данные = try JSONSerialization.data(withJSONObject: ответ, options: [.sortedKeys]) + Data([10])
                    try await Task.detached {
                        try FileHandle.standardOutput.write(contentsOf: данные)
                    }.value
                }
                строка.removeAll(keepingCapacity: true)
            } else {
                guard строка.count < 8192 else { throw Отказ.длинноеСообщение }
                строка.append(байт)
            }
        }
        guard строка.isEmpty else { throw Отказ.незаконченноеСообщение }
    }

    private mutating func обработать(_ данные: Data) -> Объект? {
        guard String(data: данные, encoding: .utf8) != nil,
              let json = try? JSONSerialization.jsonObject(with: данные)
        else { return ошибка(nil, -32700, "Ожидается UTF-8 JSON") }
        guard let запрос = json as? Объект, запрос["jsonrpc"] as? String == "2.0",
              let метод = запрос["method"] as? String
        else { return ошибка(nil, -32600, "Ожидается запрос JSON-RPC 2.0") }

        guard let id = запрос["id"] else {
            if метод == "notifications/initialized", стадия == .объявлен { стадия = .готов }
            return nil
        }
        let целыйID = (id as? NSNumber).map {
            CFGetTypeID($0) != CFBooleanGetTypeID() && $0 as? Int != nil
        } ?? false
        guard id is String || целыйID else {
            return ошибка(nil, -32600, "Неверный идентификатор запроса")
        }
        if метод == "ping" { return ответ(id, [:]) }
        if метод == "initialize", стадия == .ожидание {
            стадия = .объявлен
            return ответ(id, [
                "protocolVersion": версия,
                "capabilities": ["tools": ["listChanged": false]],
                "serverInfo": ["name": "fum-text-window", "version": "1"],
            ])
        }
        guard стадия == .готов else { return ошибка(id, -32002, "Сеанс ещё не инициализирован") }

        switch метод {
        case "tools/list":
            return ответ(id, ["tools": схемыИнструментов()])
        case "tools/call":
            guard let параметры = запрос["params"] as? Объект, let имя = параметры["name"] as? String
            else { return ошибка(id, -32602, "Ожидается имя инструмента") }
            let аргументы = параметры["arguments"] as? Объект ?? [:]
            guard параметры["arguments"] == nil || параметры["arguments"] is Объект else {
                return отказИнструмента(id, "Аргументы должны быть объектом")
            }
            return вызвать(id, имя: имя, аргументы: аргументы)
        default:
            return ошибка(id, -32601, "Метод не поддерживается")
        }
    }

    private func схемыИнструментов() -> [Объект] {
        func объект(_ поля: Объект, обязательные: [String] = []) -> Объект {
            var схема: Объект = ["type": "object", "additionalProperties": false, "properties": поля]
            if !обязательные.isEmpty { схема["required"] = обязательные }
            return схема
        }
        let целое: Объект = ["type": "integer", "minimum": 0]
        let пределСтраницы: Объект = ["type": "integer", "minimum": 1, "maximum": Self.пределСтраницыЛенты]
        let версия = объект(["номер": целое, "хэшЗаписи": ["type": "string", "pattern": "^[0-9a-f]{64}$"]],
            обязательные: ["номер", "хэшЗаписи"])
        let адрес = объект(["start": целое, "end": целое, "version": версия], обязательные: ["start", "end", "version"])
        let ревизия = объект(["сеанс": ["type": "string", "format": "uuid"], "номер": целое],
            обязательные: ["сеанс", "номер"])
        let раскладки = СеансОкнаТекста.Раскладка.allCases.map(\.rawValue)
        var схемы: [Объект] = [
            ["name": "editor_layout", "description": "Получить или изменить раскладку работающего редактора FUMA",
             "inputSchema": объект(["layout": ["type": "string", "enum": раскладки]])],
            ["name": "editor_viewport", "description": "Прочитать диапазоны строк подготовленного и предъявленного кадров",
             "inputSchema": объект([:])],
            ["name": "editor_selection", "description": "Получить точный адрес диапазона графем и ревизию редактора",
             "inputSchema": объект(["start": целое, "end": целое, "version": целое], обязательные: ["start", "end"])],
            ["name": "editor_apply_selective_undo", "description": "Сохранить выборочную отмену отдельной ветвью",
             "inputSchema": объект(["version": версия, "revision": ревизия], обязательные: ["version", "revision"])],
            ["name": "editor_preview_selective_undo", "description": "Показать текст без выбранной правки или адрес конфликта",
             "inputSchema": объект(["version": версия, "revision": ревизия], обязательные: ["version", "revision"])],
            ["name": "editor_search_history", "description": "Найти последнее совпадение в предках текущей или указанной версии",
             "inputSchema": объект(["query": ["type": "string", "minLength": 1],
                                    "depth": ["type": "integer", "minimum": 1, "maximum": СеансОкнаТекста.пределГлубиныПоиска],
                                    "version": версия],
                                   обязательные: ["query", "depth"])],
            ["name": "editor_measure_input", "description": "Измерить задержку ввода по архивному кадру",
             "inputSchema": объект(["session": ["type": "string", "format": "uuid"], "record": целое],
                                   обязательные: ["session", "record"])],
            ["name": "editor_replay_layout", "description": "Повторить разбиение строк из архивного кадра",
             "inputSchema": объект(["session": ["type": "string", "format": "uuid"], "record": целое],
                                   обязательные: ["session", "record"])],
            ["name": "editor_replay_scroll", "description": "Повторить выбор видимых строк из архивного кадра",
             "inputSchema": объект(["session": ["type": "string", "format": "uuid"], "record": целое],
                                   обязательные: ["session", "record"])],
            ["name": "editor_read_frame_episode", "description": "Прочитать архивный эпизод кадра без вывода на экран",
             "inputSchema": объект(["session": ["type": "string", "format": "uuid"], "record": целое],
                                   обязательные: ["session", "record"])],
            ["name": "editor_read_frame_feed", "description": "Прочитать страницу ленты предъявлений одного сеанса",
             "inputSchema": объект(["session": ["type": "string", "format": "uuid"], "start": целое,
                                    "limit": ["type": "integer", "minimum": 1, "maximum": Self.пределСтраницыЛенты]],
                                   обязательные: ["session", "start", "limit"])],
            ["name": "editor_read_size_feed", "description": "Прочитать размеры поверхности независимо от показанных кадров",
             "inputSchema": объект(["session": ["type": "string", "format": "uuid"],
                                    "start": ["type": "integer", "minimum": 1], "limit": пределСтраницы],
                                   обязательные: ["session", "start", "limit"])],
            ["name": "editor_read_board", "description": "Прочитать текущий текст и его ревизию из памяти редактора",
             "inputSchema": объект([:])],
            ["name": "editor_read_board_feed", "description": "Получить снимок или следующие подтверждённые ревизии доски",
             "inputSchema": объект(["after": ревизия])],
            ["name": "editor_read_version_feed", "description": "Прочитать сохранённые переходы и навигацию по версиям",
             "inputSchema": объект(["start": ["type": "integer", "minimum": 1],
                                    "limit": ["type": "integer", "minimum": 1, "maximum": Self.пределСтраницыЛенты]],
                                   обязательные: ["start", "limit"])],
            ["name": "editor_replay_input_record", "description": "Повторить активный или прерванный ввод по номеру записи",
             "inputSchema": объект(["record": ["type": "integer", "minimum": 1]], обязательные: ["record"])],
            ["name": "editor_replay_input", "description": "Повторить архивный ввод по адресу версии без изменения редактора",
             "inputSchema": объект(["version": версия], обязательные: ["version"])],
            ["name": "editor_read_history_slice", "description": "Связать страницы предъявлений и переходов по адресам версий",
             "inputSchema": объект(["session": ["type": "string", "format": "uuid"],
                                    "frames": объект(["start": целое, "limit": пределСтраницы], обязательные: ["start", "limit"]),
                                    "versions": объект(["start": ["type": "integer", "minimum": 1], "limit": пределСтраницы],
                                                       обязательные: ["start", "limit"]),
                                    "sizes": объект(["start": ["type": "integer", "minimum": 1], "limit": пределСтраницы],
                                                    обязательные: ["start", "limit"]),
                                    "attention": объект(["start": целое, "limit": пределСтраницы],
                                                        обязательные: ["start", "limit"]),
                                    "timeline": ["type": "boolean"]],
                                   обязательные: ["session", "frames", "versions"])],
            ["name": "editor_test_continue_history", "description": "Продолжить историю в новом каталоге после отказа записи",
             "inputSchema": объект(["destination": ["type": "string"]], обязательные: ["destination"])],
            ["name": "editor_snapshot_history", "description": "Сохранить подтверждённую историю в пустой приватный каталог",
             "inputSchema": объект(["destination": ["type": "string"]], обязательные: ["destination"])],
            ["name": "editor_restore_selection", "description": "Восстановить фрагмент из записанной версии в текущую выборку",
             "inputSchema": объект(["target": адрес, "source": адрес, "revision": ревизия],
                                   обязательные: ["target", "source", "revision"])],
        ]
        if сеанс.изолированнаяПроверкаMCP {
            схемы.append(["name": "editor_test_scene_accessibility", "description": "Проверить подпись, область и действие доступной кнопки",
                "inputSchema": объект([:])])
            схемы.append(["name": "editor_test_scene_click", "description": "Послать событие указателя AppKit",
                "inputSchema": объект(["x": целое, "y": целое], обязательные: ["x", "y"])])
            схемы.append(["name": "editor_scene_state", "description": "Адрес, подпись и редакция кнопки сцены",
                "inputSchema": объект([:])])
            схемы.append(["name": "editor_scene_press", "description": "Нажать кнопку сцены по адресу и редакции",
                "inputSchema": объект(["address": ["type": "string"], "revision": целое],
                                      обязательные: ["address", "revision"])])
            схемы.append(["name": "editor_test_attention", "description": "Проверить причины обращения в изолированном окне",
                "inputSchema": объект(["action": ["type": "string", "enum": ["read", "view"]]], обязательные: ["action"])])
            схемы.append(["name": "editor_test_attention_context", "description": "Получить метаданные контекста синтетического редактора по ревизии",
                "inputSchema": объект(["revision": ["type": "object"]], обязательные: ["revision"])])
            схемы.append(["name": "editor_test_delayed_pointer", "description": "Проверить указание на архивный кадр",
                "inputSchema": объект(["session": ["type": "string", "format": "uuid"],
                                      "record": целое, "frame": целое, "x": целое, "y": целое],
                                     обязательные: ["session", "record", "frame", "x", "y"])])
            схемы.append(["name": "editor_test_surface", "description": "Размер поверхности изолированного тестового окна",
                "inputSchema": объект(["width": ["type": "integer", "minimum": 640, "maximum": 1024],
                                      "height": ["type": "integer", "minimum": 110, "maximum": 440]])])
            схемы.append(["name": "editor_test_key", "description": "Подать до восьми синтетических нажатий изолированному окну",
                "inputSchema": объект(["count": ["type": "integer", "minimum": 1, "maximum": 8],
                                      "queued": ["type": "boolean"], "coalesced": ["type": "boolean"],
                                      "slowPresentation": ["type": "boolean"],
                                      "keys": ["type": "string", "pattern": "^[rtn ]{1,8}$"],
                                      "boundary": ["type": "string", "enum": ["enter", "escape", "up"]], "adaptive": ["type": "boolean"]])])
            схемы.append(["name": "editor_measure_test_queue", "description": "Замер последней завершённой серии AppKit",
                "inputSchema": объект(["frame": ["type": "integer", "minimum": 1]], обязательные: ["frame"])])
            схемы.append(["name": "editor_test_history_move", "description": "Проверить отмену или повтор изолированного редактора",
                "inputSchema": объект(["command": ["type": "string", "enum": ["отменить", "повторить"]]], обязательные: ["command"])])
            схемы.append(["name": "editor_test_scroll", "description": "Подать событие колеса изолированному окну",
                "inputSchema": объект(["steps": ["type": "integer", "minimum": -32, "maximum": 32, "not": ["const": 0]]], обязательные: ["steps"])])
            схемы.append(["name": "editor_test_current_pointer", "description": "Проверить выбор на текущем кадре без активации",
                "inputSchema": объект(["step": ["type": "string", "enum": ["off", "on", "full"]]], обязательные: ["step"])])
            схемы.append(["name": "editor_test_pixels", "description": "Свидетельство снимка текстуры подтверждённого кадра",
                "inputSchema": объект([:])])
            схемы.append(["name": "editor_test_restore_pointer", "description": "Восстановить текст и проверить указание по прежнему кадру",
                "inputSchema": объект(["target": адрес, "source": адрес, "revision": ревизия],
                                      обязательные: ["target", "source", "revision"])])
            схемы.append(["name": "editor_test_arm_physical_pointer", "description": "Восстановить текст и удержать прежний кадр для щелчка",
                "inputSchema": объект(["target": адрес, "source": адрес, "revision": ревизия],
                                      обязательные: ["target", "source", "revision"])])
            схемы.append(["name": "editor_test_physical_pointer", "description": "Прочитать или отменить проверку физического щелчка",
                "inputSchema": объект(["action": ["type": "string", "enum": ["read", "cancel"]]], обязательные: ["action"])])
        }
        return схемы
    }

    private func вызвать(_ id: Any, имя: String, аргументы: Объект) -> Объект {
        switch имя {
        case "editor_layout":
            guard Set(аргументы.keys).isSubset(of: ["layout"]) else {
                return отказИнструмента(id, "Неизвестное поле аргументов")
            }
            let прежняя = сеанс.раскладка
            if let выбор = аргументы["layout"] {
                guard let имя = выбор as? String, let раскладка = СеансОкнаТекста.Раскладка(rawValue: имя)
                else { return отказИнструмента(id, "Нужна раскладка dvorak, qwerty или cyrillic") }
                сеанс.раскладка = раскладка
            }
            return результатИнструмента(id, "Раскладка редактора: \(сеанс.раскладка.rawValue)",
                ["layout": сеанс.раскладка.rawValue, "previous": прежняя.rawValue])
        case "editor_test_continue_history" where сеанс.изолированнаяПроверкаMCP:
            do {
                guard Set(аргументы.keys) == ["destination"],
                      let путь = аргументы["destination"] as? String, путь.hasPrefix("/")
                else { throw ОтказИстории.неверныйВход }
                try сеанс.продолжитьИсторию(в: URL(filePath: путь, directoryHint: .isDirectory))
                return результатИнструмента(id, "История продолжена", ["session": сеанс.ревизияРедактора.сеанс.uuidString])
            } catch { return отказИнструмента(id, "Продолжение истории: \(error)") }
        case "editor_snapshot_history":
            do {
                guard Set(аргументы.keys) == ["destination"],
                      let путь = аргументы["destination"] as? String, путь.hasPrefix("/")
                else { throw ОтказИстории.неверныйВход }
                try сеанс.снятьИсторию(в: URL(filePath: путь, directoryHint: .isDirectory))
                return результатИнструмента(id, "Снимок истории готов", ["complete": true])
            } catch { return отказИнструмента(id, "Снимок истории: \(error)") }
        case "editor_viewport":
            do {
                guard аргументы.isEmpty else { throw ОтказИстории.неверныйВход }
                return try результатИнструмента(id, "Видимая область текста", [
                    "session": сеанс.ревизияРедактора.сеанс.uuidString,
                    "prepared": сериализовать(сеанс.подготовленнаяОбласть),
                    "presented": сериализовать(сеанс.предъявленнаяОбласть),
                ])
            } catch { return отказИнструмента(id, "Видимая область текста: \(error)") }
        case "editor_test_key" where сеанс.изолированнаяПроверкаMCP:
            do {
                struct Запрос: Decodable {
                    let count: Int?
                    let queued: Bool?
                    let coalesced: Bool?
                    let boundary: СеансОкнаТекста.ГраницаПроверочнойСерии?
                    let adaptive: Bool?
                    let keys: String?
                    let slowPresentation: Bool?
                }
                guard Set(аргументы.keys).isSubset(of: ["count", "queued", "coalesced", "boundary", "adaptive", "keys", "slowPresentation"]) else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(Запрос.self, from: данные)
                let число = запрос.keys?.count ?? запрос.count ?? 1
                guard (1...8).contains(число),
                      запрос.slowPresentation != true || запрос.adaptive == true,
                      запрос.keys == nil || (запрос.count == nil && запрос.queued == true && запрос.boundary == nil),
                      запрос.coalesced != true || запрос.queued == true,
                      запрос.boundary == nil || запрос.coalesced == true,
                      запрос.adaptive != true || (запрос.queued == true && запрос.coalesced != true)
                else { throw ОтказИстории.неверныйВход }
                if запрос.queued == true {
                    let кадр = try сеанс.проверочноПоставитьКлавиши(число, объединитьКадры: запрос.coalesced == true, граница: запрос.boundary, штатнаяОчередь: запрос.adaptive == true,
                        клавиши: запрос.keys, медленно: запрос.slowPresentation == true)
                    return результатИнструмента(id, "События поставлены в очередь AppKit", ["frame": кадр])
                }
                let прежнийКадр = сеанс.номерКадра
                let до = сеанс.замерЗаписиИстории
                var обработка: UInt64 = 0
                var маска: UInt64 = 0
                var замеров = 0
                for _ in 0..<число {
                    try ПроверкаФизическойКлавиши.отправить("r", принять: сеанс.принять)
                    if let замер = сеанс.последнийЗамерВвода, замер.кадр == сеанс.номерКадра,
                       let границы = замер.время.построениеМаски {
                        обработка += замер.время.обработано - замер.время.приём
                        маска += границы.upperBound - границы.lowerBound
                        замеров += 1
                    }
                }
                guard сеанс.номерКадра - прежнийКадр == число else { throw ОтказИстории.неверныйВход }
                var ответ: Объект = ["frame": сеанс.номерКадра, "measuredKeys": замеров,
                                     "processingNs": обработка, "maskNs": маска]
                if let до, let после = сеанс.замерЗаписиИстории {
                    ответ["writeNs"] = после.записьНс - до.записьНс
                    ответ["syncNs"] = после.синхронизацияНс - до.синхронизацияНс
                    ответ["syncCount"] = после.синхронизаций - до.синхронизаций
                }
                return результатИнструмента(id, "Проверочный ввод принят", ответ)
            } catch { return отказИнструмента(id, "Ввод тестовой поверхности: \(error)") }
        case "editor_measure_test_queue" where сеанс.изолированнаяПроверкаMCP:
            guard Set(аргументы.keys) == ["frame"], let кадр = аргументы["frame"] as? Int,
                  let замер = сеанс.замерСерииAppKit, замер.кадр == кадр else {
                return отказИнструмента(id, "У серии AppKit нет полного замера")
            }
            return результатИнструмента(id, "Замер серии AppKit", ["frame": замер.кадр,
                "eventAgeNs": замер.возрастНс, "handlerNs": замер.приёмНс,
                "presentationLogNs": замер.журналМеждуСобытиямиНс, "typedDuringWrite": замер.вводПриЗаписи,
                "measuredKeys": замер.клавиш, "maskNs": замер.раскладкаНс,
                "writeNs": замер.история.записьНс, "syncNs": замер.история.синхронизацияНс,
                "syncCount": замер.история.синхронизаций])
        case "editor_test_history_move" where сеанс.изолированнаяПроверкаMCP:
            do {
                guard Set(аргументы.keys) == ["command"], let имя = аргументы["command"] as? String,
                      let команда = КомандаИсторииFUMA(rawValue: имя), команда == .отменить || команда == .повторить
                else { throw ОтказИстории.неверныйВход }
                let итог = try сеанс.переходИстории(команда)
                return try результатИнструмента(id, "Переход истории", [
                    "outcome": итог.rawValue, "version": сериализовать(сеанс.ссылкаНаВерсию),
                    "frame": сеанс.номерКадра,
                ])
            } catch { return отказИнструмента(id, "Переход истории: \(error)") }
        case "editor_test_scroll" where сеанс.изолированнаяПроверкаMCP:
            do {
                struct Запрос: Decodable { let steps: Int }
                guard Set(аргументы.keys) == ["steps"] else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                try сеанс.проверочноПрокрутить(JSONDecoder().decode(Запрос.self, from: данные).steps)
                return результатИнструмента(id, "Событие колеса принято", ["frame": сеанс.номерКадра])
            } catch { return отказИнструмента(id, "Прокрутка тестовой поверхности: \(error)") }
        case "editor_selection", "editor_restore_selection":
            do { return try выполнитьВыборку(id, имя: имя, аргументы: аргументы) }
            catch ОтказПотокаРедактораFUMA.устаревшаяЦель(let запрошенная, let текущая) {
                return отказИнструмента(id, "Цель восстановления относится к прежней версии", данные: [
                    "code": "staleSelectionTarget",
                    "requestedVersion": ["номер": запрошенная.номер, "хэшЗаписи": запрошенная.хэшЗаписи],
                    "currentVersion": ["номер": текущая.номер, "хэшЗаписи": текущая.хэшЗаписи],
                ])
            } catch { return отказИнструмента(id, "Выборка редактора: \(error)") }
        case "editor_apply_selective_undo":
            do {
                guard Set(аргументы.keys) == ["version", "revision"] else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросВыборочнойОтмены.self, from: данные)
                let результат = try сеанс.сохранитьВыборочнуюОтмену(запрос.version, по: запрос.revision)
                switch результат {
                case .сохранено:
                    return try результатИнструмента(id, "Выборочная отмена сохранена", [
                        "outcome": "сохранено", "version": сериализовать(сеанс.ссылкаНаВерсию),
                        "revision": сериализовать(сеанс.ревизияРедактора), "frame": сеанс.номерКадра,
                    ])
                case .конфликт(let версия):
                    return try результатИнструмента(id, "Конфликт выборочной отмены",
                        ["outcome": "conflict", "conflictVersion": сериализовать(версия)])
                }
            } catch { return отказИнструмента(id, "Сохранение отмены: \(error)") }
        case "editor_preview_selective_undo":
            do {
                guard Set(аргументы.keys) == ["version", "revision"] else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросВыборочнойОтмены.self, from: данные)
                let результат = try сеанс.предпросмотрВыборочнойОтмены(запрос.version, по: запрос.revision)
                switch результат {
                case .текст(let текст):
                    return результатИнструмента(id, "Текст после выборочной отмены",
                        ["outcome": "preview", "text": текст])
                case .конфликт(let версия):
                    return try результатИнструмента(id, "Конфликт выборочной отмены",
                        ["outcome": "conflict", "conflictVersion": сериализовать(версия)])
                }
            } catch { return отказИнструмента(id, "Предпросмотр отмены: \(error)") }
        case "editor_search_history":
            do {
                guard Set(аргументы.keys).isSubset(of: ["query", "depth", "version"]),
                      !(аргументы["version"] is NSNull) else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросПоискаИстории.self, from: данные)
                guard (1...СеансОкнаТекста.пределГлубиныПоиска).contains(запрос.depth) else {
                    throw ОтказИстории.неверныйВход
                }
                let адреса = try сеанс.найтиВИстории(запрос.query, глубина: запрос.depth, от: запрос.version)
                return try результатИнструмента(id, "Поиск в истории редактора",
                    ["matches": сериализовать(адреса.map(АдресВыборки.init)),
                     "revision": сериализовать(сеанс.ревизияРедактора)])
            } catch { return отказИнструмента(id, "Поиск в истории: \(error)") }
        case "editor_measure_input":
            do {
                guard Set(аргументы.keys) == ["session", "record"] else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросЭпизода.self, from: данные)
                guard let замер = try сеанс.измеритьВвод(сеанс: запрос.session, запись: запрос.record)
                else { return отказИнструмента(id, "У записи нет отметок ввода") }
                return try результатИнструмента(id, "Замер по архиву кадра", ["frame": замер.кадр,
                    "event": замер.событие, "processingNs": сериализовать(замер.обработкаНс),
                    "queueNs": сериализовать(замер.ожиданиеПриёмаНс),
                    "eventToReceiptNs": сериализовать(замер.отВозникновенияДоКвитанцииНс),
                    "maskNs": сериализовать(замер.маскаНс), "afterProcessingNs": сериализовать(замер.послеОбработкиНс),
                    "beforeSubmitNs": сериализовать(замер.доОтправкиНс),
                    "beforeDrawNs": сериализовать(замер.доОтрисовкиНс),
                    "prepareSubmitNs": сериализовать(замер.подготовкаОтправкиНс),
                    "afterSubmitNs": сериализовать(замер.послеОтправкиНс),
                    "receiptNs": сериализовать(замер.доКвитанцииНс)])
            } catch { return отказИнструмента(id, "Замер ввода: \(error)") }
        case "editor_replay_layout":
            do {
                guard Set(аргументы.keys) == ["session", "record"] else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросЭпизода.self, from: данные)
                guard let повтор = try сеанс.повторитьРазбиение(сеанс: запрос.session, запись: запрос.record)
                else { return отказИнструмента(id, "У кадра нет подтверждённого разбиения строк") }
                return try результатИнструмента(id, "Повтор разбиения строк", ["frame": повтор.кадр,
                    "rows": повтор.строк, "programSha256": повтор.отпечатокПрограммы,
                    "rangesSha256": повтор.отпечатокДиапазонов, "version": сериализовать(повтор.версия)])
            } catch { return отказИнструмента(id, "Повтор разбиения: \(error)") }
        case "editor_replay_scroll":
            do {
                guard Set(аргументы.keys) == ["session", "record"] else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросЭпизода.self, from: данные)
                guard let повтор = try сеанс.повторитьПрокрутку(сеанс: запрос.session, запись: запрос.record)
                else { return отказИнструмента(id, "У кадра нет сохранённой программы и запроса прокрутки") }
                return try результатИнструмента(id, "Повтор расчёта прокрутки", ["frame": повтор.кадр,
                    "visibleRows": [повтор.строки.lowerBound, повтор.строки.upperBound],
                    "programSha256": повтор.отпечатокПрограммы,
                    "version": сериализовать(повтор.версия)])
            } catch { return отказИнструмента(id, "Повтор прокрутки: \(error)") }
        case "editor_read_frame_episode":
            do {
                guard Set(аргументы.keys) == ["session", "record"] else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросЭпизода.self, from: данные)
                let строки = try сеанс.эпизодПоказа(сеанс: запрос.session, доЗаписи: запрос.record)
                return try результатИнструмента(id, "Эпизод кадра", ["rows": сериализовать(строки)])
            } catch { return отказИнструмента(id, "Эпизод кадра: \(error)") }
        case "editor_read_frame_feed":
            do {
                guard Set(аргументы.keys) == ["session", "start", "limit"] else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросЛенты.self, from: данные)
                guard (1...Self.пределСтраницыЛенты).contains(запрос.limit) else { throw ОтказИстории.неверныйВход }
                let страница = try сеанс.лентаПоказа(сеанс: запрос.session, сЗаписи: запрос.start, предел: запрос.limit)
                return try результатИнструмента(id, "Страница ленты предъявлений", ["page": сериализовать(страница)])
            } catch { return отказИнструмента(id, "Лента предъявлений: \(error)") }
        case "editor_read_size_feed":
            do {
                guard Set(аргументы.keys) == ["session", "start", "limit"] else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросЛенты.self, from: данные)
                guard запрос.start >= 1, (1...Self.пределСтраницыЛенты).contains(запрос.limit)
                else { throw ОтказИстории.неверныйВход }
                let страница = try сеанс.лентаРазмеров(сеанс: запрос.session, сПоколения: запрос.start, предел: запрос.limit)
                return try результатИнструмента(id, "Страница размеров поверхности", ["page": сериализовать(страница)])
            } catch { return отказИнструмента(id, "Лента размеров: \(error)") }
        case "editor_read_board":
            guard аргументы.isEmpty else { return отказИнструмента(id, "Снимок доски не принимает аргументов") }
            do {
                try сеанс.проверитьЧтениеДоски()
                return try результатИнструмента(id, "Снимок доски", [
                    "text": сеанс.текстДляДоступности, "revision": сериализовать(сеанс.ревизияРедактора),
                    "version": сериализовать(сеанс.ссылкаНаВерсию)])
            } catch { return отказИнструмента(id, "Снимок доски: \(error)") }
        case "editor_read_board_feed":
            do {
                struct Запрос: Decodable { let after: РевизияРедактораFUMA? }
                guard Set(аргументы.keys).isSubset(of: ["after"]) else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let после = try JSONDecoder().decode(Запрос.self, from: данные).after
                try сеанс.проверитьЧтениеДоски()
                try лентаДоски.начать(сеанс)
                let текущая = сеанс.ревизияРедактора
                let новые = лентаДоски.записи.filter {
                    guard let после, после.сеанс == текущая.сеанс else { return false }
                    return $0.ревизия.сеанс == после.сеанс && $0.ревизия.номер > после.номер
                }
                if после == текущая || (!новые.isEmpty && после?.номер == новые[0].ревизия.номер - 1) {
                    return try результатИнструмента(id, "Лента доски", ["events": сериализовать(новые)])
                }
                return try результатИнструмента(id, "Начальный снимок доски", ["events": [],
                    "snapshot": ["text": сеанс.текстДляДоступности, "revision": сериализовать(текущая),
                                 "version": сериализовать(сеанс.ссылкаНаВерсию)]])
            } catch { return отказИнструмента(id, "Лента доски: \(error)") }
        case "editor_read_version_feed":
            do {
                guard Set(аргументы.keys) == ["start", "limit"] else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросЛентыПереходов.self, from: данные)
                guard (1...Self.пределСтраницыЛенты).contains(запрос.limit) else { throw ОтказИстории.неверныйВход }
                let страница = try сеанс.лентаПереходов(сЗаписи: запрос.start, предел: запрос.limit)
                return try результатИнструмента(id, "Страница ленты переходов", ["page": сериализовать(страница)])
            } catch { return отказИнструмента(id, "Лента переходов: \(error)") }
        case "editor_replay_input_record":
            do {
                struct ЗапросПовтораЗаписи: Decodable { let record: Int }
                guard Set(аргументы.keys) == ["record"] else { throw ОтказИстории.неверныйВход }
                let запрос = try JSONDecoder().decode(ЗапросПовтораЗаписи.self,
                    from: JSONSerialization.data(withJSONObject: аргументы))
                guard запрос.record >= 1 else { throw ОтказИстории.неверныйВход }
                return try результатИнструмента(id, "Повтор записи ввода", [
                    "state": сериализовать(сеанс.повторитьВвод(сЗаписи: запрос.record)),
                ])
            } catch { return отказИнструмента(id, "Повтор записи ввода: \(error)") }
        case "editor_replay_input":
            do {
                guard Set(аргументы.keys) == ["version"], let адрес = аргументы["version"] as? Объект,
                      Set(адрес.keys) == ["номер", "хэшЗаписи"] else { throw ОтказИстории.неверныйВход }
                let версия = try JSONDecoder().decode(СсылкаНаВерсиюFUMA.self,
                    from: JSONSerialization.data(withJSONObject: адрес))
                return try результатИнструмента(id, "Повтор ввода", [
                    "snapshot": сериализовать(сеанс.повторитьВвод(версии: версия)),
                ])
            } catch { return отказИнструмента(id, "Повтор ввода: \(error)") }
        case "editor_read_history_slice":
            do {
                let ключи = Set(аргументы.keys)
                let обязательные: Set<String> = ["session", "frames", "versions"]
                guard обязательные.isSubset(of: ключи), ключи.isSubset(of: обязательные.union(["sizes", "attention", "timeline"])),
                      !(аргументы["timeline"] is NSNull),
                      ключи.subtracting(["session", "timeline"]).allSatisfy({ поле in
                          (аргументы[поле] as? Объект).map { Set($0.keys) == ["start", "limit"] } == true
                      })
                else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросСрезаЖурналов.self, from: данные)
                let пределы = 1...Self.пределСтраницыЛенты
                guard пределы.contains(запрос.frames.limit), пределы.contains(запрос.versions.limit),
                      запрос.sizes.map({ $0.start >= 1 && пределы.contains($0.limit) }) ?? true,
                      запрос.attention.map({ $0.start >= 0 && пределы.contains($0.limit) }) ?? true
                else { throw ОтказИстории.неверныйВход }
                let срез = try сеанс.срезЖурналов(сеансПоказа: запрос.session,
                    предъявления: (запрос.frames.start, запрос.frames.limit), версии: (запрос.versions.start, запрос.versions.limit),
                    размеры: запрос.sizes.map { ($0.start, $0.limit) },
                    внимание: запрос.attention.map { ($0.start, $0.limit) })
                var ответ: Объект = try [
                    "session": срез.сеансПоказа.uuidString, "frames": сериализовать(срез.предъявления),
                    "versions": сериализовать(срез.версии), "links": сериализовать(срез.связи),
                ]
                if let размеры = срез.размеры { ответ["sizes"] = try сериализовать(размеры) }
                if let внимание = срез.внимание { ответ["attention"] = try сериализовать(внимание) }
                if запрос.timeline == true { ответ["timeline"] = try сериализовать(срез.лента) }
                return результатИнструмента(id, "Срез журналов редактора", ответ)
            } catch { return отказИнструмента(id, "Срез журналов: \(error)") }
        case "editor_test_restore_pointer", "editor_test_arm_physical_pointer":
            guard сеанс.изолированнаяПроверкаMCP else { return ошибка(id, -32602, "Неизвестный отладочный инструмент") }
            do { return try выполнитьВыборку(id, имя: имя, аргументы: аргументы) }
            catch { return отказИнструмента(id, "Проверка указания: \(error)") }
        case "editor_test_physical_pointer" where сеанс.изолированнаяПроверкаMCP:
            guard аргументы.count == 1, let действие = аргументы["action"] as? String,
                  ["read", "cancel"].contains(действие)
            else { return отказИнструмента(id, "Нужно read или cancel") }
            if действие == "cancel" { сеанс.отменитьПроверкуФизическогоУказателя() }
            do {
                var результат: Объект = ["holding": сеанс.удерживаетПроверочныйПоказ]
                if let указание = try сеанс.прочитатьФизическоеУказание() {
                    try добавитьУказание(указание, в: &результат)
                }
                return результатИнструмента(id, "Состояние проверки указателя", результат)
            } catch { return отказИнструмента(id, "Проверка указания: \(error)") }
        case "editor_test_attention" where сеанс.изолированнаяПроверкаMCP:
            guard аргументы.count == 1, let действие = аргументы["action"] as? String,
                  ["read", "view"].contains(действие) else { return отказИнструмента(id, "Нужно read или view") }
            do {
                let строка = try сеанс.проверитьОбращение(добавить: действие == "view")
                return результатИнструмента(id, строка, ["status": строка])
            } catch { return отказИнструмента(id, "Ошибка проверки обращения") }
        case "editor_test_attention_context" where сеанс.изолированнаяПроверкаMCP:
            do {
                guard Set(аргументы.keys) == ["revision"], let значение = аргументы["revision"] as? Объект,
                      Set(значение.keys) == ["сеанс", "номер"] else { throw ОтказИстории.неверныйВход }
                let ревизия = try JSONDecoder().decode(РевизияРедактораFUMA.self,
                    from: JSONSerialization.data(withJSONObject: значение))
                let пакет = try сеанс.проверитьКонтекстВнимания(по: ревизия)
                let sha256 = SHA256.hash(data: пакет).map { String(format: "%02x", $0) }.joined()
                return результатИнструмента(id, "Метаданные контекста",
                    ["context": пакет.base64EncodedString(), "sha256": sha256])
            } catch {
                return отказИнструмента(id, "Контекст по указанной ревизии недоступен")
            }
        case "editor_test_delayed_pointer" where сеанс.изолированнаяПроверкаMCP:
            do {
                guard Set(аргументы.keys) == ["session", "record", "frame", "x", "y"] else {
                    throw ОтказИстории.неверныйВход
                }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросЗадержанногоУказания.self, from: данные)
                let ответ = try сеанс.проверитьЗадержанноеУказание(сеанс: запрос.session, запись: запрос.record,
                    кадр: запрос.frame, x: запрос.x, y: запрос.y)
                guard let результат = try JSONSerialization.jsonObject(with: ответ) as? Объект else {
                    throw ОтказИстории.неверныйПлан
                }
                return результатИнструмента(id, "Указание на архивный кадр", результат)
            } catch {
                return отказИнструмента(id, "Ошибка архивного указания")
            }
        case "editor_test_scene_accessibility" where сеанс.изолированнаяПроверкаMCP:
            do {
                guard аргументы.isEmpty else { throw ОтказИстории.неверныйВход }
                let подпись = try сеанс.проверитьКнопкуДоступностиСцены()
                return результатИнструмента(id, "Действие доступности доставлено",
                    ["label": подпись, "revision": сеанс.редакцияСцены, "frame": сеанс.номерКадра])
            } catch { return отказИнструмента(id, "Действие доступности отклонено") }
        case "editor_test_scene_click" where сеанс.изолированнаяПроверкаMCP:
            do {
                guard Set(аргументы.keys) == ["x", "y"], let x = аргументы["x"] as? Int,
                      let y = аргументы["y"] as? Int else { throw ОтказИстории.неверныйВход }
                try сеанс.проверитьЩелчокСцены(x: x, y: y)
                return результатИнструмента(id, "Событие AppKit доставлено",
                    ["revision": сеанс.редакцияСцены, "frame": сеанс.номерКадра])
            } catch { return отказИнструмента(id, "Неверная точка сцены") }
        case "editor_scene_state" where сеанс.изолированнаяПроверкаMCP:
            guard аргументы.isEmpty, let кнопка = сеанс.кнопкаСцены
            else { return отказИнструмента(id, "У сцены нет доступной кнопки") }
            return результатИнструмента(id, "Кнопка сцены", ["revision": сеанс.редакцияСцены,
                "button": ["address": кнопка.адрес, "label": кнопка.подпись]])
        case "editor_scene_press" where сеанс.изолированнаяПроверкаMCP:
            do {
                guard Set(аргументы.keys) == ["address", "revision"],
                      let адрес = аргументы["address"] as? String,
                      let редакция = аргументы["revision"] as? Int,
                      try сеанс.нажатьКнопкуСцены(адрес: адрес, редакция: редакция,
                          поверхностьДоступна: сеанс.проверочнаяПоверхностьПодключена)
                else { return отказИнструмента(id, "Нажатие кнопки отклонено") }
                return результатИнструмента(id, "Кнопка нажата",
                    ["revision": сеанс.редакцияСцены, "frame": сеанс.номерКадра])
            } catch { return отказИнструмента(id, "Нажатие кнопки: \(error)") }
        case "editor_test_current_pointer" where сеанс.изолированнаяПроверкаMCP:
            do {
                guard Set(аргументы.keys) == ["step"], let шаг = аргументы["step"] as? String,
                      ["off", "on", "full"].contains(шаг) else { throw ОтказИстории.неверныйВход }
                let серии = шаг == "off" ? try сеанс.измеритьПереключениеУказателя() : []
                let квитанция = try сеанс.проверитьТекущееУказание(записывать: шаг != "off", повтор: шаг == "full")
                var ответ: Объект = ["frame": сеанс.номерКадра, "switchNS": серии]
                ответ["pointerAddress"] = квитанция?.адрес
                ответ["pointerReceipt"] = квитанция?.ответ
                return результатИнструмента(id, "Текущий кадр", ответ)
            } catch { return отказИнструмента(id, "Выбор на текущем кадре: \(error)") }
        case "editor_test_pixels" where сеанс.изолированнаяПроверкаMCP:
            do {
                guard аргументы.isEmpty else { throw ОтказИстории.неверныйВход }
                return try результатИнструмента(id, "Снимок текстуры", сеанс.проверитьПиксели())
            } catch { return отказИнструмента(id, "Снимок текстуры: \(error)") }
        case "editor_test_surface" where сеанс.изолированнаяПроверкаMCP:
            do {
                guard Set(аргументы.keys).isSubset(of: ["width", "height"]) else { throw ОтказИстории.неверныйВход }
                let данные = try JSONSerialization.data(withJSONObject: аргументы)
                let запрос = try JSONDecoder().decode(ЗапросПроверочногоРазмера.self, from: данные)
                if запрос.width != nil || запрос.height != nil {
                    try сеанс.установитьПроверочныйРазмер(ширина: запрос.width, высота: запрос.height)
                }
                return try результатИнструмента(id, "Размер тестовой поверхности",
                    ["size": сериализовать(сеанс.подтверждённыйРазмер),
                     "surfaceAttached": сеанс.проверочнаяПоверхностьПодключена])
            } catch { return отказИнструмента(id, "Размер тестовой поверхности: \(error)") }
        default:
            return ошибка(id, -32602, "Неизвестный отладочный инструмент")
        }
    }

    private func выполнитьВыборку(_ id: Any, имя: String, аргументы: Объект) throws -> Объект {
        let данные = try JSONSerialization.data(withJSONObject: аргументы)
        if имя == "editor_selection" {
            guard Set(аргументы.keys).isSubset(of: ["start", "end", "version"]) else { throw ОтказИстории.неверныйВход }
            let запрос = try JSONDecoder().decode(ЗапросВыборки.self, from: данные)
            let адрес = try сеанс.адресВыборки(Self.диапазон(запрос.start, запрос.end), версия: запрос.version)
            var результат: Объект = try [
                "selection": сериализовать(АдресВыборки(адрес)), "revision": сериализовать(сеанс.ревизияРедактора),
                "frame": сеанс.номерКадра, "presentedFrame": сериализовать(сеанс.номерПредъявленногоКадра),
            ]
            результат["layoutWidth"] = сеанс.размерРаскладки.ширина
            результат["layoutHeight"] = сеанс.размерРаскладки.высота
            результат["historyWriteFailure"] = сеанс.отказЗаписиИстории
            return результатИнструмента(id, "Выборка редактора", результат)
        }
        guard Set(аргументы.keys) == ["target", "source", "revision"] else { throw ОтказИстории.неверныйВход }
        let запрос = try JSONDecoder().decode(ЗапросВосстановления.self, from: данные)
        let цель = try запрос.target.адрес()
        if имя == "editor_test_arm_physical_pointer" {
            let точка = try сеанс.начатьПроверкуФизическогоУказателя(цель,
                источник: запрос.source.адрес(), ревизия: запрос.revision)
            return try результатИнструмента(id, "Предыдущий кадр удержан", [
                "outcome": "сохранено", "target": точка, "frame": сеанс.номерКадра,
                "version": сериализовать(сеанс.ссылкаНаВерсию), "revision": сериализовать(сеанс.ревизияРедактора),
            ])
        }
        let итог = try сеанс.восстановитьВыборку(цель, из: запрос.source.адрес(), по: запрос.revision)
        var указание: Объект = [:]
        if имя == "editor_test_restore_pointer" {
            let ответ = try сеанс.проверитьУказаниеПослеПравки(цель.диапазон)
            if сеанс.безАктивации { указание["pointerRecordingResumed"] = true }
            try добавитьУказание(ответ, в: &указание)
        }
        return try результатИнструмента(id, итог.rawValue, [
            "outcome": итог.rawValue, "version": сериализовать(сеанс.ссылкаНаВерсию),
            "revision": сериализовать(сеанс.ревизияРедактора), "frame": сеанс.номерКадра,
        ].merging(указание) { исходное, _ in исходное })
    }

    private func добавитьУказание(_ ответ: (выборка: Data, снимок: Data, причины: Data),
                                  в указание: inout Объект) throws {
        for (ключ, данные) in [("pointerSelection", ответ.выборка), ("pointerSnapshot", ответ.снимок),
                               ("pointerCauses", ответ.причины)] {
            guard let результат = try JSONSerialization.jsonObject(with: данные) as? Объект,
                  let значение = результат["значение"] else { throw ОтказИстории.неверныйПлан }
            указание[ключ] = значение
        }
    }

    nonisolated private static func диапазон(_ начало: Int, _ конец: Int) throws -> Range<Int> {
        guard начало >= 0, конец >= начало else { throw ОтказИстории.неверныйВход }
        return начало..<конец
    }

    private func сериализовать(_ значение: some Encodable) throws -> Any {
        try JSONSerialization.jsonObject(with: JSONEncoder().encode(значение), options: .fragmentsAllowed)
    }

    private func результатИнструмента(_ id: Any, _ строка: String, _ состояние: Объект) -> Объект {
        ответ(id, ["content": [["type": "text", "text": строка]], "structuredContent": состояние, "isError": false])
    }

    private func ответ(_ id: Any, _ результат: Объект) -> Объект {
        ["jsonrpc": "2.0", "id": id, "result": результат]
    }

    private func ошибка(_ id: Any?, _ код: Int, _ сообщение: String) -> Объект {
        ["jsonrpc": "2.0", "id": id ?? NSNull(), "error": ["code": код, "message": сообщение]]
    }

    private func отказИнструмента(_ id: Any, _ сообщение: String, данные: Объект? = nil) -> Объект {
        var результат: Объект = ["content": [["type": "text", "text": сообщение]], "isError": true]
        результат["structuredContent"] = данные
        return ответ(id, результат)
    }
}
