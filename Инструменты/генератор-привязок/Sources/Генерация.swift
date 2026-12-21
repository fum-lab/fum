import Foundation

let меткаПривязок = "// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок."

struct Отказ: Error, CustomStringConvertible {
    let description: String
    init(_ текст: String) { description = текст }
}

private func идентификатор(_ имя: String) -> Bool {
    имя.range(of: #"\A[A-Za-z][A-Za-z0-9_]*\z"#, options: .regularExpression) != nil
}

private func поддерживается(_ значение: String) -> Bool {
    let тип = значение.hasSuffix("?") ? String(значение.dropLast()) : значение
    if ["String", "CGFloat", "CGPoint", "CGSize", "CGRect", "CGVector", "CGAffineTransform"].contains(тип) { return true }
    let скаляр = #"(?:Double|Float16|Float|U?Int(?:8|16|32|64)?|Bool|CChar)"#
    let вектор = #"SIMD(?:2|3|4|8|16|32|64)<"# + скаляр + ">"
    let системный = #"simd_(?:bool|(?:half|float|double|u?char|u?short|u?int|u?long)(?:1|2|3|4|8|16|32|64))"#
    let образец = #"\A(?:"# + скаляр + "|" + вектор + "|" + системный + #")\z"#
    return тип.range(of: образец, options: .regularExpression) != nil
}

// Новые составные типы включаются в карточку только по точному ключу.
private func составнойТип(_ текст: String, типы: Set<String>, внешние: Set<String> = [], коллекции: Bool = false, глубина: Int = 0) -> Bool {
    guard глубина <= 16, !текст.isEmpty else { return false }
    func вложен(_ часть: Substring) -> Bool {
        составнойТип(String(часть.trimmingCharacters(in: CharacterSet(charactersIn: " "))),
                     типы: типы, внешние: внешние, коллекции: коллекции, глубина: глубина + 1)
    }
    if текст.hasSuffix("?") { return вложен(текст.dropLast()) }
    if типы.contains(текст) || внешние.contains(текст) || поддерживается(текст) { return true }
    let тело: Substring
    let разделитель: Character
    let число: ClosedRange<Int>
    if текст.first == "[", текст.last == "]" {
        тело = текст.dropFirst().dropLast()
        разделитель = ":"
        число = 1...2
    } else if let начало = текст.firstIndex(of: "<"), текст.last == ">" {
        switch текст[..<начало] {
        case "Array", "Set", "Optional": число = 1...1
        case "Dictionary": число = 2...2
        case "SIMDMask", "ArraySlice", "ContiguousArray", "Slice", "Range", "ClosedRange", "DefaultIndices", "IndexingIterator":
            guard коллекции else { return false }
            число = 1...1
        default: return false
        }
        тело = текст[начало...].dropFirst().dropLast()
        разделитель = ","
    } else { return false }

    var скобки: [Character] = []
    var части: [Substring] = []
    var начало = тело.startIndex
    for индекс in тело.indices {
        let знак = тело[индекс]
        switch знак {
        case "[", "<":
            guard скобки.count < 16 else { return false }
            скобки.append(знак == "[" ? "]" : ">")
        case "]", ">":
            guard скобки.popLast() == знак else { return false }
        case разделитель where скобки.isEmpty:
            guard части.isEmpty else { return false }
            части.append(тело[начало..<индекс])
            начало = тело.index(after: индекс)
        default: break
        }
    }
    части.append(тело[начало...])
    return скобки.isEmpty && число.contains(части.count) && части.allSatisfy(вложен)
}

private func поляВарианта(_ тело: Substring) -> [String]? {
    var закрыть: [Character] = []
    var начало = тело.startIndex
    var поля: [String] = []
    for индекс in тело.indices {
        switch тело[индекс] {
        case "[", "<":
            guard закрыть.count < 16 else { return nil }
            закрыть.append(тело[индекс] == "[" ? "]" : ">")
        case "]", ">":
            guard закрыть.popLast() == тело[индекс] else { return nil }
        case "," where закрыть.isEmpty:
            поля.append(тело[начало..<индекс].trimmingCharacters(in: .whitespaces))
            начало = тело.index(after: индекс)
        default: break
        }
    }
    guard закрыть.isEmpty else { return nil }
    поля.append(тело[начало...].trimmingCharacters(in: .whitespaces))
    return поля
}

struct Специализация: Codable, Hashable {
    let тип: String?
    let функция: String?
    let аргументы: [String]

    init(тип: String? = nil, функция: String? = nil, аргументы: [String]) {
        self.тип = тип
        self.функция = функция
        self.аргументы = аргументы
    }

    fileprivate func включает(_ символ: Граф.Символ) -> Bool {
        if let функция { return символ.kind.identifier == "swift.func" && символ.pathComponents == [функция] }
        return символ.pathComponents.count == 2 && символ.pathComponents.first == тип
    }
}

private struct Подстановка {
    let носитель: String
    let значения: [String: String]
    private(set) var типМаски: String?
    let запрос: Специализация

    init(_ запрос: Специализация, граф: Граф, версия: any ЦельДоступностиГрафа, известныеТипы: Set<String>? = nil) throws {
        self.запрос = запрос
        guard (запрос.тип == nil) != (запрос.функция == nil) else { throw Отказ("Задайте либо тип, либо функцию") }
        let имя = запрос.тип ?? String(запрос.функция!.prefix { $0 != "(" })
        let объявления = граф.symbols.filter {
            if запрос.функция != nil { return запрос.включает($0) }
            return $0.pathComponents == [имя] && ["swift.struct", "swift.class", "swift.enum"].contains($0.kind.identifier)
        }
        let типы = известныеТипы ?? граф.типыЗначений(версия)
        guard идентификатор(имя), объявления.count == 1,
              объявления[0].availability?.allSatisfy({ $0.доступна(версия) }) != false,
              let параметры = объявления[0].swiftGenerics?.parameters, !параметры.isEmpty,
              параметры.count == запрос.аргументы.count,
              запрос.аргументы.allSatisfy({ составнойТип($0, типы: типы, коллекции: запрос.тип == "Slice" || запрос.тип == "IndexingIterator") })
        else { throw Отказ("Проверьте тип и число аргументов специализации") }
        носитель = имя + "<" + запрос.аргументы.joined(separator: ",") + ">"
        var таблица = ["Self": носитель]
        for (номер, параметр) in параметры.sorted(by: { $0.index < $1.index }).enumerated() {
            guard параметр.index == номер, параметр.depth == 0,
                  идентификатор(параметр.name), таблица[параметр.name] == nil
            else { throw Отказ("Неоднозначные параметры типа") }
            таблица[параметр.name] = запрос.аргументы[номер]
            таблица["Self." + параметр.name] = запрос.аргументы[номер]
        }
        // Только убывающая цепочка IndexingIterator → Slice → массив.
        // Связанные типы каждого звена читаются из того же графа.
        let параметрыБазы = ["Slice": "Base", "IndexingIterator": "Elements"]
        if граф.module.name == "Swift", let владелец = запрос.тип,
           let параметр = параметрыБазы[владелец], let база = таблица[параметр] {
            var виды = ["Array", "ArraySlice", "ContiguousArray"]
            if владелец == "IndexingIterator" { виды.append("Slice") }
            let скобки = база.hasPrefix("[") && база.hasSuffix("]")
            if let вид = скобки ? "Array" : виды.first(where: { база.hasPrefix($0 + "<") && база.hasSuffix(">") }) {
                let часть = String(база.dropFirst(скобки ? 1 : вид.count + 1).dropLast())
                    .trimmingCharacters(in: .whitespaces)
                // У [Key: Value] содержимое скобок не является единым типом.
                if составнойТип(часть, типы: типы, коллекции: вид == "Slice") {
                    let основа = try Подстановка(Специализация(тип: вид, аргументы: [часть]),
                                                 граф: граф, версия: версия, известныеТипы: типы)
                    for поле in ["Index", "Indices", "Element", "SubSequence", "Iterator"] {
                        таблица[параметр + "." + поле] = основа.значения["Self." + поле]
                    }
                }
            }
        }
        if запрос.тип != nil {
            let объявления = граф.symbols.filter {
                $0.kind.identifier == "swift.typealias" && запрос.включает($0)
                    && $0.availability?.allSatisfy({ $0.доступна(версия) }) != false
            }
            // Только прямые псевдонимы. Порядок символов не должен менять результат.
            let параметры = таблица
            for (имя, группа) in Dictionary(grouping: объявления, by: { $0.pathComponents[1] }) {
                let ключ = "Self." + имя
                let начало = "typealias " + имя + " = "
                guard группа.count == 1, идентификатор(имя), таблица[ключ] == nil,
                      let текст = группа[0].declarationFragments?.map(\.spelling).joined(),
                      текст.hasPrefix(начало) else { continue }
                if граф.module.name == "Swift", let вектор = запрос.тип,
                   имя == "MaskStorage", вектор.hasPrefix("SIMD"), поддерживается(носитель),
                   текст == начало + вектор + "<Scalar.SIMDMaskScalar>" {
                    // Конкретный знаковый тип выбирает Swift по Scalar.SIMDMaskScalar.
                    типМаски = носитель + ".MaskStorage"
                    таблица[ключ] = типМаски
                    continue
                }
                let тип = Self.заменить(String(текст.dropFirst(начало.count)), значения: параметры)
                if составнойТип(тип, типы: типы, коллекции: true) { таблица[ключ] = тип }
            }
        }
        значения = таблица
    }

    func заменить(_ тип: String) -> String {
        // В графе один и тот же получатель записан как Self и Slice<Base>.
        let запись = запрос.тип == "Slice" && тип.contains("Slice<Base>.")
            ? тип.replacingOccurrences(of: #"(?<![\w.])Slice<Base>\."#, with: "Self.", options: .regularExpression)
            : тип
        return Self.заменить(запись, значения: значения)
    }

    private static func заменить(_ тип: String, значения: [String: String]) -> String {
        // Квалифицированное имя целиком, чтобы Other.Element не стало Other.Int.
        var итог = ""
        var имя = ""
        for знак in тип {
            if знак.isLetter || знак.isNumber || знак == "_" || знак == "." { имя.append(знак) }
            else {
                итог += значения[имя] ?? имя
                имя = ""
                итог.append(знак)
            }
        }
        return итог + (значения[имя] ?? имя)
    }
}

struct Карточка: Decodable {
    let специализация: Специализация?
    let модуль: String
    let функции: [String]?
    let сигнатуры: [String]?
    let главныйАктор: [String]?
    let начинаяСMacOS: String?
    let общийВладелецSDK: Bool?
    let расширитьДоInt: [String]?

    static func прочитать(_ текст: String) throws -> Self {
        let блоки = текст.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "```json\n")
        guard блоки.count == 2, let конец = блоки[1].range(of: "\n```") else {
            throw Отказ("Нужен один блок JSON в карточке")
        }
        let данные = Data(блоки[1][..<конец.lowerBound].utf8)
        let карточка = try JSONDecoder().decode(Self.self, from: данные)
        let функции = карточка.функции ?? []
        let сигнатуры = карточка.сигнатуры ?? []
        let изоляция = карточка.главныйАктор ?? []
        guard Set(изоляция).count == изоляция.count, Set(изоляция).isSubset(of: Set(сигнатуры)) else {
            throw Отказ("Главный актор задаётся один раз для каждой точной сигнатуры")
        }
        guard идентификатор(карточка.модуль), !функции.isEmpty || !сигнатуры.isEmpty,
              Set(сигнатуры).count == сигнатуры.count,
              функции.allSatisfy({ $0.components(separatedBy: ".").allSatisfy(идентификатор) }),
              Set(функции).count == функции.count else {
            throw Отказ("Проверьте имя модуля и уникальность имён функций")
        }
        return карточка
    }
}

protocol ЦельДоступностиГрафа {
    var домен: String { get }
    var номерСистемы: (Int, Int, Int)? { get }
    var номерSwift: (Int, Int, Int) { get }
}

extension ПлатформаApple: ЦельДоступностиГрафа {
    var номерСистемы: (Int, Int, Int)? { номер }
    var номерSwift: (Int, Int, Int) { (6, 0, 0) }
}

struct ЦельГрафаLinux: ЦельДоступностиГрафа {
    let домен = "Linux"
    let номерСистемы: (Int, Int, Int)? = nil
    let номерSwift = (6, 2, 4)
    static let компилятор = "Swift version 6.2.4 (swift-6.2.4-RELEASE)"
}

private struct ЦельГрафаAndroid: ЦельДоступностиГрафа {
    let домен = "Android"
    let номерСистемы: (Int, Int, Int)? = (23, 0, 0)
    let номерSwift = (6, 4, 0)
}

private struct Граф: Decodable {
    struct Модуль: Decodable {
        struct Платформа: Decodable {
            struct Система: Decodable { let name: String? }
            let architecture: String?
            let environment: String?
            let operatingSystem: Система?
        }
        let name: String
        let зависимости: [String]
        let platform: Платформа?

        enum CodingKeys: CodingKey { case name, bystanders, platform }

        init(from decoder: any Decoder) throws {
            let поля = try decoder.container(keyedBy: CodingKeys.self)
            name = try поля.decode(String.self, forKey: .name)
            platform = try поля.decodeIfPresent(Платформа.self, forKey: .platform)
            let совместные = try поля.decodeIfPresent([String].self, forKey: .bystanders) ?? []
            guard совместные.allSatisfy(идентификатор) else { throw Отказ("Недопустимый импорт графа") }
            зависимости = Set(совместные.map(импортSDK)).subtracting([импортSDK(name)]).sorted()
        }
    }
    struct Вид: Decodable { let identifier: String }
    struct Фрагмент: Decodable {
        let preciseIdentifier: String?

        // Только полное имя номинального типа верхнего уровня без сокращений.
        var модульТипа: String? {
            if kind == "typeIdentifier", let ключ = preciseIdentifier,
               let источник = импортыТиповSDK[ключ],
               ключ == "c:objc(cs)" + spelling || ключ == "c:@T@" + spelling { return источник }
            if kind == "typeIdentifier", let источник = владельцыСсылокSDK[spelling],
               preciseIdentifier == ИндексСсылокSDK.ключ(spelling) { return источник }
            guard kind == "typeIdentifier", let ключ = preciseIdentifier,
                  ключ.hasPrefix("s:"), let вид = ключ.last, "VOC".contains(вид)
            else { return nil }
            let тело = ключ.dropFirst(2)
            let цифры = тело.prefix(while: \.isNumber)
            guard let размер = Int(цифры), размер > 0, размер <= тело.utf8.count else { return nil }
            let имя = String(тело.dropFirst(цифры.count).prefix(размер))
            guard идентификатор(имя), идентификатор(spelling),
                  ключ == "s:\(имя.utf8.count)\(имя)\(spelling.utf8.count)\(spelling)\(вид)"
            else { return nil }
            return импортSDK(имя)
        }

        let spelling: String
        let kind: String?
    }
    struct Параметр: Decodable {
        let name: String?
        let declarationFragments: [Фрагмент]
    }
    struct Сигнатура: Decodable {
        let parameters: [Параметр]?
        let returns: [Фрагмент]?
    }
    struct Доступность: Codable {
        struct Версия: Codable { let major: Int; let minor: Int?; let patch: Int? }
        let domain: String
        let introduced: Версия?
        let deprecated: Версия?
        let obsoleted: Версия?
        let isUnconditionallyUnavailable: Bool?
        let isUnconditionallyDeprecated: Bool?

        func относится(_ версия: any ЦельДоступностиГрафа) -> Bool {
            [версия.домен, "Swift", "*"].contains(domain == "xrOS" ? "visionOS" : domain)
        }

        func устарела(_ версия: any ЦельДоступностиГрафа) -> Bool {
            относится(версия) && (deprecated != nil || isUnconditionallyDeprecated == true)
        }

        func доступна(_ версия: any ЦельДоступностиГрафа) -> Bool {
            guard относится(версия) else { return true }
            guard deprecated == nil, obsoleted == nil, isUnconditionallyUnavailable != true,
                  isUnconditionallyDeprecated != true else { return false }
            guard let introduced else { return true }
            guard let предел = domain == "Swift" ? версия.номерSwift : версия.номерСистемы else { return false }
            return (introduced.major, introduced.minor ?? 0, introduced.patch ?? 0) <= предел
        }
    }
    struct Идентичность: Decodable { let precise: String }

    struct Обобщение: Decodable {
        struct ПараметрТипа: Decodable { let name: String; let depth: Int; let index: Int }
        struct Ограничение: Decodable, Equatable {
            let kind, lhs, rhs, rhsPrecise: String?
        }
        let parameters: [ПараметрТипа]?
        let constraints: [Ограничение]?
    }
    struct РасширениеSwift: Decodable {
        let extendedModule: String?
        let typeKind: String?
        let constraints: [Обобщение.Ограничение]?
    }
    struct Символ: Decodable {
        let swiftGenerics: Обобщение?
        let swiftExtension: РасширениеSwift?
        let identifier: Идентичность?
        let kind: Вид
        let pathComponents: [String]
        let functionSignature: Сигнатура?
        let availability: [Доступность]?
        let declarationFragments: [Фрагмент]?
    }
    struct Метаданные: Decodable { let generator: String? }
    let metadata: Метаданные?
    let module: Модуль
    let symbols: [Символ]

    // Точный идентификатор Swift из SDK. Этот путь компилируется, но прерывает
    // процесс. В старом выпуске тот же отказ проверяется по ключу FUMA.
    func отказИсполнения(_ символ: Символ) -> Bool {
        module.name == "Accelerate" &&
            символ.identifier?.precise == "s:10Accelerate6vImageO10BufferTypeO8rawValueAESgSi_tcfc"
    }
    struct Связь: Decodable {
        let kind: String
        let source: String
        let target: String
        let targetFallback: String?

        func владелец(_ путь: [String], модуль: String) -> String? {
            guard let полное = targetFallback, let точка = полное.firstIndex(of: "."),
                  !путь.isEmpty, путь.allSatisfy(идентификатор),
                  полное[полное.index(after: точка)...] == путь.joined(separator: ".") else { return nil }
            let источник = String(полное[..<точка])
            guard идентификатор(источник), источник != модуль else { return nil }
            let импорт = импортSDK(источник)
            if путь.count == 1, target == "c:objc(cs)" + путь[0] { return импорт }
            for имя in [источник, импорт] {
                let начало = "s:\(имя.utf8.count)\(имя)"
                guard target.hasPrefix(начало) else { continue }
                var остаток = target.dropFirst(начало.count)
                for тип in путь {
                    let часть = "\(тип.utf8.count)\(тип)"
                    guard остаток.hasPrefix(часть) else { return nil }
                    остаток = остаток.dropFirst(часть.count)
                    guard let вид = остаток.first, "VOC".contains(вид) else { return nil }
                    остаток = остаток.dropFirst()
                }
                if остаток.isEmpty { return импорт }
            }
            return nil
        }
    }
    let relationships: [Связь]?

    // У члена может не быть собственной пометки. Сначала находим устаревшие
    // типы и их вложенные типы, затем проверяем владельца и ссылки сигнатуры.
    func фильтрУстаревших(_ версия: any ЦельДоступностиГрафа) -> (Символ) -> Bool {
        let типы = symbols.filter { ["swift.struct", "swift.enum", "swift.class", "swift.protocol",
                                    "swift.typealias", "swift.actor"].contains($0.kind.identifier) }
        func явно(_ с: Символ) -> Bool {
            с.availability?.contains { $0.устарела(версия) } == true
        }
        let пути = Set(типы.filter(явно).map(\.pathComponents))
        func поПути(_ с: Символ) -> Bool {
            !пути.isEmpty && с.pathComponents.indices.contains {
                пути.contains(Array(с.pathComponents[...$0]))
            }
        }
        let номера = Set(типы.filter(поПути).compactMap { $0.identifier?.precise })
        let члены = Set((relationships ?? []).filter {
            $0.kind == "memberOf" && номера.contains($0.target)
        }.map(\.source))
        func ссылается(_ части: [Фрагмент]?) -> Bool {
            части?.contains { $0.preciseIdentifier.map(номера.contains) == true } == true
        }
        return { с in
            явно(с) || поПути(с) || с.identifier.map { члены.contains($0.precise) } == true ||
            (!номера.isEmpty && (ссылается(с.declarationFragments) || ссылается(с.functionSignature?.returns) ||
                с.functionSignature?.parameters?.contains { ссылается($0.declarationFragments) } == true))
        }
    }

    /// Компилятор проверяет Sendable или возможность использования внутри MainActor.
    func типыЗначений(_ версия: any ЦельДоступностиГрафа) -> Set<String> {
        // Импорт структуры из C иногда представлен только псевдонимом и связями.
        let передаваемые = Set((relationships ?? []).lazy.filter {
            $0.kind == "conformsTo" && $0.target == "s:s8SendableP"
        }.map(\.source))
        var типы = Set<String>()
        let номинальные = ["swift.struct", "swift.enum", "swift.class"]
        var недоступные = Set<String>()
        for символ in symbols where номинальные.contains(символ.kind.identifier) {
            let текст = (символ.declarationFragments ?? []).map(\.spelling).joined()
            if текст.contains("<") || символ.availability?.allSatisfy({ $0.доступна(версия) }) == false {
                недоступные.insert(символ.pathComponents.joined(separator: "."))
            }
        }
        for символ in symbols where номинальные.contains(символ.kind.identifier) || символ.kind.identifier == "swift.typealias" {
            let путь = символ.pathComponents
            guard !путь.isEmpty, путь.allSatisfy(идентификатор),
                  символ.availability?.allSatisfy({ $0.доступна(версия) }) != false,
                  путь.indices.allSatisfy({ !недоступные.contains(путь[...$0].joined(separator: ".")) })
            else { continue }
            let имя = путь.joined(separator: ".")
            let текст = (символ.declarationFragments ?? []).map(\.spelling).joined()
            if символ.kind.identifier == "swift.typealias",
               текст.hasPrefix("typealias " + путь[путь.count - 1] + " = "),
               let основа = текст.components(separatedBy: " = ").last, поддерживается(основа) {
                типы.insert(имя)
            } else if let ключ = символ.identifier?.precise, !ключ.isEmpty,
                      номинальные.contains(символ.kind.identifier) || передаваемые.contains(ключ) {
                типы.insert(имя)
            }
        }
        return типы
    }
}

/// Идентификаторы C typedef не содержат имя Swift-модуля.
struct ИндексСсылокSDK {
    private var источники: [String: Set<String>] = [:]
    private var импорты: [String: Set<String>] = [:]
    private var непрямые: Set<String> = []

    static func ключ(_ имя: String) -> String {
        "c:@T@" + имя + (имя.hasSuffix("Ref") ? "" : "Ref")
    }

    mutating func добавить(_ данные: Data, модуль: String, количество: Int) throws {
        let граф = try JSONDecoder().decode(Граф.self, from: данные)
        guard идентификатор(модуль), модуль == граф.module.name, граф.symbols.count == количество,
              граф.module.зависимости.isEmpty else { throw Отказ("Изменился основной граф " + модуль) }
        let владелец = импортSDK(модуль)
        for символ in граф.symbols where символ.pathComponents.count == 1 {
            let имя = символ.pathComponents[0]
            guard идентификатор(имя), let ключ = символ.identifier?.precise else { continue }
            switch символ.kind.identifier {
            case "swift.class" where ключ == Self.ключ(имя):
                источники[имя, default: []].insert(владелец)
            case "swift.class" where ключ == "c:objc(cs)" + имя:
                импорты[ключ, default: []].insert(владелец)
            case "swift.typealias" where ключ == "c:@T@" + имя:
                let начало = "typealias " + имя + " = "
                let текст = символ.declarationFragments?.map(\.spelling).joined() ?? ""
                let цель = String(текст.dropFirst(начало.count))
                guard текст.hasPrefix(начало), идентификатор(цель), поддерживается(цель) else {
                    непрямые.insert(ключ)
                    continue
                }
                импорты[ключ, default: []].insert(владелец)
            default: continue
            }
        }
    }

    var код: String {
        var строки = [меткаПривязок, "// Создано командой фум-привязки --владельцы-ссылок по основным графам SDK."]
        var записи: [String] = []
        for имя in источники.keys.sorted() {
            let модули = источники[имя]!.sorted()
            if модули.count == 1 {
                записи.append("    \"\(имя)\": \"\(модули[0])\",")
            } else {
                строки.append("// Пропущен \(имя) — \(модули.joined(separator: ", ")).")
            }
        }
        строки.append("let владельцыСсылокSDK: [String: String] = [")
        строки += записи.isEmpty ? [":"] : записи
        return (строки + ["]"]).joined(separator: "\n")
    }

    // USR и имя модуля состоят только из проверенных символов.
    // В строковом литерале большая таблица не требует вывода типов элементов.
    var кодИмпортов: String {
        var строки = [меткаПривязок, "// Создано командой фум-привязки --импорты-типов по основным графам SDK.",
                      "let импортыТиповSDK = Dictionary(uniqueKeysWithValues: \"\"\""]
        for ключ in импорты.keys.sorted() where !непрямые.contains(ключ) {
            let модули = импорты[ключ]!
            if модули.count == 1, let модуль = модули.first {
                строки.append(ключ + " " + модуль)
            }
        }
        строки.append("\"\"\".split(separator: \"\\n\").map { строка in")
        строки.append("    let пара = строка.split(separator: \" \")")
        строки.append("    return (String(пара[0]), String(пара[1]))")
        строки.append("})")
        return строки.joined(separator: "\n")
    }

    static func собрать(_ путь: String, импорты: Bool = false) throws -> String {
        let корень = URL(fileURLWithPath: путь).resolvingSymlinksInPath()
        let данные = try Data(contentsOf: корень.appendingPathComponent("реестр.json"))
        let реестр = try JSONDecoder().decode(РеестрSDK.self, from: данные)
        var индекс = Self()
        for модуль in реестр.модули where идентификатор(модуль.имя) && модуль.статус == "получен" {
            let имя = модуль.имя + ".symbols.json"
            guard let количество = модуль.графы[имя] else { continue }
            let файл = корень.appendingPathComponent(модуль.каталог ?? модуль.имя)
                .appendingPathComponent(имя).resolvingSymlinksInPath()
            guard файл.pathComponents.starts(with: корень.pathComponents),
                  файл.pathComponents.count == корень.pathComponents.count + 2 else { throw Отказ("Путь графа") }
            try областьВременныхОбъектов {
                try индекс.добавить(Data(contentsOf: файл, options: .mappedIfSafe), модуль: модуль.имя, количество: количество)
            }
        }
        if импорты {
            guard индекс.импорты.contains(where: { $0.value.count == 1 && !индекс.непрямые.contains($0.key) })
            else { throw Отказ("Нет однозначных импортов в графах") }
            return индекс.кодИмпортов
        }
        guard !индекс.источники.isEmpty else { throw Отказ("Нет ссылочных типов в графах") }
        return индекс.код
    }
}

func импортSDK(_ модуль: String) -> String {
    if let имя = именаПодфреймворков[модуль] { return имя }
    switch модуль {
    case "SwiftUICore": return "SwiftUI"
    case "RealityFoundation": return "RealityKit"
    case "AppIntentsTypeSupport": return "AppIntents"
    default: return модуль
    }
}

private func проверкаОснования(_ имя: String) -> String {
    "guard (2...36).contains(\(имя)) else { throw POSIXError(.EINVAL) }"
}

struct Привязка: Hashable {
    let имя: String
    let выражение: String
    let входы: [String]
    let выход: String

    var метки: [String] = []
    var меткиЭкземпляра: [String] = []
    var зависимости: [String] = []
    var импортыКода: [String] {
        // CoreGraphics также экспортирует ColorSyncProfile.
        if имя.hasPrefix("ColorSync.ColorSyncProfile."),
           ключ.lowercased().contains("headroomadaptivegaincurve") || выход.contains("HeadroomAdaptiveGainCurve") {
            return зависимости + ["class ColorSync.ColorSyncProfile"]
        }
        return зависимости
    }
    var специализация: Специализация?
    var возможнаОшибка = false
    var изменяет = false
    enum Доступ: String { case чтение = " get", запись = " set" }
    var доступ: Доступ?
    var ожидает = false
    private var эффект: String { (ожидает ? " async" : "") + (возможнаОшибка ? " throws" : "") }
    var указыватьВыход = false
    var главныйАктор = false
    var начинаяСMacOS: String?
    var условиеApple: String?
    // Дополнительный отказ адаптера не меняет публичную сигнатуру метода Swift.
    var адаптерМожетОтказать = false
    var ключ: String {
        let параметры = входы.enumerated().map { индекс, тип in
            метки.isEmpty || метки[индекс] == "_" ? тип : метки[индекс] + ":" + тип
        }
        let изменение = доступ?.rawValue ?? (изменяет ? " mutating" : "")
        let результат = указыватьВыход ? "->" + выход : ""
        return "\(имя)(\(параметры.joined(separator: ",")))\(изменение)\(эффект)\(результат)"
    }
    private static func типВSwift(_ тип: String) -> String {
        guard тип.contains("ObjectiveC.Protocol") || тип.contains("IOSurface.IOSurface") else { return тип }
        // В позиции типа .Protocol имеет особый смысл. Класс IOSurface
        // затеняет модуль. Ключ и список импортов сохраняют полные имена.
        return тип.replacingOccurrences(of: #"(?<![\w.])ObjectiveC\.Protocol(?![\w.])"#,
                                         with: "ObjectiveC.`Protocol`", options: .regularExpression)
            .replacingOccurrences(of: #"(?<![\w.])IOSurface\.IOSurface(?![\w.])"#,
                                  with: "IOSurface", options: .regularExpression)
    }

    /// У деления Swift есть предусловия. В обоих исполнителях отказ возвращается до вызова.
    private var делениеКортежа: String? {
        guard входы.count == 2, let тип = входы.first, let модуль = модульЦелого(тип),
              выход == "(quotient: \(тип), remainder: \(тип))" else { return nil }
        let проверка: String
        if имя == "Swift.\(тип).quotientAndRemainder", входы[1] == тип {
            проверка = "guard $1 != 0 else { throw POSIXError(.EDOM) }; guard !$0.dividedReportingOverflow(by: $1).overflow else { throw POSIXError(.ERANGE) }"
        } else if имя == "Swift.\(тип).dividingFullWidth", входы[1] == "(high: \(тип), low: \(модуль))" {
            let граница: String
            if тип == модуль {
                граница = "guard $1.high < $0 else { throw POSIXError(.ERANGE) }"
            } else {
                // |делимое| должно быть строго меньше |делитель| × (предел частного + 1).
                граница = [
                    "let minus = $1.high < 0",
                    "let bits = \(модуль)(truncatingIfNeeded: $1.high)",
                    "let high = minus ? (~bits &+ ($1.low == 0 ? 1 : 0)) : bits",
                    "let low = minus ? (0 &- $1.low) : $1.low",
                    "let limit = \(тип).min.magnitude + (minus != ($0 < 0) ? 1 : 0)",
                    "let bound = limit.multipliedFullWidth(by: $0.magnitude)",
                    "guard high < bound.high || (high == bound.high && low < bound.low) else { throw POSIXError(.ERANGE) }"
                ].joined(separator: "; ")
            }
            проверка = "guard $0 != 0 else { throw POSIXError(.EDOM) }; " + граница
        } else { return nil }
        let тело = выражение.dropFirst(2).dropLast(2)
        let актор = главныйАктор ? "@MainActor " : ""
        return "{ \(проверка); return \(тело) } as \(актор)@Sendable (\(входы.joined(separator: ", "))) throws -> \(выход)"
    }

    // Правило выдаём только для точных встроенных методов с нашими проверками.
    // Частное двух беззнаковых слов той же ширины всегда представимо при ненулевом делителе.
    var правилоДеления: String? {
        guard !изменяет, !ожидает, !возможнаОшибка, доступ == nil,
              let тип = входы.first, let код = делениеКортежа else { return nil }
        let широкий = имя == "Swift.\(тип).dividingFullWidth"
        let метод = широкий ? "{ $0.dividingFullWidth($1) }" : "{ $0.quotientAndRemainder(dividingBy: $1) }"
        guard выражение == метод, главныйАктор == широкий,
              ключ == имя + "(" + входы.joined(separator: ",") + ")" else { return nil }
        let диапазон = широкий || !тип.hasPrefix("U")
        return "        правило(\(String(reflecting: ключ)), \(String(reflecting: выход)), \(String(reflecting: код)), \(диапазон))"
    }

    var вызов: String {
        if выход.hasPrefix("(quotient:"), let делениеКортежа { return делениеКортежа }
        var функция = выражение
        // При загрузке AppKit CGFloat и Double преобразуются в месте вызова.
        if имя == выражение, имя.hasPrefix("Foundation.NS"),
           (входы + [выход]).contains("Double") {
            let аргументы = входы.indices.map { "$\($0)" }.joined(separator: ", ")
            функция = "{ \(выражение)(\(аргументы)) }"
        }
        var параметры = входы.map(Self.типВSwift)
        var результат = Self.типВSwift(выход)
        // В графах медиафреймворков нет всех отметок владения из интерфейса Swift.
        let видео = "CVMutablePixelBuffer", блок = "CMMutableDataBlockBuffer"
        func владелец(_ тип: String) -> String { "ВладелецAPI<" + тип + ">" }
        for (модуль, тип, чтение) in [("CoreVideo", видео, "CVReadOnlyPixelBuffer"),
                                       ("CoreMedia", блок, "CMReadOnlyDataBlockBuffer")] {
            if имя == модуль + "." + чтение + ".init", входы == [тип],
               выход == чтение, функция == "{ " + чтение + "($0) }" {
                параметры[0] = владелец(тип)
                функция = "{ " + чтение + "($0.передать()) }"
            }
            if имя.hasPrefix(модуль + "." + тип + "."), входы.first == тип,
               функция.hasPrefix("{ $0.") || функция == "{ $0[$1] }" || функция == "{ $0 += $1 }" {
                параметры[0] = владелец(тип)
                функция = "{ $0.значение" + функция.dropFirst("{ $0".count)
            }
        }
        if имя == "CoreMedia.CMFormatDescription.init", входы == ["CoreVideo." + видео],
           функция == "{ CMFormatDescription(pixelBuffer: $0) }" {
            параметры[0] = владелец(входы[0])
            функция = "{ CMFormatDescription(pixelBuffer: $0.значение) }"
        }
        if ["CoreMedia.CMMutableDataBlockBuffer.+=", "CoreMedia.CMReadOnlyDataBlockBuffer.+",
            "CoreMedia.CMReadOnlyDataBlockBuffer.+=", "CoreMedia.CMReadOnlyDataBlockBuffer.append"].contains(имя),
           входы.count >= 2, входы[1] == блок {
            параметры[1] = владелец(блок)
            функция = функция.replacingOccurrences(of: "$1", with: "$1.передать()")
        }
        let фабрика = (выход == видео && имя.hasPrefix("CoreVideo." + видео + "."))
            || (выход == блок && имя.hasPrefix("CoreMedia." + блок + "."))
            || (выход == "CoreVideo." + видео && имя == "AVFoundation.AVVideoCompositionRenderContext.makeMutablePixelBuffer")
        if фабрика, функция.hasPrefix("{ "), функция.hasSuffix(" }") {
            результат = владелец(выход)
            let размер = выход == блок ? ", длина: { $0.count }" : ""
            функция = "{ ВладелецAPI(" + функция.dropFirst(2).dropLast(2) + размер + ") }"
        }
        let изоляция = главныйАктор ? "@MainActor " : ""
        if функция.hasPrefix("{ ") {
            let префикс = (возможнаОшибка ? "try " : "") + (ожидает ? "await " : "")
            функция = "{ " + префикс + функция.dropFirst(2)
        }
        let префикс = изменяет ? "inout " : ""
        let эффектАдаптера = эффект + (адаптерМожетОтказать && !возможнаОшибка ? " throws" : "")
        return "\(функция) as \(изоляция)@Sendable (\(префикс)\(параметры.joined(separator: ", ")))\(эффектАдаптера) -> \(результат)"
    }

    var половиннаяТочность: Bool {
        (входы + [выход]).contains { $0.contains("Float16") || $0.contains("simd_half") }
    }
}

private enum Операторы {
    static let унарные: Set<String> = ["+", "-", "!", "~", ".!"]
    static let бинарные: Set<String> = [
        "+", "-", "*", "/", "%", "&+", "&-", "&*", "<<", ">>", "&<<", "&>>",
        "|", "&", "^", "==", "!=", "<", ">", "<=", ">=", "~=", "===", "!==",
        ".==", ".!=", ".<", ".>", ".<=", ".>=", ".&", ".|", ".^"
    ]
    static let присваивания: Set<String> = [
        "+=", "-=", "*=", "/=", "%=", "&+=", "&-=", "&*=", "<<=", ">>=", "&<<=", "&>>=", "|=", "&=", "^=",
        ".&=", ".|=", ".^="
    ]
}

private struct ПсевдонимРезультата: Hashable {
    let имя: String
    let тип: String
}

private extension Граф.Символ {
    var имя: String {
        pathComponents.map { String($0.prefix { $0 != "(" }) }.joined(separator: ".")
    }

    func разобрать(_ модуль: String, типы: Set<String>, версия: any ЦельДоступностиГрафа, подстановка: Подстановка?, связь: Граф.Связь?, кортежи: Bool,
                   точнаяСигнатура: Bool = false, glibcARM64: Bool = false,
                   псевдонимы: [String: ПсевдонимРезультата] = [:], foundationLinux: Bool = false) -> Result<Привязка, Отказ> {
        var внешние = Set<String>()
        var зависимости = Set<String>()
        func текстТипа(_ части: [Граф.Фрагмент]) -> String {
            части.enumerated().map { индекс, часть in
                // Граф расширения может объявлять вложенный тип у внешнего владельца.
                if индекс + 1 < части.count, части[индекс + 1].spelling.hasPrefix(".") { return часть.spelling }
                if индекс > 0, части[индекс - 1].spelling.hasSuffix(".") { return часть.spelling }
                let имя = часть.spelling
                // MacTypes.h объявляет OSType → FourCharCode → UInt32.
                if модуль == "CoreVideo", имя == "OSType", часть.kind == "typeIdentifier",
                   часть.preciseIdentifier == "c:@T@OSType" {
                    внешние.insert(имя)
                    return имя
                }
                guard !типы.contains(имя), let исходный = часть.модульТипа,
                      исходный != импортSDK(модуль), !поддерживается(имя) else { return имя }
                // C и Objective-C используют общие USR в разных SDK Apple.
                let источник: String
                switch (версия.домен, исходный, часть.preciseIdentifier) {
                case ("iOS", "AppKit", "c:objc(cs)NSTextAttachment"),
                     ("tvOS", "AppKit", "c:objc(cs)NSTextAttachment"),
                     ("tvOS", "AppKit", "c:objc(cs)NSCollectionLayoutSection"),
                     ("visionOS", "AppKit", "c:objc(cs)NSTextAttachment"):
                    источник = "UIKit"
                case ("iOS", "OpenGL", _), ("tvOS", "OpenGL", _):
                    источник = ["c:@T@GLint", "c:@T@GLuint", "c:@T@GLenum"].contains(часть.preciseIdentifier ?? "")
                        ? "OpenGLES" : исходный
                default:
                    источник = исходный
                }
                let полное = источник + "." + имя
                внешние.insert(полное)
                if источник != "Foundation", источник != импортSDK(модуль) { зависимости.insert(источник) }
                return полное
            }.joined()
        }
        let диапазоныData = foundationLinux && pathComponents.count == 2 && pathComponents.first == "Data"
            && ["removeSubrange(_:)", "replaceSubrange(_:with:)", "subdata(in:)"].contains(pathComponents[1])
        func доступенТип(_ тип: String) -> Bool {
            if диапазоныData, тип == "Range<Data.Index>" { return true }
            return составнойТип(тип, типы: типы, внешние: внешние, коллекции: подстановка?.запрос.тип != nil)
        }
        func пропуск(_ причина: String) -> Result<Привязка, Отказ> { .failure(Отказ(причина)) }
        guard availability?.allSatisfy({ $0.доступна(версия) }) != false else { return пропуск("доступность") }
        let вид = kind.identifier
        let оператор = вид == "swift.func.op"
        let ссылка = declarationFragments?.contains { $0.spelling == "inout" } == true
        guard (!ссылка || оператор),
              declarationFragments?.contains(where: { $0.spelling == "rethrows" }) != true
        else { return пропуск("эффект") }

        let изменяет = ссылка || declarationFragments?.contains { $0.spelling == "mutating" } == true
        let ожидает = declarationFragments?.contains { $0.spelling == "async" } == true
        if ожидает && изменяет { return пропуск("эффект") }
        if изменяет && !оператор && вид != "swift.method" { return пропуск("эффект") }
        if вид == "c.func" {
            guard pathComponents.count == 1, идентификатор(модуль), идентификатор(pathComponents[0]),
                  let сигнатура = functionSignature,
                  declarationFragments?.contains(where: { $0.spelling.contains("...") }) != true
            else { return пропуск("объявление") }
            func типC(_ части: [Граф.Фрагмент]) -> String? {
                let текст = части.filter { $0.kind != "internalParam" }.map(\.spelling)
                    .joined().trimmingCharacters(in: .whitespaces)
                switch текст {
                case "int", "pid_t": return "Int32"
                case "unsigned int": return "UInt32"
                case "float": return "Float"
                case "double": return "Double"
                case "__pid_t", "__uid_t", "__gid_t":
                    guard glibcARM64, части.contains(where: {
                        $0.kind == "typeIdentifier" && $0.spelling == текст && $0.preciseIdentifier == "c:@T@" + текст
                    }) else { return nil }
                    return текст == "__pid_t" ? "Int32" : "UInt32"
                default: return nil
                }
            }
            let параметры = сигнатура.parameters ?? []
            let входы = параметры.compactMap { типC($0.declarationFragments) }
            guard входы.count == параметры.count else { return пропуск("тип-входа") }
            let результат = сигнатура.returns ?? []
            let пустой = результат.map(\.spelling).joined().trimmingCharacters(in: .whitespaces) == "void"
            guard let выход = пустой ? "Void" : типC(результат) else { return пропуск("тип-результата") }
            let функция = модуль + "." + имя
            return .success(Привязка(имя: функция, выражение: функция, входы: входы, выход: выход))
        }
        let конструктор = вид == "swift.init"
        let вариант = вид == "swift.enum.case"
        let статический = оператор || вид == "swift.type.method" || вид == "swift.type.property" || вариант
        let свойство = вид == "swift.property" || вид == "swift.type.property"
        let метод = вид == "swift.method" || вид == "swift.type.method" || вид == "swift.subscript"
        let член = (оператор && pathComponents.count >= 2) || свойство || метод || конструктор || вариант
        let экземпляр = член && !статический && !конструктор
        let глобальное = вид == "swift.var"
        guard вид == "swift.func" || глобальное || оператор || член else { return пропуск("вид") }
        guard (член ? pathComponents.count >= 2 : pathComponents.count == 1), let запись = pathComponents.last else {
            return пропуск("вложенность")
        }
        let название = String(запись.prefix { $0 != "(" })
        guard идентификатор(модуль), оператор || идентификатор(название) else { return пропуск("имя") }
        let локальноеИмя = подстановка?.носитель ?? (член ? pathComponents.dropLast().joined(separator: ".") : "")
        var носитель = локальноеИмя
        if член, подстановка == nil, !доступенТип(носитель),
           let источник = связь?.владелец(Array(pathComponents.dropLast()), модуль: модуль) {
            носитель = источник + "." + локальноеИмя
            внешние.insert(носитель)
            if источник != "Foundation" && источник != импортSDK(модуль) { зависимости.insert(источник) }
        }
        if член && (!доступенТип(носитель) || !pathComponents.dropLast().allSatisfy(идентификатор)) {
            return пропуск("тип-получателя")
        }
        // Специализируем строковые методы URL с точной связью StringProtocol.
        let строковыйПараметрURL: String? = {
            guard foundationLinux, экземпляр, pathComponents.count == 2, pathComponents[0] == "URL",
                  ["append(path:directoryHint:)", "append(component:directoryHint:)",
                   "appending(path:directoryHint:)", "appending(component:directoryHint:)",
                   "append(components:directoryHint:)", "appending(components:directoryHint:)"].contains(запись),
                  let параметры = swiftGenerics?.parameters, параметры.count == 1,
                  let параметр = параметры.first, параметр.index == 0, параметр.depth == 0,
                  let ограничения = swiftGenerics?.constraints, ограничения.count == 1,
                  let ограничение = ограничения.first, ограничение.kind == "conformance",
                  ограничение.lhs == параметр.name, ограничение.rhs == "StringProtocol",
                  ограничение.rhsPrecise == "s:Sy"
            else { return nil }
            return параметр.name
        }()
        let списокКомпонентовURL = строковыйПараметрURL != nil
            && ["append(components:directoryHint:)", "appending(components:directoryHint:)"].contains(запись)
        // У сдвига правый операнд обобщён. Для встроенных целых выбираем тот же тип,
        // что и у левого операнда, только при явном ограничении BinaryInteger в графе.
        let параметрСдвига: String? = {
            guard модуль == "Swift", оператор, pathComponents.count == 2,
                  модульЦелого(носитель) != nil, ["<<", ">>", "<<=", ">>="].contains(название),
                  let обобщение = swiftGenerics, let параметры = обобщение.parameters,
                  параметры.count == 1, let параметр = параметры.first,
                  параметр.index == 0, параметр.depth == 1,
                  let ограничения = обобщение.constraints, ограничения.count == 1,
                  let ограничение = ограничения.first, ограничение.kind == "conformance",
                  ограничение.lhs == параметр.name, ограничение.rhs == "BinaryInteger",
                  ограничение.rhsPrecise == "s:Sz"
            else { return nil }
            return параметр.name
        }()
        let элементШаблонаURL: String? = {
            guard foundationLinux, вид == "swift.type.method",
                  pathComponents.dropLast().elementsEqual(["URL", "Template", "Value"]),
                  let ограничения = swiftGenerics?.constraints, ограничения.count == 2 else { return nil }
            let элемент: String
            switch запись {
            case "list(_:)": элемент = "String"
            case "associativeList(_:)": элемент = "(key: String, value: String)"
            default: return nil
            }
            let последовательность = "some Sequence<\(элемент)>"
            guard ограничения.contains(where: {
                $0.kind == "conformance" && $0.lhs == последовательность
                    && $0.rhs == "Sequence" && $0.rhsPrecise == "s:ST"
            }), ограничения.contains(where: {
                $0.kind == "sameType" && $0.lhs == "(\(последовательность)).Element"
                    && $0.rhs == элемент && $0.rhsPrecise == (элемент == "String" ? "s:SS" : nil)
            }) else { return nil }
            return элемент
        }()
        func уточнить(_ тип: String, вход: Bool = false) -> String {
            if вход, let элементШаблонаURL, тип == "some Sequence<\(элементШаблонаURL)>" {
                return элементШаблонаURL == "String" ? "[String]" : "[[String]]"
            }
            if вход, списокКомпонентовURL, let параметр = строковыйПараметрURL, тип == параметр + "..." {
                return "[String]"
            }
            if вход, тип == строковыйПараметрURL { return "String" }
            if вход, тип == параметрСдвига { return носитель }
            if диапазоныData, тип == "Range<Self.Index>" { return "Range<Data.Index>" }
            if foundationLinux, носитель == "Data", ["insert(_:at:)", "remove(at:)"].contains(запись) {
                if тип == "Self.Element" { return "UInt8" }
                if тип == "Self.Index" { return "Data.Index" }
            }

            if тип.hasSuffix("!"),
               (вид == "swift.func" && identifier?.precise == "c:@F@" + название)
                || (глобальное && identifier?.precise == "c:@" + название) {
                // У C-параметра без сведений о допустимости nil требуем значение.
                // Возможный nil в результате сохраняется без принудительного разворачивания.
                return String(тип.dropLast()) + (вход ? "" : "?")
            }
            func раскрытьМодуль(_ имя: String) -> String? {
                guard модуль == "Swift", имя == "Self.Magnitude" || имя == носитель + ".Magnitude" else {
                    return nil
                }
                return модульЦелого(носитель)
            }
            // Скаляр из отдельной карточки нельзя повторно добавить в общий выпуск SDK.
            if точнаяСигнатура, let раскрытый = раскрытьМодуль(тип) { return раскрытый }
            if кортежи, тип.first == "(", тип.last == ")" {
                let поля = тип.dropFirst().dropLast().components(separatedBy: ", ").map { поле in
                    let части = поле.components(separatedBy: ": ")
                    guard части.count == 2 else { return поле }
                    if части[1] == "Self" { return части[0] + ": " + носитель }
                    if let раскрытый = раскрытьМодуль(части[1]) { return части[0] + ": " + раскрытый }
                    return поле
                }
                return "(" + поля.joined(separator: ", ") + ")"
            }
            return подстановка?.заменить(тип) ?? (тип == "Self" ? носитель : тип)
        }
        let свободная = подстановка?.запрос.функция != nil
        let полноеИмя = модуль + "." + (член ? локальноеИмя + "." + название : свободная ? носитель : имя)
        // В этих модулях одноимённый тип перекрывает имя модуля в выражении.
        let перекрыт = модуль == "AudioUnit" || модуль == "IOSurface"
        var выражение = полноеИмя
        if перекрыт && вид == "swift.func" {
            зависимости.insert("func \(модуль).\(название)")
            выражение = название
        }
        var входы: [String] = экземпляр ? [носитель] : []
        var меткиКлюча: [String] = []
        let получатель = экземпляр ? "$0" : носитель
        let выход: String
        if вариант {
            let текст = текстТипа(declarationFragments ?? [])
            let имяВарианта = текст.hasPrefix("case `") ? "`" + название + "`" : название
            let начало = "case " + имяВарианта
            выход = носитель
            if запись == название, текст == начало {
                выражение = "{ \(носитель).\(имяВарианта) }"
            } else {
                guard текст.hasPrefix(начало + "("), текст.hasSuffix(")"),
                      запись.hasPrefix(название + "("), запись.hasSuffix(")") else { return пропуск("вариант") }
                let список = запись.dropFirst(название.count + 1).dropLast()
                меткиКлюча = список.split(separator: ":").map(String.init)
                guard !меткиКлюча.isEmpty, список == меткиКлюча.map({ $0 + ":" }).joined(),
                      меткиКлюча.allSatisfy({ $0 == "_" || идентификатор($0) }),
                      let поля = поляВарианта(текст.dropFirst(начало.count + 1).dropLast()),
                      поля.count == меткиКлюча.count else { return пропуск("вариант") }
                var аргументы: [String] = []
                for (индекс, метка) in меткиКлюча.enumerated() {
                    let префикс = метка == "_" ? "" : метка + ": "
                    let поле = поля[индекс]
                    guard поле.hasPrefix(префикс) else { return пропуск("метки") }
                    входы.append(уточнить(String(поле.dropFirst(префикс.count))))
                    аргументы.append(префикс + "$\(индекс)")
                }
                выражение = "{ \(носитель).\(имяВарианта)(\(аргументы.joined(separator: ", "))) }"
            }
        } else if свойство || глобальное {
            let текст = текстТипа(declarationFragments ?? [])
            guard let начало = текст.range(of: ": ") else { return пропуск("объявление") }
            let тип = String(текст[начало.upperBound...]).components(separatedBy: " {").first ?? ""
            let ссылка = declarationFragments?.last(where: { $0.kind == "typeIdentifier" })?.preciseIdentifier
            let псевдоним = ссылка.flatMap { псевдонимы[$0] }
            let диапазонФрагментаURL = foundationLinux && экземпляр && носитель == "URLComponents"
                && тип == "Range<String.Index>?"
                && ["Scheme", "User", "Password", "Host", "Port", "Path", "Query", "Fragment"]
                    .contains(where: { название == "rangeOf" + $0 })
            if диапазонФрагментаURL { выход = "[Int]?" }
            else if let псевдоним, псевдоним.имя == тип { выход = псевдоним.тип }
            else { выход = уточнить(тип) }
            if глобальное && !(текст.hasPrefix("let " + название + ": ") || текст.hasPrefix("var " + название + ": ")) {
                return пропуск("объявление")
            }
            if глобальное && перекрыт {
                let объявление = текст.hasPrefix("let ") ? "let" : "var"
                зависимости.insert("\(объявление) \(модуль).\(название)")
                выражение = "{ \(название) }"
            } else {
                выражение = "{ \(глобальное ? импортSDK(модуль) : получатель).\(название) }"
            }
            if диапазонФрагментаURL {
                выражение = "{ guard let bytes = $0.string?.utf8, let range = $0.\(название), let lower = range.lowerBound.samePosition(in: bytes), let upper = range.upperBound.samePosition(in: bytes) else { return nil }; return [bytes.distance(from: bytes.startIndex, to: lower), bytes.distance(from: bytes.startIndex, to: upper)] }"
            }
        } else {
            guard let сигнатура = functionSignature else { return пропуск("объявление") }
            let параметры = сигнатура.parameters ?? []
            входы += параметры.map { параметр in
                let текст = текстТипа(параметр.declarationFragments)
                let тип = текст.range(of: ": ").map { String(текст[$0.upperBound...]) } ?? текст
                return уточнить(тип, вход: true)
            }
            if конструктор {
                let объявление = (declarationFragments ?? []).map(\.spelling).joined()
                guard название == "init", объявление.contains("init"), !объявление.contains("init!")
                else { return пропуск("объявление") }
                выход = носитель + (объявление.contains("init?") ? "?" : "")
            } else {
                let результат = уточнить(текстТипа(сигнатура.returns ?? []))
                выход = ["()", "Swift.Void"].contains(результат) ? "Void" : результат
            }
            if оператор {
                guard !ожидает, declarationFragments?.contains(where: { $0.spelling == "throws" }) != true,
                      запись == название + "(" + String(repeating: "_:", count: входы.count) + ")"
                else { return пропуск("оператор") }
                if входы.count == 1, !изменяет, Операторы.унарные.contains(название),
                   declarationFragments?.contains(where: { $0.spelling == "postfix" }) != true {
                    выражение = "{ \(название)$0 }"
                } else if входы.count == 2,
                          изменяет ? (выход == "Void" && Операторы.присваивания.contains(название)) : Операторы.бинарные.contains(название) {
                    выражение = "{ $0 \(название) $1 }"
                } else { return пропуск("оператор") }
            } else if метод || конструктор || свободная {
                guard запись.hasSuffix(")"), запись.hasPrefix(название + "(") else { return пропуск("метки") }
                let список = запись.dropFirst(название.count + 1).dropLast()
                let метки = список.split(separator: ":").map(String.init)
                guard метки.count == параметры.count,
                      список == метки.map({ $0 + ":" }).joined(),
                      метки.allSatisfy({ $0 == "_" || идентификатор($0) }) else { return пропуск("метки") }
                меткиКлюча = экземпляр ? ["_"] + метки : метки
                let аргументы = метки.enumerated().map { индекс, метка in
                    (метка == "_" ? "" : метка + ": ") + "$\(экземпляр ? индекс + 1 : индекс)"
                }.joined(separator: ", ")
                let экранированное = "`" + название + "`"
                let имяВызова = declarationFragments?.contains(where: {
                    $0.kind == "identifier" && $0.spelling == экранированное
                }) == true ? экранированное : название
                let вызов: String
                if конструктор { вызов = носитель }
                else if свободная { вызов = перекрыт ? имяВызова : импортSDK(модуль) + "." + имяВызова }
                else { вызов = получатель + "." + имяВызова }
                if вид == "swift.subscript" {
                    выражение = "{ \(получатель)[\(аргументы)] }"
                } else {
                    выражение = "{ \(вызов)(\(аргументы)) }"
                }
            }
        }
        // Без адресного импорта порядок файлов определяет, видны ли расширения профиля из ColorSync.
        if модуль == "CoreGraphics", (входы + [выход, носитель]).contains(where: {
            $0 == "ColorSyncProfile" || $0 == "ColorSyncProfile?"
        }) {
            зависимости.insert("class ColorSync.ColorSyncProfile")
        }
        guard входы.allSatisfy({ доступенТип($0) || (кортежи && поляКортежа($0) != nil) })
        else { return пропуск("тип-входа") }
        guard выход == "Void" || доступенТип(выход) || (кортежи && поляКортежа(выход) != nil)
        else { return пропуск("тип-результата") }
        var отказАдаптера = false
        if элементШаблонаURL == "(key: String, value: String)",
           входы == ["[[String]]"], выход == "URL.Template.Value",
           выражение == "{ URL.Template.Value.associativeList($0) }" {
            выражение = "{ guard $0.allSatisfy({ $0.count == 2 }) else { throw POSIXError(.EINVAL) }; let pairs = $0.map { (key: $0[0], value: $0[1]) }; guard Set(pairs.map { $0.key }).count == pairs.count else { throw POSIXError(.EEXIST) }; return URL.Template.Value.associativeList(pairs) }"
            отказАдаптера = true
        }
        if списокКомпонентовURL, входы == ["URL", "[String]", "URL.DirectoryHint"],
           выход == (изменяет ? "Void" : "URL") {
            let завершение = изменяет ? "$0 =" : "return"
            выражение = "{ guard let last = $1.last else { throw POSIXError(.EINVAL) }; let base = $1.dropLast().reduce($0) { url, component in url.appending(component: component, directoryHint: .isDirectory) }; \(завершение) base.appending(component: last, directoryHint: $2) }"
            отказАдаптера = true
        }
        if foundationLinux {
            let условие: String?
            let интервал = "$0.end.timeIntervalSinceReferenceDate.isFinite && $0.duration.isFinite && $0.duration >= 0"
            let параИнтервалов = интервал + " && $1.end.timeIntervalSinceReferenceDate.isFinite && $1.duration.isFinite && $1.duration >= 0"
            switch (полноеИмя, выражение, входы, выход, изменяет) {
            case ("FoundationEssentials.Data.subscript", "{ $0[$1] }", ["Data", "Data.Index"], "UInt8", false),
                 ("FoundationEssentials.Data.index", "{ $0.index(after: $1) }", ["Data", "Data.Index"], "Data.Index", false):
                условие = "$0.startIndex <= $1 && $1 < $0.endIndex"
            case ("FoundationEssentials.Data.removeSubrange", "{ $0.removeSubrange($1) }", ["Data", "Range<Data.Index>"], "Void", true),
                 ("FoundationEssentials.Data.replaceSubrange", "{ $0.replaceSubrange($1, with: $2) }", ["Data", "Range<Data.Index>", "Data"], "Void", true),
                 ("FoundationEssentials.Data.subdata", "{ $0.subdata(in: $1) }", ["Data", "Range<Data.Index>"], "Data", false):
                условие = "$0.startIndex <= $1.lowerBound && $1.upperBound <= $0.endIndex"
            case ("FoundationEssentials.Data.remove", "{ $0.remove(at: $1) }", ["Data", "Data.Index"], "UInt8", true):
                условие = "$0.startIndex <= $1 && $1 < $0.endIndex"
            case ("FoundationEssentials.Data.insert", "{ $0.insert($1, at: $2) }", ["Data", "UInt8", "Data.Index"], "Void", true):
                условие = "$0.startIndex <= $2 && $2 <= $0.endIndex"
            case ("FoundationEssentials.Data.index", "{ $0.index(before: $1) }", ["Data", "Data.Index"], "Data.Index", false):
                условие = "$0.startIndex < $1 && $1 <= $0.endIndex"
            case ("FoundationEssentials.Data.advanced", "{ $0.advanced(by: $1) }", ["Data", "Int"], "Data", false),
                 ("FoundationEssentials.Data.removeFirst", "{ $0.removeFirst($1) }", ["Data", "Int"], "Void", true),
                 ("FoundationEssentials.Data.removeLast", "{ $0.removeLast($1) }", ["Data", "Int"], "Void", true):
                условие = "0 <= $1 && $1 <= $0.count"
            case ("FoundationEssentials.DateInterval.init", "{ DateInterval(start: $0, duration: $1) }", ["Date", "TimeInterval"], "DateInterval", false):
                условие = "$1.isFinite && $1 >= 0 && ($0.timeIntervalSinceReferenceDate + $1).isFinite"
            case ("FoundationEssentials.DateInterval.init", "{ DateInterval(start: $0, end: $1) }", ["Date", "Date"], "DateInterval", false):
                условие = "$0 <= $1 && $1.timeIntervalSince($0).isFinite"
            case ("FoundationEssentials.DateInterval.contains", "{ $0.contains($1) }", ["DateInterval", "Date"], "Bool", false):
                условие = интервал
            case ("FoundationEssentials.DateInterval.intersects", "{ $0.intersects($1) }", ["DateInterval", "DateInterval"], "Bool", false),
                 ("FoundationEssentials.DateInterval.intersection", "{ $0.intersection(with: $1) }", ["DateInterval", "DateInterval"], "DateInterval?", false):
                условие = параИнтервалов
            case ("FoundationEssentials.DateInterval.duration", "{ $0.duration }", ["DateInterval"], "TimeInterval", false),
                 ("FoundationEssentials.DateInterval.start", "{ $0.start }", ["DateInterval"], "Date", false),
                 ("FoundationEssentials.DateInterval.end", "{ $0.end }", ["DateInterval"], "Date", false):
                условие = интервал
            case (let имя, let код, ["DateInterval", "DateInterval"], "Bool", false)
                where ["==", "!=", "<", "<=", ">", ">="].contains(where: { знак in
                    имя == "FoundationEssentials.DateInterval." + знак && код == "{ $0 \(знак) $1 }"
                }):
                условие = параИнтервалов
            default:
                условие = nil
            }
            if let условие {
                let вызов = выражение.dropFirst(2).dropLast(2)
                выражение = "{ guard \(условие) else { throw POSIXError(.ERANGE) }; return \(вызов) }"
                отказАдаптера = true
            }
        }
        return .success(Привязка(имя: полноеИмя, выражение: выражение, входы: входы, выход: выход,
                                 метки: экземпляр && !списокКомпонентовURL ? [] : меткиКлюча,
                                 меткиЭкземпляра: экземпляр ? меткиКлюча : [],
                                 зависимости: зависимости.sorted(),
                                 возможнаОшибка: declarationFragments?.contains { $0.spelling == "throws" } == true,
                                 изменяет: изменяет, доступ: глобальное ? .чтение : nil, ожидает: ожидает, адаптерМожетОтказать: отказАдаптера))
    }
}

private extension Граф {
    func операции(_ выбор: [Символ], версия: any ЦельДоступностиГрафа, подстановка: Подстановка? = nil,
                  точныеИмена: Set<String> = [], индекс: ИндексРазбора? = nil) -> [(Символ, Result<Привязка, Отказ>)] {
        let чтение = разобрать(выбор, версия: версия, подстановка: подстановка, точныеИмена: точныеИмена, индекс: индекс)
        var операции = Array(zip(выбор, чтение))
        for (символ, результат) in zip(выбор, чтение) {
            let вид = символ.kind.identifier
            let экземпляр = вид == "swift.property"
            guard экземпляр || вид == "swift.type.property",
                  case .success(let свойство) = результат,
                  let объявление = символ.declarationFragments?.map(\.spelling).joined(),
                  объявление.hasSuffix(" { get set }"), !объявление.contains("(set)") else { continue }
            // Выражение чтения уже содержит полное имя типа для статического свойства.
            let входы = свойство.входы + [свойство.выход]
            var выражение = "\(свойство.выражение.dropLast(2)) = $\(свойство.входы.count) }"
            let исходноеВыражение = выражение
            if module.name == "FoundationEssentials", module.platform?.operatingSystem?.name == "linux",
               экземпляр, входы.first == "URLComponents", входы.count == 2,
               let имя = символ.pathComponents.last {
                let разделители: String? = switch (имя, входы[1]) {
                case ("percentEncodedUser", "String?"), ("percentEncodedPassword", "String?"): ""
                case ("percentEncodedPath", "String"): "@/"
                case ("percentEncodedQuery", "String?"), ("percentEncodedFragment", "String?"): "@/?"
                default: nil
                }
                if let разделители {
                    let тип = входы[1]
                    let значение = тип == "String?" ? "value" : "$1"
                    let шаблон = #"\A(?:[A-Za-z0-9._~!$&'()*+,;=:\#(разделители)-]|%[A-Fa-f0-9]{2})*\z"#
                    let проверка = "\(значение).range(of: \(String(reflecting: шаблон)), options: .regularExpression) != nil"
                    let условие = тип == "String?" ? "if let value = $1 { guard \(проверка) else { throw POSIXError(.EINVAL) } }"
                                                   : "guard \(проверка) else { throw POSIXError(.EINVAL) }"
                    выражение = "{ \(условие); $0.\(имя) = $1 }"
                } else if имя == "percentEncodedQueryItems", входы[1] == "[URLQueryItem]?" {
                    let шаблонИмени = #"\A(?:[A-Za-z0-9._~!$'()*+,;:@/?-]|%[A-Fa-f0-9]{2})*\z"#
                    let шаблонЗначения = #"\A(?:[A-Za-z0-9._~!$&'()*+,;=:@/?-]|%[A-Fa-f0-9]{2})*\z"#
                    let имяДопустимо = "item.name.range(of: \(String(reflecting: шаблонИмени)), options: .regularExpression) != nil"
                    let значениеДопустимо = "item.value.map { $0.range(of: \(String(reflecting: шаблонЗначения)), options: .regularExpression) != nil } ?? true"
                    let проверка = "guard $1?.allSatisfy({ item in \(имяДопустимо) && (\(значениеДопустимо)) }) ?? true else { throw POSIXError(.EINVAL) }"
                    выражение = "{ \(проверка); $0.percentEncodedQueryItems = $1 }"
                }
            }
            if module.name == "FoundationEssentials", module.platform?.operatingSystem?.name == "linux", экземпляр {
                switch (свойство.имя, входы, исходноеВыражение) {
                case ("FoundationEssentials.DateInterval.end", ["DateInterval", "Date"], _):
                    выражение = "{ guard $0.duration >= 0 && $0.end.timeIntervalSinceReferenceDate.isFinite && $0.start <= $1 && $1.timeIntervalSince($0.start).isFinite else { throw POSIXError(.ERANGE) }; $0.end = $1 }"
                case ("FoundationEssentials.DateInterval.duration", ["DateInterval", "TimeInterval"], _):
                    выражение = "{ guard $0.duration >= 0 && $0.end.timeIntervalSinceReferenceDate.isFinite && $1.isFinite && $1 >= 0 && ($0.start.timeIntervalSinceReferenceDate + $1).isFinite else { throw POSIXError(.ERANGE) }; $0.duration = $1 }"
                case ("FoundationEssentials.URLComponents.encodedHost", ["URLComponents", "String?"], "{ $0.encodedHost = $1 }"):
                    let escape = "%[A-Fa-f0-9]{2}"
                    let name = "(?:[A-Za-z0-9._~!$&'()*+,;=-]|\(escape))*"
                    let address = "[A-Za-z0-9._~!$&'()*+,;=:-]*"
                    let zone = "(?:[A-Za-z0-9._~-]|\(escape))*"
                    let шаблон = #"\A(?:\#(name)|\[\#(address)(?:%25\#(zone))?\])\z"#
                    let проверка = "if let value = $1 { guard value.range(of: \(String(reflecting: шаблон)), options: .regularExpression) != nil else { throw POSIXError(.EINVAL) } }"
                    выражение = "{ \(проверка); $0.encodedHost = $1 }"
                case ("FoundationEssentials.URLComponents.scheme", ["URLComponents", "String?"], "{ $0.scheme = $1 }"):
                    выражение = "{ if let value = $1 { let letter = { (byte: UInt8) in (65...90).contains(byte) || (97...122).contains(byte) }; guard let first = value.utf8.first, letter(first), value.utf8.dropFirst().allSatisfy({ letter($0) || (48...57).contains($0) || [43, 45, 46].contains($0) }) else { throw POSIXError(.EINVAL) } }; $0.scheme = $1 }"
                case ("FoundationEssentials.URLComponents.port", ["URLComponents", "Int?"], "{ $0.port = $1 }"):
                    выражение = "{ if let value = $1, value < 0 { throw POSIXError(.ERANGE) }; $0.port = $1 }"
                default:
                    break
                }
            }
            let запись = Привязка(имя: свойство.имя, выражение: выражение, входы: входы,
                                  выход: "Void", зависимости: свойство.зависимости, специализация: свойство.специализация,
                                  изменяет: экземпляр, доступ: .запись, адаптерМожетОтказать: выражение != исходноеВыражение)
            операции.append((символ, .success(запись)))
        }
        return операции
    }

    // Граф описывает объявления. Наследование только предлагает выражение для проверки SIL.
    // В пределах одного графа берём однозначную цепочку доступных классов верхнего уровня.
    func наследуемые(_ версия: ПлатформаApple, имена: Set<String>? = nil)
        -> [(Символ, Result<Привязка, Отказ>)] {
        let индекс = индексРазбора(версия)
        let классы = symbols.filter { $0.kind.identifier == "swift.class" && $0.pathComponents.count == 1 }
        let поИмени = Dictionary(grouping: классы, by: { $0.pathComponents[0] })
        let поКлючу = Dictionary(grouping: классы, by: { $0.identifier?.precise ?? "" })
        var имя = [String: String]()
        for (ключ, группа) in поКлючу where !ключ.isEmpty && группа.count == 1 {
            let тип = группа[0], название = тип.pathComponents[0]
            guard поИмени[название]?.count == 1, индекс.типы.contains(название),
                  тип.swiftGenerics == nil, !индекс.устарел(тип) else { continue }
            имя[ключ] = название
        }
        var базы = [String: Set<String>]()
        for связь in relationships ?? [] where связь.kind == "inheritsFrom" {
            базы[связь.source, default: []].insert(связь.target)
        }
        let объявления = Dictionary(grouping: symbols.filter {
            $0.kind.identifier == "swift.init" && $0.pathComponents.count == 2
        }, by: { $0.pathComponents[0] })
        var выбор = [Символ]()
        var переходы = [(Символ, Result<Привязка, Отказ>)]()
        for ключ in имя.keys.sorted() {
            let потомок = имя[ключ]!
            let тип = module.name + "." + потомок
            let нужныВызовы = имена?.contains(тип + ".init") ?? true
            let нуженПереход = имена?.contains(тип) ?? true
            guard нужныВызовы || нуженПереход else { continue }
            var цепочка = [String](), посещены: Set<String> = [ключ]
            var текущий = ключ, годится = true
            while let родители = базы[текущий] {
                guard родители.count == 1, let база = родители.first, посещены.insert(база).inserted
                else { годится = false; break }
                guard имя[база] != nil else { break }
                цепочка.append(база)
                текущий = база
            }
            guard годится else { continue }
            if нуженПереход, ключ != ИндексСсылокSDK.ключ(потомок),
               let родитель = цепочка.first, let база = имя[родитель],
               let символ = поКлючу[ключ]?.first, !отказИсполнения(символ) {
                переходы.append((символ, .success(приведение(потомок, к: база))))
            }
            guard нужныВызовы else { continue }
            // Ближайшее объявление закрывает одноимённую группу, включая недоступные
            // перегрузки. Внутри самой группы сохраняем различные типы параметров.
            var заняты = Set((объявления[потомок] ?? []).map { $0.pathComponents[1] })
            for база in цепочка {
                let группа = объявления[имя[база]!] ?? []
                for с in группа where !заняты.contains(с.pathComponents[1]) {
                    guard let номер = с.identifier?.precise, индекс.владельцы[номер]?.target == база,
                          с.swiftGenerics == nil, !индекс.устарел(с), !отказИсполнения(с) else { continue }
                    выбор.append(Символ(swiftGenerics: nil, swiftExtension: с.swiftExtension, identifier: с.identifier, kind: с.kind,
                        pathComponents: [потомок, с.pathComponents[1]], functionSignature: с.functionSignature,
                        availability: с.availability, declarationFragments: с.declarationFragments))
                }
                заняты.formUnion(группа.map { $0.pathComponents[1] })
            }
        }
        return переходы + операции(выбор, версия: версия, индекс: индекс)
    }

    private func приведение(_ тип: String, к базе: String) -> Привязка {
        Привязка(имя: module.name + "." + тип, выражение: "{ $0 as " + базе + " }",
                 входы: [тип], выход: базе, зависимости: module.зависимости, указыватьВыход: true)
    }

    // Связь наследования разрешает обычное приведение Swift к базовому классу.
    private func приведения(_ версия: any ЦельДоступностиГрафа) -> [String: Привязка] {
        let сетевыеКлассыLinux = версия.домен == "Linux" && module.name == "FoundationNetworking"
        var классы: [String: String] = [:]
        for символ in symbols where символ.kind.identifier == "swift.class" && символ.pathComponents.count == 1 {
            let имя = символ.pathComponents[0]
            guard идентификатор(имя), символ.availability?.allSatisfy({ $0.доступна(версия) }) != false,
                  let ключ = символ.identifier?.precise,
                  ключ == ИндексСсылокSDK.ключ(имя) || (сетевыеКлассыLinux && ключ.hasPrefix("s:") && символ.swiftGenerics == nil)
            else { continue }
            if классы[ключ] == nil { классы[ключ] = имя }
            else { классы[ключ] = "" }
        }
        var базы: [String: Set<String>] = [:]
        for связь in relationships ?? [] where связь.kind == "inheritsFrom" && классы[связь.source] != nil {
            базы[связь.source, default: []].insert(связь.target)
        }
        var итог: [String: Привязка] = [:]
        for (ключ, цели) in базы {
            guard цели.count == 1, let цель = цели.first, let тип = классы[ключ], !тип.isEmpty,
                  let база = классы[цель], !база.isEmpty, база != тип, идентификатор(module.name) else { continue }
            итог[ключ] = приведение(тип, к: база)
        }
        return итог
    }

    /// Короткий ключ сохраняется, пока он задаёт единственное выражение.
    // Один неизменный граф и одна цель на весь набор специализаций.
    private func псевдонимыЦелых(_ версия: any ЦельДоступностиГрафа) -> [String: ПсевдонимРезультата] {
        guard module.name == "Swift", версия.домен == "Linux" else { return [:] }
        let номинальные = Dictionary(grouping: symbols.filter {
            $0.kind.identifier == "swift.struct" && $0.identifier != nil
        }) { $0.identifier!.precise }
        var определения: [String: Set<ПсевдонимРезультата>] = [:]
        for символ in symbols where символ.kind.identifier == "swift.typealias" {
            let части = символ.declarationFragments ?? []
            let ссылки = части.filter { $0.kind == "typeIdentifier" }
            guard let id = символ.identifier?.precise, символ.pathComponents.count == 2,
                  символ.pathComponents.allSatisfy(идентификатор),
                  символ.availability?.allSatisfy({ $0.доступна(версия) }) != false,
                  ссылки.count == 1, let ссылка = ссылки.first, let цель = ссылка.preciseIdentifier,
                  let структуры = номинальные[цель], структуры.count == 1,
                  структуры[0].pathComponents == [ссылка.spelling],
                  структуры[0].availability?.allSatisfy({ $0.доступна(версия) }) != false,
                  модульЦелого(ссылка.spelling) != nil,
                  части.map(\.spelling).joined() == "typealias \(символ.pathComponents[1]) = \(ссылка.spelling)"
            else { continue }
            определения[id, default: []].insert(.init(имя: символ.pathComponents.joined(separator: "."), тип: ссылка.spelling))
        }
        return определения.compactMapValues { $0.count == 1 ? $0.first : nil }
    }

    struct ИндексРазбора {
        let типы: Set<String>
        let владельцы: [String: Связь]
        fileprivate let псевдонимы: [String: ПсевдонимРезультата]
        let устарел: (Символ) -> Bool
    }

    func индексРазбора(_ версия: any ЦельДоступностиГрафа) -> ИндексРазбора {
        var владельцы: [String: Связь] = [:]
        var неоднозначные = Set<String>()
        for связь in relationships ?? [] where связь.kind == "memberOf" && !связь.source.isEmpty {
            if let первая = владельцы[связь.source],
               первая.target != связь.target || первая.targetFallback != связь.targetFallback {
                неоднозначные.insert(связь.source)
            } else { владельцы[связь.source] = связь }
        }
        for ключ in неоднозначные { владельцы.removeValue(forKey: ключ) }
        return ИндексРазбора(типы: типыЗначений(версия), владельцы: владельцы, псевдонимы: псевдонимыЦелых(версия), устарел: фильтрУстаревших(версия))
    }

    func разобрать(_ выбор: [Символ], версия: any ЦельДоступностиГрафа, подстановка: Подстановка? = nil,
                   кортежи: Bool = false, точныеИмена: Set<String> = [], индекс: ИндексРазбора? = nil) -> [Result<Привязка, Отказ>] {
        let сведения = индекс ?? индексРазбора(версия)
        var типы = сведения.типы
        if let подстановка { типы.insert(подстановка.носитель) }
        if let маска = подстановка?.типМаски { типы.insert(маска) }
        let базовые = выбор.contains { $0.kind.identifier == "swift.class" } ? приведения(версия) : [:]
        let устарел = сведения.устарел
        let glibcARM64 = module.name == "Glibc" && module.platform?.architecture == "aarch64"
            && module.platform?.operatingSystem?.name == "linux" && module.platform?.environment == "gnu"
        var записи = выбор.map { символ -> Result<Привязка, Отказ> in
            if отказИсполнения(символ) { return .failure(Отказ("отказ-исполнения")) }
            if устарел(символ) { return .failure(Отказ("deprecated")) }
            let ключ = символ.identifier?.precise ?? ""
            if символ.kind.identifier == "swift.class", let приведение = базовые[ключ],
               символ.pathComponents == приведение.входы { return .success(приведение) }
            let связь = сведения.владельцы[ключ]
            let точная = !точныеИмена.isEmpty && точныеИмена.contains(module.name + "." + символ.имя)
            return символ.разобрать(module.name, типы: типы, версия: версия, подстановка: подстановка,
                                    связь: связь, кортежи: кортежи, точнаяСигнатура: точная,
                                    glibcARM64: glibcARM64, псевдонимы: сведения.псевдонимы,
                                    foundationLinux: module.name == "FoundationEssentials" && module.platform?.operatingSystem?.name == "linux").map { исходная in
                var запись = исходная
                запись.зависимости = Set(module.зависимости + исходная.зависимости).sorted()
                запись.специализация = подстановка?.запрос
                return запись
            }
        }
        func коллизии() -> Set<String> {
            var первые: [String: Привязка] = [:]
            var разные = Set<String>()
            for case .success(let запись) in записи {
                let ключ = запись.ключ
                if let первая = первые[ключ] {
                    if первая.вызов != запись.вызов { разные.insert(ключ) }
                } else { первые[ключ] = запись }
            }
            return разные
        }
        let короткие = коллизии()
        guard !короткие.isEmpty else { return записи }
        for индекс in записи.indices {
            guard case .success(var запись) = записи[индекс], короткие.contains(запись.ключ),
                  !запись.меткиЭкземпляра.isEmpty else { continue }
            запись.метки = запись.меткиЭкземпляра
            записи[индекс] = .success(запись)
        }
        // Короткое имя не должно перейти к новой перегрузке с меткой «_».
        let полные = коллизии().union(короткие)
        for индекс in записи.indices {
            guard case .success(var запись) = записи[индекс], полные.contains(запись.ключ) else { continue }
            запись.указыватьВыход = true
            записи[индекс] = .success(запись)
        }
        let одинаковые = коллизии()
        for индекс in записи.indices {
            guard case .success(var запись) = записи[индекс], одинаковые.contains(запись.ключ),
                  ["swift.property", "swift.type.property"].contains(выбор[индекс].kind.identifier) else { continue }
            запись.доступ = .чтение
            записи[индекс] = .success(запись)
        }
        return записи
    }
}

private extension Граф {
    func дляСпециализаций(_ запросы: [Специализация], версия: ПлатформаApple,
                          принять: (Подстановка, [(Символ, Result<Привязка, Отказ>)]) throws -> Void) throws {
        guard !запросы.isEmpty, Set(запросы).count == запросы.count
        else { throw Отказ("Пустой список или повтор специализации") }
        let индекс = индексРазбора(версия)
        let группы = Dictionary(grouping: symbols, by: { $0.pathComponents.first ?? "" })
        for запрос in запросы {
            let подстановка = try Подстановка(запрос, граф: self, версия: версия, известныеТипы: индекс.типы)
            let выбор = (группы[запрос.тип ?? запрос.функция ?? ""] ?? []).filter { запрос.включает($0) }
            let записи = операции(выбор, версия: версия, подстановка: подстановка, индекс: индекс)
            guard записи.contains(where: { (try? $0.1.get()) != nil })
            else { throw Отказ("Нет кандидатов для " + подстановка.носитель) }
            try принять(подстановка, записи)
        }
    }
}

struct ОтсевСпециализации: Encodable {
    let ключ: String
    let объявление: String?
    let слева: String
    let справа: String
    let протокол: String?
}

private extension Подстановка {
    // Сначала проверяем равенства, чтобы сохранить прежние основания отсева.
    func противоречие(_ символ: Граф.Символ) -> (String, String, String?)? {
        func число(_ имя: String) -> Bool {
            имя.wholeMatch(of: #/(?:SIMD(?:2|3|4|8|16|32|64)<)?(?:U?Int(?:8|16|32|64|128)?|Float16|Float|Double)>?/#) != nil
                && имя.hasPrefix("SIMD") == имя.hasSuffix(">")
        }
        for условие in символ.swiftGenerics?.constraints ?? [] where условие.kind == "sameType" {
            guard let слева = условие.lhs, let справа = условие.rhs else { continue }
            let а = заменить(слева), б = заменить(справа)
            if а != б && число(а) && число(б) { return (а, б, nil) }
        }
        // Для Bool доказано отсутствие естественного порядка. Смотрим
        // ограничение объявления, поэтому перегрузки с компаратором остаются.
        let условияПорядка = (символ.swiftGenerics?.constraints ?? []) + (символ.swiftExtension?.constraints ?? [])
        if условияПорядка.contains(where: {
            $0.kind == "conformance" && $0.rhs == "Comparable" && $0.rhsPrecise == "s:SL"
                && $0.lhs.map(заменить) == "Bool"
        }), let id = символ.identifier?.precise {
            let методы = ["s:STsSL7ElementRpzrlE3minABSgyF", "s:STsSL7ElementRpzrlE3maxABSgyF",
                          "s:STsSL7ElementRpzrlE6sortedSayABGyF", "s:SMsSkRzSL7ElementSTRpzrlE4sortyyF"]
            if ["s:s3minyxx_xtSLRzlF", "s:s3maxyxx_xtSLRzlF"].contains(id)
                || методы.contains(where: { id.hasPrefix($0 + "::SYNTHESIZED::") }) {
                return ("Bool", "Comparable", "s:SL")
            }
        }
        if запрос.тип == "Slice", let база = значения["Base"], значения["Base.Element"] != nil,
           ["Array<", "ArraySlice<", "ContiguousArray<"].contains(where: { база.hasPrefix($0) }) {
            switch символ.identifier?.precise {
            case "s:s5SliceV12deinitializeSwySryqd__GRszlF":
                return (база, "UnsafeMutableBufferPointer<Element>", nil)
            case "s:s20LazySequenceProtocolPs8ElementsQzRszrlE8elementsxvp::SYNTHESIZED::s:s5SliceV":
                return (база, "LazySequenceProtocol", "s:s20LazySequenceProtocolP")
            case "s:Slss5SliceVyxG11SubSequenceRtzrlEyACSny5IndexQzGcip::SYNTHESIZED::s:s5SliceV",
                 "s:SMss5SliceVyxG11SubSequenceRtzrlEyACSny5IndexQzGcip::SYNTHESIZED::s:s5SliceV":
                if значения["Self.SubSequence"] == носитель {
                    return (носитель, "Slice<" + носитель + ">", nil)
                }
            default: break
            }
        }
        // У строкового joined две перегрузки. У каждой проверяем собственное
        // ограничение и отсеиваем только конкретные типы, проверенные в SIL.
        if символ.kind.identifier == "swift.method",
           символ.pathComponents.last == "joined(separator:)",
           let расширение = символ.swiftExtension, расширение.extendedModule == "Swift",
           расширение.typeKind == "swift.protocol",
           let элемент = значения["Self.Element"], ["Bool", "Double", "Int", "UInt8"].contains(элемент),
           let id = символ.identifier?.precise {
            for условие in расширение.constraints ?? [] where условие.lhs == "Self.Element" {
                switch (условие.kind, условие.rhs, условие.rhsPrecise) {
                case ("sameType", "String", "s:SS")
                    where id.hasPrefix("s:SKsSS7ElementRtzrlE6joined9separatorS2S_tF::SYNTHESIZED::"):
                    return (элемент, "String", nil)
                case ("conformance", "StringProtocol", "s:Sy")
                    where id.hasPrefix("s:STsSy7ElementRpzrlE6joined9separatorS2S_tF::SYNTHESIZED::"):
                    return (элемент, "StringProtocol", "s:Sy")
                default: continue
                }
            }
        }
        guard let вектор = запрос.тип, вектор.wholeMatch(of: #/SIMD(?:2|3|4|8|16|32|64)/#) != nil,
              let тип = значения["Self.Scalar"] else { return nil }
        let условия: [Граф.Обобщение.Ограничение]
        switch символ.kind.identifier {
        case "swift.func.op":
            условия = символ.swiftGenerics?.constraints ?? []
        case "swift.method", "swift.property":
            // Унаследованный член должен принадлежать расширению самого Swift.SIMD.
            // Статические методы оставляем компилятору. Граф показывает не все
            // перегрузки random(in:), которые принимает Swift.
            guard let расширение = символ.swiftExtension, расширение.extendedModule == "Swift",
                  расширение.typeKind == "swift.protocol", let номер = символ.identifier?.precise,
                  номер.hasPrefix("s:s4SIMDP"),
                  номер.hasSuffix("::SYNTHESIZED::s:s\(вектор.utf8.count)\(вектор)V")
            else { return nil }
            условия = расширение.constraints ?? []
        default:
            return nil
        }
        for условие in условия where условие.kind == "conformance" {
            guard условие.lhs == "Self.Scalar", let имя = условие.rhs,
                  let id = условие.rhsPrecise else { continue }
            switch (имя, id) {
            case ("FloatingPoint", "s:SF"):
                guard тип.wholeMatch(of: #/U?Int(?:8|16|32|64|128)?/#) != nil else { continue }
            case ("FixedWidthInteger", "s:s17FixedWidthIntegerP"):
                guard ["Float16", "Float", "Double"].contains(тип) else { continue }
            default: continue
            }
            return (тип, имя, id)
        }
        return nil
    }
}

func кандидатыГрафа(_ данные: Data, количество: Int, версия: ПлатформаApple = .исходная,
                     специализации: [Специализация]? = nil, толькоНаследуемые: Bool = false, ключи: Set<String>? = nil,
                     исключить: (ОтсевСпециализации) -> Void = { _ in }) throws -> [Привязка] {
    let граф = try JSONDecoder().decode(Граф.self, from: данные)
    guard граф.symbols.count == количество else { throw Отказ("Изменилось число объявлений") }
    if let специализации {
        var итог = [Привязка]()
        try граф.дляСпециализаций(специализации, версия: версия) { подстановка, записи in
            for (символ, результат) in записи {
                guard case .success(let запись) = результат else { continue }
                if граф.module.name == "Swift", let (а, б, протокол) = подстановка.противоречие(символ) {
                    исключить(ОтсевСпециализации(ключ: запись.ключ, объявление: символ.identifier?.precise,
                                                   слева: а, справа: б, протокол: протокол))
                    continue
                }
                итог.append(запись)
            }
        }
        return итог
    }
    if толькоНаследуемые { return граф.наследуемые(версия).compactMap { try? $0.1.get() } }
    var итог = граф.операции(граф.symbols, версия: версия).compactMap { try? $0.1.get() }
    if let ключи {
        let нужны = именаНаследования(ключи, модуль: граф.module.name)
        if !нужны.isEmpty {
            итог += граф.наследуемые(версия, имена: нужны).compactMap { try? $0.1.get() }
        }
    }
    return итог
}

private func именаНаследования(_ ключи: Set<String>, модуль: String) -> Set<String> {
    Set(ключи.compactMap { ключ in
        guard ключ.hasPrefix(модуль + ".") else { return nil }
        let имя = String(ключ.prefix { $0 != "(" })
        guard имя.hasSuffix(".init") || (ключ.contains(")->") && имя.split(separator: ".").count == 2)
        else { return nil }
        return имя
    })
}

func срезОбъявлений(_ данные: Data, _ версия: ПлатформаApple, _ число: Int) throws -> [String: [ПланSDK.Запись]] {
    let граф = try JSONDecoder().decode(Граф.self, from: данные)
    guard граф.symbols.count == число else { throw Отказ("Число объявлений отличается от реестра") }
    let устарел = граф.фильтрУстаревших(версия)
    func номер(_ v: Граф.Доступность.Версия?) -> String? {
        v.map { "\($0.major).\($0.minor ?? 0).\($0.patch ?? 0)" }
    }
    var итог = [String: [ПланSDK.Запись]]()
    for с in граф.symbols {
        guard let ключ = с.identifier?.precise, !ключ.isEmpty
        else { throw Отказ("Отсутствует идентификатор объявления в " + граф.module.name) }
        let условия = (с.availability ?? []).filter { $0.относится(версия) }
        let отбор: String
        if граф.отказИсполнения(с) { отбор = "отказ-исполнения" }
        else if устарел(с) { отбор = "deprecated" }
        else { отбор = условия.allSatisfy { $0.доступна(версия) } ? "доступно" : "недоступно" }
        let версии = условия.map { у in
            ПланSDK.Условие(домен: у.domain == "xrOS" ? "visionOS" : у.domain,
                            введено: номер(у.introduced), устарело: номер(у.deprecated), удалено: номер(у.obsoleted),
                            всегдаУстарело: у.isUnconditionallyDeprecated == true,
                            всегдаНедоступно: у.isUnconditionallyUnavailable == true)
        }.sorted { $0.домен < $1.домен }
        итог[ключ, default: []].append(.init(путь: с.pathComponents, вид: с.kind.identifier,
            объявление: (с.declarationFragments ?? []).map(\.spelling).joined(), условия: версии, отбор: отбор))
    }
    return итог
}

struct ИтогГрафа: Encodable {
    var виды: [String: Int] = [:]
    var пропуски: [String: Int] = [:]
    var получатели: [String: Int] = [:]
    var кандидаты: [String] = []
}

func итогГрафа(_ данные: Data, версия: ПлатформаApple = .исходная) throws -> ИтогГрафа {
    let граф = try JSONDecoder().decode(Граф.self, from: данные)
    var итог = ИтогГрафа()
    for символ in граф.symbols { итог.виды[символ.kind.identifier, default: 0] += 1 }
    for (символ, результат) in граф.операции(граф.symbols, версия: версия) {
        switch результат {
        case .success(let привязка): итог.кандидаты.append(привязка.ключ)
        case .failure(let причина):
            итог.пропуски[причина.description, default: 0] += 1
            if причина.description == "тип-получателя" {
                let тип = символ.pathComponents.dropLast().joined(separator: ".")
                итог.получатели[тип, default: 0] += 1
            }
        }
    }
    итог.кандидаты.sort()
    return итог
}

func кандидатыПрофиляLinux(_ данные: Data) throws -> (модуль: String, записи: [Привязка]) {
    let граф = try JSONDecoder().decode(Граф.self, from: данные)
    guard граф.module.platform?.architecture == "aarch64",
          граф.module.platform?.operatingSystem?.name == "linux" else {
        throw Отказ("Нужен граф Linux ARM64")
    }
    let записи = граф.операции(граф.symbols, версия: ЦельГрафаLinux()).compactMap { try? $0.1.get() }
    return (граф.module.name, записи)
}

private extension Граф.Модуль {
    var средаAndroid: Bool { platform?.environment?.hasPrefix("android") == true }

    func цельСпециализацииAndroid() throws -> ЦельГрафаAndroid {
        guard name == "Swift", platform?.architecture == "aarch64",
              platform?.operatingSystem?.name == "linux", platform?.environment == "android23" else {
            throw Отказ("Нужен граф Swift для Android ARM64 API 23")
        }
        return ЦельГрафаAndroid()
    }
}

func охват(_ данные: Data, версия: ПлатформаApple = .исходная, специализация: Специализация? = nil) throws -> String {
    let граф = try JSONDecoder().decode(Граф.self, from: данные)
    let кодировщик = JSONEncoder()
    кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    let выбор = специализация.map { запрос in
        граф.symbols.filter { запрос.включает($0) }
    } ?? граф.symbols
    let цель: any ЦельДоступностиГрафа
    if специализация != nil && граф.module.средаAndroid {
        цель = try граф.module.цельСпециализацииAndroid()
    } else if граф.module.platform?.operatingSystem?.name == "linux" {
        guard специализация == nil else { throw Отказ("Специализация Apple недоступна для графа Linux") }
        цель = ЦельГрафаLinux()
    } else {
        цель = версия
    }
    let подстановка = try специализация.map { try Подстановка($0, граф: граф, версия: цель) }
    let строки = try граф.операции(выбор, версия: цель, подстановка: подстановка).map { символ, результат in
        var запись = ["модуль": граф.module.name, "вид": символ.kind.identifier,
                      "имя": символ.имя, "путь": символ.pathComponents.joined(separator: "."),
                      "объявление": (символ.declarationFragments ?? []).map(\.spelling).joined()]
        switch результат {
        case .success(let привязка):
            запись["кандидат"] = привязка.ключ
            запись["возвращает"] = привязка.выход
        case .failure(let причина): запись["пропуск"] = причина.description
        }
        return String(decoding: try кодировщик.encode(запись), as: UTF8.self)
    }
    return строки.sorted().map { $0 + "\n" }.joined()
}

private extension Array where Element == ПлатформаApple {
    var условиеДоступности: String {
        map { "\($0.домен) \($0.текст)" }.joined(separator: ", ")
    }
}

private func регистрацияТекста(_ ключ: String, _ выход: String, _ тело: String, _ входы: [String],
                               импорт: String, изменяет: Bool = false, бросает: Bool = true,
                               платформы: [ПлатформаApple] = [], зависимости: [String] = []) -> String {
    let функция = изменяет ? "добавитьИзменение" : "добавить"
    let параметры = (изменяет ? "inout " : "") + входы.joined(separator: ", ")
    let выражение = "{ " + тело + " } as @MainActor @Sendable (\(параметры))\(бросает ? " throws" : "") -> \(выход)"
    let версии = платформы.first(where: { $0.домен == "macOS" }).map {
        ", начинаяСMacOS: \(String(reflecting: $0.текст)), условиеApple: \(String(reflecting: платформы.условиеДоступности))"
    } ?? ""
    let импорты = зависимости.isEmpty ? "" : ", зависимости: \(String(reflecting: зависимости))"
    return "        \(функция)(\(String(reflecting: ключ)), \(String(reflecting: выход)), \(String(reflecting: выражение)), \(выражение), импорт: \(String(reflecting: импорт))\(импорты), главныйАктор: true\(версии))"
}

func правкиSwift(_ данные: Data) throws -> String {
    let граф = try JSONDecoder().decode(Граф.self, from: данные)
    guard граф.module.name == "Swift" else { throw Отказ("Нужен граф Swift") }
    let сигнатуры = [
        ("CollectionDifference", "init(_:)", "swift.init", "init?<Changes>(_ changes: Changes) where Changes : Collection, Changes.Element == CollectionDifference<ChangeElement>.Change"),
        ("Array", "applying(_:)", "swift.method", "func applying(_ difference: CollectionDifference<Self.Element>) -> Self?"),
        ("Array", "difference(from:)", "swift.method", "func difference<C>(from other: C) -> CollectionDifference<Self.Element> where C : BidirectionalCollection, Self.Element == C.Element"),
        ("CollectionDifference", "insertions", "swift.property", "let insertions: [CollectionDifference<ChangeElement>.Change]"),
        ("CollectionDifference", "removals", "swift.property", "let removals: [CollectionDifference<ChangeElement>.Change]"),
        ("CollectionDifference", "inverse()", "swift.method", "func inverse() -> CollectionDifference<ChangeElement>"),
        ("CollectionDifference", "inferringMoves()", "swift.method", "func inferringMoves() -> CollectionDifference<ChangeElement>")
    ]
    for (владелец, имя, вид, объявление) in сигнатуры {
        let выбор = граф.symbols.filter { $0.pathComponents == [владелец, имя] }
        guard выбор.count == 1, let символ = выбор.first, символ.kind.identifier == вид,
              символ.availability?.allSatisfy({ $0.доступна(ПлатформаApple.исходная) }) != false,
              символ.declarationFragments?.map(\.spelling).joined() == объявление
        else { throw Отказ("Сигнатура \(владелец).\(имя)") }
    }
    let код = """
    func элементыПравки(_ текст: String) throws -> [[UInt8]] {
        guard текст.utf8.count <= 65536 else { throw POSIXError(.E2BIG) }
        return текст.map { Array(String($0).utf8) }
    }

    func элементыПравки(_ строки: [String]) throws -> [[UInt8]] {
        guard строки.count <= 65536 else { throw POSIXError(.E2BIG) }
        var остаток = 65536
        for строка in строки {
            let размер = строка.utf8.count
            guard размер <= остаток else { throw POSIXError(.E2BIG) }
            остаток -= размер
        }
        return строки.map { Array($0.utf8) }
    }

    struct ПравкаAPI<Документ, Элемент: Hashable & Sendable>: Sendable {
        private let исходник: [Элемент]
        private let начало: Int
        private let хвост: Int
        private let разность: CollectionDifference<Элемент>

        init(_ до: [Элемент], _ после: [Элемент]) throws {
            guard до.count <= 65536, после.count <= 65536 else { throw POSIXError(.E2BIG) }
            let общая = min(до.count, после.count)
            var i = 0, j = 0
            while i < общая && до[i] == после[i] { i += 1 }
            while j < общая - i && до[до.count-1-j] == после[после.count-1-j] { j += 1 }
            let a = до[i..<(до.count-j)], b = после[i..<(после.count-j)]
            guard a.isEmpty || b.isEmpty || a.count + b.count <= 2048 else { throw POSIXError(.E2BIG) }
            let разность: CollectionDifference<Элемент>
            if a.isEmpty || b.isEmpty {
                // Позиции относительно середины известны без поиска совпадающих элементов.
                let вставка = a.isEmpty
                let изменения = (вставка ? b : a).enumerated().map { k, элемент -> CollectionDifference<Элемент>.Change in
                    вставка ? .insert(offset: k, element: элемент, associatedWith: nil)
                            : .remove(offset: k, element: элемент, associatedWith: nil)
                }
                guard let готовая = CollectionDifference(изменения) else { throw POSIXError(.EINVAL) }
                разность = готовая
            } else {
                разность = Array(b).difference(from: Array(a))
            }
            self.init(до, i, j, разность)
        }

        private init(_ до: [Элемент], _ i: Int, _ j: Int, _ разность: CollectionDifference<Элемент>) {
            исходник = до
            начало = i
            хвост = j
            self.разность = разность
        }

        func применить(_ текущее: [Элемент]) throws -> [Элемент] {
            guard текущее == исходник else { throw NSError(domain: "FUMA.Edit", code: 1) }
            let диапазон = начало..<(исходник.count-хвост)
            guard let замена = Array(исходник[диапазон]).applying(разность) else { throw POSIXError(.EINVAL) }
            var итог = исходник
            итог.replaceSubrange(диапазон, with: замена)
            return итог
        }

        func обратная() throws -> Self {
            Self(try применить(исходник), начало, хвост, разность.inverse())
        }

        private func позиция(_ изменение: CollectionDifference<Элемент>.Change) -> Int {
            switch изменение {
            case .insert(let i, _, _), .remove(let i, _, _): return начало + i
            }
        }

        var вставки: [Int] { разность.insertions.map(позиция) }
        var удаления: [Int] { разность.removals.map(позиция) }
        var перемещения: [[Int]] {
            разность.inferringMoves().removals.compactMap {
                guard case let .remove(i, _, j?) = $0 else { return nil }
                return [начало + i, начало + j]
            }
        }
    }
    """
    var строки = [меткаПривязок, "import Foundation", код, "extension КаталогAPI {",
                  "    mutating func подключитьПравки() {"]
    let типы = ["Int", "Int8", "Int16", "Int32", "Int64", "UInt", "UInt8", "UInt16", "UInt32", "UInt64", "Bool", "String"]
    for документ in ["String"] + типы.map({ "[\($0)]" }) {
        let текст = документ == "String" || документ == "[String]"
        let элемент = текст ? "[UInt8]" : String(документ.dropFirst().dropLast())
        let правка = "ПравкаAPI<\(документ), \(элемент)>", ключ = "Edit<\(документ)>"
        func добавить(_ имя: String, _ выход: String, _ тело: String, _ входы: [String], меняет: Bool = false) {
            строки.append(регистрацияТекста("FUMA.Edit." + имя, выход, тело, входы, импорт: "Swift", изменяет: меняет))
        }
        let до = текст ? "элементыПравки($0)" : "$0", после = текст ? "элементыПравки($1)" : "$1"
        добавить("between(\(документ),\(документ))", правка, "try \(правка)(\(до), \(после))", [документ,документ])
        добавить("inverse(\(ключ))", правка, "try $0.обратная()", [правка])
        let итог: String
        switch документ {
        case "String": итог = "String(decoding: parts.flatMap { $0 }, as: UTF8.self)"
        case "[String]": итог = "parts.map { String(decoding: $0, as: UTF8.self) }"
        default: итог = "parts"
        }
        let применить = "let parts = try $1.применить(\(до)); "
        добавить("applying(\(документ),\(ключ))", документ, применить + "return " + итог, [документ,правка])
        добавить("apply(\(документ),\(ключ)) mutating", документ, применить + "$0 = " + итог + "; return $0",
                 [документ,правка], меняет: true)
        добавить("insertions(\(ключ))", "[Int]", "$0.вставки", [правка])
        добавить("removals(\(ключ))", "[Int]", "$0.удаления", [правка])
        добавить("moves(\(ключ))", "[[Int]]", "$0.перемещения", [правка])
    }
    строки += ["    }", "}", "let текстПравкиAPI = \(String(reflecting: код))", ""]
    return строки.joined(separator: "\n")
}

// Графы SDK не нужны при сборке приложения. Плагин читает компактную
// таблицу из выпуска. Тип действует во всей сигнатуре, вариант — по точному ключу.
struct ДоступностьSwift {
    struct Объявление {
        let вид: String
        let номер: String
        let путь: [String]
        var регистрация: String? = nil
    }

    // В ключе FUMA нет внешней метки аргумента метода экземпляра.
    // Сверяем и объявление SDK, и обе формы вызова при подключении библиотеки.
    static let символы: [String: Объявление] = {
        var итог = [
            "Int128": Объявление(вид: "swift.struct", номер: "s:s6Int128V", путь: ["Int128"]),
            "UInt128": Объявление(вид: "swift.struct", номер: "s:s7UInt128V", путь: ["UInt128"]),
            "ByteOrder": Объявление(вид: "swift.enum", номер: "s:s9ByteOrderO", путь: ["ByteOrder"]),
            "Unicode.UTF8.ValidationError": Объявление(вид: "swift.struct", номер: "s:s7UnicodeO4UTF8O15ValidationErrorV",
                                                       путь: ["Unicode", "UTF8", "ValidationError"]),
            "Swift.Mirror.DisplayStyle.foreignReference()": Объявление(
                вид: "swift.enum.case", номер: "s:s6MirrorV12DisplayStyleO16foreignReferenceyA2DmF",
                путь: ["Mirror", "DisplayStyle", "foreignReference"])
        ]
        итог["UnownedTaskExecutor"] = Объявление(вид: "swift.struct", номер: "s:12_Concurrency19UnownedTaskExecutorV",
            путь: ["UnownedTaskExecutor"])
        let хеш = Привязка(имя: "Swift.UnownedTaskExecutor.hashValue", выражение: "{ $0.hashValue }",
                            входы: ["UnownedTaskExecutor"], выход: "Int")
        итог[хеш.ключ] = Объявление(вид: "swift.property", номер: "s:12_Concurrency19UnownedTaskExecutorV9hashValueSivp",
            путь: ["UnownedTaskExecutor", "hashValue"], регистрация: регистрацияSDK(хеш, ключ: хеш.ключ))
        for (поле, выход, номер) in [("name", "String?", "s:Sct4nameSSSgvp"),
                                      ("hasActiveCancellationShield", "Bool", "s:Sct27hasActiveCancellationShieldSbvp")] {
            let запись = Привязка(имя: "Swift.UnsafeCurrentTask." + поле, выражение: "{ $0." + поле + " }",
                                  входы: ["UnsafeCurrentTask"], выход: выход, главныйАктор: true)
            итог[запись.ключ] = Объявление(вид: "swift.property", номер: номер, путь: ["UnsafeCurrentTask", поле],
                                          регистрация: регистрацияSDK(запись, ключ: запись.ключ))
        }
        let приоритет = Привязка(имя: "Swift.UnsafeCurrentTask.escalatePriority", выражение: "{ $0.escalatePriority(to: $1) }",
                                входы: ["UnsafeCurrentTask", "TaskPriority"], выход: "Void", главныйАктор: true)
        итог[приоритет.ключ] = Объявление(вид: "swift.method", номер: "s:Sct16escalatePriority2toyScP_tF",
            путь: ["UnsafeCurrentTask", "escalatePriority(to:)"], регистрация: регистрацияSDK(приоритет, ключ: приоритет.ключ))
        let наносекунды = Привязка(имя: "Swift.Duration.nanoseconds", выражение: "{ Duration.nanoseconds($0) }",
                                  входы: ["Double"], выход: "Duration")
        итог[наносекунды.ключ] = Объявление(вид: "swift.type.method", номер: "s:s8DurationV11nanosecondsyABSdFZ",
            путь: ["Duration", "nanoseconds(_:)"], регистрация: регистрацияSDK(наносекунды, ключ: наносекунды.ключ))
        for тип in ["DecodingError", "EncodingError"] {
            let запись = Привязка(имя: "Swift.\(тип).debugDescription",
                                  выражение: "{ $0.debugDescription }", входы: [тип], выход: "String")
            итог[запись.ключ] = Объявление(вид: "swift.property", номер: "s:s13\(тип)O16debugDescriptionSSvp",
                путь: [тип, "debugDescription"], регистрация: регистрацияSDK(запись, ключ: запись.ключ))
        }
        for (тип, номер) in [
            ("String", "s:SS20isTriviallyIdentical2toSbSS_tF"),
            ("String.UTF16View", "s:SS9UTF16ViewV20isTriviallyIdentical2toSbAB_tF"),
            ("String.UTF8View", "s:SS8UTF8ViewV20isTriviallyIdentical2toSbAB_tF"),
            ("String.UnicodeScalarView", "s:SS17UnicodeScalarViewV20isTriviallyIdentical2toSbAB_tF"),
            ("Substring", "s:Ss20isTriviallyIdentical2toSbSs_tF"),
            ("Substring.UTF16View", "s:Ss9UTF16ViewV20isTriviallyIdentical2toSbAB_tF"),
            ("Substring.UTF8View", "s:Ss8UTF8ViewV20isTriviallyIdentical2toSbAB_tF"),
            ("Substring.UnicodeScalarView", "s:Ss17UnicodeScalarViewV20isTriviallyIdentical2toSbAB_tF")
        ] {
            let путь = тип.components(separatedBy: ".") + ["isTriviallyIdentical(to:)"]
            let запись = Привязка(имя: "Swift.\(тип).isTriviallyIdentical",
                                  выражение: "{ $0.isTriviallyIdentical(to: $1) }",
                                  входы: [тип, тип], выход: "Bool")
            итог[запись.ключ] = Объявление(вид: "swift.method", номер: номер, путь: путь,
                регистрация: регистрацияSDK(запись, ключ: запись.ключ))
        }
        return итог
    }()

    // Полные ключи проверяем через словарь. Только имена типов ищем внутри сигнатур.
    static let типы = символы.keys.filter { !$0.hasPrefix("Swift.") }
    static let системы = [("macOS", "macos"), ("iOS", "ios"), ("tvOS", "tvos"),
                          ("watchOS", "watchos"), ("visionOS", "xros")]
    private let версии: [String: [ПлатформаApple]]

    init(данные: Data) throws {
        let таблица = try JSONDecoder().decode([String: [String: String]].self, from: данные)
        guard Set(таблица.keys) == Set(Self.символы.keys) else { throw Отказ("Состав профиля Swift") }
        var итог = [String: [ПлатформаApple]]()
        for (имя, значения) in таблица {
            guard значения.count == Self.системы.count else { throw Отказ("Неполные версии " + имя) }
            let цели = try Self.системы.map { домен, код in
                guard let текст = значения[домен] else { throw Отказ("Нет версии " + домен) }
                let цель = try ПлатформаApple("arm64-apple-" + код + текст)
                guard цель.текст == текст, цель.номер <= (27, 3, 0) else { throw Отказ("Версия вне выпуска " + имя) }
                return цель
            }
            if имя == "Int128" || имя == "UInt128" {
                guard цели.условиеДоступности == (try целиЦелых128()).условиеДоступности else {
                    throw Отказ("Разные версии целых " + имя)
                }
            }
            итог[имя] = цели
        }
        версии = итог
    }

    // Точка связывает компоненты вложенного типа. Не склеиваем разные аргументы
    // и не считаем ValidationErrorBox совпадением с ValidationError.
    func цели(_ ключ: String, _ выход: String, общаяБиблиотека: Bool = true) throws -> [ПлатформаApple]? {
        let пути = (ключ + " " + выход).split { !$0.isLetter && !$0.isNumber && $0 != "_" && $0 != "." }
        var имена: Set<String> = [ключ]
        for путь in пути {
            let имя = путь.hasPrefix("Swift.") ? путь.dropFirst(6) : путь
            for тип in Self.типы where имя == тип || имя.hasPrefix(тип + ".") {
                имена.insert(тип)
            }
        }
        let наборы = имена.compactMap { версии[$0] }
        guard var цели = наборы.first else { return nil }
        for набор in наборы.dropFirst() {
            for i in цели.indices where набор[i].номер > цели[i].номер { цели[i] = набор[i] }
        }
        if общаяБиблиотека { цели[0] = try ПлатформаApple("arm64-apple-macos27.3") }
        return цели
    }

    func условие(_ ключ: String, _ выход: String) throws -> String? {
        try цели(ключ, выход)?.условиеДоступности
    }
}

private struct ГраницыОбъявленийSwift {
    let типы: [[String]: [Граф.Символ]]
    let минимум: [ПлатформаApple]
    let безУсловия: ПлатформаApple

    init(_ символы: [Граф.Символ]) throws {
        типы = Dictionary(grouping: символы.filter {
            ["swift.struct", "swift.enum", "swift.class", "swift.protocol", "swift.typealias"].contains($0.kind.identifier)
        }, by: \.pathComponents)
        минимум = try ["macos27.3", "ios27.0", "tvos17.0", "watchos10.0", "xros1.0"].map {
            try ПлатформаApple("arm64-apple-" + $0)
        }
        безУсловия = try ПлатформаApple("arm64-apple-macos14.0")
    }

    func проверить(_ ключ: String, _ символы: [Граф.Символ], _ цели: [ПлатформаApple]?,
                   раньшеБиблиотеки: Bool = false, подстановка: Bool = false) throws -> [String] {
        if символы.count > 1 {
            let номера = Set(символы.compactMap { $0.identifier?.precise })
            guard номера.count == символы.count, !номера.contains(""),
                  номера.filter({ !$0.contains("::SYNTHESIZED::") }).count <= 1 ||
                    (подстановка && Set(символы.map(\.pathComponents)).count == 1)
            else { throw Отказ("Неоднозначное объявление " + ключ) }
        }
        var проверяемые = символы
        for символ in символы {
            let путь = символ.pathComponents
            for длина in путь.indices.dropFirst() {
                guard let владельцы = типы[Array(путь.prefix(длина))] else { continue }
                guard владельцы.count == 1 else { throw Отказ("Неоднозначный владелец " + ключ) }
                проверяемые += владельцы
            }
        }
        var пропуски = [String]()
        for исходная in минимум {
            let нижняя = раньшеБиблиотеки && исходная.домен == "macOS" ? безУсловия : исходная
            let граница = цели?.first { $0.домен == нижняя.домен } ?? нижняя
            let цель = граница.номер > нижняя.номер ? граница : нижняя
            if проверяемые.contains(where: { ($0.availability ?? []).contains { !$0.доступна(цель) } }) {
                пропуски.append("\(ключ) на \(цель.домен) \(цель.текст)")
            }
        }
        return пропуски
    }
}

struct СверкаСвойствSwift: Encodable {
    let объявлений: Int
    let совпало: Int
    let несколькоОбъявлений: Int
    let сУсловием: [String]
}

// Ищем по графу независимо от реестра исключений. Для неспециализированного
// чтения свойства ключ состоит из пути и, у экземпляра, типа получателя.
func сверитьСвойстваSwift(_ данные: Data, _ профиль: ДоступностьSwift,
                          _ записи: [ПроверкаSDK.Регистрация], дополнения: [String: Data] = [:]) throws -> СверкаСвойствSwift {
    let объявления = try символыSwift(данные, дополнения)
    let границы = try ГраницыОбъявленийSwift(объявления)
    let поКлючу = Dictionary(grouping: записи, by: \.ключ)
    var кандидаты = [String: [Граф.Символ]](), ограничения = [String](), пропуски = [String]()
    var всего = 0
    for символ in объявления where ["swift.property", "swift.type.property"].contains(символ.kind.identifier) {
        всего += 1
        let путь = символ.pathComponents
        guard путь.count >= 2 else { continue }
        let вход = символ.kind.identifier == "swift.property" ? путь.dropLast().joined(separator: ".") : ""
        let ключ = "Swift." + путь.joined(separator: ".") + "(" + вход + ")"
        if поКлючу[ключ] != nil { кандидаты[ключ, default: []].append(символ) }
    }
    var несколько = 0
    for (ключ, символы) in кандидаты {
        // Одновременно видны собственное свойство и реализации протоколов.
        // Проверяем ограничения каждого кандидата, не выбирая первый по порядку.
        if символы.count > 1 { несколько += 1 }
        guard let выбор = поКлючу[ключ],
              выбор.count == 1, let запись = выбор.first,
              let строка = запись.строка.components(separatedBy: "\n").first(where: { $0.hasPrefix("        добавить") })
        else { throw Отказ("Неоднозначное свойство " + ключ) }
        let выход = try ПроверкаSDK.Библиотеки.типВыхода(строка, ключ)
        let цели = try профиль.цели(ключ, выход)
        let готовая = try ПроверкаSDK.Библиотеки.доступная(запись, профиль)
        if let цели {
            guard готовая.строка.contains("условиеApple: \"\(цели.условиеДоступности)\"") else {
                throw Отказ("Потеряно условие " + ключ)
            }
            ограничения.append(ключ)
        }
        пропуски += try границы.проверить(ключ, символы, цели)
    }
    guard пропуски.isEmpty else { throw Отказ("Недоступны свойства Swift\n" + пропуски.sorted().joined(separator: "\n")) }
    return СверкаСвойствSwift(объявлений: всего, совпало: кандидаты.count, несколькоОбъявлений: несколько,
                                сУсловием: ограничения.sorted())
}

struct СверкаМетодовSwift: Encodable {
    let схема = "fuma.сверка-методов-swift.1"
    var объявлений = 0
    var графы = [String: Int]()
    var несовместимыеТипы = 0
    var послеПодстановки = 0
    var специализаций = 0
    var неРазобраны = [String: Int]()
    var безРегистрации = 0
    var ключи = [String: [String]]()
    var поВиду = [String: Int]()
    var сУсловием = [String]()
    var безУсловия: [String]?
    var ранниеУсловия: [String: String]?
}

// Проверяется именно хвост штатного односоставного перевода. Библиотечный
// пролог компилируется вместе с ним. Потеря вызова, ветви отказа или вызова
// целой части меняет последовательность строк и останавливает сверку.
private struct ЧтениеПереводаSwift {
    private let строки: [Substring]
    private var позиция: Int
    private let ожидание: String
    private var исполнение = ["do {", "    var память = ПамятьAPI()"]

    init(_ текст: String, ожидает: Bool) throws {
        let все = текст.split(separator: "\n", omittingEmptySubsequences: false)
        guard let начало = все.firstIndex(where: { $0.hasPrefix("@MainActor func часть") }) else {
            throw Отказ("Нет частей перевода")
        }
        строки = все
        позиция = начало
        ожидание = ожидает ? "await " : ""
    }

    private mutating func принять(_ образец: String, _ ключ: String) throws {
        guard позиция < строки.count, строки[позиция].utf8.elementsEqual(образец.utf8) else {
            throw Отказ("Различается перевод \(ключ), строка \(позиция + 1)")
        }
        позиция += 1
    }

    mutating func проверить(_ индекс: Int, _ запись: Привязка, общее: String?, исходное: String?) throws -> Bool {
        let ключ = запись.ключ
        if индекс.isMultiple(of: 48) {
            if индекс != 0 { try принять("}", ключ) }
            let режим = ожидание.isEmpty ? "" : " async"
            try принять("@MainActor func часть\(индекс)(_ память: inout ПамятьAPI)\(режим) throws {", ключ)
            исполнение.append("    try \(ожидание)часть\(индекс)(&память)")
        }
        let функция = запись.ожидает ? "await выполнитьОжидание" : запись.изменяет ? "выполнитьИзменение" : "выполнить"
        let вызов = "    try \(функция)(&память, \"\(ключ)\", \(запись.вызов))"
        if исходное == nil, позиция < строки.count, строки[позиция] == вызов {
            try принять(вызов, ключ)
            return true
        }
        let обычное = "    if #available(\(общее ?? "macOS 27.3"), *) {"
        let ранее = исходное.map { "    if #available(\($0), *) {" }
        let раннее = ранее != обычное && позиция < строки.count && String(строки[позиция]) == ранее
        try принять(раннее ? (ранее ?? обычное) : обычное, ключ)
        try принять("    " + вызов, ключ)
        try принять("    } else {", ключ)
        try принять("        try обработать(\"\(ключ)\") { _ in throw ПамятьAPI.Отказ.имя }", ключ)
        try принять("    }", ключ)
        return раннее
    }

    mutating func завершить() throws {
        let конец = ["    guard getchar() == EOF else { throw Отказ.поток }", "} catch {", "    exit(2)", "}"]
        for строка in ["}"] + исполнение + конец { try принять(строка, "вызов частей") }
        guard строки[позиция...].allSatisfy(\.isEmpty) else { throw Отказ("Лишний текст перевода") }
    }
}

func сверитьМетодыSwift(_ данные: Data, _ профиль: ДоступностьSwift, _ записи: [ПроверкаSDK.Регистрация],
                        _ перевод: String?, специализации: [Специализация]? = nil,
                        дополнения: [String: Data] = [:]) throws -> СверкаМетодовSwift {
    let основной = "Swift.symbols.json"
    var графы = дополнения
    guard графы.updateValue(данные, forKey: основной) == nil else { throw Отказ("Повтор графа Swift") }
    var границы = [String: ГраницыОбъявленийSwift]()
    var источники = [String: String]()
    let цель = try ПлатформаApple("arm64-apple-macos27.3")
    let поКлючу = Dictionary(grouping: записи, by: \.ключ)
    var итог = СверкаМетодовSwift()
    var вызовы = [String: Привязка]()
    var кандидаты = [String: [Граф.Символ]]()
    // Разбираем весь граф, как при выпуске. Соседние объявления влияют
    // на необходимость меток и типа результата в ключе FUMA.

    func принять(_ символ: Граф.Символ, _ результат: Result<Привязка, Отказ>, файл: String, подстановка: Подстановка?) throws {
        guard ["swift.method", "swift.type.method", "swift.init", "swift.func"].contains(символ.kind.identifier) else { return }
        if let подстановка {
            итог.послеПодстановки += 1
            if подстановка.противоречие(символ) != nil { итог.несовместимыеТипы += 1; return }
        } else { итог.объявлений += 1 }
        switch результат {
        case .failure(let отказ):
            итог.неРазобраны[отказ.description, default: 0] += 1
        case .success(var вызов):
            let ключ = вызов.ключ
            guard let выбор = поКлючу[ключ] else { итог.безРегистрации += 1; return }
            guard выбор.count == 1, let запись = выбор.first else { throw Отказ("Повтор регистрации " + ключ) }
            let строки = запись.строка.components(separatedBy: "\n").filter { $0.hasPrefix("        добавить") }
            // После компиляции SDK часть вызовов изолируется на главном акторе.
            // Требуем совпадения обеих копий выражения и признака изоляции.
            if строки != [регистрацияSDK(вызов, ключ: ключ)] { вызов.главныйАктор = true }
            guard строки == [регистрацияSDK(вызов, ключ: ключ)],
                  let номер = символ.identifier?.precise, !номер.isEmpty
            else { throw Отказ("Не совпала регистрация метода Swift " + ключ) }
            if let прежний = источники[ключ], прежний != файл { throw Отказ("Ключ из двух графов " + ключ) }
            источники[ключ] = файл
            вызовы[ключ] = вызов
            кандидаты[ключ, default: []].append(символ)
            итог.ключи[ключ, default: []].append(номер)
        }
    }
    for (файл, данныеГрафа) in графы.sorted(by: { $0.key < $1.key }) {
        let граф = try JSONDecoder().decode(Граф.self, from: данныеГрафа)
        guard граф.module.name == "Swift" else { throw Отказ("Нужен граф Swift") }
        границы[файл] = try ГраницыОбъявленийSwift(граф.symbols)
        let было = вызовы.count
        for (символ, результат) in zip(граф.symbols, граф.разобрать(граф.symbols, версия: цель)) {
            try принять(символ, результат, файл: файл, подстановка: nil)
        }
        if файл == основной, let специализации {
            итог.специализаций = специализации.count
            try граф.дляСпециализаций(специализации, версия: цель) { подстановка, выбор in
                for (символ, результат) in выбор { try принять(символ, результат, файл: файл, подстановка: подстановка) }
            }
        }
        итог.графы[файл] = вызовы.count - было
    }
    guard !вызовы.isEmpty else { throw Отказ("Нет совпавших методов Swift") }
    var чтение = try перевод.map { try ЧтениеПереводаSwift($0, ожидает: вызовы.values.contains(where: \.ожидает)) }
    if чтение != nil { итог.безУсловия = []; итог.ранниеУсловия = [:] }
    var пропуски = [String]()
    for (индекс, ключ) in вызовы.keys.sorted().enumerated() {
        guard let вызов = вызовы[ключ], let символы = кандидаты[ключ], let вид = символы.first?.kind.identifier,
              символы.allSatisfy({ $0.kind.identifier == вид }) else { throw Отказ("Неоднозначный вид " + ключ) }
        итог.ключи[ключ]?.sort()
        итог.поВиду[вид, default: 0] += 1
        let цели = try профиль.цели(ключ, вызов.выход)
        if цели != nil { итог.сУсловием.append(ключ) }
        let исходные = try профиль.цели(ключ, вызов.выход, общаяБиблиотека: false)
        let раньше = try чтение?.проверить(индекс, вызов, общее: цели?.условиеДоступности,
                                         исходное: исходные?.условиеДоступности) ?? false
        if раньше {
            if let исходные { итог.ранниеУсловия?[ключ] = исходные.условиеДоступности }
            else { итог.безУсловия?.append(ключ) }
        }
        // У обобщённого и конкретного конструктора после подстановки может
        // совпасть всё выражение. Сохраняем обе версии и проверяем каждую.
        guard let файл = источники[ключ], let проверка = границы[файл] else { throw Отказ("Нет графа " + ключ) }
        пропуски += try проверка.проверить(ключ, символы, раньше ? исходные : цели,
                                          раньшеБиблиотеки: раньше, подстановка: вызов.специализация != nil)
    }
    try чтение?.завершить()
    guard пропуски.isEmpty else { throw Отказ("Недоступны методы Swift\n" + пропуски.joined(separator: "\n")) }
    return итог
}

private func графыSwift(_ путь: String) throws -> (Data, [String: Data]) {
    let файл = URL(fileURLWithPath: путь)
    let каталог = файл.deletingLastPathComponent()
    var дополнения = [String: Data]()
    for имя in try FileManager.default.contentsOfDirectory(atPath: каталог.path).sorted()
        where имя.hasSuffix("@Swift.symbols.json") {
        дополнения[имя] = try Data(contentsOf: каталог.appendingPathComponent(имя))
    }
    guard дополнения["_Concurrency@Swift.symbols.json"] != nil else { throw Отказ("Нет графа _Concurrency@Swift") }
    return (try Data(contentsOf: файл), дополнения)
}

private func символыSwift(_ данные: Data, _ дополнения: [String: Data]) throws -> [Граф.Символ] {
    try ([данные] + дополнения.sorted { $0.key < $1.key }.map(\.value)).flatMap { часть in
        let граф = try JSONDecoder().decode(Граф.self, from: часть)
        guard граф.module.name == "Swift" else { throw Отказ("Нужен граф Swift") }
        return граф.symbols
    }
}

func профильSwift(_ данные: Data, дополнения: [String: Data] = [:]) throws -> Data {
    let пути = Dictionary(grouping: try символыSwift(данные, дополнения), by: \.pathComponents)
    var таблица = [String: [String: String]]()
    for (имя, описание) in ДоступностьSwift.символы {
        let группа = пути[описание.путь] ?? []
        // У статических перегрузок совпадают путь и внешние метки.
        let выбор = группа.filter { $0.identifier?.precise == описание.номер }
        guard выбор.count == 1, let символ = выбор.first, символ.kind.identifier == описание.вид,
              группа.count == 1 || описание.вид == "swift.type.method"
        else { throw Отказ("Неоднозначный или изменённый символ " + имя) }
        if let регистрация = описание.регистрация {
            let тип = описание.путь.dropLast().joined(separator: ".")
            let цель = try ПлатформаApple("arm64-apple-macos27.3")
            let совпадения = группа.compactMap { кандидат -> (String?, Привязка)? in
                let разбор = кандидат.разобрать("Swift", типы: [тип, "Bool", "String", "Double", "Int", "TaskPriority"],
                                              версия: цель, подстановка: nil, связь: nil, кортежи: false)
                guard case .success(var запись) = разбор, запись.ключ == имя else { return nil }
                if тип == "UnsafeCurrentTask" { запись.главныйАктор = true }
                return (кандидат.identifier?.precise, запись)
            }
            guard совпадения.count == 1, let (номер, запись) = совпадения.first, номер == описание.номер,
                  регистрацияSDK(запись, ключ: имя) == регистрация
            else { throw Отказ("Изменилась сигнатура Swift " + имя) }
            if описание.вид == "swift.property" {
                let части = символ.declarationFragments ?? []
                let номера = ["Int": "s:Si", "String": "s:SS", "String?": "s:SS", "Bool": "s:Sb"]
                guard let номерТипа = номера[запись.выход], let поле = описание.путь.last, части.map(\.spelling).joined() == "var \(поле): \(запись.выход) { get }",
                      части.filter({ $0.kind == "typeIdentifier" }).map(\.preciseIdentifier) == [номерТипа]
                else { throw Отказ("Изменилось свойство Swift " + имя) }
            } else if описание.вид == "swift.type.method" {
                let входы = символ.functionSignature?.parameters?.flatMap(\.declarationFragments) ?? []
                let выходы = символ.functionSignature?.returns ?? []
                guard входы.compactMap(\.preciseIdentifier) == ["s:Sd"],
                      выходы.compactMap(\.preciseIdentifier) == ["s:s8DurationV"]
                else { throw Отказ("Изменились типы перегрузки Swift " + имя) }
            } else {
                if запись.главныйАктор {
                    guard символ.functionSignature?.parameters?.flatMap(\.declarationFragments).compactMap(\.preciseIdentifier) == ["s:ScP"]
                    else { throw Отказ("Изменился тип приоритета Swift") }
                }
                guard символ.functionSignature?.parameters?.map(\.name) == запись.меткиЭкземпляра.dropFirst().map(Optional.some)
                else { throw Отказ("Изменились метки Swift " + имя) }
            }
        }
        for (домен, код) in ДоступностьSwift.системы {
            let версии = (символ.availability ?? []).filter {
                ($0.domain == "xrOS" ? "visionOS" : $0.domain) == домен
            }
            guard версии.count == 1, let начало = версии[0].introduced else {
                throw Отказ("Нет однозначной версии \(имя) на \(домен)")
            }
            let номер = "\(начало.major).\(начало.minor ?? 0).\(начало.patch ?? 0)"
            let цель = try ПлатформаApple("arm64-apple-" + код + номер)
            guard символ.availability?.allSatisfy({ $0.доступна(цель) }) == true else {
                throw Отказ("Недоступен \(имя) на \(домен)")
            }
            таблица[имя, default: [:]][домен] = цель.текст
        }
    }
    let файл = try документJSON(таблица)
    _ = try ДоступностьSwift(данные: файл)
    return файл
}

private func целиЦелых128() throws -> [ПлатформаApple] {
    try ["macos15.0", "ios18.0", "tvos18.0", "watchos11.0", "xros2.0"].map {
        try ПлатформаApple("arm64-apple-" + $0)
    }
}

func условиеЦелых128(macOS: String) throws -> String {
    var цели = try целиЦелых128()
    let минимум = try ПлатформаApple("arm64-apple-macos" + macOS)
    guard минимум.номер >= цели[0].номер else { throw Отказ("Слишком ранняя версия macOS для Int128") }
    цели[0] = минимум
    return цели.условиеДоступности
}

private func проверитьТипы128(_ граф: Граф, _ типы: Set<String>) throws -> [ПлатформаApple] {
    let цели = try целиЦелых128()
    let пути = Dictionary(grouping: граф.symbols, by: \.pathComponents)
    for цель in цели {
        let устарел = граф.фильтрУстаревших(цель)
        for тип in типы.sorted() {
            guard let выбор = пути[[тип]], выбор.count == 1, let символ = выбор.first,
                  символ.kind.identifier == "swift.struct", !устарел(символ),
                  символ.availability?.allSatisfy({ $0.доступна(цель) }) == true
            else { throw Отказ("Недоступен тип \(тип) на \(цель.домен)") }
            let версии = (символ.availability ?? []).filter {
                ($0.domain == "xrOS" ? "visionOS" : $0.domain) == цель.домен
            }
            guard символ.identifier?.precise == "s:s\(тип.count)\(тип)V",
                  версии.count == 1, let начало = версии[0].introduced,
                  (начало.major, начало.minor ?? 0, начало.patch ?? 0) == цель.номер
            else { throw Отказ("Изменились тип или доступность \(тип) на \(цель.домен)") }
        }
    }
    return цели
}

func широкиеТипы(_ части: [String]) -> Set<String> {
    var типы = Set<String>()
    for часть in части {
        let слова = часть.split { !$0.isLetter && !$0.isNumber && $0 != "_" }
        for слово in слова where слово == "Int128" || слово == "UInt128" {
            типы.insert(String(слово))
        }
    }
    return типы
}

// У статического свойства вроде Int128.bitWidth тип есть только в имени владельца.
// У проекций кортежа он может находиться внутри составного входа.
private func доступностьЦелых(_ записи: [Привязка], _ граф: Граф) throws -> [Привязка] {
    guard граф.module.name == "Swift" else { return записи }
    var итог = записи, типы = Set<String>()
    var условия = [String: String]()
    for (индекс, запись) in записи.enumerated() {
        guard let версия = запись.начинаяСMacOS else { continue }
        let части = запись.входы + [запись.выход, запись.имя]
        let широкие = широкиеТипы(части)
        guard !широкие.isEmpty else { continue }
        типы.formUnion(широкие)
        if условия[версия] == nil { условия[версия] = try условиеЦелых128(macOS: версия) }
        итог[индекс].условиеApple = условия[версия]
    }
    if !типы.isEmpty { _ = try проверитьТипы128(граф, типы) }
    return итог
}

private func платформыРазбора128(_ граф: Граф) throws -> [ПлатформаApple] {
    let типы = ["Int128", "UInt128"]
    let цели = try проверитьТипы128(граф, Set(типы))
    try СписокПривязок.проверитьРазбор(граф, типы: типы, версия: цели[0])
    let пути = Dictionary(grouping: граф.symbols, by: \.pathComponents)
    let общие = [["Optional", "flatMap(_:)"], ["Sequence", "compactMap(_:)"],
                 ["Dictionary", "compactMapValues(_:)"], ["FixedWidthInteger", "init(_:radix:)"]]
    for цель in цели {
        let устарел = граф.фильтрУстаревших(цель)
        for путь in общие + типы.map({ [$0, "init(_:radix:)"] }) {
            guard let выбор = пути[путь], выбор.count == 1, let символ = выбор.first,
                  !устарел(символ), символ.availability?.allSatisfy({ $0.доступна(цель) }) != false
            else { throw Отказ("Недоступно на \(цель.домен) \(путь)") }
        }
    }
    return цели
}

func последовательностиSwift(_ данные: Data, широкие: Bool = true) throws -> String {
    let граф = try JSONDecoder().decode(Граф.self, from: данные)
    guard граф.module.name == "Swift" else { throw Отказ("Нужен граф Swift") }
    let сигнатуры = [
        ("Sequence", "map(_:)", "func map<T, E>(_ transform: (Self.Element) throws(E) -> T) throws(E) -> [T] where E : Error"),
        ("Sequence", "filter(_:)", "func filter<E>(_ isIncluded: (Self.Element) throws(E) -> Bool) throws(E) -> [Self.Element] where E : Error"),
        ("Sequence", "first(where:)", "func first(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element?"),
        ("Sequence", "contains(where:)", "func contains(where predicate: (Self.Element) throws -> Bool) rethrows -> Bool"),
        ("Sequence", "allSatisfy(_:)", "func allSatisfy(_ predicate: (Self.Element) throws -> Bool) rethrows -> Bool"),
        ("Sequence", "reduce(_:_:)", "func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) throws -> Result) rethrows -> Result"),
        ("Sequence", "sorted(by:)", "func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element]"),
        ("Collection", "drop(while:)", "func drop(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence"),
        ("Collection", "prefix(while:)", "func prefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence"),
        ("Collection", "split(maxSplits:omittingEmptySubsequences:whereSeparator:)", "func split(maxSplits: Int = Int.max, omittingEmptySubsequences: Bool = true, whereSeparator isSeparator: (Self.Element) throws -> Bool) rethrows -> [Self.SubSequence]"),
        ("Collection", "firstIndex(where:)", "func firstIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index?"),
        ("BidirectionalCollection", "last(where:)", "func last(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element?"),
        ("BidirectionalCollection", "lastIndex(where:)", "func lastIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index?"),
        ("Sequence", "min(by:)", "@warn_unqualified_access func min(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Self.Element?"),
        ("Sequence", "max(by:)", "@warn_unqualified_access func max(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Self.Element?"),
        ("Sequence", "starts(with:by:)", "func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix, by areEquivalent: (Self.Element, PossiblePrefix.Element) throws -> Bool) rethrows -> Bool where PossiblePrefix : Sequence"),
        ("Sequence", "elementsEqual(_:by:)", "func elementsEqual<OtherSequence>(_ other: OtherSequence, by areEquivalent: (Self.Element, OtherSequence.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence"),
        ("Sequence", "lexicographicallyPrecedes(_:by:)", "func lexicographicallyPrecedes<OtherSequence>(_ other: OtherSequence, by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence, Self.Element == OtherSequence.Element"),
        ("Sequence", "count(where:)", "func count<E>(where predicate: (Self.Element) throws(E) -> Bool) throws(E) -> Int where E : Error")
    ]
    let объявления = объявленияМножеств + [
        ("Dictionary", "updateValue(_:forKey:)", "swift.method", "@discardableResult mutating func updateValue(_ value: Value, forKey key: Key) -> Value?"),
        ("Dictionary", "merge(_:uniquingKeysWith:)", "swift.method", "mutating func merge<E>(_ other: [Key : Value], uniquingKeysWith combine: (Value, Value) throws(E) -> Value) throws(E) where E : Error"),
        ("Dictionary", "removeValue(forKey:)", "swift.method", "@discardableResult mutating func removeValue(forKey key: Key) -> Value?"),
        ("Dictionary", "removeAll(keepingCapacity:)", "swift.method", "mutating func removeAll(keepingCapacity keepCapacity: Bool = false)"),
        ("Dictionary", "init()", "swift.init", "init()"),
        ("Dictionary", "init(grouping:by:)", "swift.init", "init<S, E>(grouping values: S, by keyForValue: (S.Element) throws(E) -> Key) throws(E) where Value == [S.Element], S : Sequence, E : Error"),
        ("Dictionary", "mapValues(_:)", "swift.method", "func mapValues<T, E>(_ transform: (Value) throws(E) -> T) throws(E) -> Dictionary<Key, T> where E : Error"),
        ("Dictionary", "merging(_:uniquingKeysWith:)", "swift.method", "func merging<E>(_ other: [Key : Value], uniquingKeysWith combine: (Value, Value) throws(E) -> Value) throws(E) -> [Key : Value] where E : Error"),
        ("Dictionary", "subscript(_:)", "swift.subscript", "subscript(key: Key) -> Value? { get set }"),
        ("Dictionary", "subscript(_:default:)", "swift.subscript", "subscript(key: Key, default defaultValue: @autoclosure () -> Value) -> Value { get set }"),
        ("Dictionary", "compactMapValues(_:)", "swift.method", "func compactMapValues<T>(_ transform: (Value) throws -> T?) rethrows -> Dictionary<Key, T>"),
        ("Optional", "map(_:)", "swift.method", "func map<E, U>(_ transform: (Wrapped) throws(E) -> U) throws(E) -> U? where E : Error, U : ~Copyable"),
        ("Optional", "flatMap(_:)", "swift.method", "func flatMap<E, U>(_ transform: (Wrapped) throws(E) -> U?) throws(E) -> U? where E : Error, U : ~Copyable"),
        ("Sequence", "compactMap(_:)", "swift.method", "func compactMap<ElementOfResult>(_ transform: (Self.Element) throws -> ElementOfResult?) rethrows -> [ElementOfResult]"),
        ("FixedWidthInteger", "init(_:radix:)", "swift.init", "init?<S>(_ text: S, radix: Int = 10) where S : StringProtocol")
    ]
    let типыОбъявлений = Set(объявления.map { $0.0 })
    let кандидаты = граф.symbols.filter { типыОбъявлений.contains($0.pathComponents.first ?? "") }
    for (тип, имя, вид, сигнатура) in объявления {
        // У merging и subscript разные перегрузки с одним путём в графе.
        let точные = кандидаты.filter {
            $0.pathComponents == [тип, имя] && $0.kind.identifier == вид &&
            $0.declarationFragments?.map(\.spelling).joined() == сигнатура
        }
        guard точные.count == 1, точные[0].availability?.allSatisfy({ $0.доступна(ПлатформаApple.исходная) }) != false
        else { throw Отказ("Сигнатура \(тип).\(имя)") }
    }
    let владельцы = Set(сигнатуры.map { $0.0 })
    let методы = граф.symbols.filter { владельцы.contains($0.pathComponents.first ?? "") }
    for (протокол, имя, сигнатура) in сигнатуры {
        let выбор = методы.filter { $0.pathComponents == [протокол, имя] }
        guard выбор.count == 1, let метод = выбор.first, метод.kind.identifier == "swift.method",
              метод.availability?.allSatisfy({ $0.доступна(ПлатформаApple.исходная) }) != false,
              метод.declarationFragments?.map(\.spelling).joined() == сигнатура
        else { throw Отказ("Сигнатура \(протокол).\(имя)") }
    }
    let код = """
    struct ФункцияAPI<A: Sendable, B: Sendable>: Sendable {
        let вызов: @Sendable (A) throws -> B
        private let длина: Int

        init(_ вызов: @escaping @Sendable (A) throws -> B) {
            self.init(длина: 1, вызов: вызов)
        }

        private init(длина: Int, вызов: @escaping @Sendable (A) throws -> B) {
            self.длина = длина
            self.вызов = вызов
        }

        func объединить<C>(_ правая: ФункцияAPI<A, B>,
                           через сведение: @escaping @Sendable (B, B) throws -> C) throws -> ФункцияAPI<A, C> {
            let размер = длина + правая.длина + 1
            guard размер <= 64 else { throw POSIXError(.E2BIG) }
            return ФункцияAPI<A, C>(длина: размер) { вход in
                let лево = try вызов(вход)
                let право = try правая.вызов(вход)
                return try сведение(лево, право)
            }
        }

        func затем<C>(_ другая: ФункцияAPI<B, C>) throws -> ФункцияAPI<A, C> {
            guard длина <= 64 - другая.длина else { throw POSIXError(.E2BIG) }
            return ФункцияAPI<A, C>(длина: длина + другая.длина) {
                try другая.вызов(вызов($0))
            }
        }
    }
    """
    var строки = [меткаПривязок, "import Foundation", код, "extension КаталогAPI {",
                  "    mutating func подключитьПоследовательности() {"]
    func добавить(_ ключ: String, _ выход: String, _ тело: String, _ входы: [String], меняет: Bool = false,
                  платформы: [ПлатформаApple] = []) {
        let типы = входы.map { $0.hasPrefix("(@Sendable") ? "@escaping " + $0 : $0 }
        строки.append(регистрацияТекста(ключ, выход, тело, типы, импорт: "Foundation", изменяет: меняет, платформы: платформы))
    }
    func функция(_ a: String, _ b: String) -> String { "ФункцияAPI<\(a), \(b)>" }
    func фабрика(_ t: String, _ цели: [ПлатформаApple] = []) {
        добавить("FUMA.Function.parse<\(t)>(radix:Int)", функция("String",t+"?"),
                 "base in \(проверкаОснования("base")); return ФункцияAPI { \(t)($0, radix: base) }", ["Int"], платформы: цели)
    }
    func применить(_ k: String, _ t: String, _ цели: [ПлатформаApple] = []) {
        добавить("Swift.Optional.flatMap(\(k)?,\(k)->\(t)?)", t+"?", "try $0.flatMap($1.вызов)",
                 [k+"?",функция(k,t+"?")], платформы: цели)
    }
    func собрать(_ a: String, _ t: String, _ цели: [ПлатформаApple] = []) {
        добавить("Swift.Sequence.compactMap([\(a)],\(a)->\(t)?)", "[\(t)]",
                 "try $0.compactMap($1.вызов)", ["[\(a)]",функция(a,t+"?")], платформы: цели)
    }
    var выходы: [String: Set<String>] = [:]
    func создать(_ ключ: String, _ a: String, _ b: String, _ тело: String, _ параметры: [String] = []) {
        выходы[a, default: []].insert(b)
        добавить("FUMA.Function." + ключ, функция(a, b), тело, параметры)
    }
    создать("not()", "Bool", "Bool", "ФункцияAPI { !$0 }")
    let целые = ["Int", "Int8", "Int16", "Int32", "Int64", "UInt", "UInt8", "UInt16", "UInt32", "UInt64"]
    for t in целые + ["String"] {
        let массив = "[\(t)]", условие = функция(t, "Bool")
        let порядок = "(@Sendable (\(t), \(t)) throws -> Bool)"
        let сумма = "(@Sendable (\(t), \(t)) throws -> \(t))"
        создать("greaterThan(\(t))", t, "Bool", "limit in ФункцияAPI { value in value > limit }", [t])
        добавить("FUMA.Function.order<\(t)>(Bool)", порядок, "ascending in { a, b in ascending ? a < b : a > b }", ["Bool"])
        for (имя, метка, результат) in [("filter", "", массив), ("first", "where:", t + "?"),
                                         ("contains", "where:", "Bool"), ("allSatisfy", "", "Bool")] {
            добавить("Swift.Sequence.\(имя)(\(массив),\(метка)\(t)->Bool)", результат,
                     "try $0.\(имя)(\(метка)$1.вызов)", [массив, условие])
        }
        добавить("Swift.Sequence.sorted(\(массив),by:(\(t),\(t))->Bool)", массив,
                 "try $0.sorted(by: $1)", [массив, порядок])
        добавить("Swift.Sequence.reduce(\(массив),\(t),(\(t),\(t))->\(t))", t,
                 "try $0.reduce($1, $2)", [массив, t, сумма])
        if t == "String" {
            создать("length()", t, "Int", "ФункцияAPI { value in value.count }")
            создать("uppercase()", t, t, "ФункцияAPI { value in value.uppercased() }")
            добавить("FUMA.Function.concat()", сумма,
                     "return { a, b in let n = a.utf8.count; guard n <= 65536, b.utf8.count <= 65536 - n else { throw POSIXError(.E2BIG) }; return a + b }", [])
        } else {
            let проверка = "guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue"
            создать("decimal<\(t)>()", t, "String", "ФункцияAPI { value in String(value) }")
            создать("scale(\(t))", t, t,
                    "factor in ФункцияAPI { value in let r = value.multipliedReportingOverflow(by: factor); \(проверка) }", [t])
            добавить("FUMA.Function.add<\(t)>()", сумма,
                     "return { a, b in let r = a.addingReportingOverflow(b); \(проверка) }", [])
        }
    }

    func бинарная(_ a: String, _ b: String) -> String { "(@Sendable (\(a), \(a)) throws -> \(b))" }
    добавить("FUMA.Function.order<Bool>(Bool)", бинарная("Bool","Bool"),
             "ascending in { a, b in a != b && b == ascending }", ["Bool"])
    for t in выходы.keys.sorted() {
        let массив = "[\(t)]", условие = функция(t,"Bool"), пара = бинарная(t,"Bool")
        добавить("FUMA.Function.equal<\(t)>()", пара, "return { a, b in a == b }", [])
        for (протокол, имя, результат) in [
            ("Sequence", "count", "Int"), ("Collection", "firstIndex", "Int?"),
            ("BidirectionalCollection", "lastIndex", "Int?"), ("BidirectionalCollection", "last", t + "?")
        ] {
            добавить("Swift.\(протокол).\(имя)(\(массив),where:\(t)->Bool)", результат,
                     "try $0.\(имя)(where: $1.вызов)", [массив, условие])
        }
        for имя in ["prefix", "drop"] {
            добавить("Swift.Collection.\(имя)(\(массив),while:\(t)->Bool)", массив,
                     "Array(try $0.\(имя)(while: $1.вызов))", [массив, условие])
        }
        добавить("Swift.Collection.split(\(массив),maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:\(t)->Bool)",
                 "[\(массив)]", "guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) }",
                 [массив,"Int","Bool",условие])
        for имя in ["min","max"] {
            добавить("Swift.Sequence.\(имя)(\(массив),by:(\(t),\(t))->Bool)", t + "?",
                     "try $0.\(имя)(by: $1)", [массив,пара])
        }
        for (имя, метка) in [("starts","with:"), ("elementsEqual",""), ("lexicographicallyPrecedes","")] {
            добавить("Swift.Sequence.\(имя)(\(массив),\(метка)\(массив),by:(\(t),\(t))->Bool)", "Bool",
                     "try $0.\(имя)(\(метка)$1, by: $2)", [массив,массив,пара])
        }
    }
    var сведения: [String: [String]] = [:]
    for t in выходы.keys.sorted() {
        создать("identity<\(t)>()", t, t, "ФункцияAPI { $0 }")
        let равны = t == "String" ? "a.utf8.elementsEqual(b.utf8)" : "a == b"
        добавить("FUMA.Function.agree<\(t)>()", бинарная(t,t),
                 "return { a, b in guard \(равны) else { throw NSError(domain: \"FUMA.Agreement\", code: 1) }; return a }", [])
        сведения[t] = t == "Bool" ? [t] : [t, "Bool"]
        for u in сведения[t, default: []] {
            добавить("FUMA.Function.apply((\(t),\(t))->\(u),\(t),\(t))", u, "try $0($1, $2)",
                     [бинарная(t,u),t,t])
        }
    }
    добавить("FUMA.Function.and()", бинарная("Bool","Bool"), "return { a, b in a && b }", [])
    добавить("FUMA.Function.or()", бинарная("Bool","Bool"), "return { a, b in a || b }", [])

    // Транзитивное замыкание графа типов. Учитываем и уже составленные функции.
    let типы = выходы.keys.sorted()
    for мост in типы {
        let продолжения = выходы[мост, default: []]
        for a in типы where выходы[a, default: []].contains(мост) {
            выходы[a, default: []].formUnion(продолжения)
        }
    }
    for a in типы {
        for b in выходы[a, default: []].sorted() {
            let f = функция(a, b)
            добавить("Swift.Sequence.map([\(a)],\(a)->\(b))", "[\(b)]", "try $0.map($1.вызов)", ["[\(a)]", f])
            добавить("FUMA.Function.apply(\(a)->\(b),\(a))", b, "try $0.вызов($1)", [f, a])
            for c in сведения[b, default: []] {
                добавить("FUMA.Function.join(\(a)->\(b),\(a)->\(b),(\(b),\(b))->\(c))", функция(a,c),
                         "try $0.объединить($1, через: $2)", [f, f, бинарная(b,c)])
            }
            for c in выходы[b, default: []].sorted() {
                добавить("FUMA.Function.then(\(a)->\(b),\(b)->\(c))", функция(a, c),
                         "try $0.затем($1)", [f, функция(b, c)])
            }
        }
    }
    // При этих типах ключа Codable представляет словарь объектом JSON.
    let ключи = ["Int", "String"]
    func собратьЗначения(_ a: String, _ t: String, _ цели: [ПлатформаApple] = []) {
        for k in ключи {
            let вход = "[\(k):\(a)]"
            добавить("Swift.Dictionary.compactMapValues(\(вход),\(a)->\(t)?)", "[\(k):\(t)]",
                     "try $0.compactMapValues($1.вызов)", [вход,функция(a,t+"?")], платформы: цели)
        }
    }
    for a in типы {
        let группы = ключи.filter { выходы[a, default: []].contains($0) }
        let массив = "[\(a)]"
        if !группы.isEmpty {
            добавить("FUMA.Function.count<\(массив)>()", функция(массив, "Int"), "ФункцияAPI { $0.count }", [])
        }
        for k in группы {
            let группыТип = "[\(k):\(массив)]"
            добавить("Swift.Dictionary.init(grouping:\(массив),by:\(a)->\(k))", группыТип,
                     "try Dictionary(grouping: $0, by: $1.вызов)", [массив, функция(a,k)])
            добавить("Swift.Dictionary.mapValues(\(группыТип),\(массив)->Int)", "[\(k):Int]",
                     "try $0.mapValues($1.вызов)", [группыТип, функция(массив,"Int")])
        }
        for k in ключи {
            let тип = "[\(k):\(a)]"
            for b in выходы[a, default: []].sorted() {
                добавить("Swift.Dictionary.mapValues(\(тип),\(a)->\(b))", "[\(k):\(b)]",
                         "try $0.mapValues($1.вызов)", [тип, функция(a,b)])
            }
            добавить("Swift.Dictionary.merging(\(тип),\(тип),uniquingKeysWith:(\(a),\(a))->\(a))", тип,
                     "try $0.merging($1, uniquingKeysWith: $2)", [тип, тип, бинарная(a,a)])
        }
    }
    for t in типы {
        let возможно = t + "?"
        добавить("FUMA.Function.identity<\(возможно)>()", функция(возможно,возможно), "ФункцияAPI { $0 }", [])
        if целые.contains(t) {
            фабрика(t)
        }
        for b in выходы[t, default: []].sorted() {
            добавить("Swift.Optional.map(\(возможно),\(t)->\(b))", b + "?",
                     "try $0.map($1.вызов)", [возможно,функция(t,b)])
        }
        for k in ключи {
            let тип = "[\(k):\(t)]", f = функция(k,возможно)
            добавить("Swift.Dictionary.subscript(\(тип),\(k))", возможно, "$0[$1]", [тип,k])
            добавить("Swift.Dictionary.subscript(\(тип),\(k),default:\(t))", t, "$0[$1, default: $2]", [тип,k,t])
            добавить("FUMA.Function.lookup(\(тип))", f, "table in ФункцияAPI { table[$0] }", [тип])
            применить(k,t)
        }
        for a in ключи + [возможно] {
            собрать(a,t)
            собратьЗначения(a,t)
        }
    }
    for t in типы {
        let массив = "[\(t)]"
        let проверка = t == "String"
            ? "var left = 65536; for group in [a,b] { for s in group { let n = s.utf8.count; guard n <= left else { throw POSIXError(.E2BIG) }; left -= n } }; "
            : ""
        добавить("FUMA.Function.concat<\(массив)>()", бинарная(массив,массив),
                 "return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; \(проверка)return a + b }", [])
        for k in ключи {
            for v in [t, массив] {
                let d = "[\(k):\(v)]"
                добавить("Swift.Dictionary.init<\(d)>()", d, "\(d)()", [])
                if v == массив {
                    добавить("Swift.Dictionary.subscript(\(d),\(k))", v + "?", "$0[$1]", [d,k])
                    добавить("Swift.Dictionary.subscript(\(d),\(k),default:\(v))", v, "$0[$1, default: $2]", [d,k,v])
                }
                добавить("Swift.Dictionary.subscript(\(d),\(k),\(v)?) set", "Void",
                         "$0[$1] = $2", [d,k,v + "?"], меняет: true)
                добавить("Swift.Dictionary.updateValue(\(d),\(v),forKey:\(k)) mutating", v + "?",
                         "$0.updateValue($1, forKey: $2)", [d,v,k], меняет: true)
                добавить("Swift.Dictionary.removeValue(\(d),forKey:\(k)) mutating", v + "?",
                         "$0.removeValue(forKey: $1)", [d,k], меняет: true)
                добавить("Swift.Dictionary.removeAll(\(d),keepingCapacity:Bool) mutating", "Void",
                         "$0.removeAll(keepingCapacity: $1)", [d,"Bool"], меняет: true)
                // Swift может изменить несколько значений до ошибки функции. Публикуем только полный результат.
                добавить("Swift.Dictionary.merge(\(d),\(d),uniquingKeysWith:(\(v),\(v))->\(v)) mutating", "Void",
                         "var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next",
                         [d,d,бинарная(v,v)], меняет: true)
            }
        }
    }
    строки.append("        подключитьМножества()")
    if широкие {
        let цели = try платформыРазбора128(граф)
        let условие = цели.условиеДоступности
        строки += ["        if #available(\(условие), *) { подключитьРазбор128() }", "    }",
                   "    @available(\(условие), *)", "    private mutating func подключитьРазбор128() {"]
        for тип in ["Int128", "UInt128"] {
            фабрика(тип, цели)
            применить("String", тип, цели)
            собрать("String", тип, цели)
            собратьЗначения("String", тип, цели)
        }
    }
    строки += ["    }", "}", "let текстФункцииAPI = \(String(reflecting: код))"]
    строки += множестваSwift(типы)
    return строки.joined(separator: "\n")
}

private let объявленияМножеств: [(String,String,String,String)] = [
    ("Set", "sorted()", "swift.method", "func sorted() -> [Self.Element]"),
    ("Set", "contains(_:)", "swift.method", "func contains(_ member: Element) -> Bool"),
    ("Set", "count", "swift.property", "var count: Int { get }"),
    ("Set", "isEmpty", "swift.property", "var isEmpty: Bool { get }"),
    ("Set", "insert(_:)", "swift.method", "@discardableResult mutating func insert(_ newMember: Element) -> (inserted: Bool, memberAfterInsert: Element)"),
    ("Set", "update(with:)", "swift.method", "@discardableResult mutating func update(with newMember: Element) -> Element?"),
    ("Set", "remove(_:)", "swift.method", "@discardableResult mutating func remove(_ member: Element) -> Element?"),
    ("Set", "removeAll(keepingCapacity:)", "swift.method", "mutating func removeAll(keepingCapacity keepCapacity: Bool = false)"),
    ("Set", "init(_:)", "swift.init", "init<Source>(_ sequence: Source) where Element == Source.Element, Source : Sequence"),
    ("Set", "isSubset(of:)", "swift.method", "func isSubset<S>(of possibleSuperset: S) -> Bool where Element == S.Element, S : Sequence"),
    ("Set", "isStrictSubset(of:)", "swift.method", "func isStrictSubset<S>(of possibleStrictSuperset: S) -> Bool where Element == S.Element, S : Sequence"),
    ("Set", "isSuperset(of:)", "swift.method", "func isSuperset<S>(of possibleSubset: S) -> Bool where Element == S.Element, S : Sequence"),
    ("Set", "isStrictSuperset(of:)", "swift.method", "func isStrictSuperset<S>(of possibleStrictSubset: S) -> Bool where Element == S.Element, S : Sequence"),
    ("Set", "isDisjoint(with:)", "swift.method", "func isDisjoint<S>(with other: S) -> Bool where Element == S.Element, S : Sequence"),
    ("Set", "union(_:)", "swift.method", "func union<S>(_ other: S) -> Set<Element> where Element == S.Element, S : Sequence"),
    ("Set", "formUnion(_:)", "swift.method", "mutating func formUnion<S>(_ other: S) where Element == S.Element, S : Sequence"),
    ("Set", "subtracting(_:)", "swift.method", "func subtracting<S>(_ other: S) -> Set<Element> where Element == S.Element, S : Sequence"),
    ("Set", "subtract(_:)", "swift.method", "mutating func subtract<S>(_ other: S) where Element == S.Element, S : Sequence"),
    ("Set", "intersection(_:)", "swift.method", "func intersection<S>(_ other: S) -> Set<Element> where Element == S.Element, S : Sequence"),
    ("Set", "formIntersection(_:)", "swift.method", "mutating func formIntersection<S>(_ other: S) where Element == S.Element, S : Sequence"),
    ("Set", "symmetricDifference(_:)", "swift.method", "func symmetricDifference<S>(_ other: S) -> Set<Element> where Element == S.Element, S : Sequence"),
    ("Set", "formSymmetricDifference(_:)", "swift.method", "mutating func formSymmetricDifference<S>(_ other: S) where Element == S.Element, S : Sequence"),
    ("Set", "subtract(_:)", "swift.method", "mutating func subtract(_ other: Set<Element>)"),
    ("Set", "isSubset(of:)", "swift.method", "func isSubset(of other: Set<Element>) -> Bool"),
    ("Set", "isSuperset(of:)", "swift.method", "func isSuperset(of other: Set<Element>) -> Bool"),
    ("Set", "isDisjoint(with:)", "swift.method", "func isDisjoint(with other: Set<Element>) -> Bool"),
    ("Set", "subtracting(_:)", "swift.method", "func subtracting(_ other: Set<Element>) -> Set<Element>"),
    ("Set", "isStrictSuperset(of:)", "swift.method", "func isStrictSuperset(of other: Set<Element>) -> Bool"),
    ("Set", "isStrictSubset(of:)", "swift.method", "func isStrictSubset(of other: Set<Element>) -> Bool"),
    ("Set", "intersection(_:)", "swift.method", "func intersection(_ other: Set<Element>) -> Set<Element>"),
    ("Set", "formSymmetricDifference(_:)", "swift.method", "mutating func formSymmetricDifference(_ other: Set<Element>)"),
    ("Set", "sorted(by:)", "swift.method", "func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element]"),
    ("SetAlgebra", "union(_:)", "swift.method", "func union(_ other: Self) -> Self"),
    ("SetAlgebra", "symmetricDifference(_:)", "swift.method", "func symmetricDifference(_ other: Self) -> Self"),
    ("SetAlgebra", "formUnion(_:)", "swift.method", "mutating func formUnion(_ other: Self)"),
    ("SetAlgebra", "formIntersection(_:)", "swift.method", "mutating func formIntersection(_ other: Self)")
]

private func множестваSwift(_ типы: [String]) -> [String] {
    let код = """
    @MainActor func вызватьСПредставлением<each Вход, Выход, Вид: Encodable>(
        _ память: inout ПамятьAPI, _ имя: String, _ аргументы: [String: String],
        _ функция: @MainActor @Sendable (repeat each Вход) throws -> Выход,
        _ вид: @MainActor @Sendable (Выход) -> Вид
    ) throws -> String {
        if аргументы["сохранить"] != nil {
            return try память.вызвать(аргументы, функция, операция: имя)
        }
        return try память.вызвать(аргументы, { (входы: repeat each Вход) throws -> Вид in
            вид(try функция(repeat each входы))
        }, операция: имя)
    }
    """
    var строки = [код, "let текстПредставленияAPI = \(String(reflecting: код))",
                  "extension КаталогAPI {", "    mutating func подключитьМножества() {"]
    for t in типы {
        let m = "Set<\(t)>", a = "[\(t)]"
        let сортировка = t == "Bool" ? "$0.sorted { !$0 && $1 }" : "$0.sorted()"
        let вид = "{ \(сортировка) } as @MainActor @Sendable (\(m)) -> \(a)"
        func добавить(_ ключ: String, _ выход: String, _ тело: String, _ входы: [String], меняет: Bool = false) {
            let имя = ключ.hasPrefix("FUMA.") ? ключ : "Swift.Set." + ключ + (меняет ? " mutating" : "")
            if выход == m {
                let вызов = "{ \(тело) } as @MainActor @Sendable (\(входы.joined(separator: ", "))) throws -> \(m)"
                строки.append("        добавитьСПредставлением(\(String(reflecting: имя)), \(String(reflecting: m)), \(String(reflecting: вызов)), \(вызов), \(String(reflecting: вид)), \(вид))")
            } else {
                // У проекций кортежа нет throws. Иначе swiftc падает при приведении к пакету аргументов.
                строки.append(регистрацияТекста(имя, выход, тело, входы, импорт: "Swift", изменяет: меняет, бросает: false))
            }
        }
        добавить("init(\(a))", m, "\(m)($0)", [a])
        добавить(t == "Bool" ? "FUMA.Set.ordered(\(m))" : "sorted(\(m))", a, сортировка, [m])
        добавить("count(\(m))", "Int", "$0.count", [m])
        добавить("isEmpty(\(m))", "Bool", "$0.isEmpty", [m])
        добавить("contains(\(m),\(t))", "Bool", "$0.contains($1)", [m,t])
        let пара = "(inserted:Bool,memberAfterInsert:\(t))"
        добавить("insert(\(m),\(t))", пара, "$0.insert($1)", [m,t], меняет: true)
        добавить("FUMA.Set.inserted(\(пара))", "Bool", "$0.inserted", [пара])
        добавить("FUMA.Set.memberAfterInsert(\(пара))", t, "$0.memberAfterInsert", [пара])
        добавить("update(\(m),with:\(t))", t + "?", "$0.update(with: $1)", [m,t], меняет: true)
        добавить("remove(\(m),\(t))", t + "?", "$0.remove($1)", [m,t], меняет: true)
        добавить("removeAll(\(m),keepingCapacity:Bool)", "Void", "$0.removeAll(keepingCapacity: $1)", [m,"Bool"], меняет: true)
        for b in [m,a] {
            for имя in ["union","intersection","subtracting","symmetricDifference"] {
                добавить("\(имя)(\(m),\(b))", m, "$0.\(имя)($1)", [m,b])
            }
            for имя in ["formUnion","formIntersection","subtract","formSymmetricDifference"] {
                добавить("\(имя)(\(m),\(b))", "Void", "$0.\(имя)($1)", [m,b], меняет: true)
            }
            for имя in ["isSubset","isStrictSubset","isSuperset","isStrictSuperset","isDisjoint"] {
                let метка = имя == "isDisjoint" ? "with" : "of"
                добавить("\(имя)(\(m),\(метка):\(b))", "Bool", "$0.\(имя)(\(метка): $1)", [m,b])
            }
        }
    }
    return строки + ["    }", "}", ""]
}

private let кодРедактора = """
@MainActor struct ПравкаПредставленияAPI {
    private weak var владелец: AnyObject?
    private let изменение: ПравкаAPI<String, [UInt8]>
    private let выделение: NSRange
    private let курсор: NSRange

    static func заменить(_ view: AnyObject, _ text: String, _ range: NSRange, _ replacement: String,
                         запись: (String, NSRange) -> Void) throws -> Self {
        guard replacement.utf8.count <= 65536 else { throw POSIXError(.E2BIG) }
        let before = try элементыПравки(text)
        let bounds = try ДиапазонТекстаAPI(text, utf16: range).indices(in: text)
        var next = text
        next.replaceSubrange(bounds, with: replacement)
        let change = try ПравкаAPI<String, [UInt8]>(before, элементыПравки(next))
        // Вставка или удаление может объединить соседние графемы.
        let target = range.location + replacement.utf16.count
        var offset = 0
        for character in next {
            if offset >= target { break }
            offset += String(character).utf16.count
        }
        let caret = NSRange(location: offset, length: 0)
        let edit = Self(владелец: view, изменение: change, выделение: range, курсор: caret)
        запись(next, caret)
        return edit
    }

    func применить(_ view: AnyObject, _ text: String, отмена: Bool,
                   запись: (String, NSRange) -> Void) throws {
        guard владелец === view else { throw POSIXError(.EINVAL) }
        let change = отмена ? try изменение.обратная() : изменение
        let result = try change.применить(элементыПравки(text))
        запись(String(decoding: result.flatMap { $0 }, as: UTF8.self), отмена ? выделение : курсор)
    }
}
"""

private func добавитьРедактор(_ класс: String, модуль: String, текст: String, диапазон: String,
                              запись: String, строки: inout [String], ключи: inout [String]) {
    let тип = "ПравкаПредставленияAPI"
    строки.append("        #if FUMA_MACOS || FUMA_EDITS")
    for действие in ["replaceSelection", "undo", "redo"] {
        let замена = действие == "replaceSelection"
        let ключ = "FUMA.Editor.\(действие)(\(класс),\(замена ? "String" : "ViewEdit"))"
        let вызов = замена
            ? "return try \(тип).заменить(view, \(текст), \(диапазон), arg)"
            : "try arg.применить(view, \(текст), отмена: \(действие == "undo"))"
        let тело = "view, arg in guard view.selectedRanges.count == 1 else { throw POSIXError(.EINVAL) }; \(вызов) { \(запись) }"
        ключи.append(ключ)
        строки.append(регистрацияТекста(ключ, замена ? тип : "Void", тело,
                                         [класс, замена ? "String" : тип], импорт: модуль))
    }
    строки.append("        #endif")
}

func выделениеUIKit(_ данные: Data) throws -> String {
    let граф = try JSONDecoder().decode(Граф.self, from: данные)
    guard граф.module.name == "UIKit" else { throw Отказ("Нужен граф UIKit") }
    let платформы = try ["ios", "tvos", "xros"].map { try ПлатформаApple("arm64-apple-\($0)26.0") }
    for (имя, вид, сигнатура) in [
        ("init(usingTextLayoutManager:)", "swift.init", "convenience init(usingTextLayoutManager: Bool)"),
        ("text", "swift.property", "var text: String! { get set }"),
        ("textLayoutManager", "swift.property", "var textLayoutManager: NSTextLayoutManager? { get }"),
        ("selectedRanges", "swift.property", "@MainActor @preconcurrency var selectedRanges: [NSRange] { get set }")
    ] {
        let выбор = граф.symbols.filter { $0.pathComponents == ["UITextView", имя] }
        guard выбор.count == 1, let символ = выбор.first, символ.kind.identifier == вид,
              символ.declarationFragments?.map(\.spelling).joined() == сигнатура,
              символ.availability?.allSatisfy({ платформы.allSatisfy($0.доступна) }) != false
        else { throw Отказ("Сигнатура UITextView.\(имя)") }
    }
    var строки = [меткаПривязок, "import UIKit", "extension КаталогAPI {",
                  "    mutating func подключитьВыделениеUIKit() {"]
    var ключи: [String] = []
    func добавить(_ ключ: String, _ выход: String, _ тело: String, _ входы: [String]) {
        ключи.append(ключ)
        строки.append(регистрацияТекста(ключ, выход, тело, входы, импорт: "UIKit"))
    }
    let тип = "ДиапазонТекстаAPI"
    добавить("UIKit.UITextView.init(usingTextLayoutManager:Bool)", "UITextView",
             "UITextView(usingTextLayoutManager: $0)", ["Bool"])
    добавить("UIKit.UITextView.text(UITextView)", "String", "$0.text ?? \"\"", ["UITextView"])
    добавить("UIKit.UITextView.text(UITextView,String) set", "Void", "$0.text = $1", ["UITextView","String"])
    добавить("UIKit.UITextView.selectedRanges(UITextView)", "[NSRange]", "$0.selectedRanges", ["UITextView"])
    добавить("UIKit.UITextView.selectedRanges(UITextView,[NSRange]) set", "Void",
             "guard $1.count <= 1 || $0.textLayoutManager != nil else { throw POSIXError(.EINVAL) }; let text = $0.text ?? \"\"; for range in $1 { _ = try ДиапазонТекстаAPI(text, utf16: range) }; $0.selectedRanges = $1",
             ["UITextView","[NSRange]"])
    добавить("FUMA.Text.select(UITextView,TextRange)", "Void",
             "$0.selectedRanges = [try $1.nsRange(in: $0.text ?? \"\")]", ["UITextView",тип])
    добавить("FUMA.Text.selection(UITextView)", тип,
             "let ranges = $0.selectedRanges; guard ranges.count == 1 else { throw POSIXError(.EINVAL) }; return try ДиапазонТекстаAPI($0.text ?? \"\", utf16: ranges[0])",
             ["UITextView"])
    добавитьРедактор("UITextView", модуль: "UIKit", текст: "view.text ?? \"\"", диапазон: "view.selectedRanges[0]",
                     запись: "view.text = $0; view.selectedRanges = [$1]", строки: &строки, ключи: &ключи)
    строки += ["    }", "}", "let ключиВыделенияUIKit: Set<String> = \(ключи)", ""]
    return строки.joined(separator: "\n")
}

// У сцены один список сигнатур для исполнения и перевода. Команды
// размещения, цвета и показа задаёт вызывающая программа FUMA.
private func операцииСценыAppKit() -> String {
    let операции: [(String, [String], String, String)] = [
        ("window", ["CGRect"], "NSWindow", """
        rect in
        guard rect.origin.x.isFinite, rect.origin.y.isFinite,
              abs(rect.origin.x) <= 65536, abs(rect.origin.y) <= 65536,
              (1...4096).contains(rect.size.width), (1...4096).contains(rect.size.height)
        else { throw NSError(domain: "FUMA.Scene", code: 1) }
        let window = NSWindow(contentRect: rect, styleMask: [.titled, .closable, .miniaturizable],
                              backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        return window
        """),
        ("mount", ["NSWindow", "NSScrollView"], "Void", """
        window, scroll in
        guard scroll.superview == nil, scroll.window == nil else { throw NSError(domain: "FUMA.Scene", code: 2) }
        window.contentView = scroll
        """),
        ("rgba", ["NSColor"], "[CGFloat]", """
        color in
        guard let rgb = color.usingColorSpace(.sRGB) else { throw NSError(domain: "FUMA.Scene", code: 3) }
        return [rgb.redComponent, rgb.greenComponent, rgb.blueComponent, rgb.alphaComponent]
        """),
        ("textView", ["NSView"], "NSTextView", """
        view in
        guard let editor = view as? NSTextView else { throw NSError(domain: "FUMA.Scene", code: 3) }
        return editor
        """),
        ("attach", ["NSWindow", "NSToolbar"], "Void", """
        window, bar in
        guard window.toolbar == nil, !NSApplication.shared.windows.contains(where: { $0.toolbar === bar })
        else { throw NSError(domain: "FUMA.Scene", code: 2) }
        window.toolbar = bar
        """),
        ("append", ["NSToolbar", "NSToolbarItem.Identifier"], "NSToolbarItem", """
        bar, id in
        guard id == .showFonts || id == .showColors else { throw NSError(domain: "FUMA.Scene", code: 1) }
        guard !bar.items.contains(where: { $0.itemIdentifier == id }) else { throw NSError(domain: "FUMA.Scene", code: 2) }
        let index = bar.items.count
        bar.insertItem(withItemIdentifier: id, at: index)
        let items = bar.items
        guard items.count == index + 1, items[index].itemIdentifier == id
        else { throw NSError(domain: "FUMA.Scene", code: 4) }
        return items[index]
        """),
        ("items", ["NSToolbar"], "[String]", "$0.items.map { $0.itemIdentifier.rawValue }"),
        ("metalMount", ["NSWindow"], "NSView", """
        window in
        guard let content = window.contentView, content.subviews.isEmpty, !(content.layer is CAMetalLayer)
        else { throw NSError(domain: "FUMA.Scene", code: 2) }
        guard let device = MTLCreateSystemDefaultDevice()
        else { throw NSError(domain: "FUMA.Scene", code: 5) }
        let view = NSView(frame: content.bounds)
        let layer = CAMetalLayer()
        layer.device = device
        layer.pixelFormat = .bgra8Unorm
        layer.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
        view.layer = layer
        view.wantsLayer = true
        window.contentView = view
        return view
        """),
        ("metalQueue", ["NSView"], "any MTLCommandQueue", """
        view in
        guard let layer = view.layer as? CAMetalLayer, let queue = layer.device?.makeCommandQueue()
        else { throw NSError(domain: "FUMA.Scene", code: 5) }
        return queue
        """),
        ("metalClear", ["NSView", "any MTLCommandQueue", "Double", "Double", "Double"], "[Int]", """
        view, queue, red, green, blue in
        guard [red, green, blue].allSatisfy({ (0...1).contains($0) }),
              let window = view.window, let layer = view.layer as? CAMetalLayer,
              layer.device === queue.device
        else { throw NSError(domain: "FUMA.Scene", code: 1) }
        let size = view.convertToBacking(view.bounds).integral.size
        guard (1...8192).contains(size.width), (1...8192).contains(size.height)
        else { throw NSError(domain: "FUMA.Scene", code: 1) }
        layer.contentsScale = window.backingScaleFactor
        layer.drawableSize = size
        guard let drawable = layer.nextDrawable(), let buffer = queue.makeCommandBuffer()
        else { throw NSError(domain: "FUMA.Scene", code: 5) }
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = drawable.texture
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].storeAction = .store
        pass.colorAttachments[0].clearColor = MTLClearColor(red: red, green: green, blue: blue, alpha: 1)
        guard let encoder = buffer.makeRenderCommandEncoder(descriptor: pass)
        else { throw NSError(domain: "FUMA.Scene", code: 5) }
        encoder.endEncoding()
        buffer.present(drawable)
        buffer.commit()
        return [drawable.texture.width, drawable.texture.height]
        """)
    ]
    var строки = [меткаПривязок, "import AppKit", "import Metal", "import QuartzCore", "extension КаталогAPI {",
                  "    mutating func подключитьСцену() {"]
    for (имя, входы, выход, тело) in операции {
        let ключ = "FUMA.Scene." + имя + "(" + входы.joined(separator: ",") + ")"
        let зависимости = имя.hasPrefix("metal") ? ["Metal", "QuartzCore"] : []
        строки.append(регистрацияТекста(ключ, выход, тело, входы, импорт: "AppKit", зависимости: зависимости))
    }
    строки.append(contentsOf: ["    }", "}", ""])
    return строки.joined(separator: "\n")
}

func выделениеAppKit(_ данные: Data) throws -> String {
    let граф = try JSONDecoder().decode(Граф.self, from: данные)
    guard граф.module.name == "AppKit" else { throw Отказ("Нужен граф AppKit") }
    func метод(_ класс: String, _ имя: String, _ параметры: [String], _ выход: String) throws -> String {
        let выбор = граф.symbols.filter { $0.pathComponents == [класс, имя] && $0.kind.identifier == "swift.method" }
        guard выбор.count == 1, let символ = выбор.first else { throw Отказ("Нет единственного метода \(имя)") }
        let запись = try символ.разобрать("AppKit", типы: [класс, "NSRange"], версия: ПлатформаApple.исходная,
                                          подстановка: nil, связь: nil, кортежи: false).get()
        guard запись.входы == [класс] + параметры, запись.выход == выход,
              !запись.изменяет, !запись.ожидает, !запись.возможнаОшибка else { throw Отказ("Сигнатура \(имя)") }
        return String(запись.выражение.dropFirst(2).dropLast(2))
    }
    let диапазоны = граф.symbols.filter { $0.pathComponents == ["NSTextView", "selectedRanges"] }
    guard диапазоны.count == 1, let диапазон = диапазоны.first, диапазон.kind.identifier == "swift.property",
          диапазон.availability?.allSatisfy({ $0.доступна(ПлатформаApple.исходная) }) != false,
          диапазон.declarationFragments?.map(\.spelling).joined() == "var selectedRanges: [NSValue] { get set }"
    else { throw Отказ("Сигнатура NSTextView.selectedRanges") }
    let чтение = try метод("NSTextInputClient", "selectedRange()", [], "NSRange")
    let установка = try метод("NSTextView", "setSelectedRange(_:)", ["NSRange"], "Void")
    let свойства = граф.symbols.filter { $0.pathComponents == ["NSText","string"] }
    guard свойства.count == 1, let свойство = свойства.first, свойство.kind.identifier == "swift.property",
          свойство.availability?.allSatisfy({ $0.доступна(ПлатформаApple.исходная) }) != false,
          свойство.declarationFragments?.map(\.spelling).joined() == "var string: String { get set }"
    else { throw Отказ("Сигнатура NSText.string") }

    let код = """
    extension ДиапазонТекстаAPI {
        func nsRange(in text: String) throws -> NSRange {
            NSRange(try indices(in: text), in: text)
        }

        init(_ text: String, utf16 range: NSRange) throws {
            let size = text.utf16.count
            guard range.location != NSNotFound, range.location >= 0, range.location <= size,
                  range.length >= 0, range.length <= size - range.location else { throw POSIXError(.ERANGE) }
            let end = range.location + range.length
            var offset = 0, position = 0
            var start: Int?
            var index = text.startIndex
            while true {
                if offset == range.location { start = position }
                if offset == end, let start {
                    try self.init(text, start, position)
                    return
                }
                guard offset < end, index != text.endIndex else { throw POSIXError(.EINVAL) }
                let next = text.index(after: index)
                offset += text[index..<next].utf16.count
                index = next
                position += 1
            }
        }
    }
    """
    let тип = "ДиапазонТекстаAPI"
    var строки = [меткаПривязок, "import Foundation", "#if canImport(AppKit)", "import AppKit", "#endif",
                  код, "extension КаталогAPI {", "    mutating func подключитьВыделение() {"]
    var ключи: [String] = []
    func добавить(_ ключ: String, _ выход: String, _ тело: String, _ входы: [String], _ импорт: String = "AppKit") {
        ключи.append(ключ)
        строки.append(регистрацияТекста(ключ, выход, тело, входы, импорт: импорт))
    }
    добавить("FUMA.Text.nsRange(String,TextRange)", "NSRange", "try $1.nsRange(in: $0)", ["String",тип], "Foundation")
    добавить("FUMA.Text.fromNSRange(String,NSRange)", тип, "try ДиапазонТекстаAPI($0, utf16: $1)", ["String","NSRange"], "Foundation")
    добавить("FUMA.Text.fromUTF16(String,Int,Int)", тип, "try ДиапазонТекстаAPI($0, utf16: NSRange(location: $1, length: $2))", ["String","Int","Int"], "Foundation")
    добавить("FUMA.Text.utf16Location(NSRange)", "Int", "$0.location", ["NSRange"], "Foundation")
    добавить("FUMA.Text.utf16Length(NSRange)", "Int", "$0.length", ["NSRange"], "Foundation")
    строки.append("        #if canImport(AppKit)")
    добавить("AppKit.NSTextView.string(NSTextView)", "String", "$0.string", ["NSTextView"])
    добавить("AppKit.NSTextView.string(NSTextView,String) set", "Void", "$0.string = $1", ["NSTextView","String"])
    добавить("AppKit.NSTextView.selectedRange(NSTextView)", "NSRange", чтение, ["NSTextView"])
    добавить("AppKit.NSTextView.setSelectedRange(NSTextView,NSRange)", "Void",
             "_ = try ДиапазонТекстаAPI($0.string, utf16: $1); " + установка, ["NSTextView","NSRange"])
    добавить("FUMA.Text.select(NSTextView,TextRange)", "Void",
             "let bounds = try $1.nsRange(in: $0.string); " + установка.replacingOccurrences(of: "$1", with: "bounds"), ["NSTextView",тип])
    добавить("FUMA.Text.selection(NSTextView)", тип, "try ДиапазонТекстаAPI($0.string, utf16: \(чтение))", ["NSTextView"])
    добавитьРедактор("NSTextView", модуль: "AppKit", текст: "view.string", диапазон: "view.selectedRange()",
                     запись: "view.string = $0; view.setSelectedRange($1)", строки: &строки, ключи: &ключи)
    строки += ["        #endif", "    }", "}", "let ключиВыделенияAPI: Set<String> = \(ключи)",
               "#if FUMA_MACOS || FUMA_EDITS", кодРедактора,
               "let текстРедактораAPI = \(String(reflecting: кодРедактора))", "#endif",
               "let текстВыделенияAPI = \(String(reflecting: код))", ""]
    return строки.joined(separator: "\n")
}

/// Оба исполнителя получают одно выражение. Индексы восстанавливаются только для исходных байтов.
func диапазоныТекста(_ данные: Data) throws -> String {
    let граф = try JSONDecoder().decode(Граф.self, from: данные)
    guard граф.module.name == "Swift" else { throw Отказ("Нужен граф Swift") }
    let диапазон = "Range<String.Index>"
    let ячейка = "ДиапазонТекстаAPI"
    let определение = """
    struct ДиапазонТекстаAPI: Sendable {
        let source: String
        let lower: Int
        let upper: Int

        init(_ text: String, _ lower: Int, _ upper: Int) throws {
            guard lower >= 0, lower <= upper, upper <= text.count else { throw POSIXError(.ERANGE) }
            self.source = text
            self.lower = lower
            self.upper = upper
        }

        func indices(in text: String) throws -> Range<String.Index> {
            guard text.utf8.elementsEqual(source.utf8) else { throw POSIXError(.EINVAL) }
            let start = text.index(text.startIndex, offsetBy: lower)
            return start..<text.index(start, offsetBy: upper - lower)
        }

        static func leap(_ text: String, _ needle: String, _ anchor: Int, _ forward: Bool) throws -> Self {
            let n = text.count, width = needle.count
            guard width > 0 else { throw POSIXError(.EINVAL) }
            guard anchor >= -1, anchor <= n else { throw POSIXError(.ERANGE) }
            let last = n - width
            guard last >= 0, forward ? anchor < last : anchor > 0 else { throw POSIXError(.ENOENT) }
            var i = forward ? anchor + 1 : min(anchor - 1, last)
            var pos = text.index(text.startIndex, offsetBy: i)
            while true {
                if text[pos...].starts(with: needle) { return try Self(text, i, i + width) }
                if forward ? i == last : i == 0 { throw POSIXError(.ENOENT) }
                pos = forward ? text.index(after: pos) : text.index(before: pos)
                i += forward ? 1 : -1
            }
        }
    }
    """
    var ключи: [String] = []
    var строки = [меткаПривязок, "import Foundation", "", определение, "", "extension КаталогAPI {",
                  "    mutating func подключитьДиапазоныТекста() {"]
    func добавить(_ ключ: String, _ выход: String, _ тело: String, _ входы: [String], изменяет: Bool = false) {
        ключи.append(ключ)
        строки.append(регистрацияТекста(ключ, выход, тело, входы, импорт: "Swift", изменяет: изменяет))
    }

    добавить("FUMA.Text.value(String)", "String", "$0", ["String"])
    добавить("FUMA.Text.utf16Count(String)", "Int", "$0.utf16.count", ["String"])
    добавить("FUMA.Text.string(Substring)", "String", "String($0)", ["Substring"])
    добавить("FUMA.Text.range(String,Int,Int)", ячейка,
             "try ДиапазонТекстаAPI($0, $1, $2)",
             ["String", "Int", "Int"])
    for поле in ["lower", "upper"] {
        добавить("FUMA.Text.\(поле)(TextRange)", "Int", "$0." + поле, [ячейка])
    }
    добавить("FUMA.Text.leap(String,String,Int,Bool)", ячейка,
             "try ДиапазонТекстаAPI.leap($0, $1, $2, $3)", ["String","String","Int","Bool"])

    let выбор = ["subscript(_:)", "removeSubrange(_:)", "replaceSubrange(_:with:)"]
    let типы: Set<String> = ["String", "Substring", диапазон, "C"]
    for имя in выбор {
        let чтение = имя == выбор[0], замена = имя == выбор[2]
        let параметры = ["String", диапазон] + (замена ? ["C"] : [])
        let выход = чтение ? "Substring" : "Void"
        let записи = граф.symbols.filter {
            $0.pathComponents == ["String", имя] && $0.kind.identifier == (чтение ? "swift.subscript" : "swift.method")
        }.compactMap {
            try? $0.разобрать("Swift", типы: типы, версия: ПлатформаApple.исходная, подстановка: nil, связь: nil, кортежи: false).get()
        }.filter {
            $0.входы == параметры && $0.выход == выход && $0.изменяет == !чтение && !$0.ожидает && !$0.возможнаОшибка
        }
        guard записи.count == 1, let запись = записи.first else { throw Отказ("Нет единственной сигнатуры String.\(имя)") }
        let ключ = замена ? запись.ключ.replacingOccurrences(of: ",C)", with: ",String)") : запись.ключ
        let вызов = запись.выражение.dropFirst(2).dropLast(2).replacingOccurrences(of: "$1", with: "bounds")
        let тело = "let bounds = try $1.indices(in: $0); return " + вызов
        добавить(ключ, выход, тело, ["String", ячейка] + (замена ? ["String"] : []), изменяет: запись.изменяет)
    }
    строки += ["    }", "}", "let ключиДиапазонаТекстаAPI: Set<String> = \(ключи)",
               "let текстДиапазонаТекстаAPI = \(String(reflecting: определение))", ""]
    return строки.joined(separator: "\n")
}

private func модульЦелого(_ тип: String) -> String? {
    let основа = тип.hasPrefix("U") ? String(тип.dropFirst()) : тип
    guard ["Int", "Int8", "Int16", "Int32", "Int64", "Int128"].contains(основа) else { return nil }
    return "U" + основа
}

private func поляКортежа(_ результат: String) -> [(имя: String, тип: String)]? {
    guard результат.first == "(", результат.last == ")" else { return nil }
    let элементы = результат.dropFirst().dropLast().components(separatedBy: ", ")
    guard элементы.count >= 2 else { return nil }
    var поля: [(String, String)] = []
    var имена = Set<String>()
    for элемент in элементы {
        let части = элемент.components(separatedBy: ": ")
        guard части.count == 2, идентификатор(части[0]), имена.insert(части[0]).inserted,
              поддерживается(части[1]) || ["Int128", "UInt128"].contains(части[1])
        else { return nil }
        поля.append((части[0], части[1]))
    }
    return поля
}

extension СписокПривязок {
    static let целые = ["", "8", "16", "32", "64", "128"].flatMap { ["Int" + $0, "UInt" + $0] }

    private static func проверитьЦелые(_ граф: Граф, типы: [String], версия: ПлатформаApple,
        метод: (String, [[String]: [Граф.Символ]], (Граф.Символ) -> Bool) throws -> Void
    ) throws {
        guard граф.module.name == "Swift", версия.домен == "macOS",
              !типы.isEmpty, Set(типы).count == типы.count, Set(типы).isSubset(of: Self.целые)
        else { throw Отказ("Ожидались граф Swift, цель macOS и различные встроенные целые") }
        let устарел = граф.фильтрУстаревших(версия)
        let поПути = Dictionary(grouping: граф.symbols, by: \.pathComponents)
        func доступен(_ символ: Граф.Символ) -> Bool {
            !устарел(символ) && символ.availability?.allSatisfy { $0.доступна(версия) } != false
        }
        for тип in типы {
            let объявления = поПути[[тип]] ?? []
            guard объявления.count == 1, let структура = объявления.first,
                  структура.kind.identifier == "swift.struct", доступен(структура),
                  структура.identifier?.precise.isEmpty == false else { throw Отказ("Недоступен тип " + тип) }
            try метод(тип, поПути, доступен)
        }
    }

    /// Одна специализация S = String. Проверяем и текст, и ссылки на типы SDK.
    fileprivate static func проверитьРазбор(_ граф: Граф, типы: [String], версия: ПлатформаApple) throws {
        try проверитьЦелые(граф, типы: типы, версия: версия) { тип, поПути, доступен in
            let методы = поПути[[тип, "init(_:radix:)"]] ?? []
            let вход = Граф.Обобщение.Ограничение(kind: "conformance", lhs: "S", rhs: "StringProtocol", rhsPrecise: "s:Sy")
            func ссылки(_ части: [Граф.Фрагмент]) -> [String] {
                части.filter { $0.kind == "typeIdentifier" }.map { $0.spelling + "=" + ($0.preciseIdentifier ?? "") }
            }
            guard методы.count == 1, let метод = методы.first, доступен(метод),
                  метод.kind.identifier == "swift.init", метод.identifier?.precise.isEmpty == false,
                  let части = метод.declarationFragments,
                  части.map(\.spelling).joined() == "init?<S>(_ text: S, radix: Int = 10) where S : StringProtocol",
                  ссылки(части) == ["S=", "Int=s:Si", "S=", "StringProtocol=s:Sy"],
                  let параметры = метод.swiftGenerics?.parameters, параметры.count == 1,
                  параметры[0].name == "S", параметры[0].depth == 1, параметры[0].index == 0,
                  метод.swiftGenerics?.constraints == [вход],
                  let аргументы = метод.functionSignature?.parameters, аргументы.count == 2,
                  аргументы.map({ $0.declarationFragments.map(\.spelling).joined() }) == ["text: S", "radix: Int"],
                  ссылки(аргументы[0].declarationFragments) == ["S="],
                  ссылки(аргументы[1].declarationFragments) == ["Int=s:Si"]
            else { throw Отказ("Нет однозначного доступного разбора \(тип).init(_:radix:)") }
        }
    }

    init(разборЦелых данные: Data, типы: [String] = целые, версия: ПлатформаApple) throws {
        let граф = try JSONDecoder().decode(Граф.self, from: данные)
        try Self.проверитьРазбор(граф, типы: типы, версия: версия)
        модуль = "Swift"
        let записи = типы.map { тип in
            let тело = "{ \(проверкаОснования("$1")); return \(тип)($0, radix: $1) }"
            return Привязка(имя: "Swift.\(тип).init", выражение: тело,
                            входы: ["String", "Int"], выход: тип + "?", метки: ["_", "radix"],
                            начинаяСMacOS: версия.текст, адаптерМожетОтказать: true)
        }
        привязки = try доступностьЦелых(записи, граф)
    }

    /// Собственное объявление и расширение протокола могут описывать одну специализацию.
    init(точныеЦелые данные: Data, типы: [String] = целые, версия: ПлатформаApple,
         всеПреобразования: Bool = false) throws {
        let метки = всеПреобразования ? ["exactly", "clamping", "truncatingIfNeeded"] : ["exactly"]
        typealias Ограничение = Граф.Обобщение.Ограничение
        let носитель = Ограничение(kind: "conformance", lhs: "Self", rhs: "FixedWidthInteger",
                                    rhsPrecise: "s:s17FixedWidthIntegerP")
        let граф = try JSONDecoder().decode(Граф.self, from: данные)
        try Self.проверитьЦелые(граф, типы: типы, версия: версия) { тип, поПути, доступен in
            for метка in метки {
                let имя = "init(\(метка):)"
                let знак = метка == "exactly" ? "?" : ""
                var глубины = Set<Int>()
                for символ in поПути[[тип, имя]] ?? [] {
                    // Отделяем вещественные перегрузки до проверки параметра. Повреждение
                    // одной целочисленной записи нельзя скрыть второй записью того же метода.
                    let части = символ.declarationFragments ?? []
                    let объявление = части.map(\.spelling).joined()
                    let ограничения = символ.swiftGenerics?.constraints ?? []
                    guard объявление.contains("BinaryInteger") || части.contains(where: { $0.preciseIdentifier == "s:Sz" })
                            || ограничения.contains(where: { $0.rhs == "BinaryInteger" || $0.rhsPrecise == "s:Sz" })
                    else { continue }
                    guard let параметры = символ.swiftGenerics?.parameters, параметры.count == 1,
                          let параметр = параметры.first
                    else { throw Отказ("Неверный параметр \(тип).\(имя)") }
                    let т = параметр.name
                    let текст = "init\(знак)<\(т)>(\(метка) source: \(т)) where \(т) : BinaryInteger"
                    let вход = Ограничение(kind: "conformance", lhs: т, rhs: "BinaryInteger", rhsPrecise: "s:Sz")
                    let прочие = метка == "exactly" && параметр.depth == 1 ? [носитель] : []
                    guard объявление == текст, символ.kind.identifier == "swift.init", доступен(символ),
                          символ.identifier?.precise.isEmpty == false,
                          части.last?.kind == "typeIdentifier", части.last?.preciseIdentifier == "s:Sz",
                          ["T", "Other"].contains(т), параметр.index == 0, [0, 1].contains(параметр.depth),
                          ограничения.filter({ $0 != вход }) == прочие,
                          ограничения.filter({ $0 == вход }).count == 1,
                          let аргументы = символ.functionSignature?.parameters, аргументы.count == 1,
                          аргументы[0].declarationFragments.map(\.spelling).joined() == "source: \(т)",
                          глубины.insert(параметр.depth).inserted
                    else { throw Отказ("Неоднозначная или неподдержанная сигнатура \(тип).\(имя)") }
                }
                guard !глубины.isEmpty else { throw Отказ("Нет \(тип).\(имя) из BinaryInteger") }
            }
        }
        модуль = "Swift"
        let записи = метки.flatMap { метка in
            типы.flatMap { цель in
                let выход = цель + (метка == "exactly" ? "?" : "")
                return типы.map { источник in
                    Привязка(имя: "Swift.\(цель).init", выражение: "{ \(цель)(\(метка): $0) }",
                             входы: [источник], выход: выход, метки: [метка], начинаяСMacOS: версия.текст)
                }
            }
        }
        привязки = try доступностьЦелых(записи, граф)
    }

    /// Отдельный выпуск сохраняет ключи и состав ранее проверенных библиотек.
    init(кортежи данные: Data, окончание: String, версия: ПлатформаApple) throws {
        let граф = try JSONDecoder().decode(Граф.self, from: данные)
        модуль = граф.module.name
        let окончания = окончание.components(separatedBy: ",")
        guard окончания.allSatisfy(идентификатор), версия.домен == "macOS" else { throw Отказ("Окончание имени или цель") }
        var остаток = Set(окончания)
        let выбор = граф.symbols.filter { окончания.contains(where: $0.имя.hasSuffix) }
        var записи = Set<Привязка>()
        for case .success(var запись) in граф.разобрать(выбор, версия: версия, кортежи: true) {
            guard let поля = поляКортежа(запись.выход) else { continue }
            остаток.subtract(окончания.filter(запись.имя.hasSuffix))
            if запись.входы.contains(where: { поляКортежа($0) != nil }) { запись.главныйАктор = true }
            запись.начинаяСMacOS = версия.текст
            записи.insert(запись)
            for (индекс, поле) in поля.enumerated() {
                записи.insert(Привязка(имя: "FUMA.Tuple." + поле.имя, выражение: "{ $0.\(индекс) }",
                                        входы: [запись.выход], выход: поле.тип,
                                        главныйАктор: true, начинаяСMacOS: версия.текст))
            }
        }
        guard остаток.isEmpty else { throw Отказ("Нет поддержанных кортежей для " + остаток.sorted().joined(separator: ", ")) }
        привязки = try доступностьЦелых(записи.sorted { $0.ключ < $1.ключ }, граф)
    }
}

struct СписокПривязок {
    let модуль: String
    let привязки: [Привязка]
    private(set) var общийВладелецSDK = false

    init(карточка: String, граф: Data, версия: ПлатформаApple = .исходная, выборка: Set<String>? = nil) throws {
        try self.init(Карточка.прочитать(карточка), описание: JSONDecoder().decode(Граф.self, from: граф),
                      версия: версия, выборка: выборка)
    }

    static func разобратьГраф(_ данные: Data) throws -> (Карточка, ПлатформаApple, Set<String>?) throws -> СписокПривязок {
        let описание = try JSONDecoder().decode(Граф.self, from: данные)
        return { try СписокПривязок($0, описание: описание, версия: $1, выборка: $2) }
    }

    private init(_ список: Карточка, описание: Граф, версия: ПлатформаApple, выборка: Set<String>?) throws {
        guard описание.module.name == список.модуль else { throw Отказ("Модули графа и карточки различаются") }
        модуль = список.модуль
        общийВладелецSDK = список.общийВладелецSDK == true
        let имена = Set(список.функции ?? [])
        var ключи = Set(список.сигнатуры ?? [])
        // Для точного выбора по-прежнему разбираем все перегрузки каждого имени.
        if имена.isEmpty, let выборка { ключи.formIntersection(выборка) }
        let расширения = список.расширитьДоInt ?? []
        let расширяемые = Set(расширения)
        guard расширяемые.count == расширения.count, расширяемые.isSubset(of: Set(список.сигнатуры ?? [])),
              расширяемые.isEmpty || описание.module.platform?.architecture == "aarch64",
              расширяемые.isEmpty || описание.module.platform?.operatingSystem?.name == "linux" else {
            throw Отказ("Расширение результата до Int требует точных сигнатур Linux ARM64")
        }
        let изоляция = Set(список.главныйАктор ?? [])
        let минимум = try список.начинаяСMacOS.map { try ПлатформаApple("arm64-apple-macosx" + $0) }
        guard минимум == nil || имена.isEmpty else { throw Отказ("Для версии нужны точные сигнатуры") }
        guard минимум == nil || версия.домен == "macOS" else { throw Отказ("Версия macOS в карточке другой платформы") }
        let точныеИмена = Set(ключи.map { String($0.prefix { $0 != "(" }) })
        let цель: any ЦельДоступностиГрафа
        if список.специализация != nil && описание.module.средаAndroid {
            guard минимум == nil else { throw Отказ("Версия macOS в карточке Android") }
            цель = try описание.module.цельСпециализацииAndroid()
        } else {
            цель = минимум ?? версия
        }
        var найдены = Set<String>()
        var результат: [Привязка] = []
        var точные = Set<Привязка>()
        let подстановка = try список.специализация.map {
            guard имена.isEmpty else { throw Отказ("Для специализации нужны точные сигнатуры") }
            return try Подстановка($0, граф: описание, версия: цель)
        }
        let выбор = описание.symbols.filter {
            if let запрос = список.специализация {
                return запрос.включает($0)
            }
            return имена.contains($0.имя) || точныеИмена.contains(список.модуль + "." + $0.имя)
        }
        var операции = описание.операции(выбор, версия: цель,
                                       подстановка: подстановка, точныеИмена: точныеИмена)
        if подстановка == nil && ключи.contains(where: { $0.contains(".init(") || $0.contains(")->") }) {
            let есть = Set(операции.compactMap { try? $0.1.get().ключ })
            let искомые = именаНаследования(ключи.subtracting(есть), модуль: список.модуль)
            if !искомые.isEmpty {
                операции += описание.наследуемые(минимум ?? версия, имена: искомые)
            }
        }
        for (символ, исход) in операции {
            let поИмени = имена.contains(символ.имя) &&
                !["swift.func.op", "swift.var", "swift.init", "swift.subscript", "swift.type.method", "swift.type.property", "swift.enum.case"].contains(символ.kind.identifier)
            guard подстановка != nil || поИмени || точныеИмена.contains(модуль + "." + символ.имя),
                  case .success(var привязка) = исход,
                  поИмени || ключи.contains(привязка.ключ) else { continue }
            if (привязка.ожидает || привязка.возможнаОшибка || привязка.изменяет || привязка.доступ == .запись) && !ключи.contains(привязка.ключ) { continue }
            // Новые типы из графа подключаются по точному ключу.
            if !ключи.contains(привязка.ключ),
               !(привязка.входы + [привязка.выход]).allSatisfy(поддерживается) { continue }
            if ключи.contains(привязка.ключ) && !точные.insert(привязка).inserted { continue }
            if расширяемые.contains(привязка.ключ) {
                guard ["Int32", "UInt32"].contains(привязка.выход), привязка.входы.isEmpty,
                      привязка.имя == привязка.выражение, !привязка.возможнаОшибка, !привязка.ожидает,
                      !изоляция.contains(привязка.ключ) else {
                    throw Отказ("Нельзя расширить результат \(привязка.ключ) до Int")
                }
                привязка = Привязка(имя: привязка.имя, выражение: "{ Int(\(привязка.выражение)()) }",
                                    входы: [], выход: "Int")
            }
            привязка.главныйАктор = изоляция.contains(привязка.ключ)
            привязка.начинаяСMacOS = минимум?.текст
            результат.append(привязка)
            if поИмени { найдены.insert(символ.имя) }
            найдены.insert(привязка.ключ)
        }
        let пропуски = имена.union(ключи).subtracting(найдены)
        guard пропуски.isEmpty else {
            throw Отказ("Нет поддержанных сигнатур для \(пропуски.sorted().joined(separator: ", "))")
        }
        привязки = try доступностьЦелых(результат, описание)
    }
}

func исходникПотокаAPI(_ поток: String, типСодержимого: String, аргументыСобытия: String) -> String {
    [меткаПривязок, поток, типСодержимого, аргументыСобытия,
     "let текстТипаСодержимогоAPI = " + String(reflecting: типСодержимого),
     "let текстАргументовСобытияAPI = " + String(reflecting: аргументыСобытия), ""].joined(separator: "\n")
}

extension СписокПривязок {
    init(модуль: String, проверенныеLinux: [Привязка]) {
        self.модуль = модуль
        привязки = проверенныеLinux
        общийВладелецSDK = false
    }
}

func сгенерировать(_ наборы: [СписокПривязок], номер: Int? = nil, части: [Int] = [], наследуемыеMacOS: Bool = false, точкаПодключения: String? = nil, префиксЧастей: String = "модуль") throws -> String {
    let записи = наборы.flatMap(\.привязки).sorted { $0.ключ < $1.ключ }
    var ключи = Set<String>()
    for запись in записи where !ключи.insert(запись.ключ).inserted {
        throw Отказ("Неоднозначная сигнатура \(запись.ключ)")
    }

    var строки = [меткаПривязок, "// Создано генератором фум-привязки из карточек API."]
    let модули = наборы.map { импортSDK($0.модуль) } + записи.flatMap(\.импортыКода)
    // Foundation экспортирует общие типы на Apple и Linux. Пространство ключей задаётся отдельно.
    let импорты = модули.map { $0 == "FoundationEssentials" ? "Foundation" : $0 } + ["Foundation"]
    for модуль in Set(импорты).sorted() { строки.append("import " + модуль) }
    if номер == nil && !наследуемыеMacOS && точкаПодключения == nil {
        let память = памятьВМодуле(общий: наборы.contains(where: \.общийВладелецSDK))
        строки += ["", память, "", "let текстПамятиAPI = #\"\"\"", исходникПамяти, "\"\"\"#"]
    }
    let точка = наследуемыеMacOS ? "подключитьНаследуемыеSDK" : номер.map { "модуль\($0)" } ?? точкаПодключения ?? "заполнить"
    if наследуемыеMacOS {
        строки.insert("#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)", at: 1)
        строки.append("@available(macOS 27.3, *)")
    }
    строки += ["", "extension КаталогAPI {", "    mutating func \(точка)() {"]
    for индекс in части { строки.append("        \(префиксЧастей)\(индекс)()") }
    // Короткие функции упрощают проверку типов компилятором Swift.
    let шаг = 48
    let начала = stride(from: 0, to: записи.count, by: шаг)
    for начало in начала { строки.append("        часть\(начало)()") }
    строки.append("    }")
    for начало in начала {
        строки += ["", "    private mutating func часть\(начало)() {"]
        for запись in записи[начало..<min(начало + шаг, записи.count)] {
            if запись.половиннаяТочность { строки.append("        #if arch(arm64)") }
            let версия = запись.начинаяСMacOS
            if let версия {
                let условие = запись.условиеApple ?? "macOS \(версия)"
                строки.append("        if #available(\(условие), *) {")
            }
            строки.append(регистрацияSDK(запись, ключ: запись.ключ))
            if версия != nil { строки.append("        }") }
            if запись.половиннаяТочность { строки.append("        #endif") }
        }
        строки.append("    }")
    }
    if let номер {
        let правила = записи.compactMap(\.правилоДеления)
        if !правила.isEmpty {
            строки += ["", "    static func правилаДеления\(номер)(_ правило: (String, String, String, Bool) -> Void) {"]
            строки += правила
            строки.append("    }")
        }
    }
    строки.append("}")
    if наследуемыеMacOS { строки.append("#endif") }
    return (строки + [""]).joined(separator: "\n")
}

func регистрацияSDK(_ запись: Привязка, ключ: String, импортПеревода: String? = nil) -> String {
    let вызов = запись.вызов
    let источник = String(запись.имя.prefix { $0 != "." })
    let модуль = запись.имя.hasPrefix("FUMA.Tuple.") ? "Swift" : импортSDK(источник)
    let импорт = импортПеревода.map { ", импорт: \"\($0)\"" }
        ?? (модуль == источник ? "" : ", импорт: \"\(модуль)\"")
    let зависимости = запись.импортыКода.isEmpty ? "" : ", зависимости: \(запись.импортыКода)"
    let актор = запись.главныйАктор ? ", главныйАктор: true" : ""
    let версия = запись.начинаяСMacOS
    let ограничение = (версия.map { ", начинаяСMacOS: \"\($0)\"" } ?? "")
        + (запись.условиеApple.map { ", условиеApple: \"\($0)\"" } ?? "")
    let регистрация = запись.ожидает ? "добавитьОжидание" : запись.изменяет ? "добавитьИзменение" : "добавить"
    return "        \(регистрация)(\"\(ключ)\", \"\(запись.выход)\", \(String(reflecting: вызов)), \(вызов)\(импорт)\(зависимости)\(актор)\(ограничение))"
}

/// Сопоставляем только публичное имя модуля. Типы, эффекты и оба выражения остаются дословными.
func кандидатыFoundation(_ данные: Data, модуль: String, типы: [String]) throws -> [String: String] {
    let граф = try JSONDecoder().decode(Граф.self, from: данные)
    let имена = Set(типы)
    guard ["Foundation", "FoundationEssentials"].contains(модуль), граф.module.name == модуль,
          !имена.isEmpty, имена.count == типы.count, имена.allSatisfy(идентификатор)
    else { throw Отказ("Неверный граф или список типов Foundation") }
    var итог = [String: String](), встречены = Set<String>()
    let выбор = граф.symbols.filter { $0.pathComponents.first.map(имена.contains) == true }
    for (_, результат) in граф.операции(выбор, версия: ПлатформаApple.исходная) {
        guard case .success(let запись) = результат, запись.имя.hasPrefix(модуль + "."),
              запись.импортыКода.isEmpty, !запись.половиннаяТочность, запись.начинаяСMacOS == nil,
              let тип = запись.имя.split(separator: ".").dropFirst().first.map(String.init),
              имена.contains(тип) else { continue }
        let ключ = "Foundation" + запись.ключ.dropFirst(модуль.count)
        let строка = регистрацияSDK(запись, ключ: ключ)
        if let старая = итог.updateValue(строка, forKey: ключ), !старая.utf8.elementsEqual(строка.utf8) {
            throw Отказ("Неоднозначный ключ Foundation " + ключ)
        }
        встречены.insert(тип)
    }
    guard встречены == имена else { throw Отказ("Нет кандидатов для " + имена.subtracting(встречены).sorted().joined(separator: ", ")) }
    return итог
}

struct СверкаFoundationLinux {
    private static let модули: Set<String> = [
        "Foundation", "FoundationEssentials", "FoundationInternationalization", "FoundationNetworking", "FoundationXML"
    ]
    private static let суффикс = ".symbols.json"
    private static let видыТипов: Set<String> = ["swift.struct", "swift.enum", "swift.class"]
    private static let файлДоступа = "доступ-записи.json"
    private static let цель = "aarch64-unknown-linux-gnu"

    private static func публичныйИмпорт(_ модуль: String) -> String {
        switch модуль {
        case "FoundationEssentials", "FoundationInternationalization": return "Foundation"
        default: return модуль
        }
    }

    struct Источник: Encodable {
        let файл: String
        let sha256: String
        let объявлений: Int
        let пропуски: [String: Int]
    }

    struct Отчёт: Encodable {
        let схема = "fum.foundation-графы-linux.4"
        let цель = СверкаFoundationLinux.цель
        let компилятор = ЦельГрафаLinux.компилятор
        let графы: [Источник]
        let доступЗаписиSHA256: String?
        let ключейВыпуска: Int
        let ключейДоСнятияКвалификаторов: Int
        let точныхСовпадений: Int
        let ключейПослеСнятияКвалификаторов: Int
        let совпалоПослеСнятияКвалификаторов: Int
        let дополнения: [String]
        let несовместимыеПолучатели: [String]
        let недоступнаяЗапись: [String]
        let пустыеТипы: [String]
        let невозможныеДополнения: [String]
        let невозможныеВОбщемВыпуске: [String]
        let неоднозначные: [String]
    }

    private struct СведенияSDK: Decodable {
        let схема: String
        let цель: String
        let компилятор: String
        let закрытыеСеттеры: [String]
        let пустыеПеречисления: [String]?

        static func прочитать(_ данные: Data) throws -> Self {
            let сведения = try JSONDecoder().decode(Self.self, from: данные)
            func безПовторов(_ список: [String]) -> Bool {
                Set(список).count == список.count &&
                    список.allSatisfy { $0.wholeMatch(of: /s:[A-Za-z0-9_]+/) != nil }
            }
            guard сведения.схема == "fum.foundation-доступ-записи-linux.1",
                  сведения.цель == СверкаFoundationLinux.цель,
                  сведения.компилятор == ЦельГрафаLinux.компилятор,
                  безПовторов(сведения.закрытыеСеттеры), безПовторов(сведения.пустыеПеречисления ?? []) else {
                throw Отказ("Недопустимые сведения SDK Foundation Linux")
            }
            return сведения
        }
    }

    struct Отбор: Decodable {
        let ключи: [String]
        let главныйАктор: [String]

        static func прочитать(_ файл: String) throws -> Self {
            let данные = try Data(contentsOf: URL(fileURLWithPath: файл))
            let декодер = JSONDecoder()
            if let ключи = try? декодер.decode([String].self, from: данные) {
                return Self(ключи: ключи, главныйАктор: [])
            }
            return try декодер.decode(Self.self, from: данные)
        }
    }

    private struct Дополнение {
        let привязка: Привязка
        let импорт: String

        func регистрация(_ ключ: String, главныйАктор: Bool = false) -> ПроверкаSDK.Регистрация {
            var запись = привязка
            запись.главныйАктор = главныйАктор
            let строка = регистрацияSDK(запись, ключ: ключ, импортПеревода: импорт)
            let импорты = Set([импорт] + запись.импортыКода).sorted().map { "import " + $0 }
            return .init(ключ: ключ, строка: строка, импорты: импорты)
        }
    }

    let отчёт: Отчёт
    private let дополнения: [String: Дополнение]
    private let недоступные: Set<String>

    static func прочитать(_ каталог: URL) throws -> [String: Data] {
        let список = try FileManager.default.contentsOfDirectory(atPath: каталог.path)
        let имена = список.filter { $0.hasSuffix(суффикс) }.sorted()
        guard модули.allSatisfy({ имена.contains($0 + суффикс) })
        else { throw Отказ("Нужны основные графы всех пяти модулей Foundation Linux") }
        var данные = [String: Data]()
        for имя in имена + список.filter({ $0 == файлДоступа }) {
            let файл = каталог.appendingPathComponent(имя)
            guard файл.path == файл.resolvingSymlinksInPath().path,
                  try файл.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
            else { throw Отказ("Недопустимый вход Foundation Linux " + имя) }
            данные[имя] = try Data(contentsOf: файл)
        }
        return данные
    }

    private static func нормализовать(_ ключ: String) -> String {
        guard let начало = ключ.firstIndex(of: "(") else { return ключ }
        let сигнатура = ключ[начало...].replacingOccurrences(
            of: #"(?<![\w.])Foundation(?:Essentials|Internationalization|Networking|XML)?\."#,
            with: "", options: .regularExpression)
        return String(ключ[..<начало]) + сигнатура
    }

    private static func разныеПолучатели(_ символ: Граф.Символ, _ типы: Set<String>) -> Bool {
        guard символ.kind.identifier == "swift.type.method", let id = символ.identifier?.precise,
              let маркер = id.range(of: "::SYNTHESIZED::") else { return false }
        let получатель = String(id[маркер.upperBound...])
        guard типы.contains(получатель) else { return false }
        // Разные объявления исключают равенство. Одинаковое объявление не
        // определяет равенство обобщённых аргументов.
        return (символ.swiftGenerics?.constraints ?? []).contains {
            guard $0.kind == "sameType", $0.lhs == "Self", let требуется = $0.rhsPrecise else { return false }
            return требуется != получатель && типы.contains(требуется)
        }
    }

    private static func пустыеТипы(_ символы: [Граф.Символ], _ номера: Set<String>) -> Set<String> {
        guard !номера.isEmpty else { return [] }
        let варианты = Set(символы.lazy.filter { $0.kind.identifier == "swift.enum.case" }.map { Array($0.pathComponents.dropLast()) })
        let виды = видыТипов.union(["swift.typealias", "swift.protocol"])
        let объявления = Dictionary(grouping: символы.filter { виды.contains($0.kind.identifier) }, by: \.pathComponents)
        return Set(объявления.compactMap { путь, типы in
            guard !варианты.contains(путь), типы.allSatisfy({ тип in
                тип.kind.identifier == "swift.enum" &&
                    тип.identifier.map { номера.contains($0.precise) } == true &&
                    тип.declarationFragments?.contains { $0.spelling == "@frozen" } == true
            }) else { return nil }
            return путь.joined(separator: ".")
        })
    }

    init(_ данные: [String: Data], выпуск: Set<String>, результатыВыпуска: [String: String?] = [:]) throws {
        guard !данные.isEmpty, !выпуск.isEmpty, выпуск.allSatisfy({ $0.hasPrefix("Foundation.") })
        else { throw Отказ("Нужны графы и ключи выпуска Foundation") }
        let декодер = JSONDecoder()
        let цель = ЦельГрафаLinux()
        let сведенияОДоступе = данные[Self.файлДоступа]
        let сведения = try сведенияОДоступе.map(СведенияSDK.прочитать)
        let закрытыеСеттеры = Set(сведения?.закрытыеСеттеры ?? [])
        let именаГрафов = данные.keys.filter { $0 != Self.файлДоступа }.sorted()
        guard !именаГрафов.isEmpty else { throw Отказ("Нужны графы Foundation Linux") }
        let графы = try именаГрафов.map { файл in
            let граф = try декодер.decode(Граф.self, from: данные[файл]!)
            let модуль = граф.module.name
            let имя = файл.dropLast(Self.суффикс.count).split(separator: "@", omittingEmptySubsequences: false)
            guard файл.hasSuffix(Self.суффикс), (1...2).contains(имя.count),
                  имя.first == Substring(модуль), имя.allSatisfy({ $0.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) != nil }),
                  Self.модули.contains(модуль), граф.module.platform?.architecture == "aarch64",
                  граф.module.platform?.operatingSystem?.name == "linux",
                  граф.metadata?.generator == ЦельГрафаLinux.компилятор, !граф.symbols.isEmpty
            else { throw Отказ("Граф вне выпуска Foundation Linux ARM64: " + файл) }
            return (файл, граф)
        }
        let символы = графы.flatMap { $0.1.symbols }
        let типы = Set(символы.compactMap { Self.видыТипов.contains($0.kind.identifier) ? $0.identifier?.precise : nil })
        let пустые = Self.пустыеТипы(символы, Set(сведения?.пустыеПеречисления ?? []))
        var пустыеКвалифицированные = пустые
        for (_, граф) in графы {
            let модуль = граф.module.name
            for символ in граф.symbols where символ.kind.identifier == "swift.enum" {
                let путь = символ.pathComponents.joined(separator: ".")
                guard пустые.contains(путь) else { continue }
                пустыеКвалифицированные.insert(модуль + "." + путь)
                пустыеКвалифицированные.insert(Self.публичныйИмпорт(модуль) + "." + путь)
            }
        }
        var исходные = Set<String>(), источники = [Источник](), несовместимые = Set<String>()
        var отказыЗаписи = Set<String>(), невозможные = Set<String>()
        var варианты = [String: [ПроверкаSDK.Регистрация: Дополнение]]()
        for (файл, граф) in графы {
            let модуль = граф.module.name
            let индекс = граф.индексРазбора(цель)
            var допустимые = [Граф.Символ](), отклонённые = [Граф.Символ]()
            for символ in граф.symbols {
                if Self.разныеПолучатели(символ, типы) { отклонённые.append(символ) }
                else { допустимые.append(символ) }
            }
            var пропуски = [String: Int]()
            if !отклонённые.isEmpty {
                пропуски["несовместимый-получатель"] = отклонённые.count
                for (_, результат) in граф.операции(отклонённые, версия: цель, индекс: индекс) {
                    guard case .success(let запись) = результат, запись.ключ.hasPrefix(модуль + ".") else { continue }
                    несовместимые.insert(Self.нормализовать("Foundation" + запись.ключ.dropFirst(модуль.count)))
                }
            }
            for (символ, результат) in граф.операции(допустимые, версия: цель, индекс: индекс) {
                switch результат {
                case .failure(let причина): пропуски[причина.description, default: 0] += 1
                case .success(var запись):
                    guard запись.ключ.hasPrefix(модуль + ".") else { throw Отказ("Чужая операция в графе " + файл) }
                    let исходный = "Foundation" + запись.ключ.dropFirst(модуль.count)
                    let ключ = Self.нормализовать(исходный)
                    if пустыеКвалифицированные.contains(запись.выход) || запись.входы.contains(where: пустыеКвалифицированные.contains) {
                        пропуски["пустой-тип", default: 0] += 1
                        невозможные.insert(ключ)
                        continue
                    }
                    if запись.доступ == .запись, let id = символ.identifier?.precise, закрытыеСеттеры.contains(id) {
                        пропуски["сеттер-недоступен", default: 0] += 1
                        отказыЗаписи.insert(ключ)
                        continue
                    }
                    исходные.insert(исходный)
                    let импорт = Self.публичныйИмпорт(модуль)
                    запись.зависимости = Set(запись.зависимости.map(Self.публичныйИмпорт)).sorted()
                    let дополнение = Дополнение(привязка: запись, импорт: импорт)
                    варианты[ключ, default: [:]][дополнение.регистрация(ключ)] = дополнение
                }
            }
            источники.append(.init(файл: файл, sha256: ТочкаSIL.хэш(данные[файл]!),
                                   объявлений: граф.symbols.count, пропуски: пропуски))
        }
        let известны = Set(выпуск.map(Self.нормализовать))
        let новые = варианты.filter { !известны.contains($0.key) }
        дополнения = новые.compactMapValues { $0.count == 1 ? $0.values.first : nil }
        let несовместимыеПолучатели = несовместимые.subtracting(известны).subtracting(варианты.keys)
        let недоступнаяЗапись = отказыЗаписи.subtracting(известны).subtracting(варианты.keys)
        let невозможныеКлючи = невозможные.subtracting(варианты.keys)
        let невозможныеДополнения = невозможныеКлючи.subtracting(известны)
        let невозможныеВОбщемВыпуске = выпуск.filter { ключ in
            guard let тип = результатыВыпуска[ключ] ?? nil else { return false }
            return невозможныеКлючи.contains(Self.нормализовать(ключ)) && пустыеКвалифицированные.contains(тип)
        }
        недоступные = несовместимыеПолучатели.union(недоступнаяЗапись).union(невозможныеДополнения)
        отчёт = Отчёт(графы: источники, доступЗаписиSHA256: сведенияОДоступе.map(ТочкаSIL.хэш),
                      ключейВыпуска: выпуск.count,
                      ключейДоСнятияКвалификаторов: исходные.count,
                      точныхСовпадений: исходные.intersection(выпуск).count,
                      ключейПослеСнятияКвалификаторов: варианты.count,
                      совпалоПослеСнятияКвалификаторов: известны.intersection(варианты.keys).count,
                      дополнения: дополнения.keys.sorted(),
                      несовместимыеПолучатели: несовместимыеПолучатели.sorted(),
                      недоступнаяЗапись: недоступнаяЗапись.sorted(),
                      пустыеТипы: пустые.sorted(),
                      невозможныеДополнения: невозможныеДополнения.sorted(),
                      невозможныеВОбщемВыпуске: невозможныеВОбщемВыпуске.sorted(),
                      неоднозначные: новые.filter { $0.value.count > 1 }.keys.sorted())
    }

    func выбрать(_ ключи: [String], главныйАктор: [String] = []) throws -> [ПроверкаSDK.Регистрация] {
        let выбранные = Set(ключи), изоляция = Set(главныйАктор)
        guard !выбранные.isEmpty, выбранные.count == ключи.count,
              изоляция.count == главныйАктор.count, изоляция.isSubset(of: выбранные),
              изоляция.isDisjoint(with: недоступные)
        else { throw Отказ("Неверные ключи или изоляция дополнений") }
        return try ключи.sorted().map { ключ in
            if недоступные.contains(ключ) { return ПроверкаSDK.Библиотеки.недоступная(ключ) }
            guard let запись = дополнения[ключ] else { throw Отказ("Нет однозначного дополнения " + ключ) }
            return запись.регистрация(ключ, главныйАктор: изоляция.contains(ключ))
        }
    }

    func код(_ ключи: [String], главныйАктор: [String] = []) throws -> String {
        let записи = try выбрать(ключи, главныйАктор: главныйАктор)
        typealias Б = ПроверкаSDK.Библиотеки
        return Б.часть("модуль1", Set(записи.flatMap(\.импорты)).sorted(), записи)
    }

    static func открыть(_ каталог: String, _ библиотека: URL) throws -> Self {
        let выпуск = try ПроверкаSDK.Библиотеки.результатыВыпускаFoundation(библиотека)
        return try Self(прочитать(URL(fileURLWithPath: каталог)), выпуск: Set(выпуск.keys), результатыВыпуска: выпуск)
    }

    func выбрать(из файл: String) throws -> [ПроверкаSDK.Регистрация] {
        let отбор = try Отбор.прочитать(файл)
        return try выбрать(отбор.ключи, главныйАктор: отбор.главныйАктор)
    }
}

private struct ГрафFoundation {
    let символы: [[String]: [Граф.Символ]]

    init(_ данные: Data, типы: Set<String>) throws {
        let граф = try JSONDecoder().decode(Граф.self, from: данные)
        guard ["Foundation", "FoundationEssentials"].contains(граф.module.name) else {
            throw Отказ("Ожидается граф Foundation или FoundationEssentials")
        }
        символы = Dictionary(grouping: граф.symbols.filter {
            типы.contains($0.pathComponents.first ?? "")
        }, by: \.pathComponents)
    }

    func проверить(_ путь: [String], _ вид: String, _ объявления: String...) throws {
        let совпадения = (символы[путь] ?? []).filter {
            $0.kind.identifier == вид && объявления.contains($0.declarationFragments?.map(\.spelling).joined() ?? "")
        }
        guard совпадения.count == 1,
              совпадения[0].availability?.allSatisfy({ $0.доступна(ПлатформаApple.исходная) }) != false else {
            throw Отказ("Недоступное, неоднозначное или отсутствующее объявление " + путь.joined(separator: "."))
        }
    }
}

private func регистрацияFoundation(_ привязка: Привязка) -> String {
    let вызов = привязка.вызов
    return "        добавить(\"\(привязка.ключ)\", \"\(привязка.выход)\", \"\(вызов)\", \(вызов))"
}

func исходникКодировок(_ данные: Data) throws -> String {
    let граф = try ГрафFoundation(данные, типы: ["String", "StringProtocol"])
    let путь = ["String", "Encoding"]
    let тип = "String.Encoding"
    let имя = "Foundation.String."
    try граф.проверить(путь, "swift.struct", "struct Encoding")
    try граф.проверить(путь + ["init(rawValue:)"], "swift.init", "init(rawValue: UInt)")
    try граф.проверить(путь + ["rawValue"], "swift.property", "var rawValue: UInt")
    try граф.проверить(["StringProtocol", "data(using:allowLossyConversion:)"], "swift.method",
                       "func data(using encoding: String.Encoding, allowLossyConversion: Bool = false) -> Data?")
    try граф.проверить(["String", "init(data:encoding:)"], "swift.init", "init?(data: Data, encoding: String.Encoding)")
    try граф.проверить(["String", "init(bytes:encoding:)"], "swift.init",
                       "init?<S>(bytes: S, encoding: String.Encoding) where S : Sequence, S.Element == UInt8")

    var строки = [меткаПривязок, "import Foundation", "", "extension КаталогAPI {", "    mutating func подключитьКодировкиСтрок() {"]
    func добавить(_ привязка: Привязка) {
        строки.append(регистрацияFoundation(привязка))
    }
    let свойства = граф.символы.compactMap { ключ, символы -> String? in
        guard ключ.count == 3, ключ.starts(with: путь),
              символы.contains(where: { $0.kind.identifier == "swift.type.property" }) else { return nil }
        return ключ[2]
    }.sorted()
    guard свойства.contains("utf8") else { throw Отказ("Нет String.Encoding.utf8") }
    for свойство in свойства {
        guard идентификатор(свойство) else { throw Отказ("Неверное имя кодировки") }
        try граф.проверить(путь + [свойство], "swift.type.property", "static let \(свойство): String.Encoding")
        добавить(Привязка(имя: имя + "Encoding." + свойство, выражение: "{ String.Encoding.\(свойство) }",
                          входы: [], выход: тип))
    }
    добавить(Привязка(имя: имя + "Encoding.init", выражение: "{ String.Encoding(rawValue: $0) }",
                      входы: ["UInt"], выход: тип, метки: ["rawValue"]))
    добавить(Привязка(имя: имя + "Encoding.rawValue", выражение: "{ $0.rawValue }", входы: [тип], выход: "UInt"))
    добавить(Привязка(имя: имя + "data", выражение: "{ $0.data(using: $1) }",
                      входы: ["String", тип], выход: "Data?", метки: ["_", "using"]))
    добавить(Привязка(имя: имя + "data", выражение: "{ $0.data(using: $1, allowLossyConversion: $2) }",
                      входы: ["String", тип, "Bool"], выход: "Data?", метки: ["_", "using", "allowLossyConversion"]))
    добавить(Привязка(имя: имя + "init", выражение: "{ String(data: $0, encoding: $1) }",
                      входы: ["Data", тип], выход: "String?", метки: ["data", "encoding"]))
    for байты in ["[UInt8]", "Data"] {
        добавить(Привязка(имя: имя + "init", выражение: "{ String(bytes: $0, encoding: $1) }",
                          входы: [байты, тип], выход: "String?", метки: ["bytes", "encoding"]))
    }
    return (строки + ["    }", "}", ""]).joined(separator: "\n")
}

/// Публичные имена Data одинаковы для собственных типов FoundationEssentials и псевдонимов Foundation.
func исходникBase64(_ данные: Data) throws -> String {
    let граф = try ГрафFoundation(данные, типы: ["Data", "NSData"])
    var строки = [меткаПривязок, "import Foundation", "", "extension КаталогAPI {", "    mutating func подключитьBase64() {"]
    func добавить(_ привязка: Привязка) {
        строки.append(регистрацияFoundation(привязка))
    }
    let кодирование = "Data.Base64EncodingOptions", декодирование = "Data.Base64DecodingOptions"
    for тип in ["String", "Data"] {
        let метод = "base64Encoded" + тип
        try граф.проверить(["Data", метод + "(options:)"], "swift.method",
                      "func \(метод)(options: \(кодирование) = []) -> \(тип)")
        let имя = "Foundation.Data." + метод
        добавить(Привязка(имя: имя, выражение: "{ $0.\(метод)() }", входы: ["Data"], выход: тип))
        добавить(Привязка(имя: имя, выражение: "{ $0.\(метод)(options: $1) }", входы: ["Data", кодирование],
                          выход: тип, метки: ["_", "options"]))
        try граф.проверить(["Data", "init(base64Encoded:options:)"], "swift.init",
                      "init?(base64Encoded base64\(тип): \(тип), options: \(декодирование) = [])")
        добавить(Привязка(имя: "Foundation.Data.init", выражение: "{ Data(base64Encoded: $0) }",
                          входы: [тип], выход: "Data?", метки: ["base64Encoded"]))
        добавить(Привязка(имя: "Foundation.Data.init", выражение: "{ Data(base64Encoded: $0, options: $1) }",
                          входы: [тип, декодирование], выход: "Data?", метки: ["base64Encoded", "options"]))
    }
    for (имя, свойства) in [
        ("Base64EncodingOptions", ["lineLength64Characters", "lineLength76Characters", "endLineWithCarriageReturn", "endLineWithLineFeed"]),
        ("Base64DecodingOptions", ["ignoreUnknownCharacters"])
    ] {
        let тип = "Data." + имя
        let ключ = "Foundation." + тип + "."
        let путьТипа = ["Data", имя]
        guard let определения = граф.символы[путьТипа], определения.count == 1 else { throw Отказ("Ожидается один тип " + тип) }
        let владелец: String
        if определения[0].kind.identifier == "swift.typealias" {
            try граф.проверить(путьТипа, "swift.typealias", "typealias \(имя) = NSData.\(имя)")
            владелец = "NSData"
        } else {
            владелец = "Data"
        }
        let путь = [владелец, имя]
        try граф.проверить(путь, "swift.struct", "struct " + имя)
        try граф.проверить(путь + ["init()"], "swift.init", "init()")
        добавить(Привязка(имя: ключ + "init", выражение: "{ \(тип)() }", входы: [], выход: тип))
        try граф.проверить(путь + ["init(rawValue:)"], "swift.init", "init(rawValue: UInt)")
        добавить(Привязка(имя: ключ + "init", выражение: "{ \(тип)(rawValue: $0) }", входы: ["UInt"],
                          выход: тип, метки: ["rawValue"]))
        try граф.проверить(путь + ["union(_:)"], "swift.method", "func union(_ other: Self) -> Self")
        добавить(Привязка(имя: ключ + "union", выражение: "{ $0.union($1) }", входы: [тип, тип], выход: тип))
        for свойство in свойства {
            let поле = свойство + ": " + владелец + "." + имя
            try граф.проверить(путь + [свойство], "swift.type.property", "static let " + поле, "static var " + поле + " { get }")
            добавить(Привязка(имя: ключ + свойство, выражение: "{ \(тип).\(свойство) }", входы: [], выход: тип))
        }
    }
    return (строки + ["    }", "}", ""]).joined(separator: "\n")
}

@main enum Генератор {
    static func main() {
        do {
            var пути = Array(CommandLine.arguments.dropFirst())
            if пути.first == "--проверка-хранилищ" || пути.first == "--проверка-векторов" {
                guard пути.count == 2 else { throw Отказ("\(пути[0]) входы|ожидания") }
                let строки = Array(IteratorSequence(AnyIterator { readLine() }))
                try FileHandle.standardOutput.write(contentsOf: ПроверкаХранилищ.поток(пути[1], строки, векторы: пути[0] == "--проверка-векторов"))
                return
            }
            if пути.first == "--проверка-разбора" || пути.first == "--проверка-фабрик-разбора" {
                guard пути.count == 2 else { throw Отказ("Для разбора укажите входы или ожидания") }
                let поток = try ПроверкаЦелых.разбор(пути[1], фабрики: пути[0] == "--проверка-фабрик-разбора")
                try FileHandle.standardOutput.write(contentsOf: поток)
                return
            }
            if пути.first == "--проверка-преобразований" {
                guard пути.count == 2 else { throw Отказ("--проверка-преобразований входы|ожидания") }
                try FileHandle.standardOutput.write(contentsOf: ПроверкаЦелых.преобразования(пути[1]))
                return
            }
            if пути.first == "--проверка-точных-целых" {
                guard пути.count == 2 else { throw Отказ("--проверка-точных-целых входы|ожидания") }
                try FileHandle.standardOutput.write(contentsOf: ПроверкаЦелых.точные(пути[1]))
                return
            }
            if пути.first == "--проверка-целых" {
                guard пути.count == 2 else { throw Отказ("--проверка-целых входы|ожидания") }
                try FileHandle.standardOutput.write(contentsOf: ПроверкаЦелых.поток(пути[1]))
                return
            }
            if пути.first == "--словари-foundation" || пути.first == "--множества-foundation" {
                guard пути.count == 3 else { throw Отказ("Нужны библиотеки и файл ключей Foundation") }
                typealias Б = ПроверкаSDK.Библиотеки
                let данные = try Б.коллекцииТипов(
                    URL(fileURLWithPath: пути[1]), URL(fileURLWithPath: пути[2]),
                    пути.first == "--словари-foundation" ? Б.словари : Б.множества)
                try FileHandle.standardOutput.write(contentsOf: данные)
                return
            }
            if пути.first == "--отказы-типов-foundation" {
                guard пути.count == 3 else { throw Отказ("Нужны библиотеки, файл ключей и диагностика LLVM на стандартном входе") }
                let данные = try ПроверкаSDK.Библиотеки.отказыТипов(
                    URL(fileURLWithPath: пути[1]), URL(fileURLWithPath: пути[2]), FileHandle.standardInput.readToEnd() ?? Data())
                try FileHandle.standardOutput.write(contentsOf: данные)
                return
            }
            if пути.first == "--отказы-регистраций-sdk" {
                guard пути.count == 3 else { throw Отказ("Укажите исходник регистраций и модуль, передайте диагностику LLVM") }
                let данные = try ПроверкаSDK.Библиотеки.отказыРегистраций(
                    URL(fileURLWithPath: пути[1]), пути[2], FileHandle.standardInput.readToEnd() ?? Data())
                try FileHandle.standardOutput.write(contentsOf: данные)
                return
            }
            if пути.first == "--принять-результат-кодов-sdk" {
                guard пути.count == 3 else { throw Отказ("Укажите каталог привязок и часть выпуска") }
                let данные = try FileHandle.standardInput.readToEnd() ?? Data()
                let число = try ВыпускКодов.принять(URL(fileURLWithPath: пути[1]), пути[2], данные)
                print("\(пути[2]) — изменено файлов \(число)")
                return
            }
            if пути.first == "--сверить-сборку-sdk" {
                guard пути.count >= 6 else { throw Отказ("Укажите графы, отчёты SIL, библиотеки, прежнюю цель и модули") }
                let итог = try ПроверкаSDK.сверитьСборку(пути[1], пути[2], пути[3], пути[4], Array(пути.dropFirst(5)))
                try FileHandle.standardOutput.write(contentsOf: документJSON(итог))
                return
            }
            if пути.first == "--план-выпуска-sdk" || пути.first == "--подготовить-выпуск-sdk" {
                try ВыпускЦели.выполнить(Array(пути.dropFirst()), запись: пути.first == "--подготовить-выпуск-sdk")
                return
            }
            if пути.first == "--пересобрать-модули-sdk" {
                try ПланSDK.пересобрать(пути)
                return
            }
            if пути.first == "--проверить-изменения-sdk" {
                guard пути.count >= 6 else { throw Отказ("Нужны SDK, прежние и новые графы, библиотеки, новый каталог SIL и при необходимости модули для повторной проверки") }
                var план = try ПланSDK.сравнить(пути[2], пути[3], [], подробно: false)
                var явно = Set(пути.dropFirst(6))
                for i in план.модули.indices where явно.remove(план.модули[i].имя) != nil {
                    план.модули[i].пересобрать = true
                }
                guard явно.isEmpty else { throw Отказ("Нет модуля " + явно.sorted().joined(separator: ", ")) }
                try ПланSDK.потребители(&план, URL(fileURLWithPath: пути[4]))
                let выбор = try ПланSDK.выбор(план)
                try FileHandle.standardError.write(contentsOf: документJSON([
                    "проверить": выбор, "безСравнения": план.безСравнения,
                    "требуютСверки": план.требуютСверки ?? []
                ]))
                try ПланSDK.проверить(пути[1], пути[3], пути[5], пути[4], план.исходнаяЦель, выбор)
                return
            }
            if пути.first == "--план-sdk" {
                let кратко = пути.dropFirst().first == "--кратко"
                if кратко { пути.remove(at: 1) }
                guard пути.count >= 3 else { throw Отказ("Укажите два каталога графов и при необходимости имена модулей") }
                let библиотеки = пути.count >= 5 && пути[3] == "--библиотеки"
                var план = try ПланSDK.сравнить(пути[1], пути[2], Array(пути.dropFirst(библиотеки ? 5 : 3)), подробно: !кратко)
                if библиотеки { try ПланSDK.потребители(&план, URL(fileURLWithPath: пути[4])) }
                try FileHandle.standardOutput.write(contentsOf: документJSON(план))
                return
            }
            if пути.first == "--сверить-исходники-кодов-sdk" || пути.first == "--обновить-исходники-кодов-sdk" {
                guard пути.count == 2 else { throw Отказ("Укажите каталог приложения FUMA") }
                let число = try ПроверкаSDK.Библиотеки.обновитьЧасти(
                    URL(fileURLWithPath: пути[1], isDirectory: true), запись: пути[0] == "--обновить-исходники-кодов-sdk")
                print("Изменено файлов: \(число)")
                return
            }
            if пути.first == "--проверка-кодов-sdk" {
                guard пути.count == 4, ["вход", "ожидание"].contains(пути[2]) else {
                    throw Отказ("Укажите библиотеки, вход/ожидание и файл значений SDK")
                }
                let значения = try JSONDecoder().decode([String: String].self, from: Data(contentsOf: URL(fileURLWithPath: пути[3])))
                let пара = try ПроверкаSDK.Библиотеки.проверкаКодов(URL(fileURLWithPath: пути[1]), значения)
                try FileHandle.standardOutput.write(contentsOf: пути[2] == "вход" ? пара.вход : пара.ожидание)
                return
            }
            if пути.first == "--файлы-кодов-sdk" || пути.first == "--образец-кодов-sdk" {
                guard пути.count == 2 else { throw Отказ("Укажите каталог библиотек") }
                let база = URL(fileURLWithPath: пути[1])
                let файлы = try пути[0] == "--файлы-кодов-sdk"
                    ? ПроверкаSDK.Библиотеки.файлыКодов(база) : ПроверкаSDK.Библиотеки.образецКодов(база)
                let кодировщик = JSONEncoder()
                кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
                try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(файлы) + Data([10]))
                return
            }
            if пути.first == "--остаток-кодов-sdk" {
                guard пути.count == 2 else { throw Отказ("Укажите каталог библиотек") }
                let данные = try ПроверкаSDK.Библиотеки.остатокКодов(URL(fileURLWithPath: пути[1]))
                try FileHandle.standardOutput.write(contentsOf: данные)
                return
            }
            if пути.first == "--коды-sdk" {
                let отбор = пути.count == 6 && пути[5] == "--без-отказов" && ["вход", "ожидание"].contains(пути[2])
                guard (пути.count == 5 || отбор), ["код", "вход", "ожидание", "охват"].contains(пути[2])
                else { throw Отказ("Укажите библиотеки, код/вход/ожидание/охват, модуль и файл эталонных чисел") }
                let примеры = try JSONDecoder().decode([String: String].self, from: Data(contentsOf: URL(fileURLWithPath: пути[4])))
                let набор = try ПроверкаSDK.Библиотеки.коды(URL(fileURLWithPath: пути[1]), пути[3], примеры)
                if отбор {
                    let отказы = try JSONDecoder().decode([String: [String]].self, from: FileHandle.standardInput.readToEnd() ?? Data())
                    guard отказы.values.allSatisfy({ !$0.isEmpty && !$0.contains("") }) else { throw Отказ("Нужна причина отказа") }
                    let пара = try ПроверкаSDK.Библиотеки.отобратьКоды(набор.вход, набор.ожидание, Set(отказы.keys))
                    try FileHandle.standardOutput.write(contentsOf: пути[2] == "вход" ? пара.0 : пара.1)
                    return
                }
                let данные: Data
                switch пути[2] {
                case "код": данные = Data(набор.код.utf8)
                case "вход": данные = набор.вход
                case "ожидание": данные = набор.ожидание
                default: данные = набор.охват
                }
                try FileHandle.standardOutput.write(contentsOf: данные)
                return
            }
            if let режим = пути.first, ["--сопоставить-foundation-linux", "--дополнения-foundation-linux"].contains(режим) {
                let дополнения = режим == "--дополнения-foundation-linux"
                guard пути.count == (дополнения ? 4 : 3) else {
                    throw Отказ("Укажите библиотеки, каталог графов и для генерации файл ключей")
                }
                let сверка = try СверкаFoundationLinux.открыть(пути[2], URL(fileURLWithPath: пути[1]))
                let данные: Data
                if дополнения {
                    let отбор = try СверкаFoundationLinux.Отбор.прочитать(пути[3])
                    данные = Data(try сверка.код(отбор.ключи, главныйАктор: отбор.главныйАктор).utf8)
                } else {
                    данные = try документJSON(сверка.отчёт)
                }
                try FileHandle.standardOutput.write(contentsOf: данные)
                return
            }
            if пути.first == "--регистрации-выпуска-sdk" {
                var основные = пути
                let флагиLinux = ["--главный-актор-linux", "--коды-кодировок-linux", "--локали-linux", "--вызовы-linux",
                                  "--календари-linux"]
                var файлыLinux = [String: URL]()
                while основные.count >= 7 && основные[2] == "Foundation" {
                    let флаг = основные[основные.count - 2]
                    guard флагиLinux.contains(флаг) else { break }
                    let файл = URL(fileURLWithPath: основные.removeLast())
                    основные.removeLast()
                    guard файлыLinux.updateValue(файл, forKey: флаг) == nil else { throw Отказ("Повтор параметра " + флаг) }
                }
                let дополнить = основные.count == 8 && основные[5] == "--дополнения-linux" && основные[2] == "Foundation"
                guard основные.count == 5 || дополнить else {
                    throw Отказ("Укажите библиотеки, модуль, профиль импортов, диагностики и при необходимости графы и ключи дополнений Linux")
                }
                typealias Б = ПроверкаSDK.Библиотеки
                let библиотека = URL(fileURLWithPath: пути[1])
                let декодер = JSONDecoder()
                let импорты = try декодер.decode(Б.ИмпортыЦели.self, from: Data(contentsOf: URL(fileURLWithPath: пути[3])))
                var отказы = try декодер.decode([String: String].self, from: Data(contentsOf: URL(fileURLWithPath: пути[4])))
                let сверка = дополнить ? try СверкаFoundationLinux.открыть(основные[6], библиотека) : nil
                for ключ in сверка?.отчёт.невозможныеВОбщемВыпуске ?? [] where отказы[ключ] == nil {
                    отказы[ключ] = "Пустой тип результата Foundation Linux"
                }
                let новые = try сверка?.выбрать(из: основные[7]) ?? []
                let актор = try файлыLinux["--главный-актор-linux"].map { try декодер.decode([String].self, from: Data(contentsOf: $0)) } ?? []
                let кодировки = try файлыLinux["--коды-кодировок-linux"].map {
                    try декодер.decode([String: String].self, from: Data(contentsOf: $0))
                } ?? [:]
                let локали = try файлыLinux["--локали-linux"].map {
                    try декодер.decode([String: Б.ПереносЛокали].self, from: Data(contentsOf: $0))
                } ?? [:]
                let вызовы = try файлыLinux["--вызовы-linux"].map { try декодер.decode([String].self, from: Data(contentsOf: $0)) } ?? []
                let календари = try файлыLinux["--календари-linux"].map {
                    try декодер.decode(Б.ПроверкаКалендарей.self, from: Data(contentsOf: $0))
                }
                let код = try Б.регистрацииВыпускаSDK(библиотека, пути[2], импорты, недоступные: отказы,
                                                    дополнения: новые, главныйАктор: актор, кодировкиLinux: кодировки,
                                                    локалиLinux: локали, вызовыLinux: вызовы, календариLinux: календари)
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--регистрации-выпуска-swift" {
                guard пути.count == 3 else { throw Отказ("Укажите каталог библиотек и файл отказов Swift") }
                let данные = try Data(contentsOf: URL(fileURLWithPath: пути[2]))
                let недоступные = try JSONDecoder().decode([String: String].self, from: данные)
                let код = try ПроверкаSDK.Библиотеки.регистрацииВыпускаSwift(
                    URL(fileURLWithPath: пути[1]), недоступные: недоступные)
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--регистрации-потока-sdk" {
                var опции = Array(пути.dropFirst(2))
                var недоступные = [String: String]()
                if опции.first == "--недоступные" {
                    guard опции.count >= 2 else { throw Отказ("Нужен файл причин недоступности") }
                    let данные = try Data(contentsOf: URL(fileURLWithPath: опции[1]))
                    недоступные = try JSONDecoder().decode([String: String].self, from: данные)
                    опции.removeFirst(2)
                }
                let параметры = Set(опции)
                guard пути.count >= 2, параметры.count == опции.count, параметры.isSubset(of: ["--с-кодами", "--файлы"])
                else { throw Отказ("Укажите каталог библиотек и передайте поток на стандартный вход") }
                let корень = URL(fileURLWithPath: пути[1]), сКодами = параметры.contains("--с-кодами")
                func читать() throws -> Data? { try FileHandle.standardInput.read(upToCount: 65536) }
                let данные: Data
                if параметры.contains("--файлы") {
                    данные = try ПроверкаSDK.Библиотеки.файлыПотока(
                        корень, сКодами: сКодами, недоступные: недоступные, читать: читать)
                } else {
                    данные = Data(try ПроверкаSDK.Библиотеки.регистрацииПотока(
                        корень, сКодами: сКодами, недоступные: недоступные, читать: читать).utf8)
                }
                try FileHandle.standardOutput.write(contentsOf: данные)
                return
            }
            if пути.first == "--сверка-значений-sdk" {
                guard пути.count >= 5, ["вход", "ожидание"].contains(пути[2])
                else { throw Отказ("Нужны библиотеки, вход или ожидание, модуль и типы") }
                typealias Библиотеки = ПроверкаSDK.Библиотеки
                var типы = Array(пути.dropFirst(4))
                var различие: Библиотеки.Различие?
                if типы.first == "--различие" {
                    guard типы.count >= 3 else { throw Отказ("Нужны файл различия и типы") }
                    let данные = try Data(contentsOf: URL(fileURLWithPath: типы[1]))
                    различие = try JSONDecoder().decode(Библиотеки.Различие.self, from: данные)
                    типы.removeFirst(2)
                }
                let пара = try Библиотеки.сверкаЗначений(
                    URL(fileURLWithPath: пути[1]), пути[3], типы, различие: различие)
                try FileHandle.standardOutput.write(contentsOf: пути[2] == "вход" ? пара.вход : пара.ожидание)
                return
            }
            if пути.first == "--проверки-констант-foundation" {
                guard пути.count >= 4, ["вход", "ожидание"].contains(пути[2])
                else { throw Отказ("Нужны каталог библиотек, вход или ожидание и типы Foundation") }
                let пара = try ПроверкаSDK.Библиотеки.проверкиКонстант(
                    URL(fileURLWithPath: пути[1]), Array(пути.dropFirst(3)))
                try FileHandle.standardOutput.write(contentsOf: пути[2] == "вход" ? пара.вход : пара.ожидание)
                return
            }
            if пути.first == "--ключи-выпуска-foundation" {
                guard пути.count == 2 else { throw Отказ("Нужны каталог библиотек и массив ключей Foundation на stdin") }
                let данные = try FileHandle.standardInput.readToEnd() ?? Data()
                let ключи = try JSONDecoder().decode([String].self, from: данные)
                let выпуск = try ПроверкаSDK.Библиотеки.выпускПоКлючамFoundation(URL(fileURLWithPath: пути[1]), ключи: ключи)
                try FileHandle.standardOutput.write(contentsOf: ПроверкаSDK.Библиотеки.описание(выпуск))
                return
            }
            if пути.first == "--типы-выпуска-foundation" {
                guard пути.count >= 3 else { throw Отказ("Нужны библиотеки, необязательный список исключений и имена типов") }
                var типы = Array(пути.dropFirst(2))
                var исключения: URL?
                if типы.first == "--исключения" {
                    guard типы.count >= 3 else { throw Отказ("Нужны файл причин и имена типов") }
                    исключения = URL(fileURLWithPath: типы[1])
                    типы.removeFirst(2)
                }
                let данные = try ПроверкаSDK.Библиотеки.выборкаТипов(URL(fileURLWithPath: пути[1]), типы, исключения)
                try FileHandle.standardOutput.write(contentsOf: данные)
                return
            }
            if пути.first == "--общие-типы-foundation" {
                guard пути.count >= 5 else { throw Отказ("Нужны библиотеки, графы Foundation и FoundationEssentials и имена типов") }
                let файлы = пути.dropFirst().prefix(3).map { URL(fileURLWithPath: $0) }
                let данные = try ПроверкаSDK.Библиотеки.перенести(файлы[0], файлы[1], файлы[2], Array(пути.dropFirst(4)))
                try FileHandle.standardOutput.write(contentsOf: данные)
                return
            }
            if пути.first == "--восстановить-типы-foundation" {
                guard пути.count == 3 else { throw Отказ("Нужны библиотеки и файл ключей") }
                let данные = try ПроверкаSDK.Библиотеки.восстановитьТипы(URL(fileURLWithPath: пути[1]), URL(fileURLWithPath: пути[2]))
                try FileHandle.standardOutput.write(contentsOf: данные)
                return
            }
            if пути.first == "--кодировки-строк" {
                guard пути.count == 2 else { throw Отказ("--кодировки-строк граф-Foundation@Swift.json") }
                let код = try исходникКодировок(Data(contentsOf: URL(fileURLWithPath: пути[1])))
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--base64" {
                guard пути.count == 2 else { throw Отказ("--base64 граф-Foundation.json") }
                let код = try исходникBase64(Data(contentsOf: URL(fileURLWithPath: пути[1])))
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--поток-api" {
                guard пути.count == 4 else {
                    throw Отказ("--поток-api поток.swift тип-содержимого.swift аргументы-события.swift")
                }
                let поток = try String(contentsOfFile: пути[1], encoding: .utf8)
                let тип = try String(contentsOfFile: пути[2], encoding: .utf8)
                let аргументы = try String(contentsOfFile: пути[3], encoding: .utf8)
                let исходник = исходникПотокаAPI(поток, типСодержимого: тип, аргументыСобытия: аргументы)
                try FileHandle.standardOutput.write(contentsOf: Data(исходник.utf8))
                return
            }
            if пути.count == 2, ["--окно-codex", "--браузер"].contains(пути[0]) {
                let браузер = пути[0] == "--браузер"
                let объект = браузер ? "Браузера" : "Окна"
                let методПодключения = браузер ? "подключитьБраузер" : "подключитьОкно"
                let область = браузер ? "Web" : "Codex"
                let код = try String(contentsOfFile: пути[1], encoding: .utf8)
                print(меткаПривязок)
                print("// Создано генератором фум-привязки.")
                print("let текст\(объект)API = " + String(reflecting: код))
                print("extension КаталогAPI {\n    mutating func \(методПодключения)() {")
                let операции = браузер ? [
                    ("create()", "Browser", "{ try await Браузер.создать() } as @MainActor @Sendable () async throws -> Браузер"),
                    ("open(Browser,String)", "Page", "{ try await $0.открыть($1) } as @MainActor @Sendable (Браузер, String) async throws -> Браузер.Страница"),
                    ("page(Browser)", "Page", "{ guard let страница = $0.текущая else { throw Браузер.Ошибка.страница }; return страница } as @MainActor @Sendable (Браузер) throws -> Браузер.Страница"),
                    ("follow(Browser,String)", "Page", "{ try await $0.перейти($1) } as @MainActor @Sendable (Браузер, String) async throws -> Браузер.Страница"),
                    ("back(Browser)", "Page", "{ try await $0.назад() } as @MainActor @Sendable (Браузер) async throws -> Браузер.Страница"),
                    ("close(Browser)", "Bool", "{ $0.закрыть(); return true } as @MainActor @Sendable (Браузер) throws -> Bool")
                ] : [
                    ("window()", "Window", "{ try ОкноCodexAPI.получить() } as @MainActor @Sendable () throws -> ОкноCodexAPI"),
                    ("frame(Window)", "Рамка", "{ try $0.рамка() } as @MainActor @Sendable (ОкноCodexAPI) throws -> ОкноCodexAPI.Рамка"),
                    ("resize(Window,Int,Int)", "Результат", "{ try await $0.изменить($1, $2) } as @MainActor @Sendable (ОкноCodexAPI, Int, Int) async throws -> ОкноCodexAPI.Результат")
                ]
                for (имя, тип, выражение) in операции {
                    let метод = выражение.contains(" async ") ? "добавитьОжидание" : "добавить"
                    print("        \(метод)(\"FUMA.\(область).\(имя)\", \"\(тип)\", \(String(reflecting: выражение)), \(выражение), импорт: \"Foundation\", главныйАктор: true)")
                }
                print("    }\n}")
                return
            }
            if пути.first == "--растр-metal", пути.count == 3 {
                let код = try String(contentsOfFile: пути[1], encoding: .utf8)
                let msl = try String(contentsOfFile: пути[2], encoding: .utf8)
                let шейдер = "let шейдерMetal = " + String(reflecting: msl)
                let выражение = "{ try РастрMetal.покрытие($0,$1,$2,msl:шейдерMetal) } as @Sendable ([[[Int]]],Int,Int) throws -> [UInt8]"
                print(меткаПривязок)
                print("import FUMStructuringOperatorMemory")
                print(шейдер)
                print("let текстРастраMetal = " + String(reflecting: код + "\n" + шейдер))
                print("extension КаталогAPI {\n    mutating func подключитьРастрMetal() {")
                print("        добавить(\"FUMA.Metal.coverage(Paths,Int,Int)\", \"[UInt8]\", \(String(reflecting: выражение)), \(выражение), импорт: \"Metal\")")
                print("    }\n}")
                return
            }
            if пути.first == "--вход-библиотеки-sdk", пути.count <= 2 {
                let код = try ПроверкаSDK.Библиотеки.входБиблиотеки(пути.dropFirst().first)
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути == ["--приёмник-sdk"] {
                try FileHandle.standardOutput.write(contentsOf: Data(ПроверкаSDK.Библиотеки.интерфейсРегистрации().utf8))
                return
            }
            if пути.first == "--обновить-пакет-macos" {
                guard пути.count == 2 else { throw Отказ("Укажите корень приложения FUMA") }
                let приложение = URL(fileURLWithPath: пути[1])
                try ПроверкаSDK.Библиотеки.самостоятельные(
                    приложение.appendingPathComponent("Привязки"),
                    приложение.appendingPathComponent("Выпуски/SwiftPM/arm64-apple-macos27.3"),
                    .init(["--все"], запись: true))
                return
            }
            if let режим = пути.first, ["--выпустить-пакеты-sdk", "--сравнить-пакеты-sdk", "--план-пакетов-sdk"].contains(режим) {
                guard пути.count >= 4 else { throw Отказ("Укажите каталог FUMA, выход и --все либо имена фреймворков") }
                let модули = try ПроверкаSDK.Библиотеки.ВыборПакетов(
                    Array(пути.dropFirst(3)), запись: режим != "--план-пакетов-sdk",
                    сравнение: режим == "--сравнить-пакеты-sdk")
                let приложение = URL(fileURLWithPath: пути[1])
                let база = приложение.appendingPathComponent("Привязки")
                try ПроверкаSDK.Библиотеки.самостоятельные(база, URL(fileURLWithPath: пути[2]), модули)
                return
            }
            if пути.first == "--штатные-библиотеки-sdk" || пути.first == "--модуль-библиотек-sdk" {
                guard пути.count >= 5 else { throw Отказ("Нужны библиотеки, профиль, исходная выборка и каталог SwiftPM") }
                let выбор = пути.first == "--модуль-библиотек-sdk" ? пути.removeLast().components(separatedBy: ",") : nil
                guard пути.count >= 5 else { throw Отказ("Не указан состав группы SDK") }
                let файлы = пути.dropFirst().map { URL(fileURLWithPath: $0) }
                try ПроверкаSDK.Библиотеки.штатные(файлы[0], файлы[1], файлы[2], файлы[3],
                                                  дополнительные: Array(файлы.dropFirst(4)), выбор: выбор)
                return
            }
            if пути.first == "--метки-библиотек-sdk" {
                guard пути.count == 2 else { throw Отказ("Укажите корень выпусков SDK") }
                let итог = try ПроверкаSDK.Библиотеки.проверитьМетки(URL(fileURLWithPath: пути[1]))
                print("Общих файлов Swift", итог.общие, "восстановленных файлов Swift", итог.восстановленные)
                return
            }
            if пути.first == "--проверить-библиотеку-sdk" {
                guard (2...3).contains(пути.count),
                      let файлы = try ПроверкаSDK.Библиотеки.исходники(URL(fileURLWithPath: пути[1])) else {
                    throw Отказ("Укажите выпуск с картой и необязательное имя файла")
                }
                if пути.count == 3 {
                    guard let данные = файлы[пути[2]] else { throw Отказ("Нет такого файла") }
                    try FileHandle.standardOutput.write(contentsOf: данные)
                } else {
                    print("Сверено файлов \(файлы.count).")
                }
                return
            }
            if пути.first == "--карта-библиотеки-sdk" {
                guard (2...3).contains(пути.count) else { throw Отказ("Укажите выпуск и при необходимости прежний компактный выпуск") }
                let прежний = пути.dropFirst(2).first.map { URL(fileURLWithPath: $0) }
                let адреса = try ПроверкаSDK.Библиотеки.восстановить(URL(fileURLWithPath: пути[1]), создатьКарту: true,
                                                                    прежнийВыпуск: прежний)
                try FileHandle.standardOutput.write(contentsOf: Data(адреса.карта.utf8))
                return
            }
            if пути.first == "--библиотеки-sdk" {
                guard пути.count >= 4 else { throw Отказ("Укажите выход и два или более выпуска") }
                let выпуски = пути.dropFirst(2).map { URL(fileURLWithPath: $0) }
                try ПроверкаSDK.библиотеки(выпуски).выпустить(URL(fileURLWithPath: пути[1]))
                return
            }
            if пути.first == "--охват-библиотек-sdk" {
                let выпуски = пути.dropFirst().map { URL(fileURLWithPath: $0) }
                print(try ПроверкаSDK.библиотеки(выпуски).таблица())
                return
            }
            if пути.first == "--общие-привязки-sdk" {
                guard пути.count >= 4 else { throw Отказ("фум-привязки --общие-привязки-sdk ключи.json выпуск1 выпуск2 …") }
                let ключи = try ПроверкаSDK.прочитатьКлючи(пути[1])
                let выпуски = пути.dropFirst(2).map { URL(fileURLWithPath: $0) }
                let код = try ПроверкаSDK.общие(выпуски, ключи: ключи)
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--сверить-дубликаты-sdk" {
                guard пути.count >= 4 else {
                    throw Отказ("фум-привязки --сверить-дубликаты-sdk библиотеки псевдонимы-json файл.swift …")
                }
                let модули = try JSONDecoder().decode([String: String].self, from: Data(пути[2].utf8))
                let отчёт = try ПроверкаSDK.Библиотеки.сверитьДубликаты(
                    URL(fileURLWithPath: пути[1]), исходники: пути.dropFirst(3).map { URL(fileURLWithPath: $0) },
                    модули: модули)
                try FileHandle.standardOutput.write(contentsOf: документJSON(отчёт))
                return
            }
            if пути.first == "--выборка-библиотеки-sdk" {
                guard (5...6).contains(пути.count) else {
                    throw Отказ("фум-привязки --выборка-библиотеки-sdk библиотеки модуль подключение ключи.json [пространство-ключей]")
                }
                let код = try ПроверкаSDK.Библиотеки.выборкаМодуля(
                    URL(fileURLWithPath: пути[1]), модуль: пути[2], подключение: пути[3],
                    ключи: ПроверкаSDK.прочитатьКлючи(пути[4]), пространствоКлючей: пути.count == 6 ? пути[5] : nil)
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--из-выпуска-sdk" {
                guard пути.count == 3 else { throw Отказ("фум-привязки --из-выпуска-sdk выпуск ключи.json") }
                let код = try ПроверкаSDK.изВыпуска(URL(fileURLWithPath: пути[1]), ключи: ПроверкаSDK.прочитатьКлючи(пути[2]))
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--подключить-sdk", пути.count == 4 {
                let данные = try Data(contentsOf: URL(fileURLWithPath: пути[2]))
                let выбор = try JSONDecoder().decode([String: [Int]].self, from: данные)
                let код = try ПроверкаSDK.подключение(URL(fileURLWithPath: пути[1]), выбор: выбор)
                try Data(код.utf8).write(to: URL(fileURLWithPath: пути[3]), options: .atomic)
                return
            }
            if пути.first == "--подключить-metal", пути.count == 3 {
                try ПроверкаSDK.подключитьMetal(URL(fileURLWithPath: пути[1]), URL(fileURLWithPath: пути[2]))
                return
            }
            if пути.first == "--сравнить-sdk" {
                try ПроверкаSDK.сверить(пути)
                return
            }
            if пути.first == "--обновить-часть-пары-sdk" {
                guard пути.count == 11, let номер = Int(пути[1]), номер >= 0 else {
                    throw Отказ("Укажите номер общей части, её прежний SHA-256 и входы пары SDK")
                }
                try ПроверкаSDK.выпуститьПару(["--выпустить-пару-sdk"] + пути.dropFirst(3),
                                               обновление: (номер, пути[2]))
                return
            }
            if пути.first == "--выпустить-пару-sdk" {
                try ПроверкаSDK.выпуститьПару(пути)
                return
            }
            if пути.first == "--диагностика-sdk" {
                try ПроверкаSDK.диагностика(пути)
                return
            }
            if пути.first == "--публичные-импорты-sdk" {
                let код = try ПубличныеИмпортыSDK.прочитать(Array(пути.dropFirst()))
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--обновить-наследуемые-sdk" {
                try ПроверкаSDK.обновитьНаследуемые(пути)
                return
            }
            if пути.first == "--вход-наследуемых-sdk" {
                let код = try ПроверкаSDK.входНаследуемых(пути)
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--выпустить-модуль-sdk" {
                try ПроверкаSDK.выпуститьМодуль(пути)
                return
            }
            if пути.first == "--дельта-выпуска-sdk" {
                let итог = try ПроверкаSDK.дельтаВыпуска(пути)
                try FileHandle.standardOutput.write(contentsOf: документJSON(итог))
                return
            }
            if пути.first == "--собрать-sdk" || пути.first == "--выпустить-sdk" {
                try ПроверкаSDK.собратьКаталог(пути)
                return
            }
            if let режим = пути.first, ["--проверить-sdk", "--проверить-специализации", "--проверить-ключи",
                                        "--проверить-наследуемые-sdk", "--перепроверить-группу-sdk"].contains(режим) {
                try ПроверкаSDK.выполнить(пути)
                return
            }
            if пути.first == "--импорты-типов", пути.count == 2 {
                print(try ИндексСсылокSDK.собрать(пути[1], импорты: true))
                return
            }
            if пути.first == "--владельцы-ссылок", пути.count == 2 {
                print(try ИндексСсылокSDK.собрать(пути[1]))
                return
            }
            if пути.first == "--сводка-sdk", пути.count == 2 {
                try РеестрSDK.сводка(URL(fileURLWithPath: пути[1]))
                return
            }
            if пути.first == "--модули-sdk" {
                try РеестрSDK.выполнить(пути)
                return
            }
            var версия = ПлатформаApple.исходная
            if пути.first == "--цель" {
                guard пути.count >= 4 else { throw Отказ("После --цель нужны платформа и входы") }
                версия = try ПлатформаApple(пути[1])
                пути.removeFirst(2)
            }
            if ["--специализация", "--специализация-функции"].contains(пути.first ?? ""), пути.count >= 4 {
                let граф = try Data(contentsOf: URL(fileURLWithPath: пути[1]))
                let аргументы = Array(пути.dropFirst(3))
                let запрос = пути[0] == "--специализация-функции"
                    ? Специализация(функция: пути[2], аргументы: аргументы)
                    : Специализация(тип: пути[2], аргументы: аргументы)
                let ответ = try охват(граф, версия: версия, специализация: запрос)
                try FileHandle.standardOutput.write(contentsOf: Data(ответ.utf8))
                return
            }
            if пути.first == "--сверить-методы-swift" {
                guard пути.count == 4 || (пути.count == 5 && пути[4] == "--перевод") else {
                    throw Отказ("--сверить-методы-swift Swift.symbols.json Библиотеки специализации.json [--перевод]")
                }
                let (граф, дополнения) = try графыSwift(пути[1])
                let профиль = try ДоступностьSwift(данные: профильSwift(граф, дополнения: дополнения))
                let записи = try ПроверкаSDK.Библиотеки.регистрацииSwift(URL(fileURLWithPath: пути[2]))
                let план = try JSONDecoder().decode([String: [Специализация]].self,
                    from: Data(contentsOf: URL(fileURLWithPath: пути[3])))
                try ВыпускЦели.проверитьПлан(план)
                guard let выбор = план["Swift/Swift.symbols.json"] else { throw Отказ("Нет плана Swift") }
                var перевод: String?
                if пути.count == 5 {
                    guard let данные = try FileHandle.standardInput.readToEnd(),
                          let текст = String(data: данные, encoding: .utf8) else { throw Отказ("Нет перевода UTF-8") }
                    перевод = текст
                }
                let итог = try сверитьМетодыSwift(граф, профиль, записи, перевод, специализации: выбор,
                                                дополнения: дополнения)
                try FileHandle.standardOutput.write(contentsOf: документJSON(итог))
                return
            }
            if пути.first == "--сверить-свойства-swift" {
                guard пути.count == 3 else { throw Отказ("--сверить-свойства-swift Swift.symbols.json Библиотеки") }
                let (граф, дополнения) = try графыSwift(пути[1])
                let профиль = try ДоступностьSwift(данные: профильSwift(граф, дополнения: дополнения))
                let записи = try ПроверкаSDK.Библиотеки.регистрацииSwift(URL(fileURLWithPath: пути[2]))
                let итог = try сверитьСвойстваSwift(граф, профиль, записи, дополнения: дополнения)
                guard итог.совпало > 0 else { throw Отказ("Нет совпавших свойств Swift") }
                try FileHandle.standardOutput.write(contentsOf: документJSON(итог))
                return
            }
            if пути.first == "--доступность-swift" {
                guard пути.count == 2 else { throw Отказ("--доступность-swift Swift.symbols.json") }
                let (граф, дополнения) = try графыSwift(пути[1])
                try FileHandle.standardOutput.write(contentsOf: профильSwift(граф, дополнения: дополнения))
                return
            }
            if пути.first == "--правки" {
                guard пути.count == 2 else { throw Отказ("--правки Swift.symbols.json") }
                let код = try правкиSwift(Data(contentsOf: URL(fileURLWithPath: пути[1])))
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--последовательности" || пути.first == "--последовательности-без-128" {
                guard пути.count == 2 else { throw Отказ("--последовательности Swift.symbols.json") }
                let код = try последовательностиSwift(Data(contentsOf: URL(fileURLWithPath: пути[1])),
                                                     широкие: пути.first == "--последовательности")
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--выделение-uikit" {
                guard пути.count == 2 else { throw Отказ("--выделение-uikit UIKit.symbols.json") }
                let код = try выделениеUIKit(Data(contentsOf: URL(fileURLWithPath: пути[1])))
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--сцена-appkit" {
                guard пути.count == 1 else { throw Отказ("--сцена-appkit") }
                try FileHandle.standardOutput.write(contentsOf: Data(операцииСценыAppKit().utf8))
                return
            }
            if пути.first == "--выделение-appkit" {
                guard пути.count == 2 else { throw Отказ("--выделение-appkit AppKit.symbols.json") }
                let код = try выделениеAppKit(Data(contentsOf: URL(fileURLWithPath: пути[1])))
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--диапазоны-текста" {
                guard пути.count == 2 else { throw Отказ("--диапазоны-текста Swift.symbols.json") }
                let код = try диапазоныТекста(Data(contentsOf: URL(fileURLWithPath: пути[1])))
                try FileHandle.standardOutput.write(contentsOf: Data(код.utf8))
                return
            }
            if пути.first == "--кортежи-sdk" {
                let разбор = пути.last == "--разбор-целых"
                let все = разбор || пути.last == "--преобразования-целых"
                let точныеЦелые = все || пути.last == "--точные-целые"
                if точныеЦелые { пути.removeLast() }
                guard (4...5).contains(пути.count), let номер = Int(пути[3]), номер >= 0
                else { throw Отказ("--кортежи-sdk граф окончание-имени номер-части [карточка.md] [--точные-целые|--преобразования-целых|--разбор-целых]") }
                let граф = try Data(contentsOf: URL(fileURLWithPath: пути[1]))
                var наборы = [try СписокПривязок(кортежи: граф, окончание: пути[2], версия: версия)]
                if пути.count == 5 {
                    let карточка = try String(contentsOfFile: пути[4], encoding: .utf8)
                    наборы.append(try СписокПривязок(карточка: карточка, граф: граф, версия: версия))
                }
                if точныеЦелые {
                    наборы.append(try СписокПривязок(точныеЦелые: граф, версия: версия, всеПреобразования: все))
                }
                if разбор {
                    наборы.append(try СписокПривязок(разборЦелых: граф, версия: версия))
                }
                try FileHandle.standardOutput.write(contentsOf: Data(сгенерировать(наборы, номер: номер).utf8))
                return
            }
            if let режим = пути.first, ["--исходник-кандидатов-linux", "--исходник-отбора-linux", "--пробы-ссылок-linux"].contains(режим) {
                try ПроверкаSDK.исходникиLinux(пути)
                return
            }
            if пути.first == "--проверить-sil-linux" {
                try ПроверкаSDK.проверитьLinux(пути)
                return
            }
            if пути.first == "--охват", пути.count == 2 {
                let граф = try Data(contentsOf: URL(fileURLWithPath: пути[1]))
                try FileHandle.standardOutput.write(contentsOf: Data(охват(граф, версия: версия).utf8))
                return
            }
            var точкаПодключения: String?
            if пути.first == "--точка-подключения" {
                guard пути.count >= 4, пути[1].first?.isLetter == true,
                          пути[1].allSatisfy({ $0.isLetter || $0.isASCII && ($0.isNumber || $0 == "_") }) else {
                    throw Отказ("Укажите имя точки подключения и пары карточка/граф")
                }
                точкаПодключения = "`\(пути[1])`"
                пути.removeFirst(2)
            }
            guard !пути.isEmpty, пути.count.isMultiple(of: 2) else {
                throw Отказ("фум-привязки карточка.md граф.symbols.json [карточка.md граф.symbols.json …]")
            }
            let наборы = try stride(from: 0, to: пути.count, by: 2).map { индекс in
                try СписокПривязок(
                    карточка: String(contentsOfFile: пути[индекс], encoding: .utf8),
                    граф: Data(contentsOf: URL(fileURLWithPath: пути[индекс + 1])), версия: версия)
            }
            try FileHandle.standardOutput.write(contentsOf: Data(сгенерировать(наборы, точкаПодключения: точкаПодключения).utf8))
        } catch {
            try? FileHandle.standardError.write(contentsOf: Data("\(error)\n".utf8))
            exit(1)
        }
    }
}
