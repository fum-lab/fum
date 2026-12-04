import AppKit
import Foundation
import FUMStructuringOperatorMemory
import SwiftUI
import ИсторияВерсий

private enum РежимОкна: String {
    case обычный
    case показ = "--проверка-предъявления"
    case клавиша = "--проверка-физической-клавиши"
    case правило = "--проверка-правила-ввода"
    case отладочныйMCP = "--отладочный-mcp"

    init(_ аргументы: [String]) {
        self = аргументы.dropFirst().first.flatMap(Self.init(rawValue:)) ?? .обычный
    }

    var синтетическийВвод: Bool { self == .клавиша || self == .правило }
    var проверяетПоказ: Bool { self == .показ || синтетическийВвод }
}

struct ОкноТекстаFUMA: App {
    private let запуск = Result { try СеансОкнаТекста(аргументы: CommandLine.arguments) }

    var body: some Scene {
        Window("FUMA", id: "fuma-text-editor") {
            switch запуск {
            case .success(let сеанс):
                ПоверхностьТекста(сеанс: сеанс)
                    .onAppear {
                        NSApplication.shared.setActivationPolicy(.regular)
                        NSApplication.shared.activate()
                    }
                    .task {
                        await сеанс.служебныйРежим()
                    }
            case .failure(let ошибка):
                Text("FUMA: \(String(describing: ошибка))")
                    .padding(24)
                    .onAppear {
                        if РежимОкна(CommandLine.arguments) != .обычный {
                            let строка = "Ошибка запуска редактора FUMA: \(ошибка)\n"
                            try? FileHandle.standardError.write(contentsOf: Data(строка.utf8))
                            exit(2)
                        }
                    }
            }
        }
        .windowResizability(.contentSize)
    }
}

@MainActor
final class СеансОкнаТекста: ObservableObject {
    enum Раскладка: String, CaseIterable {
        case дворак = "dvorak"
        case латиница = "qwerty"
        case кириллица = "cyrillic"

        var файл: String {
            switch self {
            case .дворак: "дворак"
            case .латиница: "латиница"
            case .кириллица: "кириллица"
            }
        }
    }

    private enum Отказ: Error {
        case нуженПутьКРепозиторию
        case нуженАбсолютныйКаталогИсторииВнеРепозитория
        case проверкаВводаТребуетПустогоСеанса
    }

    @Published private(set) var кадр: РастрMetal.Кадр
    @Published private(set) var состояние = "Первый кадр"
    @Published private(set) var состояниеПоказа = ""
    @Published var раскладка = Раскладка.дворак

    var поиск: ПоискLEAPFUMA? { память.поиск }
    var номерВерсии: Int { редактор.номерВерсии }
    var можноОтменить: Bool { редактор.можноОтменить }
    var можноПовторить: Bool { редактор.можноПовторить }
    var продолжения: [ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>.Версия] { редактор.продолжения }

    private static let ширина = 640
    private static let высота = 110
    private let растр: РендерСтрокиMetal
    let показ: ПредъявлениеМаскиMetal
    private let таблицы: [Раскладка: ТаблицаКлавишFUMA]
    private let редактор: РедакторСИсториейFUMA
    private var память: ПамятьРедактораFUMA { редактор.память }
    private var подтверждённыйКадр: РастрMetal.Кадр
    private var номерСобытия = 0
    private(set) var номерКадра = 1
    private let режим: РежимОкна
    private var проверкаКлавиши = ПроверкаФизическойКлавиши()
    private var обслуживаетMCP = false
    private var проверкаПравила: ПроверкаПравилаВвода?
    var синтетическийВвод: Bool { режим.синтетическийВвод }

    init(аргументы: [String]) throws {
        режим = РежимОкна(аргументы)
        let аргументы = режим != .обычный
            ? [аргументы[0]] + аргументы.dropFirst(2) : аргументы
        let (корень, каталог) = try Self.вход(аргументы, режим: режим)

        func данные(_ путь: String) throws -> Data {
            try Data(contentsOf: корень.appending(path: путь))
        }

        func программа(_ путь: String) throws -> ОпределениеОператора {
            try ОпределениеОператора.разобрать(данные("fuma/packages/" + путь))
        }

        таблицы = try Dictionary(uniqueKeysWithValues: Раскладка.allCases.map { раскладка in
            let таблица = try ТаблицаКлавишFUMA(данные("fuma/packages/раскладка-клавиатуры/\(раскладка.файл).json"))
            return (раскладка, таблица)
        })
        let ввод = try ВводРедактораFUMA(
            ввод: ВводТекстаFUMA(назначение: программа("раскладка-клавиатуры/определение.json"),
                переход: программа("текстовый-буфер/переход.json")),
            маршрут: программа("текстовый-буфер/маршрут-клавиши.json"),
            поиск: программа("текстовый-буфер/поиск-leap.json"),
            команды: ТаблицаКлавишFUMA(данные("fuma/packages/раскладка-клавиатуры/команды-leap.json")))
        растр = try РендерСтрокиMetal(
            шрифт: данные("Приложения/FUMA/Операторы/Шрифт/Ресурсы/Synthax-Regular.ttf"),
            метрики: программа("метрики-ttf/определение.json"),
            контур: программа("контур-ttf/определение.json"),
            размещение: программа("текстовый-буфер/кадр-строки.json"),
            шейдер: программа("растр-metal/определение.json"))
        let начало = ПамятьРедактораFUMA(текст: .init(номер: 0, текст: "", начало: 0, конец: 0))
        let история = try ХранилищеВерсийFUMA(программа: программа("история-версий/переход.json"),
            основание: СнимокТекстовогоРедактораFUMA(начало), профиль: "текстовый-буфер.1", каталог: каталог)
        let ревизия = Bundle.main.url(forResource: "Ревизия-Git", withExtension: "txt")
            .flatMap { try? String(contentsOf: $0, encoding: .utf8) }
            .map { $0.trimmingCharacters(in: .newlines) }
        let редактор = РедакторСИсториейFUMA(ввод: ввод, история: история, сборка: ревизия)
        self.редактор = редактор
        let первый = try Self.кадр(редактор.память.текст, растр: растр)
        кадр = первый
        подтверждённыйКадр = первый
        показ = try ПредъявлениеМаскиMetal(программа: программа("предъявление-маски-metal/определение.json"),
            устройство: первый.устройство)
        if режим == .правило {
            раскладка = .латиница
            проверкаПравила = try ПроверкаПравилаВвода(
                начальное: ПравилоВводаFUMA(определение: программа("текстовый-буфер/начальное-правило-ввода.json")),
                изменение: программа("текстовый-буфер/изменить-правило-ввода.json"))
        }
        if редактор.неполныйХвост {
            состояние = "Восстановлена версия \(номерВерсии) · неполный хвост истории"
        } else if номерВерсии != 0 {
            состояние = "Восстановлена версия \(номерВерсии) · выделение \(память.текст.начало)…\(память.текст.конец)"
        }
    }

    private static func вход(_ аргументы: [String], режим: РежимОкна) throws -> (URL, URL?) {
        let файлы = FileManager.default
        if аргументы.count == 1, Bundle.main.bundleIdentifier == "fum.app.text-editor",
           let ресурсы = Bundle.main.resourceURL {
            guard режим == .обычный else { return (ресурсы, nil) }
            let поддержка = try файлы.url(for: .applicationSupportDirectory, in: .userDomainMask,
                appropriateFor: nil, create: true)
            let каталог = поддержка.appending(path: "fum.app.text-editor/История", directoryHint: .isDirectory)
            try файлы.createDirectory(at: каталог, withIntermediateDirectories: true,
                attributes: [.posixPermissions: 0o700])
            return (ресурсы, каталог)
        }

        guard [2, 4].contains(аргументы.count), аргументы[1].hasPrefix("/") else { throw Отказ.нуженПутьКРепозиторию }
        guard !режим.синтетическийВвод || аргументы.count == 2 else {
            throw Отказ.проверкаВводаТребуетПустогоСеанса
        }
        let корень = URL(filePath: аргументы[1], directoryHint: .isDirectory)
        guard аргументы.count == 4 else { return (корень, nil) }
        guard аргументы[2] == "--история", аргументы[3].hasPrefix("/") else {
            throw Отказ.нуженАбсолютныйКаталогИсторииВнеРепозитория
        }
        let адрес = URL(filePath: аргументы[3], directoryHint: .isDirectory)
        var отношение: FileManager.URLRelationship = .other
        try файлы.getRelationship(&отношение, ofDirectoryAt: корень, toItemAt: адрес)
        guard отношение == .other else { throw Отказ.нуженАбсолютныйКаталогИсторииВнеРепозитория }
        return (корень, адрес)
    }

    func потерянФокус() {
        guard память.поиск != nil else { return }
        _ = принять(клавиша: 0, фаза: .потеряФокуса, модификаторы: 0)
    }

    func принять(клавиша: Int, фаза: СобытиеКлавишиFUMA.Фаза, модификаторы: Int) -> Bool {
        номерСобытия += 1
        guard let таблица = таблицы[раскладка] else { return false }
        let событие = СобытиеКлавишиFUMA(номер: номерСобытия, клавиша: клавиша,
            фаза: фаза, модификаторы: модификаторы)
        let былПоиск = поиск != nil
        do {
            var новыйКадр: РастрMetal.Кадр?
            let переход = try редактор.принять(событие, раскладка: таблица, меткаРаскладки: раскладка.rawValue) { текст in
                новыйКадр = try Self.кадр(текст, растр: растр)
            }
            if переход.завершённыйШаг {
                подтверждённыйКадр = новыйКадр ?? кадр
            }
            if let новыйКадр {
                кадр = новыйКадр
                номерКадра += 1
            }
            if событие.фаза == .вниз && переход.изменилось {
                проверкаПравила?.записать(событие, после: переход.память.текст)
            }
            let ввод = "Событие \(номерСобытия) · клавиша \(клавиша) · \(фаза.rawValue)"
            let кадр = "состояние \(память.текст.номер) · кадр \(номерКадра)"
            let курсор = "выделение \(память.текст.начало)…\(память.текст.конец)"
            состояние = "\(ввод) · \(кадр) · \(курсор) · \(переход.исход)"
            return переход.перехвачено
        } catch {
            if былПоиск {
                редактор.вернутьПодтверждённое()
                кадр = подтверждённыйКадр
                номерКадра += 1
            }
            let причина = (error as? ОшибкаИсполнения)?.код ?? String(describing: type(of: error))
            состояние = "Событие \(номерСобытия) · отказ \(причина) · состояние \(память.текст.номер) · кадр \(номерКадра)"
            return былПоиск
        }
    }

    func перейти(_ команда: КомандаИсторииFUMA, ветвь: Int? = nil) {
        guard поиск == nil else { return }
        do {
            var новыйКадр: РастрMetal.Кадр?
            let итог = try редактор.перейти(команда, ветвь: ветвь) { текст in
                новыйКадр = try Self.кадр(текст, растр: растр)
            }
            if let новыйКадр {
                кадр = новыйКадр
                подтверждённыйКадр = новыйКадр
                номерКадра += 1
            }
            состояние = "\(итог.rawValue) · версия \(номерВерсии) · кадр \(номерКадра) · выделение \(память.текст.начало)…\(память.текст.конец)"
        } catch {
            состояние = "История · отказ \(String(describing: error)) · версия \(номерВерсии)"
        }
    }

    func предъявлено(_ квитанция: КвитанцияПоказаMetal) {
        guard квитанция.номерКадра == номерКадра else { return }
        состояниеПоказа = "Metal · \(квитанция.ширина) × \(квитанция.высота) пикселей · показан кадр \(номерКадра)"
        guard режим.проверяетПоказ else { return }
        do {
            if режим == .клавиша {
                switch try проверкаКлавиши.принять(квитанция, события: номерСобытия, текст: память.текст.текст) {
                case .нажать(let текстСистемы):
                    try ПроверкаФизическойКлавиши.отправить(текстСистемы, принять: принять)
                case .завершить(let наблюдения):
                    try завершитьПроверку(наблюдения)
                }
            } else if let шаг = try проверкаПравила?.принять(квитанция, память: память, события: номерСобытия) {
                try выполнитьПроверкуПравила(шаг)
            } else {
                try завершитьПроверку(квитанция)
            }
        } catch {
            отказПоказа(String(describing: error))
        }
    }

    private func выполнитьПроверкуПравила(_ шаг: ПроверкаПравилаВвода.Шаг) throws {
        switch шаг {
        case .нажать(let клавиша, let текст, let правило):
            if let правило { try редактор.принятьПравило(правило, по: редактор.ревизия) }
            try ПроверкаФизическойКлавиши.отправить(текст, клавиша: клавиша, принять: принять)
        case .отменить:
            перейти(.отменить)
        case .завершить(let наблюдения):
            try завершитьПроверку(наблюдения)
        }
    }

    private func завершитьПроверку(_ свидетельство: some Encodable) throws {
        let данные = try каноническиеДанные(свидетельство)
        try FileHandle.standardOutput.write(contentsOf: данные + Data([10]))
        NSApplication.shared.terminate(nil)
    }

    func отказПоказа(_ причина: String) {
        состояниеПоказа = "Metal · отказ предъявления · \(причина)"
        if режим.проверяетПоказ {
            try? FileHandle.standardError.write(contentsOf: Data((состояниеПоказа + "\n").utf8))
            exit(2)
        }
    }

    var наблюдениеПоказа: ((String) -> Void)? {
        guard режим.проверяетПоказ else { return nil }
        return { сообщение in
            try? FileHandle.standardError.write(contentsOf: Data(("Metal · " + сообщение + "\n").utf8))
        }
    }

    func служебныйРежим() async {
        if режим == .отладочныйMCP, !обслуживаетMCP {
            обслуживаетMCP = true
            var сервер = ОтладочныйMCPРедактора(сеанс: self)
            do {
                try await сервер.обслужить()
                NSApplication.shared.terminate(nil)
            } catch {
                let сообщение = "Отладочный MCP редактора: \(error)\n"
                try? FileHandle.standardError.write(contentsOf: Data(сообщение.utf8))
                exit(2)
            }
        }
        guard режим.проверяетПоказ else { return }
        do {
            try await Task.sleep(for: .seconds(5))
            отказПоказа("За 5 секунд не получена квитанция предъявления")
        } catch {
            return
        }
    }

    private static func кадр(_ память: ПамятьТекстаFUMA, растр: РендерСтрокиMetal) throws -> РастрMetal.Кадр {
        try растр.кадр(память.текст, выделение: память.начало..<память.конец,
            ширина: ширина, высота: высота, размер: 36, х: 16, база: 33)
    }
}
