import Foundation

struct Отказ: Error, CustomStringConvertible {
    let description: String
    init(_ текст: String) { description = текст }
}

private func идентификатор(_ имя: String) -> Bool {
    имя.range(of: #"\A[A-Za-z][A-Za-z0-9_]*\z"#, options: .regularExpression) != nil
}

private func поддерживается(_ тип: String) -> Bool {
    let скаляр = #"(?:Double|Float16|Float|U?Int(?:8|16|32|64)?|Bool|CChar)"#
    let вектор = #"SIMD(?:2|3|4|8|16|32|64)<"# + скаляр + ">"
    let системный = #"simd_(?:bool|(?:half|float|double|u?char|u?short|u?int|u?long)(?:1|2|3|4|8|16|32|64))"#
    let образец = #"\A(?:"# + скаляр + "|" + вектор + "|" + системный + #")\z"#
    return тип.range(of: образец, options: .regularExpression) != nil
}

private struct Карточка: Decodable {
    let модуль: String
    let функции: [String]

    static func прочитать(_ текст: String) throws -> Self {
        let блоки = текст.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "```json\n")
        guard блоки.count == 2, let конец = блоки[1].range(of: "\n```") else {
            throw Отказ("Нужен один блок JSON в карточке")
        }
        let данные = Data(блоки[1][..<конец.lowerBound].utf8)
        let карточка = try JSONDecoder().decode(Self.self, from: данные)
        guard идентификатор(карточка.модуль), !карточка.функции.isEmpty,
              карточка.функции.allSatisfy(идентификатор),
              Set(карточка.функции).count == карточка.функции.count else {
            throw Отказ("Проверьте имя модуля и уникальность имён функций")
        }
        return карточка
    }
}

private struct Граф: Decodable {
    struct Модуль: Decodable { let name: String }
    struct Вид: Decodable { let identifier: String }
    struct Фрагмент: Decodable { let spelling: String }
    struct Параметр: Decodable { let declarationFragments: [Фрагмент] }
    struct Сигнатура: Decodable {
        let parameters: [Параметр]?
        let returns: [Фрагмент]?
    }
    struct Доступность: Decodable {
        struct Версия: Decodable { let major: Int; let minor: Int? }
        let domain: String
        let introduced: Версия?
        let deprecated: Версия?
        let obsoleted: Версия?
        let isUnconditionallyUnavailable: Bool?
        let isUnconditionallyDeprecated: Bool?

        var доступна: Bool {
            guard ["macOS", "Swift", "*"].contains(domain) else { return true }
            guard deprecated == nil, obsoleted == nil, isUnconditionallyUnavailable != true,
                  isUnconditionallyDeprecated != true else { return false }
            guard let introduced else { return true }
            return (introduced.major, introduced.minor ?? 0) <= (domain == "Swift" ? 6 : 14, 0)
        }
    }
    struct Символ: Decodable {
        let kind: Вид
        let pathComponents: [String]
        let functionSignature: Сигнатура?
        let availability: [Доступность]?
        let declarationFragments: [Фрагмент]?
    }
    let module: Модуль
    let symbols: [Символ]
}

struct Привязка {
    let имя: String
    let входы: [String]
    let выход: String

    var ключ: String { имя + "(" + входы.joined(separator: ",") + ")" }
    var половиннаяТочность: Bool {
        (входы + [выход]).contains { $0.contains("Float16") || $0.contains("simd_half") }
    }
}

struct СписокПривязок {
    let модуль: String
    let привязки: [Привязка]

    init(карточка: String, граф: Data) throws {
        let список = try Карточка.прочитать(карточка)
        let описание = try JSONDecoder().decode(Граф.self, from: граф)
        guard описание.module.name == список.модуль else { throw Отказ("Модули графа и карточки различаются") }
        модуль = список.модуль
        let имена = Set(список.функции)
        var найдены = Set<String>()
        var результат: [Привязка] = []
        for символ in описание.symbols {
            guard символ.kind.identifier == "swift.func", символ.pathComponents.count == 1,
                  let имя = символ.pathComponents[0].components(separatedBy: "(").first,
                  имена.contains(имя), let сигнатура = символ.functionSignature,
                  символ.availability?.allSatisfy(\.доступна) != false,
                  символ.declarationFragments?.contains(where: {
                      ["async", "throws", "rethrows", "inout"].contains($0.spelling)
                  }) != true else { continue }
            let входы = (сигнатура.parameters ?? []).map { параметр in
                let текст = параметр.declarationFragments.map(\.spelling).joined()
                return текст.components(separatedBy: ": ").last ?? ""
            }
            let выход = (сигнатура.returns ?? []).map(\.spelling).joined()
            guard входы.allSatisfy(поддерживается), поддерживается(выход) else { continue }
            результат.append(Привязка(имя: модуль + "." + имя, входы: входы, выход: выход))
            найдены.insert(имя)
        }
        let пропуски = имена.subtracting(найдены)
        guard пропуски.isEmpty else {
            throw Отказ("Нет поддержанных сигнатур для \(пропуски.sorted().joined(separator: ", "))")
        }
        привязки = результат
    }
}

func сгенерировать(_ наборы: [СписокПривязок]) throws -> String {
    let записи = наборы.flatMap(\.привязки).sorted { $0.ключ < $1.ключ }
    var ключи = Set<String>()
    for запись in записи where !ключи.insert(запись.ключ).inserted {
        throw Отказ("Неоднозначная сигнатура \(запись.ключ)")
    }

    var строки = ["// Создано генератором фум-привязки из карточек API."]
    for модуль in Set(наборы.map(\.модуль)).sorted() { строки.append("import " + модуль) }
    строки += ["", "extension КаталогAPI {", "    mutating func заполнить() {"]
    // Короткие функции упрощают проверку типов компилятором Swift.
    let шаг = 48
    let начала = stride(from: 0, to: записи.count, by: шаг)
    for начало in начала { строки.append("        часть\(начало)()") }
    строки.append("    }")
    for начало in начала {
        строки += ["", "    private mutating func часть\(начало)() {"]
        for запись in записи[начало..<min(начало + шаг, записи.count)] {
            if запись.половиннаяТочность { строки.append("        #if arch(arm64)") }
            let типы = запись.входы.joined(separator: ", ")
            let вызов = "\(запись.имя) as @Sendable (\(типы)) -> \(запись.выход)"
            строки.append("        добавить(\"\(запись.ключ)\", \"\(запись.выход)\", \"\(вызов)\", \(вызов))")
            if запись.половиннаяТочность { строки.append("        #endif") }
        }
        строки.append("    }")
    }
    return (строки + ["}", ""]).joined(separator: "\n")
}

@main enum Генератор {
    static func main() {
        do {
            let пути = Array(CommandLine.arguments.dropFirst())
            guard !пути.isEmpty, пути.count.isMultiple(of: 2) else {
                throw Отказ("фум-привязки карточка.md граф.symbols.json [карточка.md граф.symbols.json …]")
            }
            let наборы = try stride(from: 0, to: пути.count, by: 2).map { индекс in
                try СписокПривязок(
                    карточка: String(contentsOfFile: пути[индекс], encoding: .utf8),
                    граф: Data(contentsOf: URL(fileURLWithPath: пути[индекс + 1])))
            }
            try FileHandle.standardOutput.write(contentsOf: Data(сгенерировать(наборы).utf8))
        } catch {
            try? FileHandle.standardError.write(contentsOf: Data("\(error)\n".utf8))
            exit(1)
        }
    }
}
