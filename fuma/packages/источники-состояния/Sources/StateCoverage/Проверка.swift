import Foundation
import SwiftParser
import SwiftParserDiagnostics
import SwiftSyntax

private enum Область: String, Decodable, CaseIterable {
    case редактор, исполнение, память, устройства, агент
}

private struct Реестр: Decodable {
    let схема: String
    let источники: [Источник]
}

private struct Источник: Decodable {
    let область: Область
    let исходник: String
    let тип: String
    let члены: [String]
    let чтение: Чтение?
    let пробел: Пробел?

    var адрес: String { "\(исходник):\(тип)" }

    struct Чтение: Decodable {
        let оператор: String
        let метод: String
        let тесты: String
        let свидетельства: [String]
    }

    struct Пробел: Decodable {
        let причина: String
        let задача: String
        let команда: Int
    }
}

private struct Задача: Decodable {
    struct Блок: Decodable {
        let номерПроцесса: String
        let команды: [Команда]
    }
    struct Команда: Decodable { let инструкция: String }
    let блок: Блок
}

private struct Отказ: Error, CustomStringConvertible {
    let description: String
    init(_ сообщение: String) { description = сообщение }
}

public struct ИтогПроверки: Sendable {
    public let границ: Int
    public let членов: Int
    public let расхождения: [String]
}

public func проверить(реестр данные: Data, читать: (String) throws -> Data) throws -> ИтогПроверки {
    let реестр = try JSONDecoder().decode(Реестр.self, from: данные)
    guard реестр.схема == "fum.источники-состояния.1",
          Set(реестр.источники.map(\.область)) == Set(Область.allCases),
          Set(реестр.источники.map(\.адрес)).count == реестр.источники.count else {
        throw Отказ("Неверная схема, неполный набор областей или повтор границы")
    }
    func открыть(_ путь: String, расширение: String) throws -> Data {
        guard путь.hasSuffix(расширение),
              путь.split(separator: "/", omittingEmptySubsequences: false)
                .allSatisfy({ !$0.isEmpty && $0 != ".." && $0 != "." }) else {
            throw Отказ("Неверный путь \(путь)")
        }
        return try читать(путь)
    }
    func синтаксис(_ путь: String) throws -> [DeclSyntax] {
        let байты = try открыть(путь, расширение: ".swift")
        guard let код = String(data: байты, encoding: .utf8) else { throw Отказ("Неверный UTF-8 \(путь)") }
        let дерево = Parser.parse(source: код)
        guard !ParseDiagnosticsGenerator.diagnostics(for: дерево).contains(where: {
            $0.diagMessage.severity == .error
        }) else { throw Отказ("Не удалось разобрать Swift \(путь)") }
        return дерево.statements.compactMap { $0.item.as(DeclSyntax.self) }
    }
    var расхождения: [String] = []
    var числоЧленов = 0
    var файлы: [String: [DeclSyntax]] = [:]
    for источник in реестр.источники {
        let ожидаются = Set(источник.члены)
        guard !ожидаются.isEmpty, ожидаются.count == источник.члены.count,
              (источник.чтение == nil) != (источник.пробел == nil) else {
            throw Отказ("Нужны уникальные члены и ровно один статус: \(источник.адрес)")
        }
        if файлы[источник.исходник] == nil { файлы[источник.исходник] = try синтаксис(источник.исходник) }
        let объявления = файлы[источник.исходник, default: []]
        let найдено = try члены(объявления, тип: источник.тип)
        числоЧленов += найдено.count
        for имя in найдено.subtracting(ожидаются).sorted() {
            расхождения.append("необъявлено \(источник.адрес).\(имя)")
        }
        for имя in ожидаются.subtracting(найдено).sorted() {
            расхождения.append("несуществующий член \(источник.адрес).\(имя)")
        }
        if let чтение = источник.чтение {
            let путь = источник.тип.split(separator: ".").dropLast().joined(separator: ".")
            let методы = try путьТипа(объявления, тип: путь).compactMap { $0.as(FunctionDeclSyntax.self) }
            guard методы.contains(where: { $0.name.text == чтение.метод }),
                  !чтение.свидетельства.isEmpty else { throw Отказ("Нет метода чтения или свидетельств \(источник.адрес)") }
            let тесты = try синтаксис(чтение.тесты).compactMap { $0.as(FunctionDeclSyntax.self) }
            let имена = Set(тесты.filter { $0.attributes.contains(where: {
                $0.as(AttributeSyntax.self)?.attributeName.trimmedDescription == "Test"
            }) }.map { $0.name.text })
            guard Set(чтение.свидетельства).isSubset(of: имена) else {
                throw Отказ("Свидетельство проверки отсутствует \(источник.адрес)")
            }
            let граф = try открыть(чтение.оператор, расширение: ".json")
            let разделы = try разделыЧтения(граф)
            if разделы != найдено { расхождения.append("маршрут FUMA расходится с \(источник.адрес)") }
        }
        if let пробел = источник.пробел {
            let задача = try JSONDecoder().decode(Задача.self, from: открыть(пробел.задача, расширение: ".json"))
            guard !пробел.причина.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  пробел.задача == "корень/диспетчер/\(задача.блок.номерПроцесса).json",
                  задача.блок.команды.indices.contains(пробел.команда) else {
                throw Отказ("Пробел без действующей команды \(источник.адрес)")
            }
        }
    }
    return ИтогПроверки(границ: реестр.источники.count, членов: числоЧленов, расхождения: расхождения)
}

private func путьТипа(_ исходные: [DeclSyntax], тип: String) throws -> [DeclSyntax] {
    var объявления = исходные
    for имя in тип.split(separator: ".") {
        let совпадения: [MemberBlockItemListSyntax] = объявления.compactMap { объявление in
            if let структура = объявление.as(StructDeclSyntax.self), структура.name.text == имя {
                return структура.memberBlock.members
            }
            if let перечисление = объявление.as(EnumDeclSyntax.self), перечисление.name.text == имя {
                return перечисление.memberBlock.members
            }
            return nil
        }
        guard совпадения.count == 1, let тело = совпадения.first else {
            throw Отказ("Не найден однозначный тип \(тип)")
        }
        объявления = тело.map(\.decl)
    }
    return объявления
}

private func члены(_ исходные: [DeclSyntax], тип: String) throws -> Set<String> {
    let объявления = try путьТипа(исходные, тип: тип)
    var имена: [String] = []
    for объявление in объявления {
        if объявление.is(IfConfigDeclSyntax.self) { throw Отказ("Условные члены требуют отдельного профиля \(тип)") }
        if let варианты = объявление.as(EnumCaseDeclSyntax.self) {
            имена += варианты.elements.map { $0.name.text }
        }
        guard let свойство = объявление.as(VariableDeclSyntax.self),
              !свойство.modifiers.contains(where: { ["static", "class"].contains($0.name.text) }) else { continue }
        for связь in свойство.bindings {
            if let доступ = связь.accessorBlock {
                switch доступ.accessors {
                case .getter: continue
                case .accessors(let методы):
                    if методы.contains(where: { !["willSet", "didSet"].contains($0.accessorSpecifier.text) }) { continue }
                @unknown default: throw Отказ("Неизвестный вид свойства \(тип)")
                }
            }
            guard let имя = связь.pattern.as(IdentifierPatternSyntax.self)?.identifier.text else {
                throw Отказ("Нужны именованные члены \(тип)")
            }
            имена.append(имя)
        }
    }
    let множество = Set(имена)
    guard множество.count == имена.count else { throw Отказ("Повтор объявления \(тип)") }
    return множество
}

private func разделыЧтения(_ данные: Data) throws -> Set<String> {
    let отказ = Отказ("Неверная форма маршрута чтения FUMA")
    guard let оператор = try JSONSerialization.jsonObject(with: данные) as? [String: Any],
          оператор["схема"] as? String == "fum.определение-оператора.2",
          let шаги = оператор["шаги"] as? [[String: Any]], шаги.count == 1,
          let шаг = шаги.first, шаг["оператор"] as? String == "вычислить-JSON",
          let аргументы = шаг["аргументы"] as? [String: Any],
          let граф = аргументы["граф"] as? [String: Any],
          граф["схема"] as? String == "fuma.граф-JSON.2",
          var хвост = граф["результат"] else { throw отказ }
    var разделы = Set<String>()
    while let ветка = хвост as? [Any] {
        guard ветка.count == 4, ветка[0] as? String == "если",
              let условие = ветка[1] as? [Any], условие.count == 3,
              условие[0] as? String == "равно", условие[1] as? [String] == ["переменная", "раздел"],
              let раздел = условие[2] as? String, разделы.insert(раздел).inserted else { throw отказ }
        хвост = ветка[3]
    }
    guard (хвост as? [String: Any])?["статус"] as? String == "не-подключено",
          разделы.remove("разделы") != nil else { throw отказ }
    return разделы
}
