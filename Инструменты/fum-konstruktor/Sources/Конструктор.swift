import Foundation
import CryptoKit
import FUMStructuringOperatorMemory

private func адресБайтов(_ данные: Data) -> String { Data(SHA256.hash(data: данные)).base64EncodedString() }

// Process на macOS меняет UTF-8 аргументов. Для Git значимы точные байты пути.
func запускБезНормализации(_ программа: URL, _ аргументы: [String]) throws -> Bool {
    var argv: [UnsafeMutablePointer<CChar>?] = []
    defer { for указатель in argv { free(указатель) } }
    for строка in [программа.path] + аргументы {
        guard !строка.utf8.contains(0), let копия = strdup(строка) else {
            throw Отказ("Невозможно передать аргумент процесса")
        }
        argv.append(копия)
    }
    argv.append(nil)
    var свойства: posix_spawnattr_t?
    var файлы: posix_spawn_file_actions_t?
    guard posix_spawnattr_init(&свойства) == 0 else { throw Отказ("Нет свойств запуска") }
    defer { posix_spawnattr_destroy(&свойства) }
    guard posix_spawn_file_actions_init(&файлы) == 0 else { throw Отказ("Нет действий запуска") }
    defer { posix_spawn_file_actions_destroy(&файлы) }
    guard posix_spawnattr_setflags(&свойства, Int16(POSIX_SPAWN_CLOEXEC_DEFAULT)) == 0,
          posix_spawn_file_actions_addinherit_np(&файлы, STDIN_FILENO) == 0,
          posix_spawn_file_actions_addinherit_np(&файлы, STDOUT_FILENO) == 0,
          posix_spawn_file_actions_addinherit_np(&файлы, STDERR_FILENO) == 0
    else { throw Отказ("Невозможно ограничить наследование файлов") }
    var pid: pid_t = 0
    let ошибка = posix_spawn(&pid, программа.path, &файлы, &свойства, &argv, environ)
    guard ошибка == 0 else { throw Отказ("Ошибка запуска процесса (\(ошибка))") }
    var статус: Int32 = 0
    while waitpid(pid, &статус, 0) == -1 {
        if errno != EINTR { throw Отказ("Неизвестен исход процесса (\(errno))") }
    }
    return статус == 0
}

// Один приватный файл на действие. Неполная запись требует сверки.
func однократно(_ журнал: URL, _ вход: [Data], повтор: Bool = false, _ действие: () throws -> Void) throws {
    _ = try исполнить(журнал, вход, чтение: false, повтор: повтор) { try действие(); return Data() }
}

private func исполнить(_ журнал: URL, _ вход: [Data], чтение: Bool, повтор: Bool, _ действие: () throws -> Data) throws -> Data {
    let копия = журнал.appendingPathExtension("data")
    func подтверждение(_ данные: Data) throws -> Data {
        let поля = чтение ? ["прочитано.1", Data(SHA256.hash(data: данные)).base64EncodedString()] : ["подтверждено"]
        return try JSONEncoder().encode(поля) + Data([10])
    }
    let части = вход.map { Data(SHA256.hash(data: $0)).base64EncodedString() }
    let начало = try JSONEncoder().encode([чтение ? "чтение.1" : "начало.1"] + части) + Data([10])
    let fd = повтор ? -1 : open(журнал.path, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, 0o600)
    if fd < 0 {
        guard повтор || errno == EEXIST,
              try FileManager.default.attributesOfItem(atPath: журнал.path)[.type] as? FileAttributeType == .typeRegular,
              try !чтение || (FileManager.default.attributesOfItem(atPath: копия.path)[.type] as? FileAttributeType == .typeRegular)
        else { throw Отказ("Нужна сверка операции и квитанции") }
        let данные = чтение ? try Data(contentsOf: копия) : Data()
        let конец = try подтверждение(данные)
        guard try FileManager.default.attributesOfItem(atPath: журнал.path)[.size] as? Int == начало.count + конец.count
        else { throw Отказ("Нужна сверка операции и квитанции") }
        try допуск(0, начало + конец, Data(contentsOf: журнал))
        return данные
    }
    let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
    try допуск(1, начало + подтверждение(Data()), Data())
    try файл.write(contentsOf: начало)
    try файл.synchronize()
    let данные = try действие()
    if чтение {
        let дескриптор = open(копия.path, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, 0o600)
        guard дескриптор >= 0 else { throw Отказ("Не удалось создать копию чтения") }
        let вывод = FileHandle(fileDescriptor: дескриптор, closeOnDealloc: true)
        try вывод.write(contentsOf: данные)
        try вывод.synchronize()
        try вывод.close()
    }
    try файл.write(contentsOf: подтверждение(данные))
    try файл.synchronize()
    try файл.close()
    return данные
}

struct Отказ: Error, CustomStringConvertible {
    let description: String
    init(_ текст: String) { description = текст }
}

// Проверяем возможность удаления или замены имени до начала переноса пакета.
func проверитьЗаменуФайла(_ файл: URL) throws {
    let фс = FileManager.default
    let каталог = файл.deletingLastPathComponent()
    let свойства = try фс.attributesOfItem(atPath: файл.path)
    let родитель = try фс.attributesOfItem(atPath: каталог.path)
    guard фс.isDeletableFile(atPath: файл.path), фс.isWritableFile(atPath: каталог.path),
          [свойства, родитель].allSatisfy({
              $0[.immutable] as? Bool != true && $0[.appendOnly] as? Bool != true
          }) else { throw Отказ("Недоступна замена файла: " + файл.lastPathComponent) }
}

func цель(_ корень: URL, _ путь: String, создание: Bool = false) throws -> URL {
    let части = путь.components(separatedBy: "/")
    guard части.count >= 4, части[0] == "fuma", части[1] == "packages",
          путь.hasSuffix(".fuma"), !путь.contains("\n"),
          !части.contains(where: { $0.isEmpty || $0 == "." || $0 == ".." })
    else { throw Отказ("Нужен относительный путь к исходнику пакета FUMA") }
    var адрес = корень
    for (номер, имя) in части.enumerated() {
        адрес.appendPathComponent(имя)
        if создание && номер == части.count - 1 { return адрес }
        let свойства = try FileManager.default.attributesOfItem(atPath: адрес.path)
        let последний = номер == части.count - 1
        guard свойства[.type] as? FileAttributeType == (последний ? .typeRegular : .typeDirectory),
              !последний || свойства[.referenceCount] as? Int == 1
        else { throw Отказ("Недопустимый тип файла или ссылка") }
    }
    return адрес
}

// Один писатель дерева. Атомарная замена не блокирует сторонние редакторы.
func записать(_ корень: URL, _ путь: String, _ снимок: Data, _ итог: Data) throws {
    let файл = try цель(корень, путь)
    guard итог != снимок, !итог.isEmpty, try Data(contentsOf: файл) == снимок
    else { throw Отказ("Снимок устарел или нет изменения") }
    try итог.write(to: файл, options: .atomic)
    guard try Data(contentsOf: файл) == итог else { throw Отказ("Не подтверждена запись") }
}

private func допуск(_ новый: Int, _ эталон: Data, _ журнал: Data) throws {
    let запрос = try JSONSerialization.data(withJSONObject: [новый, Array(эталон), Array(журнал)] as [Any])
    try допускГрафа("--допуск", "допуск-действия", запрос)
}

private func допускГрафа(_ режим: String, _ имя: String, _ запрос: Data) throws {
    let граф = URL(fileURLWithPath: "fuma/packages/внимание/" + имя + ".fuma").path
    guard запрос.count <= 4096,
          try выполнить("bash", ["Приложения/FUMA/Симуляторы/ARM64/проверить-поток-vz.sh",
            режим, граф], запрос) == Data("PASS admission\n".utf8)
    else { throw Отказ("Нет допуска FUMOS") }
}

enum Запрос: String {
    case контракт
    case диагнозТипизации = "диагноз-типизации"
    case внеРезультата = "вне-результата"
}

func планЗапроса(_ снимок: Data, _ запрос: Запрос) throws -> Data {
    return try выполнить("jq", ["-L", "fuma", "-cse", "--arg", "query", запрос.rawValue, #"""
        include "вызовы";
        if length!=1 then error("Нужен один граф") else .[0] end |
        constructor_start | .program.preserveInputs=true |
        constructor_step([$query]) | .answer as $answer |
        constructor_step(["проверить",$answer]) | .program
        """#], снимок)
}

func выполнить(_ команда: String, _ параметры: [String], _ вход: Data? = nil, каталог: URL? = nil) throws -> Data {
    let процесс = Process()
    if let каталог {
        процесс.currentDirectoryURL = каталог
        процесс.environment = ProcessInfo.processInfo.environment.merging(["TMPDIR": каталог.path]) { _, новый in новый }
    }
    if параметры.first == "Приложения/FUMA/Симуляторы/ARM64/проверить-поток-vz.sh",
       let файл = Bundle.main.executableURL, файл.lastPathComponent == "fum-konstruktor" {
        var среда = процесс.environment ?? ProcessInfo.processInfo.environment
        среда["FUMA_CONSTRUCTOR"] = файл.path
        процесс.environment = среда
    }
    процесс.executableURL = URL(fileURLWithPath: команда == "bash" ? "/bin/bash" : "/usr/bin/" + команда)
    процесс.arguments = параметры
    let канал = Pipe()
    процесс.standardOutput = канал
    // Запись в канал до запуска читателя может навсегда остановить допуск.
    let файл = вход == nil ? nil : tmpfile()
    defer { if let файл { fclose(файл) } }
    if let вход {
        guard let файл else { throw Отказ("Не удалось открыть временный файл") }
        let ввод = FileHandle(fileDescriptor: fileno(файл), closeOnDealloc: false)
        try ввод.write(contentsOf: вход)
        try ввод.seek(toOffset: 0)
        процесс.standardInput = ввод
    }
    try процесс.run()
    let вывод = канал.fileHandleForReading.readDataToEndOfFile()
    процесс.waitUntilExit()
    guard процесс.terminationStatus == 0 else { throw Отказ("Отказ команды " + команда) }
    return вывод
}

// Привязка Git и интерпретатора. Сравнение проекций и вывод выполняет граф FUMA.
// Вектор хранится целиком, без вымышленных рёбер к отдельным позициям.
private func таблицаФорм(_ форма: Any) -> (рёбра: [[Any]], узлы: [Any])? {
    guard форма is [Any] else { return nil }
    var очередь: [Any] = [форма]
    var рёбра: [[Any]] = []
    var номер = 0
    while номер < очередь.count {
        defer { номер += 1 }
        if очередь[номер] is String { continue }
        if let вектор = очередь[номер] as? [String: Any] {
            guard вектор.count == 3, вектор["minimum"] is Int,
                  (вектор["positions"] as? [String: Any])?.isEmpty == true,
                  вектор["element"] != nil else { return nil }
            continue
        }
        guard let узел = очередь[номер] as? [Any], узел.count == 2,
              узел[0] as? String == "массив", let дети = узел[1] as? [Any] else { return nil }
        for (индекс, ребёнок) in дети.enumerated() {
            let вид = ребёнок as? String ?? (ребёнок is [String: Any] ? "вектор" : "массив")
            рёбра.append([номер, индекс, очередь.count, вид])
            очередь.append(ребёнок)
        }
    }
    return (рёбра, очередь)
}

private func сверитьВыпускПослеДопуска(_ копия: URL, _ выпуск: URL) throws {
    _ = try выполнить("jq", ["-e", "-L", "fuma", "--slurpfile", "plan", копия.path,
        #"include "вызовы"; verify_creation_plan_after_input_check($plan[0])"#, выпуск.path])
}

func путьПравилаОперандов(_ имя: String) -> String {
    "Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemoryProbe/" + имя + ".fuma"
}

private func диагнозЧтения(_ корень: URL, _ путь: String, _ имя: String, _ журнал: URL, индексВектора: Int?) throws -> Data {
    let git = ["-C", корень.path, "--no-replace-objects", "--literal-pathspecs"]
    func объект(_ ссылка: String) throws -> String {
        String(decoding: try выполнить("git", git + ["rev-parse", "--verify", ссылка]), as: UTF8.self)
            .trimmingCharacters(in: .newlines)
    }
    let версия = try объект("HEAD^{commit}")
    func файл(_ имя: String) throws -> (String, Data) {
        let запись = try выполнить("git", git + ["ls-tree", "--format=%(objectname)", версия, "--", имя])
        let номер = String(decoding: запись, as: UTF8.self).trimmingCharacters(in: .newlines)
        guard !номер.isEmpty, номер.allSatisfy(\.isHexDigit) else { throw Отказ("Нет файла в снимке Git: " + имя) }
        let данные = try выполнить("git", git + ["cat-file", "blob", номер])
        let адрес = корень.appendingPathComponent(имя)
        let свойства = try адрес.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
        guard свойства.isRegularFile == true, свойства.isSymbolicLink != true,
              try Data(contentsOf: адрес) == данные else { throw Отказ("Снимок отличается от Git: " + имя) }
        return (номер, данные)
    }
    let адрес = try цель(корень, путь)
    let правила = try Конструктор.правилаСверки { try файл("fuma/packages/типизация/\($0).fuma").1 }
    func программа(_ путь: String) throws -> (String, Data, String, Data) {
        let (номер, исходник) = try файл(путь)
        let сосед = String(путь.dropLast(5)) + ".json"
        let запись = try выполнить("git", git + ["ls-tree", "-z", версия, "--", сосед])
        if !запись.isEmpty {
            let (планOID, план) = try файл(сосед)
            // Историческая пара читается с правилами её версии, до появления проверки полей.
            try Конструктор.сверитьПримеры(план, правила, путь: сосед, полныйПлан: false)
            return (номер, исходник, планOID, план)
        }
        let имя = URL(fileURLWithPath: путь).deletingPathExtension().lastPathComponent
        let (граф, _) = try Конструктор.выпускПлана(имя, исходник)
        return (номер, граф, номер, исходник)
    }
    let (графOID, граф, планOID, план) = try программа(путь)
    let (операторOID, оператор, _, схема) = try программа("fuma/packages/конструктор/диагноз-чтения.fuma")
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: каталог) }
    let копия = каталог.appendingPathComponent("plan.json")
    try план.write(to: копия)
    let выпуск = каталог.appendingPathComponent("graph.fuma")
    try граф.write(to: выпуск)
    try сверитьВыпускПослеДопуска(копия, выпуск)
    guard let описание = try JSONSerialization.jsonObject(with: граф) as? [String: Any],
          let номер = описание["версия"] as? Int, let цель = описание["идентификатор"] as? String,
          цель == адрес.deletingPathExtension().lastPathComponent,
          let данные = try JSONSerialization.jsonObject(with: план) as? [String: Any],
          let строки = данные["create"] as? [[Any]], let контракт = данные["contract"] as? [String: Any],
          let форма = контракт["вход"] else { throw Отказ("Нет согласованной пары плана и графа") }
    let имена = try строки.map { строка in
        guard let имя = строка.first as? String else { throw Отказ("Нет имени привязки") }
        return имя
    }
    func правило(_ имя: String) throws -> Data {
        let (_, данные) = try файл(путьПравилаОперандов(имя))
        return данные
    }
    let бинарная = try правило("тип-бинарной-операции")
    let допуск = try правило("допуск-операндов")
    let ветви = try правило("тип-ветвей")
    let индекс = try правило("совместимость-индекса-пути")
    func загрузить(_ данные: Data) throws -> ОпределениеОператора {
        let граф = try ОпределениеОператора.разобрать(данные)
        try граф.проверитьОперанды(бинарная: бинарная, допуск: допуск, ветви: ветви, индекс: индекс)
        return граф
    }
    func ответГрафа(_ имяГрафа: String, _ пакет: [Any]) throws -> Data {
        let (_, данные) = try файл("fuma/packages/конструктор/" + имяГрафа + ".fuma")
        let выбор = try загрузить(Конструктор.выпускСнимка(имяГрафа, данные).0)
        let ключи = try JSONSerialization.data(withJSONObject: пакет)
        let ответ = try AutomationExecutor.выполнить(выбор, вход: .текст(String(decoding: ключи, as: UTF8.self)))
        guard case let .текст(текст) = ответ.результат else { throw Отказ("Нет ответа графа " + имяГрафа) }
        return Data(текст.utf8)
    }
    func запросГрафа<T: Decodable>(_ имяГрафа: String, _ пакет: [Any]) throws -> T {
        try JSONDecoder().decode(T.self, from: ответГрафа(имяГрафа, пакет))
    }
    func отбор(_ имяГрафа: String, _ пакет: [Any], обратно: Bool = false) throws -> [[Any]] {
        var маска: [Bool] = try запросГрафа(имяГрафа, пакет)
        guard маска.count == строки.count else { throw Отказ("Не подтверждена маска привязок") }
        if обратно { маска.reverse() }
        return zip(строки, маска).compactMap { $1 ? $0 : nil }
    }
    let связи = try отбор("маска-имени-привязки", [имя, имена])
    let снимок: [Any] = [цель, номер, планOID, графOID, связи, форма]
    let вход = try JSONSerialization.data(withJSONObject: ["диагноз-чтения", имя, снимок, снимок] as [Any], options: [.sortedKeys])
    let запрос = каталог.appendingPathComponent("request.json")
    func сверить(_ данные: Data, _ контракт: Data) throws -> Bool {
        guard let решение = try Конструктор.сверкаАргумента(контракт, String(decoding: данные, as: UTF8.self), правила)
        else { throw Отказ("Не доказана форма входа диагностики") }
        return решение
    }
    let прямое = try сверить(вход, схема)
    let определение = try загрузить(оператор)
    var контекст: Data?
    var запросИндекса: Data?
    if !прямое {
        struct СтрокаКаталога: Decodable { let имя: String; let ссылки: [String] }
        let данныеКаталога = try выполнить("jq", ["-L", "fuma", #"include "вызовы"; binding_catalog"#, выпуск.path])
        let записи = try JSONDecoder().decode([СтрокаКаталога].self, from: данныеКаталога)
        guard записи.map(\.имя) == имена else { throw Отказ("Порядок каталога отличается от плана") }
        let ряды = записи.reversed().map { [$0.имя] + $0.ссылки }
        let входы = try отбор("зависимости-привязки", [[имя], ряды], обратно: true)
        var сведения: [String: Any] = [
            "статус": "тип не доказан", "узел": имя, "привязки": входы,
            "граф": графOID, "план": планOID
        ]
        let (_, _, _, планПути) = try программа("fuma/packages/конструктор/путь-цепочки-чтений.fuma")
        if входы.last?.first as? String == имя,
           try сверить(JSONSerialization.data(withJSONObject: входы), планПути) {
            let индексы: [Int] = try запросГрафа("путь-цепочки-чтений", входы)
            if !индексы.isEmpty, let таблица = таблицаФорм(форма) {
                struct ДиагнозПути: Decodable {
                    let тип, статус, причина: String
                    let пройдено, номерФормы, длина: Int
                    init(from decoder: Decoder) throws {
                        var поля = try decoder.unkeyedContainer()
                        тип = try поля.decode(String.self)
                        статус = try поля.decode(String.self)
                        пройдено = try поля.decode(Int.self)
                        причина = try поля.decode(String.self)
                        номерФормы = try поля.decode(Int.self)
                        длина = try поля.decode(Int.self)
                        guard поля.isAtEnd else { throw Отказ("Лишние поля диагноза пути") }
                    }
                }
                let диагноз: ДиагнозПути = try запросГрафа("лист-таблицы-форм", [таблица.рёбра, индексы])
                guard входы.count == индексы.count, (0...индексы.count).contains(диагноз.пройдено) else {
                    throw Отказ("Длина подтверждённого пути вне границ")
                }
                сведения["путь"] = индексы
                сведения["тип"] = диагноз.тип
                сведения["статус"] = диагноз.статус
                сведения["пройдено"] = диагноз.пройдено
                сведения["причина"] = диагноз.причина
                if диагноз.номерФормы != -1 && диагноз.длина == -1 {
                    guard таблица.узлы.indices.contains(диагноз.номерФормы),
                          let вектор = таблица.узлы[диагноз.номерФормы] as? [String: Any] else {
                        throw Отказ("Ссылка на вектор не согласована с таблицей")
                    }
                    сведения["форма"] = вектор
                } else if диагноз.номерФормы != -1 || диагноз.длина != -1 {
                    guard таблица.узлы.indices.contains(диагноз.номерФормы),
                          let формаУзла = таблица.узлы[диагноз.номерФормы] as? [Any],
                          let позиции = формаУзла[1] as? [Any], позиции.count == диагноз.длина else {
                        throw Отказ("Ссылка на форму не согласована с таблицей")
                    }
                    сведения["форма"] = формаУзла
                    сведения["длина"] = диагноз.длина
                    let данныеЧтений = try ответГрафа("доступные-чтения", [имя, диагноз.номерФормы, таблица.рёбра])
                    guard let маска = try JSONSerialization.jsonObject(with: данныеЧтений) as? [[Any]],
                          маска.count == таблица.рёбра.count else { throw Отказ("Неверная маска чтений") }
                    var чтения: [[String: Any]] = []
                    for строка in маска {
                        guard строка.count == 3, let включить = строка[0] as? Bool,
                              let выражение = строка[1] as? [Any], let вид = строка[2] as? String else {
                            throw Отказ("Неверная строка маски чтений")
                        }
                        if включить { чтения.append(["выражение": выражение, "вид": вид]) }
                    }
                    guard чтения.count == диагноз.длина else { throw Отказ("Не совпало число чтений") }
                    сведения["доступныеЧтения"] = чтения
                }
                if диагноз.пройдено < индексы.count {
                    сведения["остановка"] = входы[диагноз.пройдено].first
                }
            }
        }
        // Диагностическая проекция не меняет выпуск и не подтверждает контракт результата.
        if сведения["тип"] == nil, входы.last?.first as? String == имя {
            let ссылка: [String] = try запросГрафа("наблюдение-привязки", [имя, имена])
            if ссылка == ["переменная", имя], var шаги = описание["шаги"] as? [[String: Any]],
               шаги.count == 1, var аргументы = шаги[0]["аргументы"] as? [String: Any],
               var тело = аргументы["граф"] as? [String: Any] {
                var снимокГрафа = описание
                тело["результат"] = ссылка
                аргументы["граф"] = тело
                шаги[0]["аргументы"] = аргументы
                снимокГрафа["шаги"] = шаги
                try JSONSerialization.data(withJSONObject: снимокГрафа).write(to: запрос)
                func вывод(_ интерфейс: String) throws -> Any? {
                    let ответ = try выполнить("jq", ["-L", "fuma", "--slurpfile", "plan", копия.path,
                        интерфейс, запрос.path])
                    let значение = try JSONSerialization.jsonObject(with: ответ, options: .fragmentsAllowed)
                    return значение is NSNull ? nil : значение
                }
                let точная = try вывод(#"include "вызовы"; try exact_result($plan[0].contract."вход") catch null"#)
                let частичная = точная == nil
                    ? try вывод(#"include "вызовы"; try compound_kind({"вход":$plan[0].contract."вход"}) catch null"#)
                    : nil
                let ответ: [String] = try запросГрафа("статус-наблюдения", [точная != nil, частичная != nil])
                guard ответ.count == 2, ["форма", "наблюдаемаяФорма", ""].contains(ответ[1]) else {
                    throw Отказ("Неверный формат статуса наблюдения")
                }
                сведения["статус"] = ответ[0]
                if let значение = точная ?? частичная, !ответ[1].isEmpty {
                    сведения[ответ[1]] = значение
                }
            }
        }
        if let индексВектора, let вектор = (сведения["форма"] ?? сведения["наблюдаемаяФорма"]) as? [String: Any],
           let минимум = вектор["minimum"] as? Int {
            let пакет: [Any] = [имя, минимум, индексВектора]
            let чтение = try ответГрафа("чтение-вектора", пакет)
            сведения["чтениеВектора"] = try JSONSerialization.jsonObject(with: чтение)
            запросИндекса = try JSONSerialization.data(withJSONObject: пакет)
        }
        контекст = try JSONSerialization.data(withJSONObject: сведения, options: [.sortedKeys]) + Data([10])
    }
    guard try объект("HEAD^{commit}") == версия else { throw Отказ("Снимок Git изменился") }
    guard индексВектора == nil || запросИндекса != nil else { throw Отказ("Не подтверждена форма вектора") }
    var входыЖурнала = [Data(корень.path.utf8), Data(путь.utf8), Data(версия.utf8), Data(операторOID.utf8), вход]
    if let запросИндекса { входыЖурнала.append(запросИндекса) }
    return try исполнить(журнал, входыЖурнала,
        чтение: true, повтор: false) {
        if let контекст { return контекст }
        let ответ = try AutomationExecutor.выполнить(определение, вход: .текст(String(decoding: вход, as: UTF8.self)))
        guard case let .текст(строка) = ответ.результат else { throw Отказ("Нет ответа диагностики") }
        return Data((строка + "\n").utf8)
    }
}

@main struct Конструктор {
    static func main() {
        do {
            if CommandLine.arguments.dropFirst().first == "с-фиксацией" {
                try фиксация(Array(CommandLine.arguments.dropFirst(2)))
                return
            }
            try послеПриёмки({ принять in
                try запуск(Array(CommandLine.arguments.dropFirst()), принять: принять)
            }, собрать: собратьПлатформы)
        }
        catch {
            FileHandle.standardError.write(Data((String(describing: error) + "\n").utf8))
            exit(1)
        }
    }

    static func послеПриёмки(_ действие: ((String) -> Void) throws -> Void, собрать: () throws -> Void) throws {
        var нужнаСборка = false
        try действие { путь in
            // Путь уже проверен при записи. Правила типизации исполняет стенд Apple VM.
            if !путь.hasPrefix("fuma/packages/типизация/") { нужнаСборка = true }
        }
        if нужнаСборка { try собрать() }
    }

    private static func собратьПлатформы() throws {
        let процесс = Process()
        процесс.executableURL = URL(fileURLWithPath: "/bin/bash")
        процесс.arguments = ["Приложения/FUMA/собрать-платформы.sh",
            ProcessInfo.processInfo.environment["FUMA_ACTIVE_PLATFORM"] ?? "macOS"]
        процесс.standardOutput = FileHandle.standardError
        do { try процесс.run() } catch {
            throw Отказ("Исходник записан. Сборка не запущена: \(error)")
        }
        процесс.waitUntilExit()
        guard процесс.terminationReason == .exit, процесс.terminationStatus == 0 else {
            throw Отказ("Исходник записан. Сборка платформ не прошла. Повторите только сборку.")
        }
    }

    // Привязка одной подтверждённой записи к Git. Решение принимает граф родителя.
    private static func фиксация(_ args: [String]) throws {
        let правка = args.count == 11 && ["записать","записать-исходник"].contains(args[6])
        guard (args.count == 9 && ["создать","создать-исходник"].contains(args[6])) || правка,
              args[0].hasPrefix("refs/heads/"), !args[5].isEmpty,
              UUID(uuidString: args[3]) != nil, UUID(uuidString: args[4]) != nil
        else { throw Отказ("с-фиксацией ref HEAD JSONL UUID-задачи UUID-хода сообщение создать-исходник|записать-исходник|создать|записать путь ...") }
        let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
        let ветка = args[0], база = args[1], путь = args[7]
        let файл = try цель(корень, путь, создание: !правка)
        let пути = [путь]
        let утилита = URL(fileURLWithPath: CommandLine.arguments[0]).resolvingSymlinksInPath()
            .deletingLastPathComponent().appendingPathComponent("fum-kommit")
        func git(_ параметры: String...) throws -> Data {
            try выполнить("git", ["-C", корень.path, "-c", "core.hooksPath=/dev/null", "--literal-pathspecs"] + параметры)
        }
        func строка(_ данные: Data) throws -> String {
            guard данные.last == 10, let значение = String(data: данные.dropLast(), encoding: .utf8),
                  !значение.isEmpty, !значение.contains("\n") else { throw Отказ("Нет точного ответа Git") }
            return значение
        }
        func проверить() throws {
            guard try git("rev-parse","--show-toplevel") == Data((корень.path + "\n").utf8),
                  try git("symbolic-ref","HEAD") == Data((ветка + "\n").utf8),
                  try git("rev-parse","HEAD") == Data((база + "\n").utf8),
                  try git("diff-index","--cached","--raw",база,"--").isEmpty
            else { throw Отказ("Сменились корень, ветка, родитель или занят индекс") }
        }
        guard FileManager.default.isExecutableFile(atPath: утилита.path),
              FileManager.default.fileExists(atPath: args[2]),
              ProcessInfo.processInfo.environment.keys.allSatisfy({ !["GIT_DIR","GIT_WORK_TREE","GIT_INDEX_FILE","GIT_OBJECT_DIRECTORY"].contains($0) })
        else { throw Отказ("Проверьте среду Git, журнал и fum-kommit") }
        try проверить()
        if правка {
            guard try git("cat-file","blob",база + ":" + путь) == Data(contentsOf: файл),
                  try Data(contentsOf: файл) == Data(contentsOf: URL(fileURLWithPath: args[8])),
                  try git("ls-tree",база,"--",путь).starts(with: "100644 blob ".utf8)
            else { throw Отказ("Есть посторонние изменения исходника или другой режим") }
        } else {
            for имя in пути {
                guard try git("ls-tree",база,"--",имя).isEmpty,
                      (try? FileManager.default.attributesOfItem(atPath: корень.appendingPathComponent(имя).path)) == nil
                else { throw Отказ("Путь занят: " + имя) }
            }
        }
        let правило = try правилоИзGit("фиксация-конструктора", git("cat-file","blob",база + ":fuma/packages/fiksaciya-git/фиксация-конструктора.fuma"))
        let родитель = try строка(git("rev-parse",база + "^{tree}"))
        var принято: Data?
        try запуск(Array(args.dropFirst(6)), принять: { _ in }, результатЗаписи: { принято = $0 })
        guard let принято else { throw Отказ("Нет принятой записи") }
        try проверить()
        guard try Data(contentsOf: цель(корень, путь)) == принято else { throw Отказ("Запись изменилась") }
        _ = try git("add","--",путь)
        let дерево = try строка(git("write-tree"))
        for имя in пути {
            guard try git("cat-file","blob",дерево + ":" + имя) == принято,
                  try git("ls-tree",дерево,"--",имя).starts(with: "100644 blob ".utf8)
            else { throw Отказ("Запись сохранена. Проверьте индекс и содержимое перед фиксацией") }
        }
        let состав = try git("diff-tree","--no-renames","-r","--name-only","-z",база,дерево)
        guard состав == Data((пути.joined(separator: "\0") + "\0").utf8) else { throw Отказ("Изменился состав индекса") }
        let план: [Any] = [ветка, база, дерево, пути]
        let снимок: [Any] = [try строка(git("symbolic-ref","HEAD")), try строка(git("rev-parse","HEAD")),
                             try строка(git("write-tree")), состав.split(separator: 0).map { String(decoding: $0, as: UTF8.self) }]
        let вход = try JSONSerialization.data(withJSONObject: ["запись",true,родитель,план,снимок] as [Any])
        let ответ = try AutomationExecutor.выполнить(правило, вход: .текст(String(decoding: вход, as: UTF8.self)))
        guard case let .текст(json) = ответ.результат,
              try JSONDecoder().decode(String.self, from: Data(json.utf8)) == "фиксировать"
        else { throw Отказ("Граф требует сверки записи") }
        let параметры = ["kommit-s-modelju",корень.path,ветка,база,дерево,args[5],args[2],args[3],args[4],
                             "--требовать-модель","--без-установки"] + пути
        guard try запускБезНормализации(утилита, параметры) else {
            throw Отказ("Исходник записан. Сверьте индекс, HEAD и доставку, не повторяйте запись")
        }
    }

    // Снимки сверяются с Git и намерением до передачи состояний в FUMA.
    typealias ПараПереноса = (URL, URL, Data, Data?, Data)

    static func состояниеПары(_ пара: ПараПереноса) throws -> Int {
        let (план, выпуск, исходный, прежний, новый) = пара
        func прочитать(_ адрес: URL) throws -> Data? {
            let свойства: [FileAttributeKey: Any]
            do { свойства = try FileManager.default.attributesOfItem(atPath: адрес.path) }
            catch CocoaError.fileReadNoSuchFile { return nil }
            catch CocoaError.fileNoSuchFile { return nil }
            guard свойства[.type] as? FileAttributeType == .typeRegular,
                  свойства[.referenceCount] as? Int == 1 else { throw Отказ("Недопустимый файл переноса") }
            return try Data(contentsOf: адрес)
        }
        let а = try прочитать(план), б = try прочитать(выпуск)
        if а == nil && б == новый { return 2 }
        guard а == исходный else { return -1 }
        if б == прежний { return 0 }
        if б == новый && (прежний == nil || новый != исходный) { return 1 }
        return -1
    }

    static func границаПереноса(_ состояния: [Int], правило: ОпределениеОператора) throws -> Int {
        let вход = String(decoding: try JSONEncoder().encode(состояния), as: UTF8.self)
        let ответ = try AutomationExecutor.выполнить(правило, вход: .текст(вход))
        guard case .текст(let текст) = ответ.результат, let начало = Int(текст),
              (0...состояния.count).contains(начало) else { throw Отказ("Расхождение снимков переноса") }
        return начало
    }

    private static func правилоИзGit(_ имя: String, _ данные: Data) throws -> ОпределениеОператора {
        try выпускСнимка(имя, данные).1
    }

    fileprivate static func выпускСнимка(_ имя: String, _ данные: Data, назначение: ПотокВызовов.Назначение = .общий) throws -> (Data, ОпределениеОператора) {
        if let готовое = try? ОпределениеОператора.разобрать(данные) { return (данные, готовое) }
        return try выпускПлана(имя, данные, назначение: назначение)
    }

    // Через argv macOS может передать разложенное имя. В stdin сохраняем байты NFC.
    static func входПакета(_ пути: ArraySlice<String>, _ связка: String) -> Data {
        var вход = Data()
        for путь in пути {
            let имя = URL(fileURLWithPath: путь).deletingPathExtension().lastPathComponent
            вход.append(contentsOf: имя.precomposedStringWithCanonicalMapping.utf8)
            вход.append(0)
        }
        вход.append(contentsOf: связка.utf8)
        return вход
    }

    static func данныеПрофиля(_ замеры: [(String, UInt64)], всего: UInt64) throws -> Data {
        let строки = замеры.map { [$0.0, $0.1] as [Any] }
        return try JSONSerialization.data(withJSONObject: [всего, строки] as [Any])
    }

    // Передаём наблюдение этого исполнения. Допустимый порядок определяет граф FUMA.
    static func сверитьСледы(_ план: Data, выпуск: Data, граница: ОпределениеОператора) throws {
        let граф = try ОпределениеОператора.разобрать(выпуск)
        guard let список = try ОпределениеОператора.фрагментыJSON(план)["cases"]
        else { throw Отказ("Нет примеров свёртки") }
        let ряд = try ОпределениеОператора.фрагментыJSON(список.utf8)
        guard !ряд.isEmpty else { throw Отказ("Пустая проверка следов") }
        for номер in 0..<ряд.count {
            let пример = try ОпределениеОператора.фрагментыJSON((ряд[String(номер)] ?? "").utf8)
            guard let вход = пример["вход"], let ожидание = пример["ожидание"],
                  let закон = try ОпределениеОператора.фрагментыJSON(ожидание.utf8)["0"]
            else { throw Отказ("Нет входа или ожидаемого закона свёртки") }
            let ответ = try AutomationExecutor.выполнить(граф, вход: .текст(вход))
            guard let вызовы = ответ.применения, let пропуски = ответ.пропущеноПрименений
            else { throw Отказ("Нет наблюдения свёртки") }
            let имена = try JSONEncoder().encode(вызовы.map(\.определение))
            let ввод = "[\(ответ.пропущеноЗаписей),\(пропуски),\(String(decoding: имена, as: UTF8.self)),\(закон)]"
            let решение = try AutomationExecutor.выполнить(граница, вход: .текст(ввод))
            guard case .текст("true") = решение.результат
            else { throw Отказ("Нарушена граница слияния в примере \(номер + 1)") }
        }
    }

    // Связываем исходные срезы JSON с файлами Git, сохраняя представление строк и целых.
    static func таблицаВыпуска(_ выпуск: Data, план: Data, читать: ([String]) throws -> [(Data, Data)],
                              подтвердить: (String, String) throws -> Void) throws -> Data {
        func поле(_ текст: String, _ ключ: String) throws -> String {
            guard let часть = try ОпределениеОператора.фрагментыJSON(текст.utf8)[ключ]
            else { throw Отказ("Нет поля " + ключ) }
            return часть
        }
        func контракт(_ план: Data) throws -> String {
            guard let часть = try ОпределениеОператора.фрагментыJSON(план)["contract"]
            else { throw Отказ("Нет контракта исходника") }
            return часть
        }
        let текст = String(decoding: try ОпределениеОператора.компактноеЗначениеJSON(выпуск), as: UTF8.self)
        let основа = try контракт(план)
        let шаг = try поле(поле(текст, "шаги"), "0")
        let граф = try поле(поле(шаг, "аргументы"), "граф")
        let определения = try поле(текст, "определения")
        let набор = try ОпределениеОператора.фрагментыJSON(определения.utf8)
        var тройки: [String] = []
        var строки = ["[\"\",0,\(граф),\(основа)]"]
        var пары: [String] = []
        let тела = try (0..<набор.count).map { индекс -> (String, String, String) in
            guard let тело = набор[String(индекс)] else { throw Отказ("Нет определения") }
            let ключ = try поле(тело, "идентификатор")
            let имя = try JSONDecoder().decode(String.self, from: Data(ключ.utf8))
            guard !имя.isEmpty, !имя.contains("/"), !имя.utf8.contains(0) else { throw Отказ("Неверное имя плана") }
            return (тело, ключ, имя.precomposedStringWithCanonicalMapping)
        }
        let снимки = try тела.isEmpty ? [] : читать(тела.map { $0.2 })
        guard снимки.count == тела.count else { throw Отказ("Неполный набор выпусков") }
        for ((тело, ключ, _), (планТела, выпускТела)) in zip(тела, снимки) {
            let исходник = try ОпределениеОператора.компактноеЗначениеJSON(планТела)
            let тип = try контракт(исходник)
            пары.append("[\(ключ),\(тип)]")
            let строка = try "[\(ключ),\(поле(тело, "версия")),\(поле(тело, "граф")),\(тип)]"
            строки.append(строка)
            let отдельный = try ОпределениеОператора.компактноеЗначениеJSON(выпускТела)
            тройки.append("[\(String(decoding: исходник, as: UTF8.self)),\(String(decoding: отдельный, as: UTF8.self)),\(строка)]")
        }
        let таблица = "[" + строки.joined(separator: ",") + "]"
        try подтвердить("[\(текст),\(основа),[\(пары.joined(separator: ","))],\(таблица)]",
                       "[\(определения),[\(тройки.joined(separator: ","))]]")
        return Data(таблица.utf8)
    }

    static func диагностическаяПара(_ текст: String, проверить: (String, Data) throws -> Void) throws -> Data {
        let планы = try JSONDecoder().decode([String].self, from: Data(текст.utf8))
        guard планы.count == 2, планы.allSatisfy({ !$0.isEmpty }) else { throw Отказ("Нужны два полных плана") }
        try проверить("префикс-свёртки", Data(планы[0].utf8))
        try проверить("ветви-свёртки", Data(планы[1].utf8))
        return Data(("[" + планы.joined(separator: ",") + "]").utf8)
    }

    static func снимокПары(_ первый: String, _ второй: String,
                           проверить: (String, Data) throws -> Void) throws -> Data {
        func прочитать(_ путь: String) throws -> Data {
            let файл = URL(fileURLWithPath: путь)
            let снимок = try Data(contentsOf: файл)
            try проверить(файл.deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping, снимок)
            return снимок
        }
        return try Data("[".utf8) + прочитать(первый) + Data(",".utf8) + прочитать(второй) + Data("]".utf8)
    }

    fileprivate static func выпускПлана(_ имя: String, _ данные: Data, назначение: ПотокВызовов.Назначение = .общий) throws -> (Data, ОпределениеОператора) {
        let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700])
        defer { try? FileManager.default.removeItem(at: каталог) }
        let файл = каталог.appendingPathComponent(имя + ".fuma")
        try данные.write(to: файл, options: .withoutOverwriting)
        let результат = try выпуск(имя.precomposedStringWithCanonicalMapping, файл, назначение: назначение)
        guard try Data(contentsOf: файл) == данные else { throw Отказ("Изменён снимок правила") }
        return результат
    }

    // Загруженные правила живут только до конца одного вызова конструктора.
    fileprivate final class ПравилаСверки {
        let источник: (String) throws -> Data
        let сборка: ОпределениеОператора
        private var привязки: [String: (Data, ОпределениеОператора)] = [:]
        var проверяемые: Set<String> = []
        var замеры: [(String, UInt64)]?
        var обитаемоеОписание: Data?

        init(_ источник: @escaping (String) throws -> Data) throws {
            self.источник = источник
            сборка = try ОпределениеОператора.разобрать(источник("развернуть-правило"))
        }

        func снимок(_ имя: String) throws -> (Data, ОпределениеОператора) {
            if let пара = привязки[имя] { return пара }
            let план = try источник(имя)
            let выпуск = try ОпределениеОператора.развернутьПравило(имя, план, сборка)
            let пара = (план, try ОпределениеОператора.разобрать(выпуск))
            привязки[имя] = пара
            return пара
        }

        func callAsFunction(_ имя: String) throws -> ОпределениеОператора {
            try снимок(имя).1
        }
    }

    fileprivate static func правилаСверки(_ источник: @escaping (String) throws -> Data) throws -> ПравилаСверки {
        try ПравилаСверки(источник)
    }

    // Все чтения по адресам FUMA относятся к одному неизменяемому снимку.
    // Привязка Data к запросам FUMA. Адрес вычисляется один раз на неизменяемом снимке.
    static func читательСреза(_ данные: Data, _ адрес: String) throws -> (Range<Int>, Data) throws -> Data {
        let отказ = Отказ("Срез не подтверждён")
        guard данные.startIndex == 0, Data(SHA256.hash(data: данные)).base64EncodedString() == адрес else { throw отказ }
        let имя = "шаг-переноса-среза"
        let версия = String(decoding: try выполнить("git", ["rev-parse", "--verify", "HEAD^{commit}"]).dropLast(), as: UTF8.self)
        let правила = try правилаСверки { название in
            let пакет = название == имя ? "конструктор" : "типизация"
            return try выполнить("git", ["cat-file", "blob", версия + ":fuma/packages/" + пакет + "/" + название + ".fuma"])
        }
        let чтение = ЧтениеСнимка(данные: данные, правило: правила)
        return { область, копия in
            guard область.lowerBound >= 0, область.upperBound <= данные.count,
                  копия.startIndex == 0, копия.count == область.count else { throw отказ }
            var вход: [Any] = [["начало", адрес, область.lowerBound, область.upperBound, 256] as [Any],
                                ["", 0, 0] as [Any], [UInt8](), [UInt8]()]
            var позиция = область.lowerBound
            while true {
                let ответ = try чтение.вызов(имя, вход)
                guard ответ.count == 2, let ход = ответ[0] as? [Any], ход.count == 5,
                      ход[1] as? String == адрес, ход[2] as? Int == позиция,
                      ход[3] as? Int == область.upperBound else { throw отказ }
                if ход[0] as? String == "готово", позиция == область.upperBound { return данные.subdata(in: область) }
                guard ход[0] as? String == "чтение", let запрос = ответ[1] as? [Any], запрос.count == 3,
                      запрос[0] as? String == адрес, запрос[1] as? Int == позиция,
                      let конец = запрос[2] as? Int, позиция < конец, конец <= область.upperBound else { throw отказ }
                let база = область.lowerBound
                вход = [ход, запрос, Array(данные[позиция..<конец]), Array(копия[(позиция-база)..<(конец-база)])]
                позиция = конец
            }
        }
    }

    private struct ЧтениеСнимка {
        let данные: Data
        let правило: ПравилаСверки
        let отказ = Отказ("Неполная разметка снимка")
        func результатВызова(_ имя: String, _ вход: [Any]) throws -> Data {
            let пакет = try JSONSerialization.data(withJSONObject: вход)
            let результат = try AutomationExecutor.выполнить(правило(имя), вход: .текст(String(decoding: пакет, as: UTF8.self)))
            guard case .текст(let текст) = результат.результат else { throw отказ }
            return Data(текст.utf8)
        }
        func вызов(_ имя: String, _ вход: [Any]) throws -> [Any] {
            guard let ответ = try JSONSerialization.jsonObject(with: результатВызова(имя, вход)) as? [Any]
            else { throw отказ }
            return ответ
        }
        func границы(_ пара: [Int]) throws -> Range<Int> {
            guard пара.count == 2, пара[0] >= 0, пара[0] < пара[1], пара[1] <= данные.count else { throw отказ }
            return пара[0]..<пара[1]
        }
        func сканировать(_ область: Range<Int>, _ вид: String) throws -> [[Int]] {
            let (получен, ряд) = try контейнер(область)
            guard получен == вид else { throw отказ }
            return ряд
        }
        func контейнер(_ область: Range<Int>) throws -> (String, [[Int]]) {
            let с = область.lowerBound
            var состояние: [Any] = [[с,"пусто",0,0,false] as [Any],[false,false,0,с,[]] as [Any],0]
            var ответ: [Any] = []
            let порция = 3000
            for начало in stride(from: с, to: область.upperBound, by: порция) {
                let конец = min(начало + порция, область.upperBound)
                ответ = try вызов("разметка-контейнера-порциями", [состояние, Array(данные[начало..<конец])])
                guard ответ.count == 3, let новое = ответ[0] as? [Any], новое.count == 3 else { throw отказ }
                состояние = новое
            }
            guard ответ.count == 3, ответ[1] as? Bool == true, let ряд = ответ[2] as? [[Int]],
                  let края = состояние[0] as? [Any], края.count == 5,
                  края[0] as? Int == область.upperBound, let вид = края[1] as? String else { throw отказ }
            return (вид, ряд)
        }
        let имя = "поле-по-байтам-ключей"
        func прочитатьКлючи(_ поля: [[Int]], _ ключ: String) throws -> [[Any]] {
            let запрос = try вызов(имя, ["объект",true,поля,ключ,[]])
            guard запрос.count == 2, запрос[0] as? String == "чтение", let адреса = запрос[1] as? [[Int]] else { throw отказ }
            return try адреса.map { адрес -> [Any] in
                let срез = try границы(адрес)
                return [срез.lowerBound, Array(данные[срез])]
            }
        }
        func поле(_ ключ: String, в поля: [[Int]]) throws -> Range<Int> {
            let чтения = try прочитатьКлючи(поля, ключ)
            let ответ = try вызов(имя, ["объект",true,поля,ключ,чтения])
            guard ответ.count == 2, ответ[0] as? String == "найдено",
                  let значения = ответ[1] as? [[Int]], значения.count == 1 else { throw отказ }
            return try границы(значения[0])
        }
    }

    private static func проверитьРазметку(_ данные: Data, _ ключ: String, _ ввод: Data,
        _ правило: ПравилаСверки) throws {
        let чтение = ЧтениеСнимка(данные: данные, правило: правило)
        let отказ = чтение.отказ
        let поля = try чтение.сканировать(данные.indices, "объект")
        let диапазоны = try чтение.сканировать(чтение.поле(ключ, в: поля), "массив")
        let запрос = try ОпределениеОператора.фрагментыJSON(ввод)
        guard let ряд = запрос["1"], let записи = запрос["2"],
              try JSONDecoder().decode([[Int]].self, from: Data(ряд.utf8)) == диапазоны
        else { throw Отказ("Разметка определений расходится с объектом Git") }
        let строки = try ОпределениеОператора.фрагментыJSON(записи.utf8)
        guard строки.count == диапазоны.count else { throw отказ }
        for (номер, пара) in диапазоны.enumerated() {
            guard let строка = строки[String(номер)],
                  let адрес = try ОпределениеОператора.фрагментыJSON(строка.utf8)["0"],
                  let описание = try ОпределениеОператора.фрагментыJSON(адрес.utf8)["4"] else { throw отказ }
            let срезы = try чтение.сканировать(чтение.границы(пара), "объект")
            let вход: [Any] = [срезы, try чтение.прочитатьКлючи(срезы, ключ), try JSONSerialization.jsonObject(with: Data(описание.utf8))]
            guard try JSONDecoder().decode(Bool.self, from: чтение.результатВызова("сверить-значения-полей", вход))
            else { throw Отказ("Поля определения \(номер) расходятся с объектом Git") }
        }
    }

    // Упаковываем проверенные фрагменты без преобразования чисел и логических значений через NSNumber.
    fileprivate static func сверкаАргумента(_ план: Data, _ текст: String,
                                           _ правило: ПравилаСверки) throws -> Bool? {
        let поля = try ОпределениеОператора.фрагментыJSON(план)
        guard let контракт = поля["contract"],
              let вход = try ОпределениеОператора.фрагментыJSON(контракт.utf8)["вход"]
        else { throw Отказ("Нет контракта входа плана") }
        return try сверкаАргумента(тип: вход, текст, правило)
    }

    private static func сверкаАргумента(тип: String, _ текст: String,
                                       _ правило: ПравилаСверки) throws -> Bool? {
        _ = try ОпределениеОператора.фрагментыJSON(текст.utf8)
        func ответ(_ имя: String, _ запрос: String) throws -> Data {
            let начало = правило.замеры == nil ? nil : DispatchTime.now().uptimeNanoseconds
            let ответ = try AutomationExecutor.выполнить(правило(имя), вход: .текст(запрос))
            if let начало {
                правило.замеры?.append((имя, DispatchTime.now().uptimeNanoseconds - начало))
            }
            guard case .текст(let итог) = ответ.результат else { throw Отказ("Нет ответа правила \(имя)") }
            return Data(итог.utf8)
        }
        func элемент(_ форма: String) throws -> String {
            guard let значение = try ОпределениеОператора.фрагментыJSON(форма.utf8)["element"]
            else { throw Отказ("Нет элемента вектора") }
            return значение
        }
        let выбор = try JSONDecoder().decode(String.self, from: ответ("выбор-сверки-входа", #"{"x":\#(тип)}"#))
        let результат: Data
        switch выбор {
        case "дерево":
            guard let дерево = try ОпределениеОператора.фрагментыJSON(тип.utf8)["дерево"]
            else { throw Отказ("Нет описания дерева") }
            let поля = try ОпределениеОператора.фрагментыJSON(дерево.utf8)
            guard поля.count == 3, let формы = поля["0"], let листья = поля["1"], let цель = поля["2"]
            else { throw Отказ("Нужны формы, листья и цель") }
            let запрос = #"[ \#(формы),\#(листья),{"x":\#(текст)},\#(цель)]"#
            let имя = "обитаемость-формы"
            let ключ = Data(дерево.utf8)
            if правило.обитаемоеОписание != ключ {
                let (план, _) = try правило.снимок(имя)
                guard правило.проверяемые.insert(имя).inserted else { throw Отказ("Цикл проверки контракта") }
                defer { правило.проверяемые.remove(имя) }
                guard try сверкаАргумента(план, дерево, правило) == true
                else { throw Отказ("Не подтверждён формат описания дерева") }
                let итог = try ОпределениеОператора.фрагментыJSON(ответ(имя, дерево))
                guard let первый = итог["0"] else { throw Отказ("Нет статуса обитаемости") }
                let статус = try JSONDecoder().decode(String.self, from: Data(первый.utf8))
                guard статус == "обитаема" else { throw Отказ("Ошибка описания дерева — \(статус)") }
                правило.обитаемоеОписание = ключ
            }
            let статус = try JSONDecoder().decode(String.self, from: ответ("допуск-значения-формы", запрос))
            switch статус {
            case "допуск": return true
            case "форма-корня": return false
            default: throw Отказ("Ошибка описания дерева — \(статус)")
            }
        case "точно":
            результат = try ответ("сверка-открытого-объекта", #"[{"x":[\#(текст)]},{"x":\#(тип)}]"#)
        case "вектор":
            результат = try ответ("сверка-дерева-входа", #"[{"вектор":\#(текст)},{"x":[\#(элемент(тип))]}]"#)
        case "ряды":
            результат = try ответ("сверка-дерева-входа", #"[{"вектор":\#(текст)},{"ряды":[\#(элемент(элемент(тип)))]}]"#)
        case "не-доказано", "поля":
            func передать(_ имя: String, _ запрос: String) throws -> String {
                String(decoding: try ответ(имя, запрос), as: UTF8.self)
            }
            let контракт = #"{"x":\#(тип)}"#
            let данные = #"{"x":\#(текст)}"#
            let порядок = try передать(выбор == "поля" ? "порядок-форм-полей" : "порядок-форм-входа", контракт)
            let формы = try передать("правила-форм-входа", порядок)
            let имена: String
            if выбор == "поля" {
                let требования = try передать("требования-полей-контракта", "[\(формы),\(данные),\(контракт)]")
                имена = try передать("сверка-порядка-полей", "[\(формы),\(данные),\(требования)]")
            } else {
                имена = try передать("сверка-вложенных-форм", "[\(формы),\(данные)]")
            }
            let решение = try ответ("допуск-корневой-формы", "[\(порядок),\(имена)]")
            switch try JSONDecoder().decode(String.self, from: решение) {
            case "допуск": return true
            case "отказ": return false
            case "не-доказано": return nil
            default: throw Отказ("Неизвестный ответ проверки корневой формы")
            }
        default: throw Отказ("Неизвестный способ сверки входа")
        }
        return try JSONDecoder().decode(Bool.self, from: результат)
    }

    private static func проверитьАргумент(_ план: Data, _ текст: String) throws {
        let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
        let правила = try правилаСверки { название in
            try Data(contentsOf: цель(корень, "fuma/packages/типизация/\(название).fuma"))
        }
        guard let допуск = try сверкаАргумента(план, текст, правила)
        else { throw Отказ("Не доказана форма входа плана") }
        guard допуск else { throw Отказ("Вход не соответствует контракту плана") }
    }

    private static let стендГрафов = "Приложения/FUMA/Симуляторы/ARM64/проверить-поток-vz.sh"

    private struct СнимокВыпуска {
        let план: Data
        let выпуск: Data
        let роль: ПотокВызовов.Назначение

        init(_ имя: String, _ данные: Data, _ сборка: ОпределениеОператора,
             _ назначение: ПотокВызовов.Назначение) throws {
            план = данные
            роль = назначение
            let граф = try ОпределениеОператора.развернутьПравило(имя, данные, сборка)
            выпуск = try ОпределениеОператора.компактныйВыпуск(граф)
            let определение = try ОпределениеОператора.разобрать(выпуск)
            guard определение.идентификатор.utf8.elementsEqual(имя.utf8) else { throw Отказ("Изменилось имя выпуска " + имя) }
            try ПотокВызовов.проверитьВыпуск(выпуск, определение, назначение: роль)
        }

        func сверить(_ запись: Data, файл: URL) throws -> (Data, ОпределениеОператора) {
            let (байты, граф) = try Конструктор.разобратьВыпуск(запись)
            guard try Data(contentsOf: файл) == план,
                  try ОпределениеОператора.компактныйВыпуск(байты) == выпуск
            else { throw Отказ("Выпуск расходится со снимком " + файл.lastPathComponent) }
            if байты != выпуск {
                try ПотокВызовов.проверитьВыпуск(байты, граф, назначение: роль)
            }
            return (байты, граф)
        }

        func передать(в вход: inout Data) throws {
            guard let примеры = try ОпределениеОператора.фрагментыJSON(план)["cases"]
            else { throw Отказ("Нет примеров проверенного плана") }
            вход.append(выпуск)
            вход.append(0)
            вход.append(contentsOf: примеры.utf8)
            вход.append(0)
        }
    }

    private static func выпуск(_ имя: String, _ план: URL, назначение: ПотокВызовов.Назначение = .общий) throws -> (Data, ОпределениеОператора) {
        guard !имя.isEmpty, !имя.utf8.contains(0), !имя.contains(where: { $0.isNewline }) else { throw Отказ("Нужно имя графа") }
        let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
        let правило = try цель(корень, "fuma/packages/типизация/развернуть-правило.fuma")
        let сборка = try ОпределениеОператора.разобрать(Data(contentsOf: правило))
        let снимок = try СнимокВыпуска(имя, Data(contentsOf: план), сборка, назначение)
        let поток = try выполнить("bash", [стендГрафов, "--пакет-графов", "--validate", план.path], Data((имя + "\0").utf8))
        guard поток.last == 0 else { throw Отказ("Неполный выпуск") }
        // Сохраняем точную внешнюю запись для потребителей, привязанных к её адресу.
        let запись = try снимок.сверить(Data(поток.dropLast()), файл: план)
        var вход = Data(("--" + назначение.rawValue + "\n").utf8)
        try снимок.передать(в: &вход)
        let ответ = try выполнить("bash", [стендГрафов, "--создание", "--checked"], вход)
        guard ответ.isEmpty else { throw Отказ("Лишний вывод исполнения графа") }
        return запись
    }

    // Привязка FUMA к снимку Foundation. Нумерация массивов та же, что у
    // свернуть-массивы-дерева. Относительные адреса определяет граф.
    private static func сАдресамиМест(_ данные: Data) throws -> Data {
        let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
        let правило = try правилаСверки { имя in
            let пакет = имя == "развернуть-правило" ? "типизация" : "внимание"
            return try Data(contentsOf: цель(корень, "fuma/packages/\(пакет)/\(имя).fuma"))
        }("различить-места")
        let версия = Data(SHA256.hash(data: данные)).base64EncodedString()
        // Лишний контейнер вокруг программы изменил бы глубину допустимого входа.
        let ответ = try AutomationExecutor.выполнить(правило, вход: .текст(String(decoding: данные, as: UTF8.self)))
        let отказ = Отказ("Адрес места расходится с выпуском")
        guard case let .текст(итог) = ответ.результат,
              let правки = try JSONSerialization.jsonObject(with: Data(итог.utf8)) as? [[Any]]
        else { throw отказ }
        guard !правки.isEmpty else { return данные }
        var номер = 0, позиция = 0
        func записать(_ узел: Any) throws -> Any {
            if var поля = узел as? [String: Any] {
                for ключ in поля.keys.sorted() { поля[ключ] = try записать(поля[ключ]!) }
                return поля
            }
            guard var ряд = узел as? [Any] else { return узел }
            if позиция < правки.count {
                let запись = правки[позиция]
                guard запись.count == 3, let адрес = запись[0] as? Int, адрес >= номер else { throw отказ }
                if адрес == номер {
                    guard let поле = запись[1] as? Int, поле == 1, ряд.count == 5,
                          ряд[0] as? String == "вызвать", ряд[поле] is String,
                          let суффикс = запись[2] as? String else { throw отказ }
                    ряд[поле] = версия + суффикс
                    позиция += 1
                }
            }
            номер += 1
            return try ряд.map(записать)
        }
        let снимок = try записать(JSONSerialization.jsonObject(with: данные))
        guard позиция == правки.count else { throw отказ }
        let выпуск = try JSONSerialization.data(withJSONObject: снимок, options: [.sortedKeys, .withoutEscapingSlashes])
        _ = try ОпределениеОператора.разобрать(выпуск)
        return выпуск
    }

    private static func разобратьВыпуск(_ данные: Data) throws -> (Data, ОпределениеОператора) {
        guard !данные.isEmpty else { throw Отказ("Пустой выпуск") }
        if let граф = try? ОпределениеОператора.разобрать(данные) { return (данные, граф) }
        let компактный = try ОпределениеОператора.компактныйВыпуск(данные)
        return (компактный, try ОпределениеОператора.разобрать(компактный))
    }

    // Два прохода прежнего генератора читают один закрытый поток пар.
    private static func выпускТипизации() throws -> Data {
        let фс = FileManager.default
        let корень = URL(fileURLWithPath: фс.currentDirectoryPath).resolvingSymlinksInPath()
        let каталог = фс.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try фс.createDirectory(at: каталог, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer { try? фс.removeItem(at: каталог) }
        let пакет = "fuma/packages/типизация/"
        func снимок(_ имя: String) throws -> Data {
            try Data(contentsOf: цель(корень, пакет + имя + ".fuma"))
        }
        let правила = try правилаСверки(снимок)
        let оператор = try ОпределениеОператора.разобрать(снимок("развернуть-правило"))
        try фс.createDirectory(at: каталог.appendingPathComponent("fuma"), withIntermediateDirectories: false)
        for имя in ["выпуск-типизации.sh.inc", "реестр-типизации.json", "выпустить-правила-типов.jq",
                    "вызовы.jq", "запись.jq", "типы-интерфейса.json"] {
            let путь = "fuma/" + имя
            try Data(contentsOf: корень.appendingPathComponent(путь)).write(to: каталог.appendingPathComponent(путь), options: .withoutOverwriting)
        }
        let строки = try выполнить("bash", ["-uc", "source fuma/выпуск-типизации.sh.inc && type_rules"], каталог: каталог)
        let поток = каталог.appendingPathComponent("пары")
        try Data().write(to: поток, options: .withoutOverwriting)
        let вывод = try FileHandle(forWritingTo: поток)
        defer { try? вывод.close() }
        var маски: Data?
        for строка in String(decoding: строки, as: UTF8.self).split(separator: "\n") {
            guard let поле = строка.split(separator: "\t").first else { throw Отказ("Нужно имя правила") }
            let имя = String(поле)
            let путь = пакет + имя + ".fuma"
            let план = try снимок(имя)
            let сосед = пакет + имя + ".json"
            var сведения = stat()
            guard lstat(корень.appendingPathComponent(сосед).path, &сведения) == -1, errno == ENOENT
            else { throw Отказ("Не подтверждено отсутствие соседнего плана " + сосед) }
            try сверитьПримеры(план, правила, путь: путь, полныйПлан: true)
            let граф = try ОпределениеОператора.развернутьПравило(имя, план, оператор)
            if имя == "класс-маски" { маски = план }
            for запись in [план, граф] {
                try вывод.write(contentsOf: запись)
                try вывод.write(contentsOf: [10])
            }
        }
        try вывод.close()
        guard let маски else { throw Отказ("Нет плана проверки масок") }
        return try выполнить("bash", ["-uc", "source fuma/выпуск-типизации.sh.inc && emit_rules_after_input_check"], маски, каталог: каталог)
    }

    fileprivate static func сверитьПримеры(_ план: Data, _ правила: ПравилаСверки,
                                          путь: String, полныйПлан: Bool) throws {
        var номер = 0
        do { try сверитьПримеры(план, правила, номер: &номер, полныйПлан: полныйПлан) }
        catch { throw Отказ("\(путь), пример \(номер): \(error)") }
    }

    private static func сверитьПримеры(_ план: Data, _ правила: ПравилаСверки,
                                       номер: inout Int, полныйПлан: Bool) throws {
        let поля = try ОпределениеОператора.фрагментыJSON(план)
        guard let список = поля["cases"],
              список.trimmingCharacters(in: .whitespacesAndNewlines).first == "[" else { throw Отказ("Нет массива примеров") }
        guard let контракт = поля["contract"] else { throw Отказ("Нет контракта входа плана") }
        let описание = try ОпределениеОператора.фрагментыJSON(контракт.utf8)
        let ряд = try ОпределениеОператора.фрагментыJSON(список.utf8)
        let примеры = try (0..<ряд.count).map {
            guard let пример = ряд[String($0)] else { throw Отказ("Нет примера") }
            return try ОпределениеОператора.фрагментыJSON(пример.utf8)
        }
        if полныйПлан {
            let чтение = ЧтениеСнимка(данные: план, правило: правила)
            let ответ = try чтение.результатВызова("сверить-поля-плана", [
                Array(поля.keys), Array(описание.keys), примеры.map { Array($0.keys) }
            ])
            guard try JSONDecoder().decode(Bool.self, from: ответ)
            else { throw Отказ("Неверный состав полей плана, контракта или примеров") }
        }
        guard let тип = описание["вход"] else { throw Отказ("Нет контракта входа плана") }
        guard !примеры.isEmpty else { throw Отказ("Нет примеров") }
        for (индекс, пример) in примеры.enumerated() {
            номер = индекс + 1
            guard let вход = пример["вход"]
            else { throw Отказ("Нет входа примера") }
            guard let решение = try сверкаАргумента(тип: тип, вход, правила)
            else { throw Отказ("Не доказано") }
            guard решение else { throw Отказ("Несовпадение") }
        }
    }

    private static func связанныеПланы(контракты: Bool) throws -> Data {
        let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
        func снимок(_ путь: String) throws -> Data { try Data(contentsOf: цель(корень, путь)) }
        let правила = try правилаСверки { try снимок("fuma/packages/типизация/\($0).fuma") }
        let сборка = try ОпределениеОператора.разобрать(снимок("fuma/packages/типизация/развернуть-правило.fuma"))
        let отбор = try ОпределениеОператора.разобрать(ОпределениеОператора.развернутьПравило(
            "содержит-вызов", снимок("fuma/packages/обход-дерева/содержит-вызов.fuma"), сборка))
        let список = try выполнить("git", ["-C", корень.path, "ls-files", "-z", "--", "fuma/packages/*.fuma"])
        var поток = Data()
        struct Заголовок: Decodable {
            struct Поле: Decodable {}
            let contract: Поле?
        }
        for запись in список.split(separator: 0) {
            guard let путь = String(data: запись, encoding: .utf8) else { throw Отказ("Неверный путь Git") }
            let план = try снимок(путь)
            guard try JSONDecoder().decode(Заголовок.self, from: план).contract != nil else { continue }
            let имя = URL(fileURLWithPath: путь).deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping
            let выпуск = try ОпределениеОператора.развернутьПравило(имя, план, сборка)
            let граф = try ОпределениеОператора.компактныйВыпуск(выпуск)
            let ответ = try AutomationExecutor.выполнить(отбор, вход: .текст(String(decoding: граф, as: UTF8.self)))
            guard case .текст(let текст) = ответ.результат else { throw Отказ("Нет ответа отбора " + путь) }
            guard try JSONDecoder().decode(Bool.self, from: Data(текст.utf8)) else { continue }
            поток += Data("{\"source\":".utf8)
            поток += try JSONEncoder().encode(путь)
            поток += Data(",\"graph\":".utf8) + граф
            if контракты {
                try сверитьПримеры(план, правила, путь: путь, полныйПлан: true)
                поток += Data(",\"plan\":".utf8) + план.filter { $0 != 10 && $0 != 13 }
            }
            поток += Data("}\n".utf8)
        }
        return поток
    }

    private static func запуск(_ параметры: [String], принять: (String) -> Void, результатЗаписи: (Data) -> Void = { _ in }) throws {
        if параметры == ["проверить-операнды-выпуска", "-"] {
            let данные = try КонечныйВвод.прочитать(.standardInput, предел: ПределыИсполнения().байтовВхода)
            let граф = try ОпределениеОператора.разобрать(данные)
            func правило(_ имя: String) throws -> Data {
                try КонечныйВвод.определение(путьПравилаОперандов(имя))
            }
            try граф.проверитьОперанды(бинарная: правило("тип-бинарной-операции"),
                допуск: правило("допуск-операндов"), ветви: правило("тип-ветвей"),
                индекс: правило("совместимость-индекса-пути"))
            try FileHandle.standardOutput.write(contentsOf: Data("true".utf8))
            return
        }
        if параметры == ["проверить-допуск-выпуска", "-"] {
            let данные = try КонечныйВвод.прочитать(.standardInput, предел: ПределыИсполнения().байтовВхода)
            struct Заявка: Decodable {
                let имя: String
                let вложенные: [String]
                let отпечаток: String
                let назначение: ПотокВызовов.Назначение
            }
            let заявка = try JSONDecoder().decode(Заявка.self, from: данные)
            try ПотокВызовов.проверитьДопускВыпуска(имя: заявка.имя, вложенные: заявка.вложенные, отпечаток: заявка.отпечаток, назначение: заявка.назначение)
            try FileHandle.standardOutput.write(contentsOf: Data("true".utf8))
            return
        }
        if параметры == ["связанные-планы"] || параметры == ["связанные-планы", "--контракты"] {
            try FileHandle.standardOutput.write(contentsOf: связанныеПланы(контракты: параметры.count == 2))
            return
        }
        let сРежимом = параметры == ["передать-режим-и-план", "-"]
        let правка = сРежимом || параметры == ["передать-план-правки", "-"]
        let профильДопуска = параметры == ["допустить-снимок", "-", "--профиль"]
        let потокСнимка = правка || профильДопуска || параметры == ["допустить-снимок", "-"]
        if параметры.first == "сверить-входы" || потокСнимка {
            guard параметры.count > 1 else { throw Отказ("Нужны пути планов") }
            let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
            func источник(_ имя: String) throws -> Data {
                try Data(contentsOf: цель(корень, "fuma/packages/типизация/\(имя).fuma"))
            }
            let правила = try правилаСверки(источник)
            var ошибка = false
            let началоДопуска = профильДопуска ? DispatchTime.now().uptimeNanoseconds : nil
            if профильДопуска { правила.замеры = [] }
            for путь in параметры.dropFirst().dropLast(профильДопуска ? 1 : 0) {
                var номер = 0
                do {
                    let план: Data
                    if путь == "-", (параметры.count == 2 || профильДопуска) {
                        план = try FileHandle.standardInput.readToEnd() ?? Data()
                    } else {
                        план = try Data(contentsOf: цель(корень, путь))
                    }
                    var заголовок = Data()
                    func передатьСнимок() throws {
                        if !заголовок.isEmpty { try FileHandle.standardOutput.write(contentsOf: заголовок) }
                        try FileHandle.standardOutput.write(contentsOf: план)
                    }
                    if правка {
                        let чтение = ЧтениеСнимка(данные: план, правило: правила)
                        let имена: [String] = Array(try ОпределениеОператора.фрагментыJSON(план).keys)
                        let режим = try чтение.результатВызова("режим-контракта-плана", имена)
                        let имяРежима = try JSONDecoder().decode(String.self, from: режим)
                        if сРежимом { заголовок = Data((имяРежима + "\n").utf8) }
                        switch имяРежима {
                        case "контракт": break
                        case "шаги", "вывод":
                            // Проверка по исходному графу остаётся за исполнителем правки.
                            try передатьСнимок()
                            return
                        default: throw Отказ("Неизвестный состав полей правки")
                        }
                    }
                    try сверитьПримеры(план, правила, номер: &номер, полныйПлан: потокСнимка && !правка)
                    if let началоДопуска {
                        let запись = try данныеПрофиля(правила.замеры ?? [], всего: DispatchTime.now().uptimeNanoseconds - началоДопуска)
                        try FileHandle(fileDescriptor: 3, closeOnDealloc: false).write(contentsOf: запись)
                    }
                    if потокСнимка {
                        try передатьСнимок()
                    } else {
                        print("PASS\t\(номер)\t\(путь)")
                    }
                } catch let отказ {
                    if потокСнимка { throw отказ }
                    ошибка = true
                    print("FAIL\t\(номер)\t\(путь)\t\(отказ)")
                }
            }
            if ошибка { throw Отказ("Не все входы подтверждены") }
            return
        }
        func образецСвёртки(_ правило: (String) throws -> Data) throws -> String {
            let эталон = try правило("типизация/исполнить-место-свёртки")
            guard let образец = try ОпределениеОператора.фрагментыJSON(эталон)["contract"]
            else { throw Отказ("Нет контракта свёртки в принятом плане") }
            return образец
        }
        func выпускиПакета(_ список: [String], правило: (String) throws -> Data, источник: (String) throws -> Data,
                            назначение: (String, Data) throws -> ПотокВызовов.Назначение,
                            отчётПакета: (Data) throws -> Void) throws -> [(Data, Data)] {
            guard !список.isEmpty else { throw Отказ("Нужны пути .fuma") }
            let фс = FileManager.default
            var результат: [(Data, Data)] = []
            let сборка = try ОпределениеОператора.разобрать(правило("типизация/развернуть-правило"))
            func оператор(_ имя: String) throws -> ([Int]) throws -> String {
                let данные = try правило("сверка-результата-теста/" + имя)
                let выпуск = try ОпределениеОператора.развернутьПравило(имя, данные, сборка)
                let правило = try ОпределениеОператора.разобрать(выпуск)
                return { числа in
                    let вход = String(decoding: try JSONEncoder().encode(числа), as: UTF8.self)
                    let ответ = try AutomationExecutor.выполнить(правило, вход: .текст(вход))
                    guard case .текст(let текст) = ответ.результат else { throw Отказ("Нет ответа \(имя)") }
                    return try JSONDecoder().decode(String.self, from: Data(текст.utf8))
                }
            }
            let разбить = try оператор("разбиение-проверок")
            let связать = try оператор("связать-проверки")
            let каталог = фс.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try фс.createDirectory(at: каталог, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
            defer { try? фс.removeItem(at: каталог) }
            struct План: Decodable {
                struct Пример: Decodable {}
                let cases: [Пример]
            }
            var размеры: [Int] = [], пути: [String] = []
            var допущенные: [СнимокВыпуска] = []
            for (номер, путь) in список.enumerated() {
                let файл = URL(fileURLWithPath: путь)
                let данные = try источник(путь)
                let имя = файл.deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping
                let роль = try назначение(имя, данные)
                допущенные.append(try СнимокВыпуска(имя, данные, сборка, роль))
                let снимок = каталог.appendingPathComponent(String(номер), isDirectory: true)
                try фс.createDirectory(at: снимок, withIntermediateDirectories: false)
                let копия = снимок.appendingPathComponent(файл.lastPathComponent.precomposedStringWithCanonicalMapping)
                try данные.write(to: копия, options: .withoutOverwriting)
                размеры.append(try JSONDecoder().decode(План.self, from: данные).cases.count)
                пути.append(копия.path)
            }
            let границы = try JSONDecoder().decode([Int].self, from: Data(разбить(размеры).utf8))
            guard границы.last == пути.count else { throw Отказ("Нужно от 1 до 254 примеров в каждом плане") }
            var от = 0
            let пакеты = try границы.map { до -> (Range<Int>, String) in
                guard от < до, до <= пути.count else { throw Отказ("Неверная граница пакета") }
                let диапазон = от..<до
                let связка = try связать(Array(размеры[диапазон]))
                guard !связка.isEmpty else { throw Отказ("Нет выпуска связки") }
                от = до
                return (диапазон, связка)
            }
            let стенд = [стендГрафов, "--пакет-графов"]
            // Сначала проверяем все группы. Независимый выпуск служит только для сверки.
            for (диапазон, _) in пакеты {
                let вход = входПакета(пути[диапазон], "")
                let поток = try выполнить("bash", стенд + ["--validate"] + пути[диапазон], вход)
                let записи = поток.split(separator: 0, omittingEmptySubsequences: false)
                guard записи.count == диапазон.count + 1, записи.last?.isEmpty == true
                else { throw Отказ("Неполный поток выпусков") }
                for (индекс, запись) in zip(диапазон, записи.dropLast()) {
                    let копия = URL(fileURLWithPath: пути[индекс])
                    let снимок = допущенные[индекс]
                    _ = try снимок.сверить(Data(запись), файл: копия)
                    результат.append((снимок.план, снимок.выпуск))
                }
            }
            var начало = 1
            for (номер, пакет) in пакеты.enumerated() {
                let (диапазон, связка) = пакет
                var отчёт = "Пакет \(номер + 1)/\(пакеты.count)\n"
                var код = 1
                var вход = Data()
                for индекс in диапазон {
                    try допущенные[индекс].передать(в: &вход)
                    let число = размеры[индекс]
                    отчёт += "\(начало)…\(начало + число - 1) \(список[индекс]) (код \(код)…\(код + число - 1))\n"
                    начало += число
                    код += число
                }
                вход.append(contentsOf: связка.utf8)
                try отчётПакета(Data(отчёт.utf8))
                let ответ = try выполнить("bash", стенд + ["--checked"] + пути[диапазон], вход)
                guard ответ.isEmpty else { throw Отказ("Лишний вывод исполнения пакета") }
            }
            return результат
        }
        if параметры.first == "проверить-пакет" || параметры.first == "проверить-снимки" {
            let снимки = параметры.first == "проверить-снимки"
            let список = Array(параметры.dropFirst(снимки ? 2 : 1))
            guard !список.isEmpty else { throw Отказ("Нужны пути .fuma") }
            let корень = URL(fileURLWithPath: снимки ? параметры[1] : FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
            func правилоСнимка(_ имя: String) throws -> Data {
                try Data(contentsOf: цель(корень, "fuma/packages/" + имя + ".fuma"))
            }
            let образец = try образецСвёртки(правилоСнимка)
            _ = try выпускиПакета(список, правило: правилоСнимка, источник: { путь in
                try Data(contentsOf: цель(корень, путь))
            }, назначение: { _, данные in
                let контракт = try ОпределениеОператора.фрагментыJSON(данные)["contract"] ?? "{}"
                return try ПотокВызовов.назначениеПлана(контракт, образец: образец, запрос: .общий)
            }) { try FileHandle.standardOutput.write(contentsOf: $0) }
            return
        }
        if параметры.first == "проверить-пару" {
            guard параметры.count == 3 else { throw Отказ("Нужны два пути .fuma") }
            let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
            let начальный = try цель(корень, "fuma/packages/типизация/развернуть-правило.fuma")
            let сборка = try ОпределениеОператора.разобрать(Data(contentsOf: начальный))
            func поля(_ текст: String) throws -> [String: String] {
                try ОпределениеОператора.фрагментыJSON(текст.utf8)
            }
            func прочесть(_ путь: String) throws -> (String, String, [[String]]) {
                let файл = try цель(корень, путь)
                let данные = try Data(contentsOf: файл)
                let план = try ОпределениеОператора.фрагментыJSON(данные)
                guard Set(план.keys) == ["contract","create","result","cases"],
                      let контракт = план["contract"], let список = план["cases"],
                      список.trimmingCharacters(in: .whitespacesAndNewlines).first == "[" else { throw Отказ("Нужен план без вложенных определений " + путь) }
                let примеры = try поля(список)
                let пары = try (0..<примеры.count).map { номер -> [String] in
                    let пример = try поля(примеры[String(номер)] ?? "")
                    guard пример.count == 2, let вход = пример["вход"], let итог = пример["ожидание"]
                    else { throw Отказ("Нужны вход и ожидание " + путь) }
                    return [вход, итог]
                }
                let выпуск = try ОпределениеОператора.развернутьПравило(файл.deletingPathExtension().lastPathComponent, данные, сборка)
                let документ = try ОпределениеОператора.фрагментыJSON(выпуск)
                guard let шаги = документ["шаги"], let шаг = try поля(шаги)["0"],
                      let аргументы = try поля(шаг)["аргументы"], let граф = try поля(аргументы)["граф"],
                      !пары.isEmpty else { throw Отказ("Нет графа или примеров " + путь) }
                return (контракт, граф, пары)
            }
            let а = try прочесть(параметры[1]), б = try прочесть(параметры[2])
            let контракт = try поля(а.0)
            let второй = try поля(б.0)
            guard контракт.count == 2, второй.count == 2,
                  контракт.allSatisfy({ второй[$0.key]?.trimmingCharacters(in: .whitespacesAndNewlines).utf8.elementsEqual($0.value.trimmingCharacters(in: .whitespacesAndNewlines).utf8) == true }),
                  let вход = контракт["вход"], let выход = контракт["выход"],
                  а.2.count + б.2.count <= 254 else { throw Отказ("Нужны одинаковые контракты и до 254 примеров") }
            func вид(_ поле: String) throws -> String {
                let описание = поле.trimmingCharacters(in: .whitespacesAndNewlines)
                if описание.first == "[", let тип = try поля(описание)["0"] { return тип }
                guard описание.first == "\"" else { throw Отказ("Нужен явный тип") }
                return описание
            }
            let источник = try цель(корень, "fuma/packages/сверка-результата-теста/пакет-пары.fuma")
            let пакет = try ОпределениеОператора.развернутьПравило("пакет-пары", Data(contentsOf: источник), сборка)
            let ввод: [Any] = try [вход, выход, вид(вход), вид(выход), а.1, б.1, а.2, б.2]
            let байты = try JSONSerialization.data(withJSONObject: ввод, options: [.withoutEscapingSlashes])
            let ответ = try AutomationExecutor.выполнить(ОпределениеОператора.разобрать(пакет), вход: .текст(String(decoding: байты, as: UTF8.self)))
            guard case .текст(let текст) = ответ.результат else { throw Отказ("Нет плана пары") }
            let план = try JSONDecoder().decode(String.self, from: Data(текст.utf8))
            print("1…\(а.2.count) \(параметры[1]), \(а.2.count + 1)…\(а.2.count + б.2.count) \(параметры[2])")
            _ = try выпускСнимка("проверка-пары", Data(план.utf8))
            return
        }
        if параметры.first == "развернуть-исходник" || параметры.first == "сверить-ресурс" {
            let сверка = параметры.first == "сверить-ресурс"
            let безВМ = !сверка && параметры.last == "--без-вм"
            guard параметры.count == (сверка || безВМ ? 3 : 2) else { throw Отказ("Нужен путь исходника и при сверке путь ресурса") }
            let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
            let файл = try цель(корень, параметры[1])
            let данные = try Data(contentsOf: файл)
            let выпуск: Data
            if (try? ОпределениеОператора.разобрать(данные)) != nil {
                выпуск = данные
            } else {
                let путь = try цель(корень, "fuma/packages/типизация/развернуть-правило.fuma")
                let оператор = try ОпределениеОператора.разобрать(Data(contentsOf: путь))
                let имя = файл.deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping
                выпуск = try ОпределениеОператора.развернутьПравило(имя, данные, оператор)
            }
            if сверка {
                let ресурс = try Data(contentsOf: URL(fileURLWithPath: параметры[2]))
                guard try ОпределениеОператора.компактныйВыпуск(выпуск) == ОпределениеОператора.компактныйВыпуск(ресурс)
                else { throw Отказ("Ресурс отличается от выпуска " + параметры[1]) }
            } else {
                try FileHandle.standardOutput.write(contentsOf: выпуск)
            }
            return
        }
        if параметры == ["выпустить-типизацию"] {
            try FileHandle.standardOutput.write(contentsOf: выпускТипизации())
            return
        }
        let серия = параметры.first == "серия-по-индексу"
        // Только внутри команды. Контракт каждого входа проверяется до повторного обращения.
        var выпуски: [Data: (Data, (Data, ОпределениеОператора))] = [:]
        func исполнитьВвод(_ имя: String, _ снимок: Data, _ ввод: Data?, поток: ПотокВызовов? = nil,
                           адресовать: Bool = false, назначение: ПотокВызовов.Назначение = .общий) throws -> Data {
            guard let ввод,
                  let текст = String(data: ввод, encoding: .utf8), !текст.isEmpty
            else { throw Отказ("Нужен вход UTF-8") }
            try проверитьАргумент(снимок, текст)
            let (данные, граф): (Data, ОпределениеОператора)
            let ключ = Data(имя.utf8)
            if let выпуск = выпуски[ключ], выпуск.0 == снимок {
                (данные, граф) = выпуск.1
            } else {
                (данные, граф) = try выпускСнимка(имя, снимок, назначение: назначение)
                if серия { выпуски[ключ] = (снимок, (данные, граф)) }
            }
            let ответ: НаблюдениеОператора
            if let поток {
                ответ = try поток.выполнить(адресовать ? сАдресамиМест(данные) : данные, вход: .текст(текст),
                    канал: FileHandle(fileDescriptor: 3, closeOnDealloc: false), назначение: назначение) { правило in
                    try КонечныйВвод.определение(путьПравилаОперандов(правило))
                }
            } else {
                try ПотокВызовов.проверитьВыпуск(данные, граф, назначение: назначение)
                ответ = try AutomationExecutor.выполнить(граф, вход: .текст(текст))
            }
            guard case let .текст(итог) = ответ.результат else { throw Отказ("Нет текстового результата плана") }
            return Data(итог.utf8)
        }
        if параметры.first == "сверить-срез" {
            guard параметры.count == 6, let от = Int(параметры[3]), let до = Int(параметры[4]), от < до
            else { throw Отказ("fum-konstruktor сверить-срез снимок SHA256-base64 начало конец копия") }
            let читать = try читательСреза(Data(contentsOf: URL(fileURLWithPath: параметры[1])), параметры[2])
            let срез = try читать(от..<до, Data(contentsOf: URL(fileURLWithPath: параметры[5])))
            try FileHandle.standardOutput.write(contentsOf: срез)
            return
        }
        let сравнение = параметры.first == "сравнить-ключи"
        let сохранитьИндекс = параметры.first == "сохранить-индекс-полей"
        let повторитьИндекс = параметры.first == "повторить-индекс-полей"
        let создатьКлючи = параметры.first == "создать-индекс-документа"
        let искатьКлючи = серия || параметры.first == "поиск-по-индексу"
        let отдельно = создатьКлючи || искатьКлючи
        let поиск = параметры.first == "поиск-полей" || сравнение || сохранитьИндекс || повторитьИндекс || отдельно
        if параметры == ["вход-nfc"] || поиск {
            let сохранитьВыпуски = серия && параметры.count == 8 && параметры[5] == "--сохранить-выпуски"
            let читатьВыпуски = серия && параметры.count == 9 && параметры[5] == "--повторить-выпуски"
            guard !поиск || сохранитьВыпуски || читатьВыпуски || параметры.count == ((повторитьИндекс || искатьКлючи) ? 5 : сохранитьИндекс ? 4 : 3) else {
                if серия { throw Отказ("серия-по-индексу режим массив массивов имён JSON файл адрес [--сохранить-выпуски файл среда | --повторить-выпуски файл среда адрес]") }
                if отдельно { throw Отказ("создать-индекс-документа режим файл или поиск-по-индексу режим имена JSON файл адрес") }
                if сохранитьИндекс || повторитьИндекс { throw Отказ("Нужны режим, имена JSON, файл и при повторе адрес") }
                throw Отказ(сравнение ? "сравнить-ключи режим пара-имён-JSON" : "поиск-полей режим массив-имён-JSON < документ")
            }
            // Адаптер UTF-8 и закреплённого файла. Все преобразования Unicode выполняет граф FUMA.
            let файл = URL(fileURLWithPath: "fuma/packages/правила-unicode/таблицы.json")
            let снимок = try Data(contentsOf: файл)
            let (версия, суффикс) = try ПрофильГрафемFUMA.разделыNFC(снимок)
            let ввод = try сравнение ? Data("{}".utf8) : КонечныйВвод.прочитать(.standardInput, предел: ПределыИсполнения().байтовВхода)
            if поиск {
                guard ввод.count <= ПределыИсполнения().байтовВхода else { throw Отказ("Превышен размер входа FUMA") }
                // На границе хоста документ остаётся байтами. Массив сохраняет порядок и повторы запросов.
                let группы = try серия ? JSONDecoder().decode([[String]].self, from: Data(параметры[2].utf8)) : []
                guard !серия || !группы.isEmpty else { throw Отказ("Нужна непустая серия запросов") }
                let имена = try (создатьКлючи || серия) ? [] : JSONDecoder().decode([String].self, from: Data(параметры[2].utf8))
                func json<T: Encodable>(_ значение: T) throws -> String {
                    String(decoding: try JSONEncoder().encode(значение), as: UTF8.self)
                }
                func вводГруппы(_ имена: [String]) throws -> String {
                    let запрос = try "[\(json(параметры[1])),\(json(Array(искатьКлючи ? Data("{}".utf8) : ввод))),\(json(имена))]"
                    guard запрос.utf8.count <= ПределыИсполнения().байтовВхода else { throw Отказ("Превышен размер входа FUMA") }
                    return запрос
                }
                let запрос = try серия ? "" : вводГруппы(имена)
                let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
                func план(_ имя: String) throws -> Data {
                    try Data(contentsOf: цель(корень, "fuma/packages/типизация/\(имя).fuma"))
                }
                let проекция = "равенство-пары-ключей"
                let первый = "подготовить-поиск-полей"
                let второй = "завершить-поиск-полей"
                let начало = try план(первый)
                let конец = try план(второй)
                let повтор = "повтор-индекса-полей"
                let привязка = try (сохранитьИндекс || повторитьИндекс) ? план(повтор) : Data()
                let подготовка = "ключи-отдельного-индекса"
                let соединение = "запрос-к-индексу-полей"
                let подготовитель = try отдельно ? план(подготовка) : Data()
                let связка = try отдельно ? план(соединение) : Data()
                let основание: String
                if отдельно {
                    let сборка = try json([начало, подготовитель, конец].map(адресБайтов))
                    основание = try json([параметры[1], адресБайтов(ввод), адресБайтов(Data(сборка.utf8)),
                        адресБайтов(снимок), адресБайтов(связка), "документ.1"])
                } else {
                    основание = try (сохранитьИндекс || повторитьИндекс)
                        ? json([параметры[1]] + [Data(запрос.utf8), начало, конец, снимок, привязка].map(адресБайтов)) : ""
                }
                func прочитатьЗапись() throws -> String {
                    let поток = try FileHandle(forReadingFrom: URL(fileURLWithPath: параметры[3]))
                    defer { try? поток.close() }
                    let запись = try КонечныйВвод.прочитать(поток, предел: ПределыИсполнения().байтовВхода - основание.utf8.count - 3)
                    guard адресБайтов(запись) == параметры[4] else { throw Отказ("Адрес индекса не совпал") }
                    return String(decoding: запись, as: UTF8.self)
                }
                let запись = try (повторитьИндекс || искатьКлючи) ? прочитатьЗапись() : ""
                var подтверждения: [[String]] = []
                if сохранитьВыпуски || читатьВыпуски {
                    // Полный адрес среды проверки поставляет вызывающий процесс.
                    guard let среда = Data(base64Encoded: параметры[7]), среда.count == SHA256.Digest.byteCount else {
                        throw Отказ("Нужен адрес среды проверки SHA256-base64")
                    }
                    let путь = URL(fileURLWithPath: CommandLine.arguments[0]).resolvingSymlinksInPath()
                    let исполнитель = адресБайтов(try Data(contentsOf: путь))
                    let сборка = try план("развернуть-правило")
                    let проверка = try план("повтор-проверенного-выпуска")
                    let развёртка = try ОпределениеОператора.разобрать(сборка)
                    let правило = try правилаСверки { имя in
                        имя == "развернуть-правило" ? сборка : проверка
                    }("повтор-проверенного-выпуска")
                    let средства = адресБайтов(Data(try json([среда, сборка, проверка].map(адресБайтов)).utf8))
                    let профиль = адресБайтов(Data(try json([параметры[1], адресБайтов(снимок)]).utf8))
                    let планы = [(первый, начало), (подготовка, подготовитель), (соединение, связка), (второй, конец)]
                    var прежние: [[String]] = []
                    if читатьВыпуски {
                        let поток = try FileHandle(forReadingFrom: URL(fileURLWithPath: параметры[6]))
                        defer { try? поток.close() }
                        let данные = try КонечныйВвод.прочитать(поток, предел: ПределыИсполнения().байтовВхода)
                        guard адресБайтов(данные) == параметры[8] else { throw Отказ("Адрес подтверждений не совпал") }
                        прежние = try JSONDecoder().decode([[String]].self, from: данные)
                        guard прежние.count == планы.count else { throw Отказ("Неполный набор подтверждений") }
                    }
                    for (номер, пара) in планы.enumerated() {
                        let (имя, исходник) = пара
                        let ключ = Data(имя.utf8)
                        let граф = try ОпределениеОператора.развернутьПравило(имя, исходник, развёртка)
                        let выпуск = try ОпределениеОператора.компактныйВыпуск(граф)
                        let сейчас = [адресБайтов(ключ), адресБайтов(исходник), адресБайтов(выпуск), профиль, средства, исполнитель]
                        if сохранитьВыпуски {
                            let проверенный = try выпускСнимка(имя, исходник).0
                            guard try ОпределениеОператора.компактныйВыпуск(проверенный) == выпуск else {
                                throw Отказ("Выпуск расходится с исходником")
                            }
                            подтверждения.append(сейчас)
                        } else {
                            let ранее = прежние[номер]
                            guard ранее.count == сейчас.count else { throw Отказ("Неверная форма подтверждения") }
                            let вход = try JSONSerialization.data(withJSONObject: [сейчас, ранее, true, сейчас[2] == ранее[2]] as [Any])
                            let ответ = try AutomationExecutor.выполнить(правило, вход: .текст(String(decoding: вход, as: UTF8.self)))
                            guard case .текст("true") = ответ.результат else { throw Отказ("Основание выпуска изменилось") }
                        }
                        выпуски[ключ] = (исходник, (выпуск, try ОпределениеОператора.разобрать(выпуск)))
                    }
                }
                if повторитьИндекс {
                    let вход = Data("[\(основание),\(запись)]".utf8)
                    let ответ = try исполнитьВвод(повтор, привязка, вход)
                    try FileHandle.standardOutput.write(contentsOf: ответ)
                    return
                }
                func подготовить(_ запрос: String) throws -> Data {
                    let срезы = try исполнитьВвод(первый, начало, Data(запрос.utf8))
                    let пакет = "[\(String(decoding: срезы, as: UTF8.self))\(суффикс)"
                    guard пакет.utf8.count <= ПределыИсполнения().байтовВхода else { throw Отказ("Превышен размер входа FUMA") }
                    return try исполнитьВвод(отдельно ? подготовка : второй, отдельно ? подготовитель : конец, Data(пакет.utf8))
                }
                if искатьКлючи {
                    func найти(_ запрос: String) throws -> Data {
                        let вычислено = try подготовить(запрос)
                        let вход = Data("[\(основание),\(запись),\(String(decoding: вычислено, as: UTF8.self))]".utf8)
                        guard вход.count <= ПределыИсполнения().байтовВхода else { throw Отказ("Индекс и запрос не помещаются во вход FUMA") }
                        let ряд = try исполнитьВвод(соединение, связка, вход)
                        let завершение = Data("[\(String(decoding: ряд, as: UTF8.self)),[],[],[]]".utf8)
                        guard завершение.count <= ПределыИсполнения().байтовВхода else { throw Отказ("Ряд ключей не помещается во вход FUMA") }
                        let ответ = try исполнитьВвод(второй, конец, завершение)
                        return ответ
                    }
                    if серия {
                        var вывод = Data("[".utf8)
                        for (номер, имена) in группы.enumerated() {
                            let ответ = try найти(вводГруппы(имена))
                            if номер > 0 { вывод.append(contentsOf: ",".utf8) }
                            вывод.append(ответ)
                            guard вывод.count < ПределыИсполнения().байтовВхода else { throw Отказ("Серия ответов не помещается во вход FUMA") }
                        }
                        вывод.append(contentsOf: "]".utf8)
                        if сохранитьВыпуски {
                            let данные = try JSONEncoder().encode(подтверждения)
                            let файл = URL(fileURLWithPath: параметры[6])
                            try данные.write(to: файл, options: .withoutOverwriting)
                            guard try Data(contentsOf: файл) == данные else { throw Отказ("Подтверждения изменены") }
                            try FileHandle.standardError.write(contentsOf: Data((адресБайтов(данные) + "\n").utf8))
                        }
                        try FileHandle.standardOutput.write(contentsOf: вывод)
                    } else {
                        try FileHandle.standardOutput.write(contentsOf: найти(запрос))
                    }
                    return
                }
                let вычислено = try подготовить(запрос)
                if сохранитьИндекс || создатьКлючи {
                    let результат = вычислено
                    let запись = Data("[\(основание),\(String(decoding: результат, as: UTF8.self))]".utf8)
                    guard запись.count + основание.utf8.count + 3 <= ПределыИсполнения().байтовВхода else {
                        throw Отказ("Снимок не помещается во вход повторного обращения")
                    }
                    let место = URL(fileURLWithPath: параметры[создатьКлючи ? 2 : 3])
                    try запись.write(to: место, options: .withoutOverwriting)
                    guard try Data(contentsOf: место) == запись else { throw Отказ("Снимок не подтверждён") }
                    print(адресБайтов(запись))
                    return
                }
                let ответ = try сравнение ? исполнитьВвод(проекция, план(проекция), вычислено) : вычислено
                try FileHandle.standardOutput.write(contentsOf: ответ)
                return
            }
            // Начальный U+FEFF принадлежит ключу. Обратная сверка исключает замену ошибочных байтов.
            let строка = String(decoding: ввод, as: UTF8.self)
            guard строка.utf8.elementsEqual(ввод) else { throw Отказ("Нужен корректный UTF-8") }
            let коды = try JSONEncoder().encode(строка.unicodeScalars.map(\.value))
            let данные = Data("[\(версия),\(String(decoding: коды, as: UTF8.self))\(суффикс)".utf8)
            guard данные.count <= ПределыИсполнения().байтовВхода else { throw Отказ("Превышен размер входа FUMA") }
            try FileHandle.standardOutput.write(contentsOf: данные)
            return
        }
        if параметры.first == "исполнить-с-ветвями" {
            guard параметры.count >= 4 else { throw Отказ("исполнить-с-ветвями определение ветвь.fuma ветвь.fuma …") }
            let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
            let правило = try правилаСверки { try Data(contentsOf: цель(корень, "fuma/packages/типизация/\($0).fuma")) }
            let выбор = try правило("единственная-ветвь-по-типу")
            let источник = try ОпределениеОператора.разобрать(Data(contentsOf: URL(fileURLWithPath: параметры[1])))
            let ветви = try параметры.dropFirst(2).map { путь -> (Data, ОпределениеОператора) in
                let файл = URL(fileURLWithPath: путь)
                let снимок = try Data(contentsOf: файл)
                return (снимок, try выпускПлана(файл.deletingPathExtension().lastPathComponent, снимок).1)
            }
            guard let данные = try FileHandle.standardInput.readToEnd().flatMap({ String(data: $0, encoding: .utf8) })
            else { throw Отказ("Нужен вход UTF-8") }
            func передать(_ граф: ОпределениеОператора, _ ввод: String) throws -> String {
                let ответ = try AutomationExecutor.выполнить(граф, вход: .текст(ввод))
                guard case .текст(let итог) = ответ.результат else { throw Отказ("Нет текстового ответа") }
                return итог
            }
            let результат = try передать(источник, данные)
            let проверки = try ветви.map { try сверкаАргумента($0.0, результат, правило) }
            let запрос = String(decoding: try JSONEncoder().encode(проверки), as: UTF8.self)
            let ответ = try передать(выбор, запрос)
            let номера = try JSONDecoder().decode([Int].self, from: Data(ответ.utf8))
            guard номера.count == 1, let номер = номера.first, ветви.indices.contains(номер)
            else { throw Отказ("Не доказана единственная ветвь результата") }
            let итог = try передать(ветви[номер].1, результат)
            try FileHandle.standardOutput.write(contentsOf: Data(итог.utf8))
            return
        }
        if параметры.first == "соединить-планы" {
            guard параметры.count == 3 else { throw Отказ("соединить-планы первый.fuma второй.fuma") }
            // В привязке остаются чтение снимков и передача фрагментов JSON без перекодирования ключей.
            func часть(_ путь: String, _ конец: String) throws -> (тип: String, шаг: String, определения: [String]) {
                let файл = URL(fileURLWithPath: путь)
                let снимок = try Data(contentsOf: файл)
                let имя = файл.deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping
                let (данные, выпуск) = try выпускПлана(имя, снимок)
                let поля = try ОпределениеОператора.фрагментыJSON(данные)
                guard выпуск.правила.isEmpty, выпуск.шаги.count == 1,
                      let контракт = try ОпределениеОператора.фрагментыJSON(снимок)["contract"],
                      let тип = try ОпределениеОператора.фрагментыJSON(контракт.utf8)[конец],
                      let шаги = поля["шаги"], let шаг = try ОпределениеОператора.фрагментыJSON(шаги.utf8)["0"],
                      let вложенные = поля["определения"] else { throw Отказ("Нужен выпуск одного шага с контрактом") }
                let части = try ОпределениеОператора.фрагментыJSON(вложенные.utf8)
                return (тип, шаг, try (0..<части.count).map {
                    guard let запись = части[String($0)] else { throw Отказ("Нарушена нумерация определений") }
                    return запись
                })
            }
            let а = try часть(параметры[1], "выход")
            let б = try часть(параметры[2], "вход")
            let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
            let правило = try правилаСверки { try Data(contentsOf: цель(корень, "fuma/packages/типизация/\($0).fuma")) }
            func строка(_ текст: String) throws -> String { String(decoding: try JSONEncoder().encode(текст), as: UTF8.self) }
            let список = (а.определения + б.определения).joined(separator: ",")
            let вход = try "[[\(а.тип)],[\(б.тип)],\(строка(список)),\(строка(а.шаг)),\(строка(б.шаг))]"
            let ответ = try AutomationExecutor.выполнить(правило("соединить-выпуски-планов"), вход: .текст(вход))
            guard case .текст(let json) = ответ.результат else { throw Отказ("Нет ответа сборщика") }
            let текст = try JSONDecoder().decode(String.self, from: Data(json.utf8))
            guard !текст.isEmpty else { throw Отказ("Не совпадают выход первого плана и вход второго") }
            let (связь, _) = try разобратьВыпуск(Data(текст.utf8))
            try FileHandle.standardOutput.write(contentsOf: связь)
            return
        }
        let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
        // Git и точные фрагменты файла остаются на границе платформы.
        // Область действия и обязательные адреса задаёт принятая программа FUMA.
        var опорыПримеров: ОпределениеОператора?
        let изВыпуска = параметры.first == "проверить-вызовы-свёртки"
        let поОдному = изВыпуска && параметры.dropFirst().elementsEqual(["--по-одному", "--профиль"])
        let профиль = поОдному || (изВыпуска && параметры.count == 2 && параметры[1] == "--профиль")
        let старт = профиль ? DispatchTime.now().uptimeNanoseconds : nil
        var замеры: [(String, UInt64)] = []
        let покрытие = изВыпуска || параметры.first == "проверить-покрытие-свёртки"
        var версияПравил: String?
        func источникПравила(_ название: String) throws -> Data {
            if версияПравил == nil {
                let oid = try выполнить("git", ["-C", корень.path, "rev-parse", "--verify", "HEAD^{commit}"])
                версияПравил = String(decoding: oid, as: UTF8.self).trimmingCharacters(in: .newlines)
            }
            guard let версияПравил, !версияПравил.isEmpty else { throw Отказ("Нет версии правил") }
            return try выполнить("git", ["-C", корень.path, "--literal-pathspecs", "cat-file", "blob",
                версияПравил + ":fuma/packages/" + название + ".fuma"])
        }
        var опорыКорня: (контракт: String, адреса: [String])?
        func адресаПримеров(_ поля: [String: String]) throws -> [String] {
            guard let список = поля["cases"], список.first == "[" else { throw Отказ("Нет массива обязательных примеров") }
            return try ОпределениеОператора.фрагментыJSON(список.utf8).values.map { пример in
                адресБайтов(try ОпределениеОператора.компактноеЗначениеJSON(Data(пример.utf8)))
            }
        }
        func сверитьОпоры(_ исходныйПуть: String, _ данные: Data,
                          запрос: ПотокВызовов.Назначение = .общий) throws -> ПотокВызовов.Назначение {
            if опорыПримеров == nil {
                let сборка = try ОпределениеОператора.разобрать(источникПравила("типизация/развернуть-правило"))
                let план = try источникПравила("конструктор/обязательные-примеры")
                опорыПримеров = try ОпределениеОператора.разобрать(
                    ОпределениеОператора.развернутьПравило("обязательные-примеры", план, сборка))
            }
            guard let опорыПримеров else { throw Отказ("Нет правила обязательных примеров") }
            let поля = try ОпределениеОператора.фрагментыJSON(данные)
            let образец = try образецСвёртки(источникПравила)
            let контракт = поля["contract"] ?? "{}"
            let роль = try ПотокВызовов.назначениеПлана(контракт, образец: образец, запрос: запрос)
            if опорыКорня == nil {
                let корень = try ОпределениеОператора.фрагментыJSON(источникПравила("типизация/исполнить-корень-экстремума"))
                guard let форма = корень["contract"] else { throw Отказ("Нет контракта экстремума") }
                опорыКорня = (форма, try адресаПримеров(корень))
            }
            guard let опорыКорня else { throw Отказ("Нет опор экстремума") }
            let путь = исходныйПуть.precomposedStringWithCanonicalMapping
            func текст<T: Encodable>(_ значение: T) throws -> String {
                String(decoding: try JSONEncoder().encode(значение), as: UTF8.self)
            }
            func допущено(_ адреса: [String]) throws -> Bool {
                let ввод = try [текст(путь), текст(адреса), контракт, опорыКорня.контракт,
                                текст(опорыКорня.адреса), текст(роль.rawValue)].joined(separator: ",")
                let ответ = try AutomationExecutor.выполнить(опорыПримеров, вход: .текст("[\(ввод)]"))
                switch ответ.результат {
                case .текст("true"): return true
                case .текст("false"): return false
                default: throw Отказ("Нет решения об обязательных примерах")
                }
            }
            if try допущено([]) { return роль }
            let адреса = try адресаПримеров(поля)
            guard try допущено(адреса) else { throw Отказ("Не пройдена проверка имени, контракта и обязательных примеров плана " + путь) }
            return роль
        }
        func проверенныйВыпуск(_ имя: String, _ снимок: Data, _ роль: ПотокВызовов.Назначение,
                               _ адресовать: Bool) throws -> Data {
            let начало = профиль ? DispatchTime.now().uptimeNanoseconds : nil
            let (данные, граф) = try выпускПлана(имя, снимок, назначение: роль)
            let итог = try адресовать ? сАдресамиМест(данные) : данные
            try ПотокВызовов.проверитьВыпуск(итог, граф, назначение: роль)
            if let начало {
                замеры.append((имя, DispatchTime.now().uptimeNanoseconds - начало))
            }
            return итог
        }
        let проверятьПару = параметры.first == "проверить-выпущенную-пару"
        if покрытие || проверятьПару || параметры.first == "снимок-выпущенной-пары" {
            let автоматически = изВыпуска && (параметры.count == 1 || профиль)
            guard автоматически || (проверятьПару ? параметры.count >= 6 : параметры.count == 3) else {
                throw Отказ(проверятьПару ? "Нужны два пути планов, граф приёма и цепочка графов"
                    : "Нужны только два пути планов")
            }
            func проверитьПлан(_ имя: String, _ снимок: Data) throws {
                let роль = try сверитьОпоры(имя, снимок)
                _ = try проверенныйВыпуск(имя, снимок, роль, false)
            }
            func прочитатьПару() throws -> Data {
                try снимокПары(параметры[1], параметры[2], проверить: проверитьПлан)
            }
            if !покрытие {
                let пара = try прочитатьПару()
                if проверятьПару {
                    let ответ = try КонечныйВвод.исполнитьСоСнимком(
                        .standardInput, пути: Array(параметры.dropFirst(4)), проверка: параметры[3]
                    ) { пара }
                    try FileHandle.standardOutput.write(contentsOf: Data((ответ + "\n").utf8))
                } else {
                    try FileHandle.standardOutput.write(contentsOf: пара)
                }
                return
            } else {
                func загрузить(_ имя: String) throws -> ОпределениеОператора {
                    let план = try источникПравила("типизация/" + имя)
                    let роль = try сверитьОпоры(имя, план)
                    return try ОпределениеОператора.разобрать(проверенныйВыпуск(имя, план, роль, false))
                }
                let пара: Data
                if автоматически {
                    let правило = try загрузить("планы-диагностики-свёртки")
                    let план = try источникПравила("типизация/исполнить-место-свёртки")
                    let итог = try AutomationExecutor.выполнить(правило, вход: .текст(КонечныйВвод.входДиагностики(план)))
                    guard case .текст(let текст) = итог.результат else { throw Отказ("Нет диагностических планов") }
                    пара = try диагностическаяПара(текст, проверить: проверитьПлан)
                } else {
                    пара = try прочитатьПару()
                }
                func таблица() throws -> Data {
                    guard изВыпуска else { return try КонечныйВвод.прочитать(.standardInput, предел: 262_144) }
                    let имя = "исполнить-место-свёртки"
                    let план = try источникПравила("типизация/" + имя)
                    let роль = try сверитьОпоры(имя, план, запрос: .местоСвёртки)
                    let выпуск = try проверенныйВыпуск(имя, план, роль, false)
                    let граница = try загрузить("граница-слияния")
                    let доСледов = профиль ? DispatchTime.now().uptimeNanoseconds : nil
                    try сверитьСледы(план, выпуск: выпуск, граница: граница)
                    if let доСледов { замеры.append(("свежие-следы", DispatchTime.now().uptimeNanoseconds - доСледов)) }
                    let доГостя = DispatchTime.now().uptimeNanoseconds
                    try ПакетСледов.сверить(план, выпуск: выпуск, корень: корень, поОдному: поОдному, читать: источникПравила)
                    if профиль { замеры.append(("следы-Apple-VM", DispatchTime.now().uptimeNanoseconds - доГостя)) }
                    let сверка = try загрузить("сверить-таблицу-тел-выпуска")
                    let набор = try загрузить("проверить-набор-контрактов")
                    return try таблицаВыпуска(выпуск, план: план, читать: { имена in
                        let начало = профиль ? DispatchTime.now().uptimeNanoseconds : nil
                        let пары = try выпускиПакета(имена.map { $0 + ".fuma" }, правило: источникПравила, источник: { путь in
                            try источникПравила("типизация/" + String(путь.dropLast(5)))
                        }, назначение: { имя, данные in
                            try сверитьОпоры(имя, данные)
                        }, отчётПакета: { _ in })
                        if let начало {
                            замеры.append(("пакет-тел-свёртки", DispatchTime.now().uptimeNanoseconds - начало))
                        }
                        return пары
                    }) { таблица, источники in
                        let итог = try AutomationExecutor.выполнить(сверка, вход: .текст(таблица))
                        guard case .текст("true") = итог.результат else { throw Отказ("Таблица не подтверждена") }
                        let тела = try AutomationExecutor.выполнить(набор, вход: .текст(источники))
                        guard case .текст("true") = тела.результат else { throw Отказ("Не подтверждены тела определений") }
                    }
                }
                let ответ = try КонечныйВвод.исполнитьСоСнимком(
                    источник: таблица, пути: ["ответы-ветвей-всех-тел", "дополнить-ответы-парой",
                        "дополнить-ответы-областью", "дополнить-ответы-планами"],
                    проверка: "принять-покрытие-вызовов", загрузка: загрузить
                ) { пара }
                if let старт {
                    let запись = try данныеПрофиля(замеры, всего: DispatchTime.now().uptimeNanoseconds - старт)
                    try FileHandle(fileDescriptor: 3, closeOnDealloc: false).write(contentsOf: запись)
                }
                try FileHandle.standardOutput.write(contentsOf: Data((ответ + "\n").utf8))
            }
            return
        }
        var параметры = параметры
        let назначение: ПотокВызовов.Назначение
        switch параметры.first {
        case "исполнить-свёртку": назначение = .свёртка; параметры[0] = "исполнить-план"
        case "выпустить-свёртку": назначение = .свёртка; параметры[0] = "выпустить-план"
        default: назначение = .общий
        }
        if параметры.first == "выпустить-план" || параметры.first == "исполнить-план" {
            let флаг = параметры.count > 2 ? параметры[2] : ""
            let разметка: ПотокВызовов.Режим? = switch флаг {
            case "--адреса-мест": .места
            case "--адреса-с-входом": .местаСВходом
            case "--адреса-с-ответом": .местаСОтветом
            default: nil
            }
            let адресовать = разметка != nil
            let режим = параметры.count == 4 && параметры[0] == "исполнить-план"
                ? (разметка ?? ПотокВызовов.Режим(rawValue: флаг)) : nil
            guard параметры.count == 2 || режим?.сПроисхождением == true ||
                  (параметры[0] == "выпустить-план" && параметры.count == 3 && флаг == "--адреса-мест") else {
                throw Отказ("fum-konstruktor выпустить-план путь [--адреса-мест] | исполнить-план путь [--происхождение|--дерево-источников|--места-вызовов|--адреса-мест|--адреса-с-входом|--адреса-с-ответом граф-границы 3>история 4>вход 5>ответ]")
            }
            let план = URL(fileURLWithPath: параметры[1])
            let имя = план.deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping
            let снимок = try Data(contentsOf: план)
            let роль = try сверитьОпоры(имя, снимок, запрос: назначение)
            if параметры[0] == "выпустить-план" {
                let итог = try проверенныйВыпуск(имя, снимок, роль, адресовать)
                try FileHandle.standardOutput.write(contentsOf: итог)
                return
            }
            let поток = try режим.map { try ПотокВызовов($0, наблюдатель: КонечныйВвод.определение(параметры[3])) }
            try FileHandle.standardOutput.write(contentsOf: исполнитьВвод(имя, снимок, FileHandle.standardInput.readToEnd(),
                                                                        поток: поток, адресовать: адресовать, назначение: роль))
            return
        }
        let запрос = параметры.first.flatMap(Запрос.init(rawValue:))
        let повтор = параметры.first == "воспроизвести"
        let просмотрЗамены = параметры.first == "показать-замену"
        if просмотрЗамены && параметры.count != 2 { throw Отказ("fum-konstruktor показать-замену путь.fuma < запрос") }
        let записьПакета = параметры.first == "записать-связанные"
        let связанный = записьПакета || параметры.first == "проверить-связанные"
        let ширина = записьПакета ? 4 : 3
        if связанный && (параметры.count < 1 + ширина || (параметры.count - 1) % ширина != 0) {
            throw Отказ("Для каждого графа нужны путь, снимок, кандидат и при записи проверенная копия")
        }
        guard связанный || просмотрЗамены || (параметры.count >= 2 && ["перенести", "проверить-перенос"].contains(параметры[0])) || (параметры.count >= 5 && параметры.count % 2 == 1 && (повтор || параметры[0] == "программа")) ||
              (параметры.count == 3 && (запрос != nil || ["создать", "создать-исходник", "прочитать"].contains(параметры[0]))) ||
              (параметры.count == 4 && ["показать", "показать-исходник", "диагноз-чтения"].contains(параметры[0])) ||
              (параметры.count == 5 && ["записать", "записать-исходник", "диагноз-чтения"].contains(параметры[0])) ||
              (параметры.count == 6 && параметры[0] == "однократно")
        else { throw Отказ("fum-konstruktor проверить-перенос|перенести путь.json ... или показать-исходник путь.fuma снимок кандидат или записать-исходник путь.fuma снимок кандидат проверенная-копия или fum-konstruktor диагноз-чтения путь.fuma имя [индекс-вектора] UUID.jsonl или fum-konstruktor создать-исходник путь.fuma план.fuma или fum-konstruktor создать путь.fuma план.json или fum-konstruktor программа|воспроизвести путь.fuma план проверенная-копия [план копия ...] шаги.jsonl или fum-konstruktor прочитать|контракт|диагноз-типизации|вне-результата путь.fuma UUID.jsonl или fum-konstruktor показать|записать|однократно путь.fuma снимок программа [проверенная-копия [UUID.jsonl]]") }
        let путь = параметры[1]
        if параметры[0] == "создать" || параметры[0] == "создать-исходник" {
            let файл = try цель(корень, путь, создание: true)
            let имя = файл.deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping
            guard !имя.isEmpty, !FileManager.default.fileExists(atPath: файл.path),
                  try выполнить("git", ["-C", корень.path, "--literal-pathspecs", "ls-files", "-z", "--", путь]).isEmpty
            else { throw Отказ("Для создания нужен новый путь") }
            let план = URL(fileURLWithPath: параметры[2])
            let данные: Data
            if параметры[0] == "создать-исходник" {
                let сосед = String(путь.dropLast(5)) + ".json"
                func свободно() throws {
                    let индекс = try выполнить("git", ["-C", корень.path, "--literal-pathspecs", "ls-files", "-z", "--", сосед])
                    let дерево = try выполнить("git", ["-C", корень.path, "--literal-pathspecs", "ls-tree", "-z", "HEAD", "--", сосед])
                    guard индекс.isEmpty, дерево.isEmpty,
                          (try? FileManager.default.attributesOfItem(atPath: корень.appendingPathComponent(сосед).path)) == nil
                    else { throw Отказ("У исходника уже есть соседний план") }
                }
                try свободно()
                данные = try Data(contentsOf: план)
                let роль = try сверитьОпоры(имя, данные)
                guard (try? ОпределениеОператора.разобрать(данные)) == nil else { throw Отказ("Нужен план с примерами") }
                let выпуск = try выпускСнимка(имя, данные, назначение: роль)
                try ПотокВызовов.проверитьВыпуск(выпуск.0, выпуск.1, назначение: роль)
                try показатьСверку(корень, путь, выпуск.0)
                try свободно()
            } else {
                let снимок = try Data(contentsOf: план)
                let роль = try сверитьОпоры(имя, снимок)
                let выпуск = try выпускПлана(имя, снимок, назначение: роль)
                try ПотокВызовов.проверитьВыпуск(выпуск.0, выпуск.1, назначение: роль)
                данные = выпуск.0
            }
            guard try цель(корень, путь, создание: true) == файл
            else { throw Отказ("Не подтверждено создание") }
            try данные.write(to: файл, options: .withoutOverwriting)
            guard try Data(contentsOf: файл) == данные else { throw Отказ("Не подтверждена запись") }
            результатЗаписи(данные)
            принять(путь)
            return
        }
        func исходник(_ путь: String) throws -> URL {
            let файл = try цель(корень, путь)
            let git = ["-C", корень.path, "--literal-pathspecs"]
            guard try выполнить("git", git + ["rev-parse", "--show-prefix"]) == Data([10]),
                  try выполнить("git", git + ["ls-files", "-z", "--error-unmatch", "--", путь]) == Data((путь+"\0").utf8)
            else { throw Отказ("Нужен отслеживаемый файл из корня дерева") }
            return файл
        }
        func адрес(_ имя: String) throws -> URL {
            let журнал = URL(fileURLWithPath: имя).standardizedFileURL
            let папка = журнал.deletingLastPathComponent().resolvingSymlinksInPath()
            guard папка.path != корень.path, !папка.path.hasPrefix(корень.path + "/"),
                  журнал.pathExtension == "jsonl", UUID(uuidString: журнал.deletingPathExtension().lastPathComponent) != nil
            else { throw Отказ("Нужен приватный путь UUID.jsonl вне дерева") }
            return журнал
        }
        func прочитать(_ журнал: URL, _ путь: String) throws -> Data {
            try исполнить(журнал, [Data(корень.path.utf8), Data(путь.utf8)], чтение: true, повтор: повтор) {
                try Data(contentsOf: исходник(путь))
            }
        }
        if параметры[0] == "диагноз-чтения" {
            var индекс: Int?
            if параметры.count == 5 {
                guard let число = Int(параметры[3]), (-9007199254740991...9007199254740991).contains(число) else {
                    throw Отказ("Нужен точно представимый целый индекс вектора")
                }
                индекс = число
            }
            try FileHandle.standardOutput.write(contentsOf: диагнозЧтения(корень, путь, параметры[2], адрес(параметры[параметры.count - 1]), индексВектора: индекс))
            return
        }
        if параметры[0] == "прочитать" || запрос != nil {
            let снимок = try прочитать(адрес(параметры[2]), путь)
            let ответ = try запрос.map { вид in
                let имя = URL(fileURLWithPath: путь).deletingPathExtension().lastPathComponent
                let выпуск = try выпускСнимка(имя, снимок).0
                let план = try планЗапроса(выпуск, вид)
                if вид == .диагнозТипизации {
                    // Сохраняем байты программы в stdout. В FUMA передаём тот же выпуск без повторного чтения.
                    do {
                        let правила = try правилаСверки { try Data(contentsOf: цель(корень, "fuma/packages/типизация/\($0).fuma")) }
                        func показать(_ имя: String, _ вход: String) throws {
                            let вывод = try AutomationExecutor.выполнить(правила(имя), вход: .текст(вход))
                            guard case let .текст(строка) = вывод.результат else { throw Отказ("Нет ответа диагностики") }
                            try FileHandle.standardError.write(contentsOf: Data("\(имя) \(строка)\n".utf8))
                        }
                        try показать("обходы-выпуска", String(decoding: выпуск, as: UTF8.self))
                        // Передаём тела в порядке выпуска, без повторного кодирования JSON.
                        if let список = try ОпределениеОператора.фрагментыJSON(выпуск)["определения"] {
                            let части = try ОпределениеОператора.фрагментыJSON(список.utf8)
                            let тела = try (0..<части.count).map { номер in
                                guard let запись = части[String(номер)],
                                      let граф = try ОпределениеОператора.фрагментыJSON(запись.utf8)["граф"]
                                else { throw Отказ("Нет графа определения") }
                                return граф
                            }
                            if !тела.isEmpty { try показать("обходы-определений", "[" + тела.joined(separator: ",") + "]") }
                        }
                    } catch {
                        FileHandle.standardError.write(Data("Диагностика обходов недоступна\n".utf8))
                    }
                }
                return план
            } ?? снимок
            try FileHandle.standardOutput.write(contentsOf: ответ)
            return
        }
        func применить(_ путь: String, _ журнал: URL, _ имя: String, _ снимок: Data, _ план: String,
                       _ проверка: String, _ связи: [Data]) throws {
            let вход = try [Data(корень.path.utf8), Data(путь.utf8), снимок,
                Data(contentsOf: URL(fileURLWithPath: план)),
                Data(contentsOf: URL(fileURLWithPath: проверка))]
            try однократно(журнал, вход + связи, повтор: повтор) {
                try запуск(["записать", путь, имя, план, проверка], принять: принять)
            }
        }
        func результат(_ файл: URL, _ снимок: String, _ план: String) throws -> Data {
            let итог = try выполнить("bash", ["Приложения/FUMA/Симуляторы/ARM64/проверить-поток-vz.sh",
                "--просмотр-правки", файл.path, URL(fileURLWithPath: план).path,
                URL(fileURLWithPath: снимок).path])
            guard !итог.isEmpty else { throw Отказ("Нет результата конструктора") }
            return итог
        }
        if повтор || параметры[0] == "программа" {
            let описание = URL(fileURLWithPath: параметры[параметры.count - 1])
            let строки = try Data(contentsOf: описание).split(separator: 10, omittingEmptySubsequences: false)
            guard строки.count > 1, строки.last?.isEmpty == true else { throw Отказ("Нужны строки JSONL с LF") }
            enum Шаг {
                case чтение(UUID)
                case запись(UUID, UUID, Int)
                case проверка(UUID, UUID, Int)
            }
            let список = путь.hasPrefix("[")
            let пути = список ? try JSONDecoder().decode([String].self, from: Data(путь.utf8)) : [путь]
            guard !пути.isEmpty, Set(пути).count == пути.count else { throw Отказ("Нужны разные пути") }
            var план = [(String, Шаг)]()
            var номера = [UUID: Int]()
            var владельцы = [UUID: Int]()
            var связи = [[Int]]()
            var пара = 0
            var записи = [Int: (строка: Int, копия: Int)]()
            func место(_ номер: UUID) throws -> URL {
                try адрес(описание.deletingLastPathComponent().appendingPathComponent(номер.uuidString + ".jsonl").path)
            }
            for строка in строки.dropLast() {
                var поля = try JSONDecoder().decode([String].self, from: строка)
                var файл = 0
                if список {
                    guard let ключ = поля.first, let i = Int(ключ), String(i) == ключ, пути.indices.contains(i)
                    else { throw Отказ("Нет исходника с таким номером") }
                    файл = i
                    поля.removeFirst()
                }
                guard (2...3).contains(поля.count), let номер = UUID(uuidString: поля[1])
                else { throw Отказ("Нужен номер действия") }
                _ = try место(номер)
                let индекс = план.count + 1
                let источник = поля.count == 3 ? UUID(uuidString: поля[2]) : nil
                let ссылка = поля.count == 2 ? 0 : (источник.flatMap { владельцы[$0] == файл ? номера[$0] : nil } ?? -1)
                let первое = номера[номер] ?? индекс
                связи.append([поля[0] == "прочитать" ? 0 : 1, индекс, первое, ссылка, записи[файл]?.строка ?? 0])
                switch (поля[0], поля.count, источник) {
                case ("прочитать", 2, _):
                    план.append((пути[файл], .чтение(номер)))
                case ("однократно", 3, let источник?):
                    пара += 2
                    guard пара + 1 < параметры.count - 1 else { throw Отказ("Нет пары плана и копии") }
                    for имя in параметры[пара...пара+1] {
                        _ = try Data(contentsOf: URL(fileURLWithPath: имя))
                    }
                    записи[файл] = (индекс, пара + 1)
                    план.append((пути[файл], .запись(номер, источник, пара)))
                case ("прочитать", 3, let предок?):
                    guard let копия = записи[файл]?.копия else { throw Отказ("Нет записи исходника") }
                    план.append((пути[файл], .проверка(номер, предок, копия)))
                default: throw Отказ("Недопустимый шаг программы")
                }
                номера[номер] = первое
                владельцы[номер] = файл
            }
            guard max(2, пара) == параметры.count - 3 else { throw Отказ("Лишняя пара плана и копии") }
            for начало in stride(from: 0, to: связи.count, by: 32) {
                let пакет = связи[начало...].prefix(32)
                try допускГрафа("--связи", "допуск-связи", JSONEncoder().encode(Array(пакет)))
            }
            if !повтор {
                var основания = [String: URL]()
                for имя in пути { основания[имя] = try исходник(имя) }
                for (имя, шаг) in план {
                    guard case .запись(let номер, _, let индекс) = шаг,
                          let основание = основания[имя] else { continue }
                    if FileManager.default.fileExists(atPath: try место(номер).path) { continue }
                    let копия = URL(fileURLWithPath: параметры[индекс + 1])
                    guard try результат(основание, основание.path, параметры[индекс]) == Data(contentsOf: копия)
                    else { throw Отказ("План расходится с проверенной копией") }
                    основания[имя] = копия
                }
            }
            var снимки = [String: [UUID: Data]]()
            for (путь, шаг) in план {
                switch шаг {
                case .чтение(let номер):
                    снимки[путь, default: [:]][номер] = try прочитать(место(номер), путь)
                case .запись(let номер, let источник, let индекс):
                    guard let данные = снимки[путь]?[источник] else { throw Отказ("Нет снимка") }
                    try применить(путь, место(номер), место(источник).appendingPathExtension("data").path,
                                 данные, параметры[индекс], параметры[индекс + 1], [Data(источник.uuidString.utf8)])
                    снимки[путь] = nil
                case .проверка(let номер, let предок, let индекс):
                    let эталон = try Data(contentsOf: URL(fileURLWithPath: параметры[индекс]))
                    let данные = try исполнить(место(номер), [Data(корень.path.utf8), Data(путь.utf8),
                        Data(предок.uuidString.utf8), эталон], чтение: true, повтор: повтор) {
                        try Data(contentsOf: исходник(путь))
                    }
                    guard данные == эталон else { throw Отказ("Наблюдение расходится с проверенной копией") }
                    снимки[путь, default: [:]][номер] = данные
                }
            }
            return
        }
        @discardableResult
        func проверитьИсходник(_ путь: String, _ файл: URL, _ снимок: Data,
                              _ кандидат: Data, _ проверено: Data) throws -> Data {
            guard кандидат == проверено else { throw Отказ("Кандидат отличается от проверенного снимка") }
            // На томе без учёта регистра одно имя файла допускает несколько написаний.
            guard let канон = try файл.resourceValues(forKeys: [.canonicalPathKey]).canonicalPath,
                  let база = try корень.resourceValues(forKeys: [.canonicalPathKey]).canonicalPath,
                  канон.hasPrefix(база + "/") else { throw Отказ("Нет пути исходника внутри корня") }
            let роль = try сверитьОпоры(String(канон.dropFirst(база.count + 1)), проверено)
            let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
                attributes: [.posixPermissions: 0o700])
            defer { try? FileManager.default.removeItem(at: каталог) }
            let копия = каталог.appendingPathComponent(файл.lastPathComponent)
            let имя = файл.deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping
            let git = ["-C", корень.path, "--literal-pathspecs", "cat-file", "blob"]
            let правило = try правилоИзGit("сверка-составной-правки", выполнить("git", git + [
                "HEAD:fuma/packages/конструктор/сверка-составной-правки.fuma"]))
            try проверено.write(to: копия, options: .withoutOverwriting)
            let (граф, определение) = try выпуск(имя, копия, назначение: роль)
            try ПотокВызовов.проверитьВыпуск(граф, определение, назначение: роль)
            guard try Data(contentsOf: копия) == проверено,
                  let поля = try JSONSerialization.jsonObject(with: проверено) as? [String: Any],
                  let примеры = поля["cases"] as? [Any] else { throw Отказ("Не подтверждён снимок примеров") }
            if (try? ОпределениеОператора.разобрать(снимок)) != nil {
                // Сверяем весь ожидаемый план, включая порядок и повторы тестов.
                let старый = String(путь.dropLast(5)) + ".json"
                let план = try выполнить("git", git + ["HEAD:" + старый])
                let ожидаемый = try ОпределениеОператора.планПереноса(план, выпуск: снимок) {
                    try выполнить("git", git + ["HEAD:" + ОпределениеОператора.путьСоставаПереноса])
                }
                guard ожидаемый == кандидат,
                      try ОпределениеОператора.компактныйВыпуск(граф) == ОпределениеОператора.компактныйВыпуск(снимок),
                      try Data(contentsOf: корень.appendingPathComponent(старый)) == план
                else { throw Отказ("Для переноса нужны неизменные план, примеры и выпуск") }
            } else {
                try снимок.write(to: копия, options: .atomic)
                _ = try выпуск(имя, копия)
            }
            let вход = try JSONSerialization.data(withJSONObject: [имя, адресБайтов(снимок),
                адресБайтов(Data(contentsOf: цель(корень, путь))), адресБайтов(кандидат),
                имя, адресБайтов(проверено), true, примеры.count, примеры.count] as [Any])
            let ответ = try AutomationExecutor.выполнить(правило, вход: .текст(String(decoding: вход, as: UTF8.self)))
            if !связанный { try показатьСверку(корень, путь, граф) }
            guard case .текст("true") = ответ.результат
            else { throw Отказ("Нет допуска составной правки") }
            // Передаём исходные фрагменты без перекодирования значений через Foundation.
            func входПлана(_ данные: Data) throws -> String? {
                guard let контракт = try ОпределениеОператора.фрагментыJSON(данные)["contract"]
                else { return nil }
                return try ОпределениеОператора.фрагментыJSON(контракт.utf8)["вход"]
            }
            if let до = try входПлана(снимок), let после = try входПлана(кандидат),
               !до.utf8.elementsEqual(после.utf8) {
                let чтение = try правилаСверки { название in
                    try выполнить("git", git + ["HEAD:fuma/packages/типизация/" + название + ".fuma"])
                }
                func описание(_ тип: String) throws -> String? {
                    let вид = try AutomationExecutor.выполнить(чтение("выбор-сверки-входа"), вход: .текст(#"{"x":\#(тип)}"#))
                    guard case .текст(#""дерево""#) = вид.результат else { return nil }
                    return try ОпределениеОператора.фрагментыJSON(тип.utf8)["дерево"]
                }
                if let левое = try описание(до), let правое = try описание(после) {
                    let запрос = "[\(левое),\(правое)]"
                    let итог = try AutomationExecutor.выполнить(чтение("включение-контрактов-дерева"), вход: .текст(запрос))
                    guard case .текст(let статус) = итог.результат else { throw Отказ("Нет ответа о включении") }
                    let запись = try JSONEncoder().encode([путь, "сохранение прежних входов", JSONDecoder().decode(String.self, from: Data(статус.utf8))])
                    FileHandle.standardError.write(запись + Data([10]))
                }
            }
            return граф
        }
        if связанный {
            var выпуски: [String: Data] = [:]
            var файлы: [(String, Data, Data)] = []
            for i in stride(from: 1, to: параметры.count, by: ширина) {
                let имя = параметры[i]
                guard выпуски[имя] == nil else { throw Отказ("Повтор пути " + имя) }
                let файл = try исходник(имя)
                let до = try Data(contentsOf: URL(fileURLWithPath: параметры[i+1]))
                let после = try Data(contentsOf: URL(fileURLWithPath: параметры[i+2]))
                let копия = try записьПакета ? Data(contentsOf: URL(fileURLWithPath: параметры[i+3])) : после
                guard String(data: до, encoding: .utf8) != nil, try Data(contentsOf: файл) == до
                else { throw Отказ("Устарел снимок " + имя) }
                выпуски[имя] = try проверитьИсходник(имя, файл, до, после, копия)
                файлы.append((имя, до, после))
            }
            try сверитьПакет(корень, выпуски)
            for (имя, до, _) in файлы {
                guard try Data(contentsOf: исходник(имя)) == до else { throw Отказ("Изменён снимок " + имя) }
            }
            if записьПакета {
                try записатьПакет(корень, файлы)
                for (имя, _, _) in файлы { принять(имя) }
            }
            try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(файлы.map { [$0.0, адресБайтов($0.2)] }))
            return
        }
        if просмотрЗамены {
            let файл = try исходник(путь)
            let git = ["-C", корень.path, "--no-replace-objects", "--literal-pathspecs"]
            let база = try выполнить("git", git + ["rev-parse", "--verify", "HEAD^{commit}"])
            let версия = String(decoding: база.dropLast(), as: UTF8.self)
            let адрес = try выполнить("git", git + ["ls-tree", "--format=%(objectname)", версия, "--", путь])
            let имя = "обновить-по-разметке"
            let правило = try выполнить("git", git + ["cat-file", "blob", версия + ":fuma/packages/конструктор/" + имя + ".fuma"])
            guard let ввод = try FileHandle.standardInput.readToEnd() else { throw Отказ("Нет разметки") }
            let ответ = try JSONDecoder().decode([String].self, from: исполнитьВвод(имя, правило, ввод))
            guard ответ.count == 4, ответ[0] == "замена", !ответ[2].isEmpty,
                  адрес == Data((ответ[2] + "\n").utf8) else { throw Отказ("Нет замены для объекта Git") }
            let снимок = try выполнить("git", git + ["cat-file", "blob", ответ[2]])
            let кандидат = Data(ответ[1].utf8)
            guard снимок == Data(ответ[3].utf8), снимок != кандидат,
                  try Data(contentsOf: файл) == снимок else { throw Отказ("Текст не совпадает с объектом Git") }
            let чтение = try правилаСверки { название in
                try выполнить("git", git + ["cat-file", "blob", версия + ":fuma/packages/типизация/" + название + ".fuma"])
            }
            try проверитьРазметку(снимок, "definitions", ввод, чтение)
            try проверитьИсходник(путь, файл, снимок, кандидат, кандидат)
            guard try выполнить("git", git + ["rev-parse", "--verify", "HEAD^{commit}"]) == база,
                  try Data(contentsOf: исходник(путь)) == снимок else { throw Отказ("Снимок изменён во время проверки") }
            try FileHandle.standardOutput.write(contentsOf: кандидат)
            return
        }
        if параметры[0] == "перенести" || параметры[0] == "проверить-перенос" {
            let git = ["-C", корень.path, "--literal-pathspecs"]
            let база = try выполнить("git", git + ["rev-parse", "HEAD"])
            var пары: [(URL, URL, Data, Data?, Data)] = []
            let фс = FileManager.default
            let каталогGit = try выполнить("git", git + ["rev-parse", "--absolute-git-dir"])
            let журнал = URL(fileURLWithPath: String(decoding: каталогGit.dropLast(), as: UTF8.self))
                .appendingPathComponent("fum-pending-transfer-v1")
            let продолжение = параметры[0] == "перенести" && фс.fileExists(atPath: журнал.path)
            func изБазы(_ путь: String, _ граф: String) throws -> (URL, URL, Data, Data?) {
                let выпуск = try цель(корень, граф, создание: true)
                _ = try выполнить("git", git + ["diff", "--cached", "--quiet", "HEAD", "--", путь, граф])
                func взять(_ имя: String) throws -> Data? {
                    let запись = try выполнить("git", git + ["ls-tree", "-z", "HEAD", "--", имя])
                    if запись.isEmpty { return nil }
                    guard запись.starts(with: "100644 blob ".utf8) else { throw Отказ("Нужен обычный файл") }
                    return try выполнить("git", git + ["cat-file", "blob", "HEAD:" + имя])
                }
                guard let байты = try взять(путь) else { throw Отказ("Нет исходного плана") }
                return (корень.appendingPathComponent(путь), выпуск, байты, try взять(граф))
            }
            var пути = Set<String>()
            var ошибки = 0
            func чистаяПара(_ путь: String, _ граф: String) throws -> (URL, URL, Data, Data?) {
                let выпуск = try цель(корень, граф, создание: true)
                let план = корень.appendingPathComponent(путь)
                let свойства = try FileManager.default.attributesOfItem(atPath: план.path)
                if параметры[0] == "перенести" { try проверитьЗаменуФайла(план) }
                guard свойства[.type] as? FileAttributeType == .typeRegular,
                      свойства[.referenceCount] as? Int == 1 else { throw Отказ("Недопустимый план") }
                _ = try выполнить("git", git + ["diff", "--cached", "--quiet", "HEAD", "--", путь, граф])
                let байты = try Data(contentsOf: план)
                if try выполнить("git", git + ["ls-tree", "-z", "HEAD", "--", граф]).isEmpty {
                    guard (try? FileManager.default.attributesOfItem(atPath: выпуск.path)) == nil,
                          try выполнить("git", git + ["ls-files", "-z", "--", граф]).isEmpty,
                          try выполнить("git", git + ["ls-tree", "HEAD", "--", путь]).starts(with: "100644 blob ".utf8),
                          try выполнить("git", git + ["cat-file", "blob", "HEAD:" + путь]) == байты
                    else { throw Отказ("Изменён план или занят путь " + граф) }
                    return (план, выпуск, байты, nil)
                }
                let снимок = try Data(contentsOf: исходник(граф))
                if параметры[0] == "перенести" { try проверитьЗаменуФайла(выпуск) }
                for (имя, данные) in [(путь, байты), (граф, снимок)] {
                    guard try выполнить("git", git + ["ls-tree", "HEAD", "--", имя]).starts(with: "100644 blob ".utf8),
                          try выполнить("git", git + ["cat-file", "blob", "HEAD:" + имя]) == данные
                    else { throw Отказ("Изменён файл пары: " + имя) }
                }
                return (план, выпуск, байты, снимок)
            }
            for путь in параметры.dropFirst() {
                do {
                    guard путь.hasSuffix(".json"), пути.insert(путь).inserted else { throw Отказ("Нужен уникальный путь .json") }
                    let граф = String(путь.dropLast(5)) + ".fuma"
                    let пара = try продолжение ? изБазы(путь, граф) : чистаяПара(путь, граф)
                    let кандидат: Data
                    if let снимок = пара.3 {
                        _ = try ОпределениеОператора.разобрать(снимок)
                        кандидат = try ОпределениеОператора.планПереноса(пара.2, выпуск: снимок) {
                            try выполнить("git", git + ["cat-file", "blob", "HEAD:" + ОпределениеОператора.путьСоставаПереноса])
                        }
                        if продолжение {
                            let (восстановлен, _) = try выпускСнимка(пара.1.deletingPathExtension().lastPathComponent, кандидат)
                            guard try ОпределениеОператора.компактныйВыпуск(восстановлен) == ОпределениеОператора.компактныйВыпуск(снимок)
                            else { throw Отказ("Расхождение выпуска при восстановлении") }
                        } else {
                            try проверитьИсходник(граф, пара.1, снимок, кандидат, кандидат)
                        }
                    } else {
                        кандидат = пара.2
                        guard (try? ОпределениеОператора.разобрать(кандидат)) == nil else { throw Отказ("Нужен план с примерами") }
                        _ = try выпускСнимка(пара.1.deletingPathExtension().lastPathComponent, кандидат)
                    }
                    пары.append((пара.0, пара.1, пара.2, пара.3, кандидат))
                    print("PASS", путь)
                } catch {
                    ошибки += 1
                    FileHandle.standardError.write(Data("FAIL \(путь) — \(error)\n".utf8))
                }
            }
            guard ошибки == 0 else { throw Отказ("Отказов: \(ошибки). Запись не начата.") }
            if параметры[0] == "проверить-перенос" { return }
            let имена = Array(параметры.dropFirst())
            let ключ = try JSONEncoder().encode([база.base64EncodedString(), корень.path] + имена +
                пары.map { Data(SHA256.hash(data: $0.4)).base64EncodedString() })
            func сверитьЖурнал() throws {
                let свойства = try фс.attributesOfItem(atPath: журнал.path)
                guard свойства[.type] as? FileAttributeType == .typeRegular,
                      свойства[.referenceCount] as? Int == 1, try Data(contentsOf: журнал) == ключ,
                      try выполнить("git", git + ["rev-parse", "HEAD"]) == база
                else { throw Отказ("Другое намерение переноса или ревизия") }
            }
            if продолжение { try сверитьЖурнал() }
            let имяПравила = "граница-переноса"
            let правило = try правилоИзGit(имяПравила, выполнить("git", git + ["cat-file", "blob",
                "HEAD:fuma/packages/конструктор/граница-переноса.fuma"]))
            let состояния = try пары.map(состояниеПары)
            let начало = try границаПереноса(состояния, правило: правило)
            for i in пары.indices {
                let путь = имена[i], граф = String(путь.dropLast(5)) + ".fuma"
                if состояния[i] == 0 {
                    let сейчас = try чистаяПара(путь, граф)
                    guard сейчас.2 == пары[i].2, сейчас.3 == пары[i].3 else { throw Отказ("Снимок изменён") }
                } else {
                    guard продолжение else { throw Отказ("Изменение без намерения") }
                    if состояния[i] == 1 { try проверитьЗаменуФайла(пары[i].0) }
                }
            }
            guard try выполнить("git", git + ["rev-parse", "HEAD"]) == база else { throw Отказ("Сменился HEAD") }
            if !продолжение { try ключ.write(to: журнал, options: .withoutOverwriting) }
            try сверитьЖурнал()
            for i in начало..<пары.count {
                let (план, выпуск, байты, снимок, кандидат) = пары[i]
                guard try состояниеПары(пары[i]) == состояния[i] else { throw Отказ("Снимок изменён") }
                if снимок != nil && кандидат == байты {
                    guard rename(план.path, выпуск.path) == 0 else { throw Отказ("Отказ переноса") }
                } else {
                    if состояния[i] == 0 {
                        try кандидат.write(to: выпуск, options: снимок == nil ? .withoutOverwriting : .atomic)
                    }
                    guard try состояниеПары(пары[i]) == 1 else { throw Отказ("Проверьте связанный план") }
                    try фс.removeItem(at: план)
                }
                guard try состояниеПары(пары[i]) == 2 else { throw Отказ("Проверьте состояние переноса") }
                print("Перенесено", выпуск.path)
            }
            try сверитьЖурнал()
            guard try пары.allSatisfy({ try состояниеПары($0) == 2 }) else { throw Отказ("Пакет изменён") }
            try фс.removeItem(at: журнал)
            return
        }
        let снимок = try Data(contentsOf: URL(fileURLWithPath: параметры[2]))
        if параметры[0] == "однократно" {
            try применить(путь, адрес(параметры[5]), параметры[2], снимок, параметры[3], параметры[4], [])
            return
        }
        let файл = try исходник(путь)
        guard String(data: снимок, encoding: .utf8) != nil, try Data(contentsOf: файл) == снимок
        else { throw Отказ("Исходник отличается от снимка UTF-8") }
        // Привязка неизменяемого снимка к файлам, проверке FUMOS и правилу из Git.
        if параметры[0] == "показать-исходник" || параметры[0] == "записать-исходник" {
            let кандидат = try Data(contentsOf: URL(fileURLWithPath: параметры[3]))
            let проверено = параметры.count == 5
                ? try Data(contentsOf: URL(fileURLWithPath: параметры[4])) : кандидат
            try проверитьИсходник(путь, файл, снимок, кандидат, проверено)
            if параметры[0] == "показать-исходник" {
                try FileHandle.standardOutput.write(contentsOf: кандидат)
                return
            }
            try записать(корень, путь, снимок, кандидат)
            результатЗаписи(кандидат)
            принять(путь)
            return
        }
        let итог = try результат(файл, параметры[2], параметры[3])
        if параметры[0] == "показать" {
            FileHandle.standardOutput.write(итог)
            return
        }
        guard try Data(contentsOf: URL(fileURLWithPath: параметры[4])) == итог
        else { throw Отказ("Результат отличается от проверенной копии") }
        try записать(корень, путь, снимок, итог)
        результатЗаписи(итог)
        принять(путь)
    }
}
