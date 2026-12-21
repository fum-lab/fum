import Dispatch
import Darwin
import КонтейнерНаблюдений
import Foundation
import FUMStructuringOperatorMemory
import ИсторияВерсий

let аргументы = CommandLine.arguments
let переносПакета = аргументы.count == 3 && аргументы[2] == "--перенести-пакет"
let вызовы = аргументы.count == 3 && аргументы[2] == "--вызовы"
let наблюденияВызовов = аргументы.count == 3 && аргументы[2] == "--наблюдения-вызовов"
let сравнениеВызовов = аргументы.count == 3 && аргументы[2] == "--сравнить-вызовы"
let ветви = аргументы.count == 3 && аргументы[2] == "--ветви"
let снимкиВетвей = аргументы.count == 3 && аргументы[2] == "--снимки-ветвей"
let выборкиРедактора = (аргументы.count == 3 || аргументы.count == 5) && аргументы[2] == "--выборки-редактора"
let подборКэша = аргументы.count == 3 && аргументы[2] == "--подобрать-кэш"
let сверкаПодбораКэша = аргументы.count == 3 && аргументы[2] == "--сверить-подбор-кэша"
let повторЗамераПлотности = аргументы.count == 3 && аргументы[2] == "--повторить-замер-плотности"
let восстановлениеКопии = аргументы.count == 5 && аргументы[2] == "--восстановить-копию-плотности"
let сверкаКопии = аргументы.count == 5 && аргументы[2] == "--сверить-копию-плотности"
let сравнениеПлотностей = аргументы.count == 4 && аргументы[2] == "--сравнить-плотности-и-принять"
let квантСессии = аргументы.count == 3 && аргументы[2] == "--квант-сессии-и-ждать"
let продолжениеСессии = аргументы.count == 3 && аргументы[2] == "--продолжить-сессию"
let сравнениеБиблиотеки = аргументы.count == 3 && аргументы[2] == "--сравнить-библиотеку"
let прерватьЗаписьСтраниц = аргументы.count == 5 && аргументы[2] == "--прервать-запись-страниц"
let прерватьОтправку = аргументы.count == 4 && аргументы[2] == "--прервать-отправку-сессии"
let резервКанала = аргументы.count == 8 && аргументы[2] == "--резерв-канала" && ["обрыв-резерва", "до-резерва", "после-резерва", "другой-первым"].contains(аргументы[7])
let продолжитьКанал = (аргументы.count == 8 || (аргументы.count == 9 && ["до", "после", "нет-места"].contains(аргументы[8]))) && аргументы[2] == "--продолжить-канал"
guard резервКанала || продолжитьКанал || аргументы.count == 2 || переносПакета || вызовы || наблюденияВызовов || сравнениеВызовов ||
    ветви || снимкиВетвей || выборкиРедактора || подборКэша || сверкаПодбораКэша || повторЗамераПлотности || сравнениеПлотностей || восстановлениеКопии || сверкаКопии || квантСессии || продолжениеСессии || сравнениеБиблиотеки || прерватьЗаписьСтраниц || прерватьОтправку else { exit(64) }
let каталог = URL(filePath: CommandLine.arguments[1], directoryHint: .isDirectory)
if резервКанала || продолжитьКанал { try продолжениеКанала(каталог, аргументы); exit(0) }
if прерватьОтправку {
    let сессия = try ДолговременнаяСессияFUMA(открыть: каталог)
    let доставка = URL(filePath: аргументы[3])
    try сессия.произвестиЭффект { квант in
        try Data(квант.работа.идентификатор.utf8).write(to: доставка, options: .withoutOverwriting)
        Darwin.raise(SIGKILL)
        exit(70)
    }
    exit(70)
}
if прерватьЗаписьСтраниц {
    let точка = аргументы[4]
    guard точка == "до" || точка == "после" else { exit(64) }
    let программа = try ОпределениеОператора.разобрать(Data(contentsOf: URL(filePath: аргументы[3])))
    let отказ = ФайловыеОперации(запись: { fd, буфер in
        let байт = UnsafeRawBufferPointer(rebasing: буфер.prefix(1))
        guard буфер.count == 24, Darwin.write(fd, байт.baseAddress, 1) == 1
        else { throw ОшибкаКонтейнера.система(ENOSPC) }
        Darwin.raise(SIGKILL)
        exit(70)
    }, синхронизация: ФайловыеОперации.системные.синхронизация)
    let новое = СнимокТекстовогоРедактораFUMA(.init(текст: .init(номер: 0, текст: "правка", начало: 6, конец: 6)))
    let история = try ХранилищеВерсийFUMA(программа: программа, основание: новое,
        профиль: "текстовый-буфер.1", каталог: каталог, операции: точка == "до" ? отказ : .системные)
    try история.подключитьПодготовленныеСтраницыРедактора(в: каталог)
    try история.включитьЗаписьАдресовСтраницРедактора()
    guard try история.выполнить(.сохранить, снимок: новое) == .сохранено, точка == "после"
    else { exit(70) }
    Darwin.raise(SIGKILL)
    exit(70)
}
let предел = 262_144
var вход = Data()
while вход.count <= предел,
      let часть = try FileHandle.standardInput.read(upToCount: предел + 1 - вход.count), !часть.isEmpty {
    вход.append(часть)
}
guard вход.count <= предел else { exit(65) }
if сравнениеБиблиотеки {
    do {
        let запрос = try JSONDecoder().decode(ЗапросСравненияБиблиотеки.self, from: вход)
        try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(запрос.выполнить(в: каталог)))
        exit(0)
    } catch {
        try FileHandle.standardError.write(contentsOf: Data("Сравнение библиотеки отклонено: \(error)\n".utf8))
        exit(65)
    }
}
if квантСессии || продолжениеСессии {
    guard вход.isEmpty else { exit(65) }
    let сессия = try ДолговременнаяСессияFUMA(открыть: каталог)
    guard try сессия.квант() == .квант else { exit(66) }
    if квантСессии {
        try JSONEncoder().encode(сессия.состояние).write(
            to: каталог.appendingPathComponent("контрольная-точка.json"), options: .atomic)
        withExtendedLifetime(сессия) { DispatchSemaphore(value: 0).wait() }
    }
    guard try сессия.квант() == .бюджет else { exit(66) }
    exit(0)
}
if переносПакета {
    struct Запрос: Decodable {
        let план, пакет: Data
        let имя, проба, ожидание, новыйВход, путьИсточника: String
    }
    struct Ответ: Encodable {
        let байтовПакета: Int
        let импорт, проверкаИАктивация, первыйВызов, повтор: Double
        let первыйОтвет, повторённыйОтвет, новыйОтвет: String
        let деактивирован: Bool
    }
    func текст(_ наблюдение: НаблюдениеОператора) throws -> String {
        guard case .текст(let ответ) = наблюдение.результат else { throw ОтказИстории.неверныйВход }
        return ответ
    }
    do {
        let запрос = try JSONDecoder().decode(Запрос.self, from: вход)
        guard !FileManager.default.isReadableFile(atPath: запрос.путьИсточника)
        else { throw ОтказИстории.неверныйВход }
        let первый, активация: СсылкаНаВерсиюFUMA
        let импорт, проверкаИАктивация, первыйВызов: Double
        let первыйОтвет: String
        do {
            let узел = try ИсторияВызововОператоровFUMA(каталог: каталог, план: запрос.план)
            let началоИмпорта = ProcessInfo.processInfo.systemUptime
            let пакет = try узел.импортироватьПакет(запрос.пакет, пределБайт: предел)
            импорт = ProcessInfo.processInfo.systemUptime - началоИмпорта
            let началоПроверки = ProcessInfo.processInfo.systemUptime
            let проверка = try узел.проверитьПакет(пакет, разрешённоеИмя: запрос.имя,
                проба: запрос.проба, ожидание: запрос.ожидание)
            активация = try узел.активироватьПакет(проверка)
            let началоВызова = ProcessInfo.processInfo.systemUptime
            проверкаИАктивация = началоВызова - началоПроверки
            первый = try узел.вызвать(запрос.проба)
            первыйВызов = ProcessInfo.processInfo.systemUptime - началоВызова
            первыйОтвет = try текст(узел.повторить(первый))
        }
        let узел = try ИсторияВызововОператоровFUMA(открыть: каталог)
        let началоПовтора = ProcessInfo.processInfo.systemUptime
        let повторённыйОтвет = try текст(узел.повторить(первый))
        let повтор = ProcessInfo.processInfo.systemUptime - началоПовтора
        let новый = try узел.вызвать(запрос.новыйВход)
        let новыйОтвет = try текст(узел.повторить(новый))
        try узел.деактивироватьПакет(активация)
        do {
            _ = try узел.вызвать(запрос.новыйВход)
            throw ОтказИстории.неверныйПлан
        } catch ОтказИстории.неверныйВход {}
        guard try текст(узел.повторить(первый)) == повторённыйОтвет,
              try текст(узел.повторить(новый)) == новыйОтвет else { throw ОтказИстории.неверныйПлан }
        let ответ = Ответ(байтовПакета: запрос.пакет.count, импорт: импорт,
            проверкаИАктивация: проверкаИАктивация, первыйВызов: первыйВызов,
            повтор: повтор, первыйОтвет: первыйОтвет, повторённыйОтвет: повторённыйОтвет,
            новыйОтвет: новыйОтвет, деактивирован: true)
        try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(ответ))
        exit(0)
    } catch {
        try FileHandle.standardError.write(contentsOf: Data("Перенос пакета отклонён: \(error)\n".utf8))
        exit(65)
    }
}
if сравнениеПлотностей {
    struct ЗапросВыбора: Decodable {
        let сценарий: [ИсторияПарногоУзлаFUMA.ШагСравненияПлотности]
        let интервалы: [Int]
        let пределЗамеров: Int
        let пределРостаБайт: Int
        let бюджетПересчётаНс: UInt64
    }

    struct ОтветВыбора: Encodable {
        let снимок: ПамятьПарногоУзла.Снимок?
        let версияРешения: СсылкаНаВерсиюFUMA?
        let замеры: [ИсторияПарногоУзлаFUMA.ЗамерПлотности]
    }

    do {
        let запрос = try JSONDecoder().decode(ЗапросВыбора.self, from: вход)
        let копии = URL(filePath: аргументы[3], directoryHint: .isDirectory)
        let узел = try ИсторияПарногоУзлаFUMA(открыть: каталог)
        let выбор = try узел.сравнитьПлотностиИПринятьПервыйВход(запрос.сценарий,
            интервалы: запрос.интервалы, в: копии, пределЗамеров: запрос.пределЗамеров,
            пределРостаБайт: запрос.пределРостаБайт, бюджетПересчётаНс: запрос.бюджетПересчётаНс)
        let ответ = ОтветВыбора(снимок: выбор.ответ?.память,
            версияРешения: выбор.ответ == nil ? nil : узел.ссылкаНаВерсию, замеры: выбор.замеры)
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys]
        try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(ответ))
        exit(0)
    } catch {
        try FileHandle.standardError.write(contentsOf: Data("Выбор плотности отклонён: \(error)\n".utf8))
        exit(65)
    }
}
if восстановлениеКопии || сверкаКопии {
    guard let интервал = Int(аргументы[3]), аргументы[4].hasPrefix("/") else { exit(64) }
    do {
        let узел = try ИсторияПарногоУзлаFUMA(открыть: каталог, толькоЧтение: true)
        let путь = URL(filePath: аргументы[4], directoryHint: .isDirectory)
        let адрес = вход.isEmpty ? nil : try JSONDecoder().decode(СсылкаНаВерсиюFUMA.self, from: вход)
        if let адрес { _ = try узел.политикаСнимков(к: адрес) }
        let замер = try сверкаКопии
            ? узел.сверитьИзмереннуюКопию(интервал: интервал, к: адрес?.номер, в: путь)
            : узел.восстановитьИзмереннуюКопию(интервал: интервал, к: адрес?.номер, в: путь)
        try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(замер))
        exit(0)
    } catch {
        try FileHandle.standardError.write(contentsOf: Data("Проверка копии отклонена: \(error)\n".utf8))
        exit(65)
    }
}
if подборКэша || сверкаПодбораКэша {
    struct Запрос: Decodable {
        let версии: [СсылкаНаВерсиюFUMA]
        let ёмкости: [Int]
        let бюджетВычислений: Int
        let пределПути: Int
    }
    struct Ответ: Codable, Equatable {
        let версии: [СсылкаНаВерсиюFUMA]
        let ёмкости: [Int]
        let бюджетВычислений: Int
        let пределПути: Int
        let ёмкость: Int?
        let замеры: [ИсторияПарногоУзлаFUMA.ЗамерКэша]
        let снимки: [ПамятьПарногоУзла.Снимок]
    }

    enum ОтказСверки: Error {
        case расхождениеОтчёта
    }

    do {
        let декодировщик = JSONDecoder()
        let запрос = try декодировщик.decode(Запрос.self, from: вход)
        let ожидаемый = try сверкаПодбораКэша ? декодировщик.decode(Ответ.self, from: вход) : nil
        guard (1...4).contains(запрос.версии.count) else { exit(65) }
        let читатель = try ИсторияПарногоУзлаFUMA(открыть: каталог, толькоЧтение: true)
        for адрес in запрос.версии { _ = try читатель.политикаСнимков(к: адрес) }
        let номера = запрос.версии.map(\.номер)
        let выбор = try читатель.подобратьКэш(для: номера, ёмкости: запрос.ёмкости,
            бюджетВычислений: запрос.бюджетВычислений, пределПути: запрос.пределПути)
        let снимки = try номера.map { try читатель.восстановление(к: $0, предел: запрос.пределПути).снимок }
        let ответ = Ответ(версии: запрос.версии, ёмкости: запрос.ёмкости,
            бюджетВычислений: запрос.бюджетВычислений, пределПути: запрос.пределПути,
            ёмкость: выбор.ёмкость, замеры: выбор.замеры, снимки: снимки)
        if let ожидаемый, ожидаемый != ответ { throw ОтказСверки.расхождениеОтчёта }
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys]
        try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(ответ))
        exit(0)
    } catch {
        try FileHandle.standardError.write(contentsOf: Data("Подбор кэша отклонён: \(error)\n".utf8))
        exit(65)
    }
}
if повторЗамераПлотности {
    do {
        let замер = try JSONDecoder().decode(ИсторияПарногоУзлаFUMA.ЗамерПлотности.self, from: вход)
        let читатель = try ИсторияПарногоУзлаFUMA(открыть: каталог, толькоЧтение: true)
        let повтор = try читатель.повторитьЗамерПлотности(замер, пределЗамеров: 256)
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys]
        try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(повтор))
        exit(0)
    } catch {
        try FileHandle.standardError.write(contentsOf: Data("Повтор замера плотности отклонён: \(error)\n".utf8))
        exit(65)
    }
}
if сравнениеВызовов {
    let ссылки = try JSONDecoder().decode([СсылкаНаВерсиюFUMA].self, from: вход)
    guard ссылки.count == 2 else { exit(65) }
    let история = try ИсторияВызововОператоровFUMA(открыть: каталог, толькоЧтение: true)
    let сравнение = try история.сравнитьПовторы(ссылки[0], ссылки[1])
    let кодировщик = JSONEncoder()
    кодировщик.outputFormatting = [.sortedKeys]
    try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(сравнение))
    exit(0)
}
if вызовы || наблюденияВызовов {
    let ссылки = try JSONDecoder().decode([СсылкаНаВерсиюFUMA].self, from: вход)
    guard (1...4).contains(ссылки.count) else { exit(65) }
    let история = try ИсторияВызововОператоровFUMA(открыть: каталог, толькоЧтение: true)
    if наблюденияВызовов {
        let наблюдения = try ссылки.map { try история.повторить($0) }
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys]
        try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(наблюдения))
        exit(0)
    }
    let ответы = try ссылки.map { ссылка -> String in
        do {
            guard case .текст(let текст) = try история.повторить(ссылка).результат else {
                throw ОтказИстории.невернаяЗапись(ссылка.номер)
            }
            return текст
        } catch let отказ as ИсторияВызововОператоровFUMA.ОтказВызова {
            return отказ.код
        }
    }
    try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(ответы))
    exit(0)
}
if ветви {
    guard вход.isEmpty else { exit(65) }
    struct Продолжение: Encodable {
        let номер: Int
        let вход: Data
        let снимок: ПамятьПарногоУзла.Снимок
        let путь: [ПамятьПарногоУзла.Снимок]
    }
    let читатель = try ИсторияПарногоУзлаFUMA(открыть: каталог, толькоЧтение: true)
    let продолжения = try читатель.продолжения()
    guard (1...4).contains(продолжения.count) else { exit(66) }
    let пути = try продолжения.map { ветвь in
        let путь = try читатель.повторитьПуть(к: ветвь.номер)
        guard путь.last == ветвь.снимок else { throw ОтказИстории.невернаяЗапись(ветвь.номер) }
        return Продолжение(номер: ветвь.номер, вход: ветвь.вход, снимок: ветвь.снимок, путь: путь)
    }
    try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(пути))
    exit(0)
}

if снимкиВетвей {
    struct Замер: Encodable {
        let снимки: [ПамятьПарногоУзла.Снимок]
        let переходы: [Int]
        let наносекунд: Int64
    }
    let адреса = try JSONDecoder().decode([Int?].self, from: вход)
    guard (1...4).contains(адреса.count) else { exit(65) }
    let часы = ContinuousClock()
    let старт = часы.now
    let читатель = try ИсторияПарногоУзлаFUMA(открыть: каталог, толькоЧтение: true)
    let состояния = try адреса.map { try читатель.восстановление(к: $0) }
    let время = старт.duration(to: часы.now).components
    let замер = Замер(снимки: состояния.map(\.снимок), переходы: состояния.map(\.вычислено),
        наносекунд: время.seconds * 1_000_000_000 + время.attoseconds / 1_000_000_000)
    try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(замер))
    exit(0)
}

if выборкиРедактора {
    struct Выборка: Encodable {
        let родитель: Int
        let слово: String
        let повтор: СнимокТекстовогоРедактораFUMA
    }
    let адреса = try JSONDecoder().decode([АдресТекстовойВыборкиFUMA].self, from: вход)
    guard (1...4).contains(адреса.count) else { exit(65) }
    let история = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: каталог)
    if аргументы.count == 5 {
        let страницы = try СтраницыИсторииРедактораFUMA(
            каталог: URL(filePath: аргументы[3], directoryHint: .isDirectory), отпечатокКарты: аргументы[4])
        try история.подключитьСтраницыРедактора(страницы)
    } else {
        try история.подключитьПодготовленныеСтраницыРедактора(в: каталог)
    }
    let выборки = try адреса.map { адрес in
        let версия = try история.прочитатьВерсию(адрес.версия)
        guard let родитель = версия.родитель, let повтор = try история.повторитьВвод(версии: адрес.версия)
        else { throw ОтказИстории.невернаяЗапись(версия.номер) }
        return Выборка(родитель: родитель, слово: try история.текстВыборки(адрес), повтор: повтор)
    }
    try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(выборки))
    exit(0)
}

let узел = try ИсторияПарногоУзлаFUMA(открыть: каталог)
let ответ = try узел.принятьПоЦелиВетви(вход)
guard ответ.статус == "применено" else { exit(66) }
try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(узел.повторитьПуть()))
