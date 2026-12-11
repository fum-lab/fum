import Darwin
import Foundation

enum Отказ: Error {
    case артефакт, вызов, снимок, сверка
}

struct Библиотека {
    let версия: String
    let образ: НативныйОбразABI1
    var адрес: UnsafeMutableRawPointer { образ.адрес }

    static func проверить(_ url: URL, sha256: String) throws {
        try НативныйОбразABI1.проверить(url, sha256: sha256, идентификатор: "org.fum.native-module.fixture")
    }

    init(_ url: URL, версия: String, abi: Int, sha256: String) throws {
        self.версия = версия
        образ = try НативныйОбразABI1(url, abi: abi, sha256: sha256,
            идентификатор: "org.fum.native-module.fixture")
    }

    func исполнить(_ вход: Data) throws -> Ответ {
        let ответ = try образ.исполнить(вход)
        return Ответ(статус: ответ.статус, байты: ответ.байты)
    }
}

struct Артефакт: Decodable {
    let имя: String
    let sha256: String
    let abi: Int
}

struct Ответ: Codable, Equatable {
    let статус: UInt32
    let байты: Data

    func наблюдение() throws -> Any {
        if статус == 0 { return try JSONSerialization.jsonObject(with: байты) }
        guard let код = String(data: байты, encoding: .utf8), !код.contains("\0") else {
            throw Отказ.вызов
        }
        return код
    }

    func снимок() throws -> [String: Any] {
        guard статус == 0,
              let результат = try наблюдение() as? [String: Any],
              let память = результат["память"] as? [String: Any],
              память["номер"] is Int, память["текст"] is String,
              память["начало"] is Int, память["конец"] is Int,
              результат["назначение"] == nil else { throw Отказ.снимок }
        return память
    }
}

struct Запись: Codable {
    let pid: Int32
    let версия: String
    let вход: Data
    let ответ: Ответ
}

func отпечаток(_ байты: Data) -> String {
    НативныйОбразABI1.отпечаток(байты)
}

func json(_ значение: Any) throws -> Data {
    try JSONSerialization.data(withJSONObject: значение, options: [.sortedKeys, .fragmentsAllowed])
}

func сверить(_ факт: Data, _ ожидание: Data) throws {
    guard факт == ожидание else { throw Отказ.сверка }
}

let args = CommandLine.arguments
guard args.count == 7 else { throw Отказ.артефакт }
let корень = URL(fileURLWithPath: args[1], isDirectory: true)
let квитанция = try Data(contentsOf: URL(fileURLWithPath: args[2]))
guard отпечаток(квитанция) == args[3] else { throw Отказ.артефакт }
let артефакты = try JSONDecoder().decode([String: Артефакт].self, from: квитанция)
guard let общие = артефакты["общие"], общие.имя == "libFUMNativeSupport.dylib" else {
    throw Отказ.артефакт
}
try Библиотека.проверить(корень.appendingPathComponent(общие.имя), sha256: общие.sha256)
@MainActor
func загрузить(_ ключ: String) throws -> Библиотека {
    guard let артефакт = артефакты[ключ], !артефакт.имя.contains("/") else { throw Отказ.артефакт }
    return try Библиотека(корень.appendingPathComponent(артефакт.имя),
        версия: ключ, abi: артефакт.abi, sha256: артефакт.sha256)
}
let входы = try JSONDecoder().decode([String].self, from: Data(contentsOf: URL(fileURLWithPath: args[4])))
    .map { Data($0.utf8) }
let ожидание = try json(JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: args[5]))))
let журнал = URL(fileURLWithPath: args[6], isDirectory: true)
guard входы.count == 3 else { throw Отказ.сверка }

let версияA = try загрузить("A")
var активная = версияA
var снимок = Data()
let pid = getpid()
let кодировщик = JSONEncoder()
кодировщик.outputFormatting = .sortedKeys

func проверитьСнимочныеОтветы(_ версия: Библиотека) throws {
    let ответы = try json(входы.map { try версия.исполнить($0).наблюдение() })
    try сверить(ответы, ожидание)
    let путь = журнал.appendingPathComponent("ответы-\(версия.версия).json")
    try ответы.write(to: путь, options: .withoutOverwriting)
}

@MainActor
func применить(_ вход: Data, индекс: Int) throws {
    let ответ = try активная.исполнить(вход)
    let следующий = try json(ответ.снимок())
    let запись = Запись(pid: getpid(), версия: активная.версия, вход: вход, ответ: ответ)
    let путь = журнал.appendingPathComponent("переход-\(индекс).json")
    try кодировщик.encode(запись).write(to: путь, options: .withoutOverwriting)
    снимок = следующий
}

@MainActor
func сСохранённымСнимком(_ вход: Data) throws -> Data {
    guard var запрос = try JSONSerialization.jsonObject(with: вход) as? [String: Any] else {
        throw Отказ.снимок
    }
    запрос["память"] = try JSONSerialization.jsonObject(with: снимок)
    return try json(запрос)
}

@MainActor
func ожидатьОтказ(_ ключ: String, _ причина: НативныйОбразABI1.Отказ, пробныйВызов: Bool = false) throws {
    let прежнийСнимок = снимок
    let прежняяВерсия = активная.версия
    do {
        let кандидат = try загрузить(ключ)
        if пробныйВызов { _ = try кандидат.исполнить(входы[0]) }
        throw Отказ.сверка
    } catch let отказ as НативныйОбразABI1.Отказ where отказ == причина {
        // Отказ соответствует именно проверяемой стадии.
    } catch {
        FileHandle.standardError.write(Data("Проба \(ключ): ожидалось \(причина), получено \(error)\n".utf8))
        throw error
    }
    guard pid == getpid(), активная.версия == прежняяВерсия else { throw Отказ.сверка }
    try сверить(снимок, прежнийСнимок)
    try сверить(json(активная.исполнить(входы[0]).наблюдение()), json(версияA.исполнить(входы[0]).наблюдение()))
    print("отказ \(ключ): \(причина)")
}

try проверитьСнимочныеОтветы(версияA)
try применить(входы[0], индекс: 0)
try ожидатьОтказ("без-подписи", .подпись)
try ожидатьОтказ("другой-идентификатор", .подпись)
try ожидатьОтказ("ABI-2", .интерфейс)
try ожидатьОтказ("другой-экспорт", .интерфейс)
try ожидатьОтказ("чужая-архитектура", .загрузка)
try ожидатьОтказ("неверная-длина", .вызов, пробныйВызов: true)

let версияB = try загрузить("B")
guard версияB.адрес != версияA.адрес else { throw Отказ.сверка }
try проверитьСнимочныеОтветы(версияB)

активная = версияB
let следующийВход = try сСохранённымСнимком(входы[1])
try применить(следующийВход, индекс: 1)
активная = версияA
guard let память = try JSONSerialization.jsonObject(with: снимок) as? [String: Any],
      память["номер"] as? Int == 2, память["текст"] as? String == "slat",
      var следующийЗапрос = try JSONSerialization.jsonObject(with: входы[0]) as? [String: Any],
      var назначение = следующийЗапрос["назначение"] as? [String: Any] else { throw Отказ.снимок }
назначение["номер"] = 3
следующийЗапрос["назначение"] = назначение
try применить(сСохранённымСнимком(json(следующийЗапрос)), индекс: 2)

let записи = try (0...2).map { индекс in
    try JSONDecoder().decode(Запись.self,
        from: Data(contentsOf: журнал.appendingPathComponent("переход-\(индекс).json")))
}
guard записи.map(\.версия) == ["A", "B", "A"], записи.allSatisfy({ $0.pid == pid }),
      let последний = try записи.last?.ответ.снимок(),
      последний["номер"] as? Int == 3, последний["текст"] as? String == "splat" else {
    throw Отказ.сверка
}
for запись in записи {
    let версия = запись.версия == "A" ? версияA : версияB
    guard try версия.исполнить(запись.вход) == запись.ответ else { throw Отказ.сверка }
}
try JSONEncoder().encode(try записи.map { запись in
    guard let текст = String(data: запись.вход, encoding: .utf8) else { throw Отказ.сверка }
    return текст
}).write(to: журнал.appendingPathComponent("цепочка-входы.json"), options: .withoutOverwriting)
try json(записи.map { try $0.ответ.наблюдение() }).write(
    to: журнал.appendingPathComponent("цепочка-ответы.json"), options: .withoutOverwriting)
print("PID \(pid): A → B → A, подтверждённые снимки 1 → 2 → 3, три побайтных повтора")
