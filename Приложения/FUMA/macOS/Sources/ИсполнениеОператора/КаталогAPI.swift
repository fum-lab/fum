import Foundation
#if FUMA_MACOS
import FUMStructuringOperatorMemory
#endif
#if canImport(CryptoKit)
import CryptoKit
#endif

#if FUMA_MACOS && canImport(БиблиотекаSDK)
import БиблиотекаSDK
extension КаталогAPI: ПриёмникSDK {}
#endif

struct КаталогAPI: Sendable {
    typealias Отказ = ПамятьAPI.Отказ

    // После алгебры множеств Foundation может сохранить заголовок пустой плоскости.
    private static func пустойНаборСимволов(_ набор: CharacterSet) -> Bool {
        набор.bitmapRepresentation.enumerated().allSatisfy { смещение, байт in
            байт == 0 || (смещение >= 8192 && (смещение - 8192).isMultiple(of: 8193))
        }
    }

    private static func плоскостьНабораСимволов(_ набор: CharacterSet, _ плоскость: UInt8) -> Bool {
        guard плоскость <= 16 else { return false }
        let биты = набор.bitmapRepresentation
        if плоскость == 0 { return биты.prefix(8192).contains { $0 != 0 } }
        for заголовок in stride(from: 8192, to: биты.count, by: 8193) where биты[заголовок] == плоскость {
            return биты.dropFirst(заголовок + 1).prefix(8192).contains { $0 != 0 }
        }
        return false
    }

    private static func плоскостиНабораСимволов(_ набор: CharacterSet) -> [UInt8: Data] {
        let биты = набор.bitmapRepresentation
        var итог: [UInt8: Data] = [0: биты.prefix(8192)]
        for заголовок in stride(from: 8192, to: биты.count, by: 8193) {
            итог[биты[заголовок]] = биты.dropFirst(заголовок + 1).prefix(8192)
        }
        return итог
    }

    private static func разностьНаборовСимволов(
        _ левый: CharacterSet, _ правый: CharacterSet, симметрическая: Bool
    ) -> CharacterSet {
        let слева = плоскостиНабораСимволов(левый)
        let справа = плоскостиНабораСимволов(правый)
        let плоскости = симметрическая ? Set(слева.keys).union(справа.keys) : Set(слева.keys)
        let нули = Data(repeating: 0, count: 8192)
        var результат = Data()
        for плоскость in плоскости.sorted() {
            let а = слева[плоскость] ?? нули
            let б = справа[плоскость] ?? нули
            let биты = Data(zip(а, б).map { симметрическая ? $0 ^ $1 : $0 & ~$1 })
            if плоскость != 0 {
                guard биты.contains(where: { $0 != 0 }) else { continue }
                результат.append(плоскость)
            }
            результат.append(биты)
        }
        return CharacterSet(bitmapRepresentation: результат)
    }

    private enum СравнениеНабораСимволов: String, Sendable {
        case равны, различны, часть, содержащий, строгаяЧасть, строгоСодержащий

        private static func включено(_ часть: [UInt8: Data], в целое: [UInt8: Data]) -> Bool {
            часть.allSatisfy { плоскость, биты in
                guard let другиеБиты = целое[плоскость] else { return !биты.contains { $0 != 0 } }
                return zip(биты, другиеБиты).allSatisfy { $0 & $1 == $0 }
            }
        }

        func проверить(_ левый: CharacterSet, _ правый: CharacterSet) -> Bool {
            let слева = плоскостиНабораСимволов(левый)
            let справа = плоскостиНабораСимволов(правый)
            let левоВПравом = Self.включено(слева, в: справа)
            switch self {
            case .часть: return левоВПравом
            case .содержащий: return Self.включено(справа, в: слева)
            case .равны: return левоВПравом && Self.включено(справа, в: слева)
            case .различны: return !левоВПравом || !Self.включено(справа, в: слева)
            case .строгаяЧасть: return левоВПравом && !Self.включено(справа, в: слева)
            case .строгоСодержащий: return !левоВПравом && Self.включено(справа, в: слева)
            }
        }
    }

    private static let разностиНаборовСимволов: [String: (выражение: String, симметрическая: Bool)] = [
        "Foundation.CharacterSet.subtracting(CharacterSet,CharacterSet)": ("subtracting", false),
        "Foundation.CharacterSet.symmetricDifference(CharacterSet,CharacterSet)": ("symmetricDifference", true),
        "Foundation.CharacterSet.subtract(CharacterSet,CharacterSet) mutating": ("subtract", false),
        "Foundation.CharacterSet.formSymmetricDifference(CharacterSet,CharacterSet) mutating": ("formSymmetricDifference", true)
    ]

    private static let сравненияНаборовСимволов: [String: (выражение: String, сравнение: СравнениеНабораСимволов)] = [
        "Foundation.CharacterSet.==(CharacterSet,CharacterSet)": ("$0 == $1", .равны),
        "Foundation.CharacterSet.!=(CharacterSet,CharacterSet)": ("$0 != $1", .различны),
        "Foundation.CharacterSet.isSubset(CharacterSet,CharacterSet)": ("$0.isSubset(of: $1)", .часть),
        "Foundation.CharacterSet.isSuperset(CharacterSet,CharacterSet)": ("$0.isSuperset(of: $1)", .содержащий),
        "Foundation.CharacterSet.isStrictSubset(CharacterSet,CharacterSet)": ("$0.isStrictSubset(of: $1)", .строгаяЧасть),
        "Foundation.CharacterSet.isStrictSuperset(CharacterSet,CharacterSet)": ("$0.isStrictSuperset(of: $1)", .строгоСодержащий)
    ]

    private static let измененияИндексаМножества: [
        String: (метод: String, выражение: String, изменить: @Sendable (inout IndexSet, Int) -> Void)
    ] = [
        "Foundation.IndexSet.update(IndexSet,IndexSet.Element) mutating":
            ("update(with: $1)", "set.update(with: index)", { _ = $0.update(with: $1) }),
        "Foundation.IndexSet.remove(IndexSet,IndexSet.Element) mutating":
            ("remove($1)", "set.remove(index)", { _ = $0.remove($1) })
    ]

    #if FUMA_PORTABLE || FUMA_MACOS
    // Индекс Foundation непрозрачен. Для исполнения вместе с ним храним снимок множества.
    private struct КурсорIndexSet: Sendable {
        let снимок: IndexSet
        let индекс: IndexSet.Index
    }
    private static let сравненияКурсоровIndexSet: [
        String: (знак: String, сравнить: @Sendable (IndexSet.Index, IndexSet.Index) -> Bool)
    ] = {
        let операции: [(String, @Sendable (IndexSet.Index, IndexSet.Index) -> Bool)] = [
            ("!=", { $0 != $1 }), ("<", { $0 < $1 }), ("<=", { $0 <= $1 }),
            ("==", { $0 == $1 }), (">", { $0 > $1 }), (">=", { $0 >= $1 })
        ]
        return Dictionary(uniqueKeysWithValues: операции.map { знак, сравнить in
            ("Foundation.IndexSet.Index.\(знак)(IndexSet.Index,IndexSet.Index)", (знак, сравнить))
        })
    }()
    private static let границыIndexSet = [
        "Foundation.IndexSet.startIndex(IndexSet)": "startIndex",
        "Foundation.IndexSet.endIndex(IndexSet)": "endIndex"
    ]
    private static let переходыКурсораIndexSet: [String: (метка: String, вперёд: Bool)] = [
        "Foundation.IndexSet.index(IndexSet,after:IndexSet.Index)": ("after", true),
        "Foundation.IndexSet.index(IndexSet,before:IndexSet.Index)": ("before", false)
    ]

    #endif

    private static let переходыПредставленияИндексов: [String: (метка: String, вперёд: Bool)] = [
        "Foundation.IndexSet.RangeView.index(IndexSet.RangeView,after:IndexSet.RangeView.Index)": ("after", true),
        "Foundation.IndexSet.RangeView.index(IndexSet.RangeView,before:IndexSet.RangeView.Index)": ("before", false)
    ]

    private static let границыСтрогогоПоискаИндекса: [
        String: (метод: String, граница: String, число: Int, поиск: @Sendable (IndexSet, Int) -> Int?)
    ] = [
        "Foundation.IndexSet.integerGreaterThan(IndexSet,IndexSet.Element)":
            ("integerGreaterThan", "Int.max", Int.max, { $0.integerGreaterThan($1) }),
        "Foundation.IndexSet.integerLessThan(IndexSet,IndexSet.Element)":
            ("integerLessThan", "Int.min", Int.min, { $0.integerLessThan($1) })
    ]

    private static let кодыОшибокURL: [(String, URLError.Code)] = [
        ("appTransportSecurityRequiresSecureConnection", .appTransportSecurityRequiresSecureConnection),         ("backgroundSessionInUseByAnotherProcess", .backgroundSessionInUseByAnotherProcess),
        ("backgroundSessionRequiresSharedContainer", .backgroundSessionRequiresSharedContainer),         ("backgroundSessionWasDisconnected", .backgroundSessionWasDisconnected),
        ("badServerResponse", .badServerResponse),         ("badURL", .badURL),
        ("callIsActive", .callIsActive),         ("cancelled", .cancelled),
        ("cannotCloseFile", .cannotCloseFile),         ("cannotConnectToHost", .cannotConnectToHost),
        ("cannotCreateFile", .cannotCreateFile),         ("cannotDecodeContentData", .cannotDecodeContentData),
        ("cannotDecodeRawData", .cannotDecodeRawData),         ("cannotFindHost", .cannotFindHost),
        ("cannotLoadFromNetwork", .cannotLoadFromNetwork),         ("cannotMoveFile", .cannotMoveFile),
        ("cannotOpenFile", .cannotOpenFile),         ("cannotParseResponse", .cannotParseResponse),
        ("cannotRemoveFile", .cannotRemoveFile),         ("cannotWriteToFile", .cannotWriteToFile),
        ("clientCertificateRejected", .clientCertificateRejected),         ("clientCertificateRequired", .clientCertificateRequired),
        ("dataLengthExceedsMaximum", .dataLengthExceedsMaximum),         ("dataNotAllowed", .dataNotAllowed),
        ("dnsLookupFailed", .dnsLookupFailed),         ("downloadDecodingFailedMidStream", .downloadDecodingFailedMidStream),
        ("downloadDecodingFailedToComplete", .downloadDecodingFailedToComplete),         ("fileDoesNotExist", .fileDoesNotExist),
        ("fileIsDirectory", .fileIsDirectory),         ("httpTooManyRedirects", .httpTooManyRedirects),
        ("internationalRoamingOff", .internationalRoamingOff),         ("networkConnectionLost", .networkConnectionLost),
        ("noPermissionsToReadFile", .noPermissionsToReadFile),         ("notConnectedToInternet", .notConnectedToInternet),
        ("redirectToNonExistentLocation", .redirectToNonExistentLocation),         ("requestBodyStreamExhausted", .requestBodyStreamExhausted),
        ("resourceUnavailable", .resourceUnavailable),         ("secureConnectionFailed", .secureConnectionFailed),
        ("serverCertificateHasBadDate", .serverCertificateHasBadDate),         ("serverCertificateHasUnknownRoot", .serverCertificateHasUnknownRoot),
        ("serverCertificateNotYetValid", .serverCertificateNotYetValid),         ("serverCertificateUntrusted", .serverCertificateUntrusted),
        ("timedOut", .timedOut),         ("unknown", .unknown),
        ("unsupportedURL", .unsupportedURL),         ("userAuthenticationRequired", .userAuthenticationRequired),
        ("userCancelledAuthentication", .userCancelledAuthentication),         ("zeroByteResource", .zeroByteResource)
    ]
    private static let имяПроверенногоКодаURL = "FUMA.URLError.Code.fromKnownRawValue(Int) throws"
    private static let кодПроверенногоКодаURL: String = {
        let варианты = кодыОшибокURL.map { имя, код in "case \(код.rawValue): return .\(имя)" }.joined(separator: "; ")
        return #"{ raw in switch raw { \#(варианты); default: throw NSError(domain: "FUMA.URLError.Code", code: 1) } } as @Sendable (Int) throws -> URLError.Code"#
    }()

    private static let имяФайловогоЛитерала = "Foundation.URL.init(fileReferenceLiteralResourceName:String)"

    private static func кодФайловогоЛитерала(_ выражение: String) -> String {
        #"{ name in guard !name.isEmpty, !name.utf8.contains(0), Bundle.main.url(forResource: name, withExtension: nil) != nil else { throw NSError(domain: "FUMA.Bundle", code: 1) }; return (\#(выражение))(name) } as @Sendable (String) throws -> URL"#
    }

    // Классифицируем сам вызов. Чтение аргументов и сохранение ответа в памяти
    // FUMA определяются конкретной инструкцией и не входят в эту характеристику.
    enum Эффект: Sendable, Equatable {
        case неизвестен, арифметика, изменениеЧисла, изменение, файлы, часы, контекстПроцесса, размерСтраницы, байтыData, индексыData, изменениеПоИндексуData, смещениеData, изменениеData, удалениеData, шагИтератораData
        case деление(возможенВыходЗаДиапазон: Bool), разборЦелого, арифметикаВещественных(String), изменениеВещественного, правилоОкругления, арифметикаИндексов, явныйИнтервалDate, явныйUUID, компонентыURL
        case изменениеСвойствURL, системныйКаталогURL, чтениеРесурсаURL, записьРесурсаURL, сбросКэшаURL, постоянныйКлючРесурса, хешКлючаРесурса, сохранённыеСвойстваРесурса
        case словарьШаблонаURL, значениеКлючаРесурса, ресурсКомплекта, хешМножестваИндексов
        case изменениеСтрокиФормата, изменениеНастроекДаты, символФорматаДаты, хешСимволаФорматаДаты, настройкиISO8601, изменениеISO8601
        case генерацияUUID, хешЗначения(String), значениеКодаОшибкиURL, проверенныйКодОшибкиURL, хешКодаОшибкиURL
        case значениеПутиИндексов, изменениеПутиИндексов, хешПутиИндексов, перемешиваниеПутиИндексов
        case чтениеПоляДаты, записьПоляДаты, значениеПеречисленияКалендаря
        case десятичноеЗначение, изменениеДесятичного
        case данныеЧасовыхПоясов, настройкиКалендаря, изменениеПоясаКалендаря
        case значениеНабораСимволов, изменениеНабораСимволов
        case значениеМножестваИндексов, изменениеМножестваИндексов
        case хешДаты, форматированиеДаты, изменениеДаты, проверенныйИнтервалDate, изменениеИнтервалаDate, присваиваниеИнтервалаDate, хешИнтервалаDate, описаниеИнтервалаDate
        case изменениеКомпонентовURL, схемаURL, портURL, кодировкаURL, разборURL, созданиеФайловогоURL, рабочийКаталогURL, парыШаблонаURL, путьURL, изменениеПутиURL, списокПутиURL(изменяет: Bool), файловыйURL(изменяет: Bool)

        enum ПроверкаIndexSet: String, Sendable {
            case элемент = "индекс-вне-0..<Int.max-1"
            case сдвиг = "недопустимый-индекс-или-сдвиг"
            case после = "вне-startIndex..<endIndex"
            case до = "вне-startIndex<…<=endIndex"
            case сравнение = "разные-снимки"
            case чтение = "чужой-снимок-или-endIndex"
            case назад = "чужой-снимок-или-startIndex"
        }
        case проверкаIndexSet(ПроверкаIndexSet), проверенноеИзменениеIndexSet(ПроверкаIndexSet)

        static let schemeURL = "{ if let value = $1 { let letter = { (byte: UInt8) in (65...90).contains(byte) || (97...122).contains(byte) }; guard let first = value.utf8.first, letter(first), value.utf8.dropFirst().allSatisfy({ letter($0) || (48...57).contains($0) || [43, 45, 46].contains($0) }) else { throw POSIXError(.EINVAL) } }; $0.scheme = $1 } as @Sendable (inout URLComponents, String?) throws -> Void"
        static let portURL = "{ if let value = $1, value < 0 { throw POSIXError(.ERANGE) }; $0.port = $1 } as @Sendable (inout URLComponents, Int?) throws -> Void"
        case записьСхемыURL, записьПортаURL, записьКодировкиURL
        case созданиеИнтервала, записьИнтервала

        static func защитаИнтервала(_ имя: String, _ тип: String, _ выражение: String, изменяет: Bool) -> String? {
            guard имя.hasPrefix("Foundation.DateInterval."),
                  let правило = правила[имя], правило.тип == тип, правило.изменяет == изменяет,
                  правило.выражение.utf8.elementsEqual(выражение.utf8),
                  let проверка = правила["FoundationEssentials." + имя.dropFirst("Foundation.".count)],
                  проверка.тип == тип, проверка.изменяет == изменяет,
                  проверка.выражение.contains("throw POSIXError(.ERANGE)") else { return nil }
            return проверка.выражение.replacingOccurrences(of: "throw POSIXError(.ERANGE)",
                with: #"throw NSError(domain: "FUMA.DateInterval", code: 1)"#)
        }

        var допускаетПересчёт: Bool {
            switch self {
            case .арифметика, .деление, .разборЦелого, .арифметикаВещественных, .правилоОкругления: true
            default: false
            }
        }

        var отказы: [String: String] {
            switch self {
            case .записьКодировкиURL:
                return ["состояние": "проверка-кодировки-URL", "FUMA.URLComponents.3": "неверная-кодировка-URL"]
            case .записьСхемыURL:
                return ["состояние": "проверка-схемы-URL", "FUMA.URLComponents.1": "неверная-схема-URL"]
            case .записьПортаURL:
                return ["состояние": "проверка-порта-URL", "FUMA.URLComponents.2": "отрицательный-порт-URL"]
            case .созданиеИнтервала, .записьИнтервала:
                return ["состояние": "проверка-интервала-Date", "FUMA.DateInterval.1": "недопустимый-интервал-Date"]
            case .словарьШаблонаURL:
                return ["состояние": "проверка-словаря-URL", "FUMA.Dictionary.1": "разные-длины-массивов",
                        "FUMA.Dictionary.2": "повтор-ключа"]
            case .ресурсКомплекта:
                return ["состояние": "проверка-ресурса-URL", "FUMA.Bundle.1": "пустое-имя-нуль-или-ресурс-не-найден"]
            case .проверенныйКодОшибкиURL:
                return ["состояние": "проверка-кода-ошибки-URL", "FUMA.URLError.Code.1": "код-вне-известного-набора"]
            case .проверкаIndexSet(let правило), .проверенноеИзменениеIndexSet(let правило):
                return ["состояние": "проверка-IndexSet", "FUMA.IndexSet.1": правило.rawValue]
            default: break
            }
            if self == .проверенныйИнтервалDate || self == .изменениеИнтервалаDate {
                return ["состояние": "проверка-интервала-Date", "ERANGE": "недопустимый-интервал-Date"]
            }
            if self == .разборЦелого {
                return ["состояние": "проверка-основания", "EINVAL": "основание-вне-2…36"]
            }
            if self == .индексыData || self == .изменениеПоИндексуData {
                return ["состояние": "проверки-индекса", "ERANGE": "индекс-вне-границ"]
            }
            if self == .смещениеData {
                return ["состояние": "проверка-смещения", "ERANGE": "смещение-вне-границ"]
            }
            if self == .удалениеData {
                return ["состояние": "проверка-числа-байтов", "ERANGE": "число-байтов-вне-границ"]
            }
            if self == .схемаURL {
                return ["состояние": "проверка-схемы-URL", "EINVAL": "неверная-схема-URL"]
            }
            if self == .парыШаблонаURL {
                return ["состояние": "проверка-пар-шаблона-URL",
                        "EINVAL": "неверная-длина-пары", "EEXIST": "повтор-ключа-пары"]
            }
            if case .списокПутиURL = self {
                return ["состояние": "проверка-списка-компонентов-URL", "EINVAL": "пустой-список-компонентов-URL"]
            }
            if self == .кодировкаURL {
                return ["состояние": "проверка-кодировки-URL", "EINVAL": "неверная-кодировка-компонента-URL"]
            }
            if self == .портURL {
                return ["состояние": "проверка-порта-URL", "ERANGE": "отрицательный-порт-URL"]
            }
            guard case .деление(let диапазон) = self else { return ["состояние": "неизвестно"] }
            var описание = ["состояние": "проверки-деления", "EDOM": "нулевой-делитель"]
            if диапазон { описание["ERANGE"] = "частное-вне-диапазона" }
            return описание
        }

        var описание: [String: String] {
            let признаки: (String, String, String, String)
            switch self {
            case .неизвестен:
                признаки = ("неизвестно", "неизвестно", "неизвестно", "нет-проверенного-правила")
            case .арифметика, .деление, .разборЦелого, .арифметикаИндексов:
                признаки = ("чистая", "нет", "нет", "целое-фиксированной-разрядности")
            case .арифметикаВещественных(let тип):
                признаки = ("чистая", "нет", "нет", "скалярная-арифметика-\(тип)")
            case .изменениеВещественного:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-вещественного")
            case .правилоОкругления:
                признаки = ("чистая", "нет", "нет", "явное-правило-округления")
            case .изменениеЧисла:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "смена-знака-целого")
            case .изменение:
                признаки = ("нечистая", "неизвестно", "изменение-первого-аргумента", "регистрация-inout")
            case .файлы:
                признаки = ("нечистая", "чтение-файловой-системы", "внешнее", "запрос-FileManager")
            case .хешИнтервалаDate:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "хеш-интервала-Date")
            case .описаниеИнтервалаDate:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "описание-интервала-Date")
            case .изменениеИнтервалаDate, .присваиваниеИнтервалаDate, .записьИнтервала:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-интервала-Date")
            case .хешДаты:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "хеш-Date")
            case .изменениеСтрокиФормата:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-строки-формата-Date")
            case .изменениеНастроекДаты:
                признаки = ("нечистая", "чтение-состояния-процесса", "изменение-первого-аргумента", "форматирование-Date")
            case .форматированиеДаты:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "форматирование-Date")
            case .изменениеДаты:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-Date")
            case .явныйИнтервалDate, .проверенныйИнтервалDate, .созданиеИнтервала:
                признаки = ("чистая", "нет", "нет", "явный-интервал-Date")
            case .генерацияUUID:
                признаки = ("нечистая", "чтение-системной-случайности", "внешнее", "генерация-UUID")
            case .хешЗначения(let тип):
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "хеш-\(тип)")
            case .явныйUUID:
                признаки = ("чистая", "нет", "нет", "явное-значение-UUID")
            case .парыШаблонаURL:
                признаки = ("чистая", "нет", "нет", "упорядоченные-пары-шаблона-URL")
            case .постоянныйКлючРесурса:
                признаки = ("чистая", "нет", "нет", "постоянный-ключ-ресурса-URL")
            case .значениеМножестваИндексов, .проверкаIndexSet:
                признаки = ("чистая", "нет", "нет", "значение-множества-индексов")
            case .изменениеМножестваИндексов, .проверенноеИзменениеIndexSet:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-множества-индексов")
            case .хешМножестваИндексов:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "хеш-множества-индексов")
            case .хешКлючаРесурса:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "хеш-ключа-ресурса-URL")
            case .настройкиISO8601, .изменениеISO8601:
                признаки = ("нечистая", "чтение-состояния-процесса",
                            self == .изменениеISO8601 ? "изменение-первого-аргумента" : "нет", "настройки-ISO8601")
            case .символФорматаДаты:
                признаки = ("чистая", "нет", "нет", "символ-формата-Date")
            case .хешСимволаФорматаДаты:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "хеш-символа-формата-Date")
            case .хешКодаОшибкиURL:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "хеш-кода-ошибки-URL")
            case .значениеНабораСимволов:
                признаки = ("чистая", "нет", "нет", "значение-набора-символов")
            case .изменениеНабораСимволов:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-набора-символов")
            case .значениеПутиИндексов:
                признаки = ("чистая", "нет", "нет", "значение-пути-индексов")
            case .изменениеПутиИндексов:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-пути-индексов")
            case .хешПутиИндексов:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "хеш-пути-индексов")
            case .перемешиваниеПутиИндексов:
                признаки = ("нечистая", "чтение-системной-случайности", "изменение-первого-аргумента", "перемешивание-пути-индексов")
            case .значениеПеречисленияКалендаря:
                признаки = ("чистая", "нет", "нет", "значение-перечисления-Calendar")
            case .чтениеПоляДаты:
                признаки = ("чистая", "нет", "нет", "чтение-поля-DateComponents")
            case .записьПоляДаты:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "запись-поля-DateComponents")
            case .десятичноеЗначение:
                признаки = ("чистая", "нет", "нет", "десятичное-значение")
            case .изменениеДесятичного:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-десятичного")
            case .данныеЧасовыхПоясов:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "версия-данных-часовых-поясов")
            case .изменениеПоясаКалендаря:
                признаки = ("нечистая", "чтение-состояния-процесса", "изменение-первого-аргумента", "настройки-календаря-процесса")
            case .настройкиКалендаря:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "настройки-календаря-процесса")
            case .словарьШаблонаURL:
                признаки = ("чистая", "нет", "нет", "словарь-шаблона-URL")
            case .значениеКодаОшибкиURL, .проверенныйКодОшибкиURL:
                признаки = ("чистая", "нет", "нет", "значение-кода-ошибки-URL")
            case .значениеКлючаРесурса:
                признаки = ("чистая", "нет", "нет", "значение-ключа-ресурса-URL")
            case .ресурсКомплекта:
                признаки = ("нечистая", "чтение-файловой-системы", "нет", "поиск-ресурса-в-комплекте")
            case .изменениеСвойствURL:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-свойств-ресурса-URL")
            case .системныйКаталогURL:
                признаки = ("нечистая", "условное-чтение-файловой-системы", "нет", "системный-каталог-URL")
            case .чтениеРесурсаURL:
                признаки = ("нечистая", "чтение-файловой-системы", "нет", "чтение-ресурса-URL")
            case .записьРесурсаURL:
                признаки = ("нечистая", "запись-файловой-системы", "изменение-первого-аргумента", "запись-ресурса-URL")
            case .сбросКэшаURL:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "сброс-кэша-URL")
            case .сохранённыеСвойстваРесурса:
                признаки = ("чистая", "нет", "нет", "сохранённые-свойства-ресурса-URL")
            case .компонентыURL:
                признаки = ("чистая", "нет", "нет", "явные-компоненты-URL")
            case .записьКодировкиURL, .записьСхемыURL, .записьПортаURL, .изменениеКомпонентовURL, .схемаURL, .портURL, .кодировкаURL:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-компонентов-URL")
            case .разборURL:
                признаки = ("нечистая", "условное-чтение-файловой-системы", "нет", "разрешение-файловой-ссылки-URL")
            case .рабочийКаталогURL:
                признаки = ("нечистая", "чтение-состояния-процесса", "нет", "рабочий-каталог-URL")
            case .созданиеФайловогоURL:
                признаки = ("нечистая", "условное-чтение-файловой-системы", "нет", "путь-и-база-файлового-URL")
            case .списокПутиURL(let изменяет):
                признаки = ("нечистая", "условное-чтение-файловой-системы",
                            изменяет ? "изменение-первого-аргумента" : "нет",
                            "список-компонентов-пути-URL")
            case .файловыйURL(let изменяет):
                признаки = ("нечистая", "условное-чтение-файловой-системы",
                            изменяет ? "изменение-первого-аргумента" : "нет",
                            "файловый-путь-URL")
            case .путьURL, .изменениеПутиURL:
                признаки = ("нечистая", "условное-чтение-файловой-системы",
                            self == .изменениеПутиURL ? "изменение-первого-аргумента" : "нет",
                            "явная-подсказка-каталога-URL")
            case .часы:
                признаки = ("нечистая", "чтение-часов", "внешнее", "текущее-время-Date")
            case .байтыData:
                признаки = ("чистая", "нет", "нет", "структура-байтов-Data")
            case .индексыData:
                признаки = ("чистая", "нет", "нет", "границы-индекса-Data")
            case .изменениеПоИндексуData:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-байтов-Data")
            case .смещениеData:
                признаки = ("чистая", "нет", "нет", "границы-смещения-Data")
            case .изменениеData:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "изменение-байтов-Data")
            case .удалениеData:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "границы-удаления-байтов-Data")
            case .шагИтератораData:
                признаки = ("нечистая", "нет", "изменение-первого-аргумента", "шаг-итератора-Data")
            case .контекстПроцесса:
                признаки = ("нечистая", "чтение-состояния-процесса", "внешнее", "контекст-процесса-Glibc")
            case .размерСтраницы:
                признаки = ("нечистая", "чтение-конфигурации-системы", "внешнее", "размер-страницы-Glibc")
            }
            return ["чистота": признаки.0, "вводВывод": признаки.1,
                    "состояние": признаки.2, "основание": признаки.3]
        }

        private struct Правило: Sendable {
            let тип: String
            let выражение: String
            let изменяет: Bool
            let эффект: Эффект
        }

        private static let правила: [String: Правило] = {
            var таблица: [String: Правило] = [:]
            func задать(_ имя: String, _ тип: String, _ выражение: String, _ эффект: Эффект, изменяет: Bool = false) {
                таблица[имя] = Правило(тип: тип, выражение: выражение,
                                       изменяет: изменяет, эффект: эффект)
            }
            let символыДаты: [(String, [String])] = [
                ("Date.ComponentsFormatStyle.Field", ["day", "hour", "minute", "month", "second", "week", "year"]),
                ("Date.FormatStyle.Symbol.CyclicYear", ["abbreviated", "narrow", "omitted", "wide"]),
                ("Date.FormatStyle.Symbol.Day", ["defaultDigits", "omitted", "ordinalOfDayInMonth", "twoDigits"]),
                ("Date.FormatStyle.Symbol.DayOfYear", ["defaultDigits", "omitted", "threeDigits", "twoDigits"]),
                ("Date.FormatStyle.Symbol.DayPeriod", ["omitted"]),
                ("Date.FormatStyle.Symbol.DayPeriod.Width", ["abbreviated", "narrow", "wide"]),
                ("Date.FormatStyle.Symbol.Era", ["abbreviated", "narrow", "omitted", "wide"]),
                ("Date.FormatStyle.Symbol.Hour", ["omitted"]),
                ("Date.FormatStyle.Symbol.Hour.AMPMStyle", ["abbreviated", "narrow", "omitted", "wide"]),
                ("Date.FormatStyle.Symbol.Minute", ["defaultDigits", "omitted", "twoDigits"]),
                ("Date.FormatStyle.Symbol.Month", ["abbreviated", "defaultDigits", "narrow", "omitted", "twoDigits", "wide"]),
                ("Date.FormatStyle.Symbol.Quarter", ["abbreviated", "narrow", "omitted", "oneDigit", "twoDigits", "wide"]),
                ("Date.FormatStyle.Symbol.Second", ["defaultDigits", "omitted", "twoDigits"]),
                ("Date.FormatStyle.Symbol.SecondFraction", ["omitted"]),
                ("Date.FormatStyle.Symbol.StandaloneMonth", ["abbreviated", "defaultDigits", "narrow", "twoDigits", "wide"]),
                ("Date.FormatStyle.Symbol.StandaloneQuarter", ["abbreviated", "narrow", "oneDigit", "twoDigits", "wide"]),
                ("Date.FormatStyle.Symbol.StandaloneWeekday", ["abbreviated", "narrow", "oneDigit", "short", "wide"]),
                ("Date.FormatStyle.Symbol.TimeZone", ["exemplarLocation", "genericLocation", "omitted"]),
                ("Date.FormatStyle.Symbol.TimeZone.Width", ["long", "short"]),
                ("Date.FormatStyle.Symbol.VerbatimHour.Clock", ["twelveHour", "twentyFourHour"]),
                ("Date.FormatStyle.Symbol.VerbatimHour.HourCycle", ["oneBased", "zeroBased"]),
                ("Date.FormatStyle.Symbol.Week", ["defaultDigits", "omitted", "twoDigits", "weekOfMonth"]),
                ("Date.FormatStyle.Symbol.Weekday", ["abbreviated", "narrow", "omitted", "oneDigit", "short", "twoDigits", "wide"]),
                ("Date.FormatStyle.Symbol.Year", ["defaultDigits", "omitted", "twoDigits"]),
                ("Date.FormatStyle.Symbol.YearForWeekOfYear", ["defaultDigits", "omitted", "twoDigits"]),
                ("Date.RelativeFormatStyle.Presentation", ["named", "numeric"]),
                ("Date.RelativeFormatStyle.UnitsStyle", ["abbreviated", "narrow", "spellOut", "wide"])
            ]
            func описатьСимвол(_ тип: String, _ поля: [String], знаки: [String]) {
                for поле in поля {
                    задать("Foundation.\(тип).\(поле)()", тип,
                           "{ \(тип).\(поле) } as @Sendable () -> \(тип)", .символФорматаДаты)
                }
                for знак in знаки {
                    задать("Foundation.\(тип).\(знак)(\(тип),\(тип))", "Bool",
                           "{ $0 \(знак) $1 } as @Sendable (\(тип), \(тип)) -> Bool", .символФорматаДаты)
                }
                задать("Foundation.\(тип).hashValue(\(тип))", "Int",
                       "{ $0.hashValue } as @Sendable (\(тип)) -> Int", .хешСимволаФорматаДаты)
            }
            for (тип, поля) in символыДаты {
                описатьСимвол(тип, поля, знаки: ["==", "!="])
            }
            let формат = "Date.FormatStyle"
            let час = "\(формат).Symbol.VerbatimHour"
            описатьСимвол("\(формат).DateStyle", ["abbreviated", "complete", "long", "numeric", "omitted"], знаки: ["==", "!="])
            описатьСимвол("\(формат).TimeStyle", ["complete", "omitted", "shortened", "standard"], знаки: ["==", "!="])
            описатьСимвол(час, [], знаки: ["==", "!="])
            for поле in ["defaultDigits", "twoDigits"] {
                задать("Foundation.\(час).\(поле)(clock:\(час).Clock,hourCycle:\(час).HourCycle)", час,
                       "{ \(час).\(поле)(clock: $0, hourCycle: $1) } as @Sendable (\(час).Clock, \(час).HourCycle) -> \(час)", .символФорматаДаты)
            }
            let дословный = "Date.VerbatimFormatStyle"
            let опорный = "Date.AnchoredRelativeFormatStyle"
            let относительный = "Date.RelativeFormatStyle"
            let интервальный = "Date.IntervalFormatStyle"
            let разбор = "Date.ParseStrategy"
            let строка = "Date.FormatString"
            let вставка = "\(строка).StringInterpolation"
            let стили = [формат, "\(формат).Attributed", дословный, "\(дословный).Attributed", опорный]
            for тип in стили + [относительный, интервальный, разбор, "Date.ComponentsFormatStyle"] {
                let имя = "Foundation.\(тип)"
                for знак in ["==", "!="] {
                    задать("\(имя).\(знак)(\(тип),\(тип))", "Bool",
                           "{ $0 \(знак) $1 } as @Sendable (\(тип), \(тип)) -> Bool", .форматированиеДаты)
                }
                задать("\(имя).hashValue(\(тип))", "Int", "{ $0.hashValue } as @Sendable (\(тип)) -> Int", .хешСимволаФорматаДаты)
            }
            for тип in стили {
                let имя = "Foundation.\(тип)"
                for метод in ["input", "discreteInput"] {
                    for метка in ["before", "after"] {
                        задать("\(имя).\(метод)(\(тип),\(метка):Date)", "Date?",
                               "{ $0.\(метод)(\(метка): $1) } as @Sendable (\(тип), Date) -> Date?", .форматированиеДаты)
                    }
                }
            }
            for тип in стили + [относительный, интервальный] {
                func вызов(_ поле: String, _ вход: String, _ выход: String, _ эффект: Эффект = .форматированиеДаты) {
                    задать("Foundation.\(тип).\(поле)(\(тип),\(вход))", выход,
                           "{ $0.\(поле)($1) } as @Sendable (\(тип), \(вход)) -> \(выход)", эффект)
                }
                вызов("locale", "Locale", тип)
                if тип != интервальный {
                    вызов("format", "Date", тип.hasSuffix(".Attributed") ? "AttributedString" : "String",
                          тип == относительный ? .часы : .форматированиеДаты)
                }
                if тип == формат || тип == "\(формат).Attributed" {
                    for поле in ["day", "dayOfYear", "era", "hour", "minute", "month", "quarter", "second", "secondFraction",
                                 "timeZone", "week", "weekday", "year"] {
                        вызов(поле, "\(формат).Symbol.\(поле.prefix(1).uppercased())\(поле.dropFirst())", тип)
                    }
                }
            }
            let контекст = "FormatStyleCapitalizationContext"
            let календарь = ("calendar", "Calendar")
            let зона = ("timeZone", "TimeZone")
            let локаль = ("locale", "Locale")
            let контекстПоля = ("capitalizationContext", контекст)
            let оформление = [календарь, локаль, контекстПоля]
            func свойства(_ тип: String, _ поля: [(String, String)]) {
                for (поле, выход) in поля {
                    задать("Foundation.\(тип).\(поле)(\(тип))", выход,
                           "{ $0.\(поле) } as @Sendable (\(тип)) -> \(выход)", .форматированиеДаты)
                }
            }
            свойства(формат, оформление + [зона, ("attributedStyle", "\(формат).Attributed"), ("parseStrategy", формат)])
            свойства(дословный, [календарь, зона, ("locale", "Locale?"), ("attributedStyle", "\(дословный).Attributed"), ("parseStrategy", разбор)])
            свойства(опорный, оформление + [("anchor", "Date")])
            свойства(интервальный, [календарь, зона, локаль])
            свойства(разбор, [календарь, зона, ("locale", "Locale?"), ("format", "String"), ("isLenient", "Bool"), ("twoDigitStartDate", "Date")])
            let представление = [("presentation", "\(относительный).Presentation"), ("unitsStyle", "\(относительный).UnitsStyle")]
            свойства(относительный, оформление + представление)
            for (поле, вход) in оформление {
                задать("Foundation.\(опорный).\(поле)(\(опорный),\(вход)) set", "Void",
                       "{ $0.\(поле) = $1 } as @Sendable (inout \(опорный), \(вход)) -> Void", .изменениеНастроекДаты, изменяет: true)
            }
            for (тип, поле) in [(формат, "dateTime"), (интервальный, "interval")] {
                задать("Foundation.\(тип).\(поле)()", тип, "{ \(тип).\(поле) } as @Sendable () -> \(тип)", .форматированиеДаты)
            }
            for поле in ["day", "minute", "second", "year"] {
                задать("Foundation.\(интервальный).\(поле)(\(интервальный))", интервальный,
                       "{ $0.\(поле)() } as @Sendable (\(интервальный)) -> \(интервальный)", .форматированиеДаты)
            }
            for тип in [формат, разбор] {
                задать("Foundation.\(тип).parse(\(тип),String) throws", "Date",
                       "{ try $0.parse($1) } as @Sendable (\(тип), String) throws -> Date", .форматированиеДаты)
            }
            func создание(_ тип: String, _ метод: String, _ поля: [(String, String)], _ эффект: Эффект = .форматированиеДаты) {
                let ключ = поля.map { ($0.0.isEmpty ? "" : $0.0 + ":") + $0.1 }.joined(separator: ",")
                let вход = поля.map { $0.1 }.joined(separator: ", ")
                let значения = поля.enumerated().map { номер, поле in
                    (поле.0.isEmpty ? "" : поле.0 + ": ") + "$\(номер)"
                }.joined(separator: ", ")
                let вызов = метод == "init" ? тип : "\(тип).\(метод)"
                задать("Foundation.\(тип).\(метод)(\(ключ))", тип,
                       "{ \(вызов)(\(значения)) } as @Sendable (\(вход)) -> \(тип)", эффект)
            }
            let дата = "\(формат).DateStyle"
            let время = "\(формат).TimeStyle"
            let параметры = [локаль, зона, ("calendar", "Calendar?")]
            let шаблон = ("format", строка)
            let язык = ("locale", "Locale?")
            let началоВека = ("twoDigitStartDate", "Date")
            создание(формат, "init", [("date", дата + "?"), ("time", время + "?"), локаль, календарь, зона, контекстПоля])
            создание(относительный, "init", представление + [локаль, календарь, контекстПоля])
            создание(относительный, "relative", представление)
            создание(дословный, "init", [шаблон, язык, зона, календарь])
            создание(дословный, "verbatim", [("", строка), язык, зона, календарь])
            создание(разбор, "date", [("", дата)] + параметры)
            создание(разбор, "date", [шаблон] + параметры + [началоВека])
            создание(разбор, "dateTime", [("date", дата), ("time", время)] + параметры)
            создание(разбор, "fixed", [шаблон, зона, язык])
            создание(разбор, "init", [шаблон, язык, зона, календарь, ("isLenient", "Bool"), началоВека])
            описатьСимвол(строка, [], знаки: ["==", "!="])
            создание(строка, "init", [("stringLiteral", "String")], .символФорматаДаты)
            создание(строка, "init", [("stringInterpolation", вставка)], .символФорматаДаты)
            создание(вставка, "init", [("literalCapacity", "Int"), ("interpolationCount", "Int")], .символФорматаДаты)
            for поле in ["String", "CyclicYear", "Day", "DayOfYear", "DayPeriod", "Era", "Minute", "Month", "Quarter",
                         "Second", "SecondFraction", "StandaloneMonth", "StandaloneQuarter", "StandaloneWeekday",
                         "TimeZone", "VerbatimHour", "Week", "Weekday", "Year", "YearForWeekOfYear"] {
                let литерал = поле == "String"
                let вход = литерал ? поле : "\(формат).Symbol.\(поле)"
                let метод = литерал ? "appendLiteral" : "appendInterpolation"
                let имя = поле == "VerbatimHour" ? "hour" : поле.prefix(1).lowercased() + поле.dropFirst()
                let метка = литерал ? "" : имя + ": "
                задать("Foundation.\(вставка).\(метод)(\(вставка),\(вход)) mutating", "Void",
                       "{ $0.\(метод)(\(метка)$1) } as @Sendable (inout \(вставка), \(вход)) -> Void", .изменениеСтрокиФормата, изменяет: true)
            }
            let стиль = "Date.ISO8601FormatStyle"
            func правилоISO(_ ключ: String, _ тип: String, _ входы: String, _ тело: String,
                            _ эффект: Эффект = .настройкиISO8601) {
                let разбор = ключ.hasSuffix(" throws")
                let форма = разбор ? " throws" : ""
                задать("Foundation.\(стиль).\(ключ)", тип, "{ \(тело) } as @Sendable (\(входы))\(форма) -> \(тип)",
                       эффект, изменяет: эффект == .изменениеISO8601)
            }
            let разделители = [("dateSeparator", ["dash", "omitted"]), ("dateTimeSeparator", ["space", "standard"]),
                               ("timeSeparator", ["colon", "omitted"]), ("timeZoneSeparator", ["colon", "omitted"])]
            let поляISO = разделители.map { ($0.0, стиль + "." + $0.0.prefix(1).uppercased() + $0.0.dropFirst()) }
            for ((поле, тип), (_, значения)) in zip(поляISO, разделители) {
                описатьСимвол(тип, значения, знаки: ["!="])
                задать("Foundation.\(тип).init(rawValue:String)", тип + "?",
                       "{ \(тип)(rawValue: $0) } as @Sendable (String) -> \(тип)?", .символФорматаДаты)
                задать("Foundation.\(тип).rawValue(\(тип))", "String",
                       "{ $0.rawValue } as @Sendable (\(тип)) -> String", .символФорматаДаты)
                правилоISO("\(поле)(\(стиль))", тип, стиль, "$0.\(поле)", .символФорматаДаты)
                правилоISO("\(поле)(\(стиль),\(тип))", стиль, стиль + ", " + тип, "$0.\(поле)($1)")
            }
            for знак in ["==", "!="] {
                правилоISO("\(знак)(\(стиль),\(стиль))", "Bool", "\(стиль), \(стиль)", "$0 \(знак) $1")
            }
            правилоISO("hashValue(\(стиль))", "Int", стиль, "$0.hashValue", .хешСимволаФорматаДаты)
            правилоISO("includingFractionalSeconds(\(стиль))", "Bool", стиль, "$0.includingFractionalSeconds", .символФорматаДаты)
            правилоISO("format(\(стиль),Date)", "String", стиль + ", Date", "$0.format($1)", .данныеЧасовыхПоясов)
            правилоISO("parse(\(стиль),String) throws", "Date", стиль + ", String", "try $0.parse($1)", .данныеЧасовыхПоясов)
            правилоISO("parseStrategy(\(стиль))", стиль, стиль, "$0.parseStrategy")
            правилоISO("timeZone(\(стиль))", "TimeZone", стиль, "$0.timeZone")
            правилоISO("timeZone(\(стиль),TimeZone) set", "Void", "inout \(стиль), TimeZone", "$0.timeZone = $1", .изменениеISO8601)
            правилоISO("timeZone(\(стиль),\(стиль).TimeZoneSeparator)", стиль, "\(стиль), \(стиль).TimeZoneSeparator", "$0.timeZone(separator: $1)")
            правилоISO("time(\(стиль),Bool)", стиль, стиль + ", Bool", "$0.time(includingFractionalSeconds: $1)")
            правилоISO("locale(\(стиль),Locale)", стиль, стиль + ", Locale", "$0.locale($1)")
            for метод in ["day", "month", "year", "weekOfYear"] {
                правилоISO("\(метод)(\(стиль))", стиль, стиль, "$0.\(метод)()")
            }
            правилоISO("iso8601()", стиль, "", стиль + ".iso8601")
            let доли = ("includingFractionalSeconds", "Bool")
            let датаISO = Array(поляISO.prefix(2))
            let конструкторыISO: [(String, [(String, String)])] = [
                ("init", поляISO + [доли, зона]), ("init", датаISO + [зона]),
                ("iso8601", [зона, доли] + датаISO + [поляISO[2]]),
                ("iso8601Date", [зона, поляISO[0]]), ("iso8601WithTimeZone", [доли] + поляISO)
            ]
            for (имя, параметры) in конструкторыISO {
                let ключ = параметры.map { $0.0 + ":" + $0.1 }.joined(separator: ",")
                let типы = параметры.map { $0.1 }.joined(separator: ", ")
                let значения = параметры.enumerated().map { "\($0.element.0): $\($0.offset)" }.joined(separator: ", ")
                let функция = имя == "init" ? стиль : стиль + "." + имя
                правилоISO("\(имя)(\(ключ))", стиль, типы, "\(функция)(\(значения))")
            }
            let символ = "Date.FormatStyle.Symbol."
            let фабрики: [(String, String, String, [String])] = [
                ("Day", "Int", "minimumLength", ["julianModified"]),
                ("DayPeriod", символ + "DayPeriod.Width", "", ["conversational", "standard", "with12s"]),
                ("Hour", символ + "Hour.AMPMStyle", "amPM",
                 ["conversationalDefaultDigits", "conversationalTwoDigits", "defaultDigits", "twoDigits"]),
                ("SecondFraction", "Int", "", ["fractional", "milliseconds"]),
                ("TimeZone", символ + "TimeZone.Width", "", ["genericName", "identifier", "iso8601", "localizedGMT", "specificName"]),
                ("Year", "Int", "minimumLength", ["extended", "relatedGregorian"]),
                ("Year", "Int", "", ["padded"]),
                ("YearForWeekOfYear", "Int", "", ["padded"])
            ]
            for (владелец, вход, метка, методы) in фабрики {
                let тип = символ + владелец
                let подпись = метка.isEmpty ? вход : метка + ":" + вход
                let аргумент = метка.isEmpty ? "$0" : метка + ": $0"
                for метод in методы {
                    задать("Foundation.\(тип).\(метод)(\(подпись))", тип,
                           "{ \(тип).\(метод)(\(аргумент)) } as @Sendable (\(вход)) -> \(тип)", .символФорматаДаты)
                }
            }
            let поляДаты = ["era", "year", "month", "day", "dayOfYear", "hour", "minute", "second",
                            "nanosecond", "weekday", "weekdayOrdinal", "quarter", "weekOfMonth",
                            "weekOfYear", "yearForWeekOfYear", "isLeapMonth"]
            let календари = ["bangla", "buddhist", "chinese", "coptic", "dangi", "ethiopicAmeteAlem",
                             "ethiopicAmeteMihret", "gregorian", "gujarati", "hebrew", "indian", "islamic",
                             "islamicCivil", "islamicTabular", "islamicUmmAlQura", "iso8601", "japanese",
                             "kannada", "malayalam", "marathi", "odia", "persian", "republicOfChina",
                             "tamil", "telugu", "vietnamese", "vikram"]
            let компоненты = поляДаты + ["calendar", "timeZone", "isRepeatedDay"]
            for (тип, значения) in [("Calendar.Component", компоненты), ("Calendar.Identifier", календари)] {
                for значение in значения {
                    задать("Foundation.\(тип).\(значение)()", тип,
                           "{ \(тип).\(значение) } as @Sendable () -> \(тип)", .значениеПеречисленияКалендаря)
                }
                for знак in ["==", "!="] {
                    задать("Foundation.\(тип).\(знак)(\(тип),\(тип))", "Bool",
                           "{ $0 \(знак) $1 } as @Sendable (\(тип), \(тип)) -> Bool", .значениеПеречисленияКалендаря)
                }
            }
            for поле in поляДаты {
                let тип = поле == "isLeapMonth" ? "Bool?" : "Int?"
                let имя = "Foundation.DateComponents.\(поле)"
                задать(имя + "(DateComponents)", тип,
                       "{ $0.\(поле) } as @Sendable (DateComponents) -> \(тип)", .чтениеПоляДаты)
                задать(имя + "(DateComponents,\(тип)) set", "Void",
                       "{ $0.\(поле) = $1 } as @Sendable (inout DateComponents, \(тип)) -> Void",
                       .записьПоляДаты, изменяет: true)
            }
            let путь = "Foundation.IndexPath."
            задать(путь + "init()", "IndexPath",
                   "{ IndexPath() } as @Sendable () -> IndexPath", .значениеПутиИндексов)
            for (метка, тип) in [("index", "IndexPath.Element"), ("indexes", "Array<IndexPath.Element>")] {
                задать(путь + "init(\(метка):\(тип))", "IndexPath",
                       "{ IndexPath(\(метка): $0) } as @Sendable (\(тип)) -> IndexPath", .значениеПутиИндексов)
            }
            for (знаки, тип) in [(["+"], "IndexPath"), (["!=", "==", "<", "<=", ">", ">="], "Bool")] {
                for знак in знаки {
                    задать(путь + "\(знак)(IndexPath,IndexPath)", тип,
                           "{ $0 \(знак) $1 } as @Sendable (IndexPath, IndexPath) -> \(тип)", .значениеПутиИндексов)
                }
            }
            for (поле, тип) in [("count", "Int"), ("underestimatedCount", "Int"), ("isEmpty", "Bool")] {
                задать(путь + "\(поле)(IndexPath)", тип,
                       "{ $0.\(поле) } as @Sendable (IndexPath) -> \(тип)", .значениеПутиИндексов)
            }
            задать(путь + "dropLast(IndexPath)", "IndexPath",
                   "{ $0.dropLast() } as @Sendable (IndexPath) -> IndexPath", .значениеПутиИндексов)
            for тип in ["Array<IndexPath.Element>", "IndexPath", "IndexPath.Element"] {
                задать(путь + "appending(IndexPath,\(тип))", "IndexPath",
                       "{ $0.appending($1) } as @Sendable (IndexPath, \(тип)) -> IndexPath", .значениеПутиИндексов)
                задать(путь + "append(IndexPath,\(тип)) mutating", "Void",
                       "{ $0.append($1) } as @Sendable (inout IndexPath, \(тип)) -> Void",
                       .изменениеПутиИндексов, изменяет: true)
            }
            задать(путь + "+=(IndexPath,IndexPath) mutating", "Void",
                   "{ $0 += $1 } as @Sendable (inout IndexPath, IndexPath) -> Void",
                   .изменениеПутиИндексов, изменяет: true)
            for метод in ["removeFirst", "removeLast"] {
                задать(путь + "\(метод)(IndexPath,Int) mutating", "Void",
                       "{ $0.\(метод)($1) } as @Sendable (inout IndexPath, Int) -> Void",
                       .изменениеПутиИндексов, изменяет: true)
            }
            for метод in ["reverse", "sort"] {
                задать(путь + "\(метод)(IndexPath) mutating", "Void",
                       "{ $0.\(метод)() } as @Sendable (inout IndexPath) -> Void",
                       .изменениеПутиИндексов, изменяет: true)
            }

            задать(путь + "compare(IndexPath,IndexPath)", "ComparisonResult",
                   "{ $0.compare($1) } as @Sendable (IndexPath, IndexPath) -> ComparisonResult", .значениеПутиИндексов)
            for поле in ["description", "debugDescription"] {
                задать(путь + "\(поле)(IndexPath)", "String",
                       "{ $0.\(поле) } as @Sendable (IndexPath) -> String", .значениеПутиИндексов)
            }
            задать(путь + "hashValue(IndexPath)", "Int",
                   "{ $0.hashValue } as @Sendable (IndexPath) -> Int", .хешПутиИндексов)
            задать(путь + "shuffle(IndexPath) mutating", "Void",
                   "{ $0.shuffle() } as @Sendable (inout IndexPath) -> Void", .перемешиваниеПутиИндексов, изменяет: true)
            let decimal = "Foundation.Decimal."
            задать(decimal + "init()", "Decimal", "{ Decimal() } as @Sendable () -> Decimal", .десятичноеЗначение)
            for тип in ["Int", "Int64", "UInt64"] {
                задать(decimal + "init(\(тип))", "Decimal",
                       "{ Decimal($0) } as @Sendable (\(тип)) -> Decimal", .десятичноеЗначение)
            }
            for знак in ["+", "-"] {
                задать(decimal + "\(знак)(Decimal)", "Decimal",
                       "{ \(знак)$0 } as @Sendable (Decimal) -> Decimal", .десятичноеЗначение)
            }
            for (знаки, тип) in [(["+", "-", "*", "/"], "Decimal"), (["!=", "==", "<", "<=", ">", ">="], "Bool")] {
                for знак in знаки {
                    задать(decimal + "\(знак)(Decimal,Decimal)", тип,
                           "{ $0 \(знак) $1 } as @Sendable (Decimal, Decimal) -> \(тип)", .десятичноеЗначение)
                }
            }
            for (имя, метка, тип) in [
                ("advanced", "by: ", "Decimal"), ("distance", "to: ", "Decimal"),
                ("isEqual", "to: ", "Bool"), ("isLess", "than: ", "Bool"), ("isLessThanOrEqualTo", "", "Bool")
            ] {
                задать(decimal + "\(имя)(Decimal,Decimal)", тип,
                       "{ $0.\(имя)(\(метка)$1) } as @Sendable (Decimal, Decimal) -> \(тип)", .десятичноеЗначение)
            }
            for (имена, тип) in [(["magnitude"], "Decimal"), (["exponent"], "Int"), (["description"], "String"),
                                 (["isFinite", "isNaN", "isSignMinus", "isZero"], "Bool")] {
                for имя in имена {
                    задать(decimal + "\(имя)(Decimal)", тип,
                           "{ $0.\(имя) } as @Sendable (Decimal) -> \(тип)", .десятичноеЗначение)
                }
            }
            for знак in ["+=", "-=", "*=", "/="] {
                задать(decimal + "\(знак)(Decimal,Decimal) mutating", "Void",
                       "{ $0 \(знак) $1 } as @Sendable (inout Decimal, Decimal) -> Void",
                       .изменениеДесятичного, изменяет: true)
            }
            задать(decimal + "negate(Decimal) mutating", "Void",
                   "{ $0.negate() } as @Sendable (inout Decimal) -> Void", .изменениеДесятичного, изменяет: true)

            // Проверенные статические константы из общего выпуска Foundation.
            let постоянныеКлючиРесурса = [
                "addedToDirectoryDateKey", "attributeModificationDateKey", "canonicalPathKey",
                "contentAccessDateKey", "contentModificationDateKey", "creationDateKey",
                "customIconKey", "documentIdentifierKey", "effectiveIconKey",
                "fileAllocatedSizeKey", "fileResourceIdentifierKey", "fileResourceTypeKey",
                "fileSecurityKey", "fileSizeKey", "generationIdentifierKey",
                "hasHiddenExtensionKey", "isAliasFileKey", "isApplicationKey",
                "isDirectoryKey", "isExcludedFromBackupKey", "isExecutableKey",
                "isHiddenKey", "isMountTriggerKey", "isPackageKey",
                "isReadableKey", "isRegularFileKey", "isSymbolicLinkKey",
                "isSystemImmutableKey", "isUbiquitousItemKey", "isUserImmutableKey",
                "isVolumeKey", "isWritableKey", "keysOfUnsetValuesKey",
                "labelColorKey", "labelNumberKey", "linkCountKey",
                "localizedLabelKey", "localizedNameKey", "localizedTypeDescriptionKey",
                "nameKey", "parentDirectoryURLKey", "pathKey",
                "preferredIOBlockSizeKey", "totalFileAllocatedSizeKey", "totalFileSizeKey",
                "ubiquitousItemContainerDisplayNameKey", "ubiquitousItemDownloadRequestedKey", "ubiquitousItemDownloadingErrorKey",
                "ubiquitousItemDownloadingStatusKey", "ubiquitousItemHasUnresolvedConflictsKey", "ubiquitousItemIsDownloadingKey",
                "ubiquitousItemIsUploadedKey", "ubiquitousItemIsUploadingKey", "ubiquitousItemUploadingErrorKey",
                "volumeAvailableCapacityKey", "volumeCreationDateKey", "volumeIdentifierKey",
                "volumeIsAutomountedKey", "volumeIsBrowsableKey", "volumeIsEjectableKey",
                "volumeIsEncryptedKey", "volumeIsInternalKey", "volumeIsJournalingKey",
                "volumeIsLocalKey", "volumeIsReadOnlyKey", "volumeIsRemovableKey",
                "volumeIsRootFileSystemKey", "volumeLocalizedFormatDescriptionKey", "volumeLocalizedNameKey",
                "volumeMaximumFileSizeKey", "volumeNameKey", "volumeResourceCountKey",
                "volumeSupportsAdvisoryFileLockingKey", "volumeSupportsCasePreservedNamesKey", "volumeSupportsCaseSensitiveNamesKey",
                "volumeSupportsCompressionKey", "volumeSupportsExclusiveRenamingKey", "volumeSupportsExtendedSecurityKey",
                "volumeSupportsFileCloningKey", "volumeSupportsHardLinksKey", "volumeSupportsJournalingKey",
                "volumeSupportsPersistentIDsKey", "volumeSupportsRenamingKey", "volumeSupportsRootDirectoryDatesKey",
                "volumeSupportsSparseFilesKey", "volumeSupportsSwapRenamingKey", "volumeSupportsSymbolicLinksKey",
                "volumeSupportsVolumeSizesKey", "volumeSupportsZeroRunsKey", "volumeTotalCapacityKey",
                "volumeURLForRemountingKey", "volumeURLKey", "volumeUUIDStringKey"
            ]
            for ключ in постоянныеКлючиРесурса {
                задать("Foundation.URLResourceKey.\(ключ)()", "URLResourceKey",
                       "{ URLResourceKey.\(ключ) } as @Sendable () -> URLResourceKey", .постоянныйКлючРесурса)
            }
            задать("Foundation.IndexSet.init()", "IndexSet",
                   "{ IndexSet() } as @Sendable () -> IndexSet", .значениеМножестваИндексов)
            let свойстваIndexSet = [
                ("count", "Int"), ("underestimatedCount", "Int"), ("isEmpty", "Bool"),
                ("first", "IndexSet.Element?"), ("last", "IndexSet.Element?"),
                ("description", "String"), ("debugDescription", "String"), ("rangeView", "IndexSet.RangeView")
            ]
            let свойстваДиапазонов = [
                ("count", "Int"), ("underestimatedCount", "Int"), ("isEmpty", "Bool"),
                ("startIndex", "IndexSet.RangeView.Index"), ("endIndex", "IndexSet.RangeView.Index")
            ]
            for (владелец, свойства) in [("IndexSet", свойстваIndexSet), ("IndexSet.RangeView", свойстваДиапазонов)] {
                for (поле, тип) in свойства {
                    задать("Foundation.\(владелец).\(поле)(\(владелец))", тип,
                           "{ $0.\(поле) } as @Sendable (\(владелец)) -> \(тип)", .значениеМножестваИндексов)
                }
                for знак in ["==", "!="] {
                    задать("Foundation.\(владелец).\(знак)(\(владелец),\(владелец))", "Bool",
                           "{ $0 \(знак) $1 } as @Sendable (\(владелец), \(владелец)) -> Bool", .значениеМножестваИндексов)
                }
            }
            for метод in ["intersection", "union", "subtracting", "symmetricDifference"] {
                задать("Foundation.IndexSet.\(метод)(IndexSet,IndexSet)", "IndexSet",
                       "{ $0.\(метод)($1) } as @Sendable (IndexSet, IndexSet) -> IndexSet", .значениеМножестваИндексов)
            }
            for метод in ["isDisjoint", "isSubset", "isSuperset", "isStrictSubset", "isStrictSuperset"] {
                let метка = метод == "isDisjoint" ? "with" : "of"
                задать("Foundation.IndexSet.\(метод)(IndexSet,IndexSet)", "Bool",
                       "{ $0.\(метод)(\(метка): $1) } as @Sendable (IndexSet, IndexSet) -> Bool", .значениеМножестваИндексов)
            }
            задать("Foundation.IndexSet.contains(IndexSet,IndexSet)", "Bool",
                   "{ $0.contains(integersIn: $1) } as @Sendable (IndexSet, IndexSet) -> Bool", .значениеМножестваИндексов)
            задать("Foundation.IndexSet.contains(IndexSet,IndexSet.Element)", "Bool",
                   "{ $0.contains($1) } as @Sendable (IndexSet, IndexSet.Element) -> Bool", .значениеМножестваИндексов)
            for метод in ["integerGreaterThanOrEqualTo", "integerLessThanOrEqualTo"] {
                задать("Foundation.IndexSet.\(метод)(IndexSet,IndexSet.Element)", "IndexSet.Element?",
                       "{ $0.\(метод)($1) } as @Sendable (IndexSet, IndexSet.Element) -> IndexSet.Element?", .значениеМножестваИндексов)
            }
            for метод in ["formIntersection", "formUnion", "formSymmetricDifference", "subtract"] {
                задать("Foundation.IndexSet.\(метод)(IndexSet,IndexSet) mutating", "Void",
                       "{ $0.\(метод)($1) } as @Sendable (inout IndexSet, IndexSet) -> Void",
                       .изменениеМножестваИндексов, изменяет: true)
            }
            задать("Foundation.IndexSet.removeAll(IndexSet) mutating", "Void",
                   "{ $0.removeAll() } as @Sendable (inout IndexSet) -> Void", .изменениеМножестваИндексов, изменяет: true)
            задать("Foundation.IndexSet.hashValue(IndexSet)", "Int",
                   "{ $0.hashValue } as @Sendable (IndexSet) -> Int", .хешМножестваИндексов)
            задать("Foundation.URLResourceKey.hashValue(URLResourceKey)", "Int",
                   "{ $0.hashValue } as @Sendable (URLResourceKey) -> Int", .хешКлючаРесурса)
            задать("Foundation.URLResourceKey.!=(URLResourceKey,URLResourceKey)", "Bool",
                   "{ $0 != $1 } as @Sendable (URLResourceKey, URLResourceKey) -> Bool", .значениеКлючаРесурса)
            задать("Foundation.URLResourceKey.init(String)", "URLResourceKey",
                   "{ URLResourceKey($0) } as @Sendable (String) -> URLResourceKey", .значениеКлючаРесурса)
            задать("Foundation.URLResourceKey.init(rawValue:String)", "URLResourceKey",
                   "{ URLResourceKey(rawValue: $0) } as @Sendable (String) -> URLResourceKey", .значениеКлючаРесурса)
            let ключ = "URL.Template.VariableName", значение = "URL.Template.Value"
            let словарь = "[\(ключ) : \(значение)]"
            задать("FUMA.Dictionary.fromArrays([\(ключ)],[\(значение)]) throws", словарь,
                   #"{ keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = \#(словарь)(); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([\#(ключ)], [\#(значение)]) throws -> \#(словарь)"#,
                   .словарьШаблонаURL)
            задать(КаталогAPI.имяФайловогоЛитерала, "URL",
                   КаталогAPI.кодФайловогоЛитерала("{ URL(fileReferenceLiteralResourceName: $0) } as @Sendable (String) -> URL"),
                   .ресурсКомплекта)
            задать(КаталогAPI.имяПроверенногоКодаURL, "URLError.Code",
                   КаталогAPI.кодПроверенногоКодаURL, .проверенныйКодОшибкиURL)
            задать("Foundation.URLError.Code.hashValue(URLError.Code)", "Int",
                   "{ $0.hashValue } as @Sendable (URLError.Code) -> Int", .хешКодаОшибкиURL)
            for (код, _) in КаталогAPI.кодыОшибокURL {
                задать("Foundation.URLError.Code.\(код)()", "URLError.Code",
                       "{ URLError.Code.\(код) } as @Sendable () -> URLError.Code", .значениеКодаОшибкиURL)
            }
            задать("Foundation.URLError.Code.rawValue(URLError.Code)", "Int",
                   "{ $0.rawValue } as @Sendable (URLError.Code) -> Int", .значениеКодаОшибкиURL)
            задать("Foundation.URLError.Code.!=(URLError.Code,URLError.Code)", "Bool",
                   "{ $0 != $1 } as @Sendable (URLError.Code, URLError.Code) -> Bool", .значениеКодаОшибкиURL)
            задать("Foundation.CharacterSet.init()", "CharacterSet",
                   "{ CharacterSet() } as @Sendable () -> CharacterSet", .значениеНабораСимволов)
            задать("Foundation.CharacterSet.inverted(CharacterSet)", "CharacterSet",
                   "{ $0.inverted } as @Sendable (CharacterSet) -> CharacterSet", .значениеНабораСимволов)
            задать("Foundation.CharacterSet.invert(CharacterSet) mutating", "Void",
                   "{ $0.invert() } as @Sendable (inout CharacterSet) -> Void", .изменениеНабораСимволов, изменяет: true)
            for метод in ["intersection", "union"] {
                задать("Foundation.CharacterSet.\(метод)(CharacterSet,CharacterSet)", "CharacterSet",
                       "{ $0.\(метод)($1) } as @Sendable (CharacterSet, CharacterSet) -> CharacterSet", .значениеНабораСимволов)
            }
            for метод in ["formIntersection", "formUnion"] {
                задать("Foundation.CharacterSet.\(метод)(CharacterSet,CharacterSet) mutating", "Void",
                       "{ $0.\(метод)($1) } as @Sendable (inout CharacterSet, CharacterSet) -> Void",
                       .изменениеНабораСимволов, изменяет: true)
            }
            задать("Foundation.DateComponents.value(DateComponents,Calendar.Component)", "Int?",
                   "{ $0.value(for: $1) } as @Sendable (DateComponents, Calendar.Component) -> Int?", .чтениеПоляДаты)
            задать("Foundation.DateComponents.setValue(DateComponents,Int?,Calendar.Component) mutating", "Void",
                   "{ $0.setValue($1, for: $2) } as @Sendable (inout DateComponents, Int?, Calendar.Component) -> Void",
                   .записьПоляДаты, изменяет: true)

            // Календарь и пояс могут следовать настройкам процесса. По одной сигнатуре
            // нельзя отличить такой аргумент от фиксированного значения.
            задать("Foundation.Calendar.timeZone(Calendar,TimeZone) set", "Void",
                   "{ $0.timeZone = $1 } as @Sendable (inout Calendar, TimeZone) -> Void",
                   .изменениеПоясаКалендаря, изменяет: true)
            for (тип, поле, результат) in [("Calendar", "identifier", "Calendar.Identifier"),
                                            ("Calendar", "timeZone", "TimeZone"),
                                            ("DateComponents", "calendar", "Calendar?"),
                                            ("DateComponents", "timeZone", "TimeZone?")] {
                задать("Foundation.\(тип).\(поле)(\(тип))", результат,
                       "{ $0.\(поле) } as @Sendable (\(тип)) -> \(результат)", .настройкиКалендаря)
            }
            for знак in ["==", "!="] {
                задать("Foundation.DateComponents.\(знак)(DateComponents,DateComponents)", "Bool",
                       "{ $0 \(знак) $1 } as @Sendable (DateComponents, DateComponents) -> Bool", .настройкиКалендаря)
            }
            let меткиДаты = ["calendar", "timeZone", "era", "year", "month", "day", "hour", "minute", "second",
                             "nanosecond", "weekday", "weekdayOrdinal", "quarter", "weekOfMonth", "weekOfYear", "yearForWeekOfYear"]
            let типыДаты = ["Calendar?", "TimeZone?"] + Array(repeating: "Int?", count: меткиДаты.count - 2)
            let параметрыДаты = zip(меткиДаты, типыДаты).map { "\($0):\($1)" }.joined(separator: ",")
            let аргументыДаты = меткиДаты.enumerated().map { "\($1): $\($0)" }.joined(separator: ", ")
            задать("Foundation.DateComponents.init(\(параметрыДаты))", "DateComponents",
                   "{ DateComponents(\(аргументыДаты)) } as @Sendable (\(типыДаты.joined(separator: ", "))) -> DateComponents",
                   .настройкиКалендаря)
            задать("Foundation.DateComponents.date(DateComponents)", "Date?",
                   "{ $0.date } as @Sendable (DateComponents) -> Date?", .данныеЧасовыхПоясов)
            задать("Foundation.DateComponents.isValidDate(DateComponents)", "Bool",
                   "{ $0.isValidDate } as @Sendable (DateComponents) -> Bool", .данныеЧасовыхПоясов)
            задать("Foundation.DateComponents.isValidDate(DateComponents,Calendar)", "Bool",
                   "{ $0.isValidDate(in: $1) } as @Sendable (DateComponents, Calendar) -> Bool", .данныеЧасовыхПоясов)
            задать("Foundation.TimeZone.init(secondsFromGMT:Int)", "TimeZone?",
                   "{ TimeZone(secondsFromGMT: $0) } as @Sendable (Int) -> TimeZone?", .данныеЧасовыхПоясов)
            задать("Foundation.TimeZone.identifier(TimeZone)", "String",
                   "{ $0.identifier } as @Sendable (TimeZone) -> String", .данныеЧасовыхПоясов)
            задать("Foundation.TimeZone.==(TimeZone,TimeZone)", "Bool",
                   "{ $0 == $1 } as @Sendable (TimeZone, TimeZone) -> Bool", .данныеЧасовыхПоясов)
            задать("Foundation.TimeZone.init(identifier:String)", "TimeZone?",
                   "{ TimeZone(identifier: $0) } as @Sendable (String) -> TimeZone?", .данныеЧасовыхПоясов)
            задать("Foundation.TimeZone.secondsFromGMT(TimeZone,Date)", "Int",
                   "{ $0.secondsFromGMT(for: $1) } as @Sendable (TimeZone, Date) -> Int", .данныеЧасовыхПоясов)
            задать("Foundation.TimeZone.isDaylightSavingTime(TimeZone,Date)", "Bool",
                   "{ $0.isDaylightSavingTime(for: $1) } as @Sendable (TimeZone, Date) -> Bool", .данныеЧасовыхПоясов)
            задать("Foundation.Calendar.date(Calendar,Calendar.Component,Int,Date,Bool)", "Date?",
                   "{ $0.date(byAdding: $1, value: $2, to: $3, wrappingComponents: $4) } as @Sendable (Calendar, Calendar.Component, Int, Date, Bool) -> Date?",
                   .данныеЧасовыхПоясов)
            задать("Foundation.Calendar.component(Calendar,Calendar.Component,Date)", "Int",
                   "{ $0.component($1, from: $2) } as @Sendable (Calendar, Calendar.Component, Date) -> Int", .данныеЧасовыхПоясов)
            задать("Foundation.Calendar.isDate(Calendar,Date,Date)", "Bool",
                   "{ $0.isDate($1, inSameDayAs: $2) } as @Sendable (Calendar, Date, Date) -> Bool", .данныеЧасовыхПоясов)
            задать("Foundation.Calendar.init(identifier:Calendar.Identifier)", "Calendar",
                   "{ Calendar(identifier: $0) } as @Sendable (Calendar.Identifier) -> Calendar", .настройкиКалендаря)
            let свойстваРесурса: [(String, [String])] = [
                ("Bool?", [
                    "hasHiddenExtension", "isAliasFile", "isApplication",
                    "isDirectory", "isExcludedFromBackup", "isExecutable",
                    "isHidden", "isMountTrigger", "isPackage",
                    "isReadable", "isRegularFile", "isSymbolicLink",
                    "isSystemImmutable", "isUbiquitousItem", "isUserImmutable",
                    "isVolume", "isWritable", "ubiquitousItemDownloadRequested",
                    "ubiquitousItemHasUnresolvedConflicts", "ubiquitousItemIsDownloading", "ubiquitousItemIsUploaded",
                    "ubiquitousItemIsUploading", "volumeIsAutomounted", "volumeIsBrowsable",
                    "volumeIsEjectable", "volumeIsEncrypted", "volumeIsInternal",
                    "volumeIsJournaling", "volumeIsLocal", "volumeIsReadOnly",
                    "volumeIsRemovable", "volumeIsRootFileSystem", "volumeSupportsAdvisoryFileLocking",
                    "volumeSupportsCasePreservedNames", "volumeSupportsCaseSensitiveNames", "volumeSupportsCompression",
                    "volumeSupportsExtendedSecurity", "volumeSupportsHardLinks", "volumeSupportsJournaling",
                    "volumeSupportsPersistentIDs", "volumeSupportsRenaming", "volumeSupportsRootDirectoryDates",
                    "volumeSupportsSparseFiles", "volumeSupportsSymbolicLinks", "volumeSupportsVolumeSizes",
                    "volumeSupportsZeroRuns"
                ]),
                ("Date?", [
                    "addedToDirectoryDate", "attributeModificationDate", "contentAccessDate",
                    "contentModificationDate", "creationDate", "volumeCreationDate"
                ]),
                ("Int?", [
                    "documentIdentifier", "fileAllocatedSize", "fileSize",
                    "labelNumber", "linkCount", "preferredIOBlockSize",
                    "totalFileAllocatedSize", "totalFileSize", "volumeAvailableCapacity",
                    "volumeMaximumFileSize", "volumeResourceCount", "volumeTotalCapacity"
                ]),
                ("NSError?", [
                    "ubiquitousItemDownloadingError", "ubiquitousItemUploadingError"
                ]),
                ("String?", [
                    "canonicalPath", "localizedLabel", "localizedName",
                    "localizedTypeDescription", "name", "path",
                    "ubiquitousItemContainerDisplayName", "volumeLocalizedFormatDescription", "volumeLocalizedName",
                    "volumeName", "volumeUUIDString"
                ]),
                ("URL?", [
                    "parentDirectory", "volume", "volumeURLForRemounting"
                ]),
                ("URLFileResourceType?", [
                    "fileResourceType"
                ])
            ]
            for (тип, поля) in свойстваРесурса {
                for поле in поля {
                    задать("Foundation.URLResourceValues.\(поле)(URLResourceValues)", тип,
                           "{ $0.\(поле) } as @MainActor @Sendable (URLResourceValues) -> \(тип)", .сохранённыеСвойстваРесурса)
                }
            }
            задать("Foundation.URLResourceValues.init()", "URLResourceValues",
                   "{ URLResourceValues() } as @MainActor @Sendable () -> URLResourceValues", .сохранённыеСвойстваРесурса)
            // Строим точные формы регистрации для встроенных целых. У перегрузки
            // другого типа и даже у одноимённого свойства могут быть свои эффекты.
            func поляПары(_ первое: String, _ типПервого: String, _ второе: String, _ типВторого: String) -> String {
                let пара = "(\(первое): \(типПервого), \(второе): \(типВторого))"
                for (индекс, поле, тип) in [(0, первое, типПервого), (1, второе, типВторого)] {
                    задать("FUMA.Tuple.\(поле)(\(пара))", тип,
                           "{ $0.\(индекс) } as @MainActor @Sendable (\(пара)) -> \(тип)", .арифметика)
                }
                return пара
            }

            for основа in ["Int", "UInt"] {
                for размер in ["", "8", "16", "32", "64", "128"] {
                    let целое = основа + размер
                    let модуль = "UInt" + размер
                    let противоположныйТип = (основа == "Int" ? "UInt" : "Int") + размер
                    let пара = [целое, целое]

                    func чистая(_ имя: String, _ входы: [String], _ выход: String, _ тело: String) {
                        let параметры = входы.joined(separator: ", ")
                        задать("Swift.\(целое).\(имя)", выход,
                               "{ \(тело) } as @Sendable (\(параметры)) -> \(выход)", .арифметика)
                    }

                    for знак in ["+", "-", "*", "/", "%", "&+", "&-", "&*", "&", "|", "^", "&<<", "&>>", "<<", ">>"] {
                        чистая("\(знак)(\(целое),\(целое))", пара, целое, "$0 \(знак) $1")
                    }
                    for знак in ["&=", "|=", "^=", "&<<=", "&>>=", "&+=", "&-=", "&*=", "/=", "%=", "+=", "-=", "*=", "<<=", ">>="] {
                        задать("Swift.\(целое).\(знак)(\(целое),\(целое)) mutating", "Void",
                               "{ $0 \(знак) $1 } as @Sendable (inout \(целое), \(целое)) -> Void",
                               .изменениеЧисла, изменяет: true)
                    }
                    for знак in ["==", "!=", "<", "<=", ">", ">="] {
                        чистая("\(знак)(\(целое),\(целое))", пара, "Bool", "$0 \(знак) $1")
                    }
                    for знак in ["+", "~"] {
                        чистая("\(знак)(\(целое))", [целое], целое, "\(знак)$0")
                    }
                    if основа == "Int" {
                        чистая("-(\(целое))", [целое], целое, "-$0")
                        задать("Swift.\(целое).negate(\(целое)) mutating", "Void",
                               "{ $0.negate() } as @Sendable (inout \(целое)) -> Void", .изменениеЧисла, изменяет: true)
                    }

                    for (поле, тип) in [("min", целое), ("max", целое), ("zero", целое),
                                        ("bitWidth", "Int"), ("isSigned", "Bool")] {
                        чистая("\(поле)()", [], тип, "\(целое).\(поле)")
                    }
                    for поле in ["bitWidth", "leadingZeroBitCount", "nonzeroBitCount", "trailingZeroBitCount"] {
                        чистая("\(поле)(\(целое))", [целое], "Int", "$0.\(поле)")
                    }
                    for поле in ["byteSwapped", "bigEndian", "littleEndian"] {
                        чистая("\(поле)(\(целое))", [целое], целое, "$0.\(поле)")
                    }
                    чистая("init()", [], целое, "\(целое)()")
                    let разбор = "{ guard (2...36).contains($1) else { throw POSIXError(.EINVAL) }; return \(целое)($0, radix: $1) }"
                    задать("Swift.\(целое).init(String,radix:Int)", целое + "?",
                           разбор + " as @Sendable (String, Int) throws -> \(целое)?", .разборЦелого)
                    for ширина in ["", "8", "16", "32", "64", "128"] {
                        for источник in ["Int" + ширина, "UInt" + ширина] {
                            for метка in ["exactly", "clamping", "truncatingIfNeeded"] {
                                let выход = целое + (метка == "exactly" ? "?" : "")
                                чистая("init(\(метка):\(источник))", [источник], выход, "\(целое)(\(метка): $0)")
                            }
                        }
                    }
                    for (метка, тип) in [("bigEndian", целое), ("littleEndian", целое),
                                         ("integerLiteral", целое), ("bitPattern", противоположныйТип)] {
                        чистая("init(\(метка):\(тип))", [тип], целое, "\(целое)(\(метка): $0)")
                    }
                    чистая("magnitude(\(целое))", [целое], модуль, "$0.magnitude")
                    чистая("signum(\(целое))", [целое], целое, "$0.signum()")
                    чистая("description(\(целое))", [целое], "String", "$0.description")
                    чистая("init(String)", ["String"], целое + "?", "\(целое)($0)")
                    чистая("isMultiple(\(целое),\(целое))", пара, "Bool", "$0.isMultiple(of: $1)")
                    // У Strideable есть дополнительные предусловия представимости результата.
                    задать("Swift.\(целое).advanced(\(целое),Int)", целое,
                           "{ $0.advanced(by: $1) } as @Sendable (\(целое), Int) -> \(целое)", .арифметикаИндексов)
                    задать("Swift.\(целое).distance(\(целое),\(целое))", "Int",
                           "{ $0.distance(to: $1) } as @Sendable (\(целое), \(целое)) -> Int", .арифметикаИндексов)

                    let сПереполнением = поляПары("partialValue", целое, "overflow", "Bool")
                    for (основаИмени, метка) in [("adding", ""), ("subtracting", ""), ("multiplied", "by: "),
                                                  ("divided", "by: "), ("remainder", "dividingBy: ")] {
                        let метод = основаИмени + "ReportingOverflow"
                        чистая("\(метод)(\(целое),\(целое))", пара, сПереполнением, "$0.\(метод)(\(метка)$1)")
                    }
                    let произведение = поляПары("high", целое, "low", модуль)
                    чистая("multipliedFullWidth(\(целое),\(целое))", пара, произведение, "$0.multipliedFullWidth(by: $1)")
                    _ = поляПары("quotient", целое, "remainder", целое)
                }
            }
            for тип in ["Double", "Float", "Float16"] {
                for знак in ["+", "-", "*", "/", "==", "!=", "<", "<=", ">", ">="] {
                    let результат = знак.count == 1 && "+-*/".contains(знак) ? тип : "Bool"

                    задать("Swift.\(тип).\(знак)(\(тип),\(тип))", результат,
                           "{ $0 \(знак) $1 } as @Sendable (\(тип), \(тип)) -> \(результат)", .арифметикаВещественных(тип))
                }
                for (имя, результат, вызов) in [
                    ("isFinite", "Bool", "isFinite"), ("isNormal", "Bool", "isNormal"),
                    ("isSubnormal", "Bool", "isSubnormal"), ("isZero", "Bool", "isZero"),
                    ("isNaN", "Bool", "isNaN"),
                    ("magnitude", тип, "magnitude"), ("rounded", тип, "rounded()"),
                    ("squareRoot", тип, "squareRoot()")
                ] {
                    задать("Swift.\(тип).\(имя)(\(тип))", результат,
                           "{ $0.\(вызов) } as @Sendable (\(тип)) -> \(результат)", .арифметикаВещественных(тип))
                }
                задать("Swift.\(тип).rounded(\(тип),FloatingPointRoundingRule)", тип,
                       "{ $0.rounded($1) } as @Sendable (\(тип), FloatingPointRoundingRule) -> \(тип)", .арифметикаВещественных(тип))
        for метод in ["formSquareRoot", "negate", "round"] {
            задать("Swift.\(тип).\(метод)(\(тип)) mutating", "Void",
                   "{ $0.\(метод)() } as @Sendable (inout \(тип)) -> Void", .изменениеВещественного, изменяет: true)
        }
        задать("Swift.\(тип).round(\(тип),FloatingPointRoundingRule) mutating", "Void",
               "{ $0.round($1) } as @Sendable (inout \(тип), FloatingPointRoundingRule) -> Void",
               .изменениеВещественного, изменяет: true)
            }
            for режим in ["awayFromZero", "down", "toNearestOrAwayFromZero", "toNearestOrEven", "towardZero", "up"] {
                задать("Swift.FloatingPointRoundingRule.\(режим)()", "FloatingPointRoundingRule",
                       "{ FloatingPointRoundingRule.\(режим) } as @Sendable () -> FloatingPointRoundingRule", .правилоОкругления)
            }
            задать("Foundation.FileManager.fileExists(FileManager,String)", "Bool",
                   "{ $0.fileExists(atPath: $1) } as @MainActor @Sendable (FileManager, String) -> Bool", .файлы)
            задать("Foundation.FileManager.contentsOfDirectory(FileManager,String) throws", "[String]",
                   "{ try $0.contentsOfDirectory(atPath: $1) } as @MainActor @Sendable (FileManager, String) throws -> [String]", .файлы)
            for модуль in ["Foundation", "FoundationEssentials"] {
                for знак in ["==", "!=", "<", "<=", ">", ">="] {
                    задать("\(модуль).Date.\(знак)(Date,Date)", "Bool",
                           "{ $0 \(знак) $1 } as @Sendable (Date, Date) -> Bool", .явныйИнтервалDate)
                }
                for знак in ["+", "-"] {
                    задать("\(модуль).Date.\(знак)(Date,TimeInterval)", "Date",
                           "{ $0 \(знак) $1 } as @Sendable (Date, TimeInterval) -> Date", .явныйИнтервалDate)
                    задать("\(модуль).Date.\(знак)=(Date,TimeInterval) mutating", "Void",
                           "{ $0 \(знак)= $1 } as @Sendable (inout Date, TimeInterval) -> Void", .изменениеДаты, изменяет: true)
                }
                задать("\(модуль).Date.advanced(Date,TimeInterval)", "Date",
                       "{ $0.advanced(by: $1) } as @Sendable (Date, TimeInterval) -> Date", .явныйИнтервалDate)
                задать("\(модуль).Date.distance(Date,Date)", "TimeInterval",
                       "{ $0.distance(to: $1) } as @Sendable (Date, Date) -> TimeInterval", .явныйИнтервалDate)
                задать("\(модуль).Date.addingTimeInterval(Date,TimeInterval)", "Date", "{ $0.addingTimeInterval($1) } as @Sendable (Date, TimeInterval) -> Date", .явныйИнтервалDate)
                задать("\(модуль).Date.init(timeInterval:TimeInterval,since:Date)", "Date", "{ Date(timeInterval: $0, since: $1) } as @Sendable (TimeInterval, Date) -> Date", .явныйИнтервалDate)
                задать("\(модуль).Date.init(timeIntervalSince1970:TimeInterval)", "Date", "{ Date(timeIntervalSince1970: $0) } as @Sendable (TimeInterval) -> Date", .явныйИнтервалDate)
                задать("\(модуль).Date.init(timeIntervalSinceReferenceDate:TimeInterval)", "Date", "{ Date(timeIntervalSinceReferenceDate: $0) } as @Sendable (TimeInterval) -> Date", .явныйИнтервалDate)
                задать("\(модуль).Date.timeIntervalBetween1970AndReferenceDate()", "Double", "{ Date.timeIntervalBetween1970AndReferenceDate } as @Sendable () -> Double", .явныйИнтервалDate)
                задать("\(модуль).Date.timeIntervalSince(Date,Date)", "TimeInterval", "{ $0.timeIntervalSince($1) } as @Sendable (Date, Date) -> TimeInterval", .явныйИнтервалDate)
                задать("\(модуль).Date.timeIntervalSince1970(Date)", "TimeInterval", "{ $0.timeIntervalSince1970 } as @Sendable (Date) -> TimeInterval", .явныйИнтервалDate)
                задать("\(модуль).Date.timeIntervalSinceReferenceDate(Date)", "TimeInterval", "{ $0.timeIntervalSinceReferenceDate } as @Sendable (Date) -> TimeInterval", .явныйИнтервалDate)
            }
            задать("Foundation.Date.addTimeInterval(Date,TimeInterval) mutating", "Void",
                   "{ $0.addTimeInterval($1) } as @Sendable (inout Date, TimeInterval) -> Void", .изменениеДаты, изменяет: true)
            задать("Foundation.Date.compare(Date,Date)", "ComparisonResult",
                   "{ $0.compare($1) } as @Sendable (Date, Date) -> ComparisonResult", .явныйИнтервалDate)
            for поле in ["distantFuture", "distantPast"] {
                задать("Foundation.Date.\(поле)()", "Date", "{ Date.\(поле) } as @Sendable () -> Date", .явныйИнтервалDate)
            }
            задать("Foundation.Date.hashValue(Date)", "Int", "{ $0.hashValue } as @Sendable (Date) -> Int", .хешДаты)
            for поле in ["description", "debugDescription"] {
                задать("Foundation.Date.\(поле)(Date)", "String", "{ $0.\(поле) } as @Sendable (Date) -> String", .форматированиеДаты)
            }
            задать("Foundation.Date.description(Date,Locale?)", "String",
                   "{ $0.description(with: $1) } as @Sendable (Date, Locale?) -> String", .форматированиеДаты)
            задать("Foundation.Date.formatted(Date)", "String", "{ $0.formatted() } as @Sendable (Date) -> String", .форматированиеДаты)
            задать("Foundation.Date.formatted(Date,Date.FormatStyle.DateStyle,Date.FormatStyle.TimeStyle)", "String",
                   "{ $0.formatted(date: $1, time: $2) } as @Sendable (Date, Date.FormatStyle.DateStyle, Date.FormatStyle.TimeStyle) -> String", .форматированиеДаты)
            задать("Foundation.Date.ISO8601Format(Date,Date.ISO8601FormatStyle)", "String",
                   "{ $0.ISO8601Format($1) } as @Sendable (Date, Date.ISO8601FormatStyle) -> String", .данныеЧасовыхПоясов)
            задать("Foundation.Date.init(timeIntervalSinceNow:TimeInterval)", "Date",
                   "{ Date(timeIntervalSinceNow: $0) } as @Sendable (TimeInterval) -> Date", .часы)
            задать("Foundation.Date.timeIntervalSinceNow(Date)", "TimeInterval",
                   "{ $0.timeIntervalSinceNow } as @Sendable (Date) -> TimeInterval", .часы)
            задать("Foundation.Date.init()", "Date", "{ Date() } as @Sendable () -> Date", .часы)
            задать("Foundation.Date.timeIntervalSinceReferenceDate()", "TimeInterval",
                   "{ Date.timeIntervalSinceReferenceDate } as @Sendable () -> TimeInterval", .часы)
            задать("Foundation.Data.base64EncodedString(Data)", "String", "{ $0.base64EncodedString() } as @Sendable (Data) -> String", .байтыData)
            задать("Foundation.Data.base64EncodedString(Data,options:Data.Base64EncodingOptions)", "String", "{ $0.base64EncodedString(options: $1) } as @Sendable (Data, Data.Base64EncodingOptions) -> String", .байтыData)
            задать("Foundation.Data.init(base64Encoded:String)", "Data?", "{ Data(base64Encoded: $0) } as @Sendable (String) -> Data?", .байтыData)
            задать("Foundation.Data.init(base64Encoded:String,options:Data.Base64DecodingOptions)", "Data?", "{ Data(base64Encoded: $0, options: $1) } as @Sendable (String, Data.Base64DecodingOptions) -> Data?", .байтыData)
            задать("Foundation.Data.base64EncodedData(Data)", "Data", "{ $0.base64EncodedData() } as @Sendable (Data) -> Data", .байтыData)
            задать("Foundation.Data.base64EncodedData(Data,options:Data.Base64EncodingOptions)", "Data", "{ $0.base64EncodedData(options: $1) } as @Sendable (Data, Data.Base64EncodingOptions) -> Data", .байтыData)
            задать("Foundation.Data.init(base64Encoded:Data)", "Data?", "{ Data(base64Encoded: $0) } as @Sendable (Data) -> Data?", .байтыData)
            задать("Foundation.Data.init(base64Encoded:Data,options:Data.Base64DecodingOptions)", "Data?", "{ Data(base64Encoded: $0, options: $1) } as @Sendable (Data, Data.Base64DecodingOptions) -> Data?", .байтыData)
            for модуль in ["Foundation", "FoundationEssentials"] {
                for знак in ["!=", "<", "<=", "==", ">", ">="] {
                    задать("\(модуль).UUID.\(знак)(UUID,UUID)", "Bool", "{ $0 \(знак) $1 } as @Sendable (UUID, UUID) -> Bool", .явныйUUID)
                }
                задать("\(модуль).UUID.init(uuidString:String)", "UUID?", "{ UUID(uuidString: $0) } as @Sendable (String) -> UUID?", .явныйUUID)
                задать("\(модуль).UUID.uuidString(UUID)", "String", "{ $0.uuidString } as @Sendable (UUID) -> String", .явныйUUID)
            }
            задать("Foundation.DateInterval.init()", "DateInterval", "{ DateInterval() } as @Sendable () -> DateInterval", .часы)
            задать("Foundation.DateInterval.hashValue(DateInterval)", "Int",
                   "{ $0.hashValue } as @Sendable (DateInterval) -> Int", .хешИнтервалаDate)
            for имя in ["description", "debugDescription"] {
                задать("Foundation.DateInterval.\(имя)(DateInterval)", "String",
                       "{ $0.\(имя) } as @Sendable (DateInterval) -> String", .описаниеИнтервалаDate)
            }
            задать("Foundation.DateInterval.compare(DateInterval,DateInterval)", "ComparisonResult",
                   "{ $0.compare($1) } as @Sendable (DateInterval, DateInterval) -> ComparisonResult", .явныйИнтервалDate)
            for (имя, тип) in [("duration", "TimeInterval"), ("end", "Date")] {
                задать("Foundation.DateInterval.\(имя)(DateInterval,\(тип)) set", "Void",
                       "{ $0.\(имя) = $1 } as @Sendable (inout DateInterval, \(тип)) -> Void", .присваиваниеИнтервалаDate, изменяет: true)
            }
            let интервал = "$0.end.timeIntervalSinceReferenceDate.isFinite && $0.duration.isFinite && $0.duration >= 0"
            let параИнтервалов = интервал + " && $1.end.timeIntervalSinceReferenceDate.isFinite && $1.duration.isFinite && $1.duration >= 0"
            for (свойство, тип) in [("start", "Date"), ("end", "Date"), ("duration", "TimeInterval")] {
                задать("Foundation.DateInterval.\(свойство)(DateInterval)", тип,
                       "{ $0.\(свойство) } as @Sendable (DateInterval) -> \(тип)", .явныйИнтервалDate)
                задать("FoundationEssentials.DateInterval.\(свойство)(DateInterval)", тип,
                       "{ guard \(интервал) else { throw POSIXError(.ERANGE) }; return $0.\(свойство) } as @Sendable (DateInterval) throws -> \(тип)", .проверенныйИнтервалDate)
            }
            for знак in ["==", "!=", "<", "<=", ">", ">="] {
                задать("Foundation.DateInterval.\(знак)(DateInterval,DateInterval)", "Bool",
                       "{ $0 \(знак) $1 } as @Sendable (DateInterval, DateInterval) -> Bool", .явныйИнтервалDate)
                задать("FoundationEssentials.DateInterval.\(знак)(DateInterval,DateInterval)", "Bool",
                       "{ guard \(параИнтервалов) else { throw POSIXError(.ERANGE) }; return $0 \(знак) $1 } as @Sendable (DateInterval, DateInterval) throws -> Bool", .проверенныйИнтервалDate)
            }
            for (ключ, тип, входы, условие, вызов) in [
                ("init(start:Date,duration:TimeInterval)", "DateInterval", "Date, TimeInterval",
                 "$1.isFinite && $1 >= 0 && ($0.timeIntervalSinceReferenceDate + $1).isFinite", "DateInterval(start: $0, duration: $1)"),
                ("init(start:Date,end:Date)", "DateInterval", "Date, Date",
                 "$0 <= $1 && $1.timeIntervalSince($0).isFinite", "DateInterval(start: $0, end: $1)"),
                ("contains(DateInterval,Date)", "Bool", "DateInterval, Date", интервал, "$0.contains($1)"),
                ("intersects(DateInterval,DateInterval)", "Bool", "DateInterval, DateInterval", параИнтервалов, "$0.intersects($1)"),
                ("intersection(DateInterval,DateInterval)", "DateInterval?", "DateInterval, DateInterval", параИнтервалов, "$0.intersection(with: $1)")
            ] {
                задать("Foundation.DateInterval.\(ключ)", тип,
                       "{ \(вызов) } as @Sendable (\(входы)) -> \(тип)", .явныйИнтервалDate)
                задать("FoundationEssentials.DateInterval.\(ключ)", тип,
                       "{ guard \(условие) else { throw POSIXError(.ERANGE) }; return \(вызов) } as @Sendable (\(входы)) throws -> \(тип)", .проверенныйИнтервалDate)
            }
            задать("FoundationEssentials.DateInterval.duration(DateInterval,TimeInterval) set", "Void",
                   "{ guard $0.duration >= 0 && $0.end.timeIntervalSinceReferenceDate.isFinite && $1.isFinite && $1 >= 0 && ($0.start.timeIntervalSinceReferenceDate + $1).isFinite else { throw POSIXError(.ERANGE) }; $0.duration = $1 } as @Sendable (inout DateInterval, TimeInterval) throws -> Void", .изменениеИнтервалаDate, изменяет: true)
            задать("FoundationEssentials.DateInterval.end(DateInterval,Date) set", "Void",
                   "{ guard $0.duration >= 0 && $0.end.timeIntervalSinceReferenceDate.isFinite && $0.start <= $1 && $1.timeIntervalSince($0.start).isFinite else { throw POSIXError(.ERANGE) }; $0.end = $1 } as @Sendable (inout DateInterval, Date) throws -> Void", .изменениеИнтервалаDate, изменяет: true)
            #if FUMA_LINUX || FUMA_CHECKED_DATA
            задать("FoundationEssentials.Data.!=(Data,Data)", "Bool", "{ $0 != $1 } as @Sendable (Data, Data) -> Bool", .байтыData)
            задать("FoundationEssentials.Data.==(Data,Data)", "Bool", "{ $0 == $1 } as @Sendable (Data, Data) -> Bool", .байтыData)
            задать("FoundationEssentials.Data.underestimatedCount(Data)", "Int", "{ $0.underestimatedCount } as @Sendable (Data) -> Int", .байтыData)
            задать("FoundationEssentials.Data.advanced(Data,Int)", "Data", "{ guard 0 <= $1 && $1 <= $0.count else { throw POSIXError(.ERANGE) }; return $0.advanced(by: $1) } as @Sendable (Data, Int) throws -> Data", .смещениеData)
            задать("FoundationEssentials.Data.init(Data)", "Data", "{ Data($0) } as @Sendable (Data) -> Data", .байтыData)
            задать("FoundationEssentials.Data.init()", "Data", "{ Data() } as @Sendable () -> Data", .байтыData)
            for (поле, тип) in [("count", "Int"), ("isEmpty", "Bool"), ("startIndex", "Data.Index"), ("endIndex", "Data.Index")] {
                задать("FoundationEssentials.Data.\(поле)(Data)", тип,
                       "{ $0.\(поле) } as @Sendable (Data) -> \(тип)", .байтыData)
            }
            #endif
            #if FUMA_LINUX || FUMA_CHECKED_DATA
            задать("FoundationEssentials.Data.append(Data,UInt8) mutating", "Void", "{ $0.append($1) } as @Sendable (inout Data, UInt8) -> Void", .изменениеData, изменяет: true)
            задать("FoundationEssentials.Data.append(Data,Data) mutating", "Void", "{ $0.append($1) } as @Sendable (inout Data, Data) -> Void", .изменениеData, изменяет: true)
            задать("FoundationEssentials.Data.append(Data,[UInt8]) mutating", "Void", "{ $0.append(contentsOf: $1) } as @Sendable (inout Data, [UInt8]) -> Void", .изменениеData, изменяет: true)
            задать("FoundationEssentials.Data.removeAll(Data,Bool) mutating", "Void", "{ $0.removeAll(keepingCapacity: $1) } as @Sendable (inout Data, Bool) -> Void", .изменениеData, изменяет: true)
            задать("FoundationEssentials.Data.reverse(Data) mutating", "Void", "{ $0.reverse() } as @Sendable (inout Data) -> Void", .изменениеData, изменяет: true)
            задать("FoundationEssentials.Data.sort(Data) mutating", "Void", "{ $0.sort() } as @Sendable (inout Data) -> Void", .изменениеData, изменяет: true)
            задать("FoundationEssentials.Data.index(Data,after:Data.Index)", "Data.Index", "{ guard $0.startIndex <= $1 && $1 < $0.endIndex else { throw POSIXError(.ERANGE) }; return $0.index(after: $1) } as @Sendable (Data, Data.Index) throws -> Data.Index", .индексыData)
            задать("FoundationEssentials.Data.index(Data,before:Data.Index)", "Data.Index", "{ guard $0.startIndex < $1 && $1 <= $0.endIndex else { throw POSIXError(.ERANGE) }; return $0.index(before: $1) } as @Sendable (Data, Data.Index) throws -> Data.Index", .индексыData)
            задать("FoundationEssentials.Data.subscript(Data,Data.Index)", "UInt8", "{ guard $0.startIndex <= $1 && $1 < $0.endIndex else { throw POSIXError(.ERANGE) }; return $0[$1] } as @Sendable (Data, Data.Index) throws -> UInt8", .индексыData)
            задать("FoundationEssentials.Data.insert(Data,UInt8,Data.Index) mutating", "Void", "{ guard $0.startIndex <= $2 && $2 <= $0.endIndex else { throw POSIXError(.ERANGE) }; return $0.insert($1, at: $2) } as @Sendable (inout Data, UInt8, Data.Index) throws -> Void", .изменениеПоИндексуData, изменяет: true)
            задать("FoundationEssentials.Data.remove(Data,Data.Index) mutating", "UInt8", "{ guard $0.startIndex <= $1 && $1 < $0.endIndex else { throw POSIXError(.ERANGE) }; return $0.remove(at: $1) } as @Sendable (inout Data, Data.Index) throws -> UInt8", .изменениеПоИндексуData, изменяет: true)
            let диапазонData = "{ guard $0.startIndex <= $1.lowerBound && $1.upperBound <= $0.endIndex else { throw POSIXError(.ERANGE) }; return "
            задать("FoundationEssentials.Data.subdata(Data,Range<Data.Index>)", "Data", диапазонData + "$0.subdata(in: $1) } as @Sendable (Data, Range<Data.Index>) throws -> Data", .индексыData)
            задать("FoundationEssentials.Data.removeSubrange(Data,Range<Data.Index>) mutating", "Void", диапазонData + "$0.removeSubrange($1) } as @Sendable (inout Data, Range<Data.Index>) throws -> Void", .изменениеПоИндексуData, изменяет: true)
            задать("FoundationEssentials.Data.replaceSubrange(Data,Range<Data.Index>,Data) mutating", "Void", диапазонData + "$0.replaceSubrange($1, with: $2) } as @Sendable (inout Data, Range<Data.Index>, Data) throws -> Void", .изменениеПоИндексуData, изменяет: true)
            задать("FoundationEssentials.Data.removeFirst(Data,Int) mutating", "Void", "{ guard 0 <= $1 && $1 <= $0.count else { throw POSIXError(.ERANGE) }; return $0.removeFirst($1) } as @Sendable (inout Data, Int) throws -> Void", .удалениеData, изменяет: true)
            задать("FoundationEssentials.Data.removeLast(Data,Int) mutating", "Void", "{ guard 0 <= $1 && $1 <= $0.count else { throw POSIXError(.ERANGE) }; return $0.removeLast($1) } as @Sendable (inout Data, Int) throws -> Void", .удалениеData, изменяет: true)
            задать("FoundationEssentials.Data.Iterator.next(Data.Iterator) mutating", "UInt8?", "{ $0.next() } as @Sendable (inout Data.Iterator) -> UInt8?", .шагИтератораData, изменяет: true)
            задать("FoundationEssentials.Data.makeIterator(Data)", "Data.Iterator", "{ $0.makeIterator() } as @Sendable (Data) -> Data.Iterator", .байтыData)
            #endif
            for тип in ["UUID", "URLComponents", "URLQueryItem"] {
                for поле in ["description", "debugDescription"] {
                    задать("Foundation.\(тип).\(поле)(\(тип))", "String", "{ $0.\(поле) } as @Sendable (\(тип)) -> String",
                           тип == "UUID" ? .явныйUUID : .компонентыURL)
                }
                задать("Foundation.\(тип).hashValue(\(тип))", "Int", "{ $0.hashValue } as @Sendable (\(тип)) -> Int", .хешЗначения(тип))
            }
            задать("Foundation.UUID.init()", "UUID", "{ UUID() } as @Sendable () -> UUID", .генерацияUUID)
            for (тип, поля) in [
                ("Date?", ["contentAccessDate", "contentModificationDate", "creationDate"]),
                ("Bool?", ["hasHiddenExtension", "isExcludedFromBackup", "isHidden", "isPackage", "isUserImmutable"]),
                ("Int?", ["labelNumber"]), ("String?", ["name", "volumeName"])
            ] {
                for поле in поля {
                    задать("Foundation.URLResourceValues.\(поле)(URLResourceValues,\(тип)) set", "Void",
                           "{ $0.\(поле) = $1 } as @MainActor @Sendable (inout URLResourceValues, \(тип)) -> Void",
                           .изменениеСвойствURL, изменяет: true)
                }
            }
            for тип in ["URL", "URL.DirectoryHint", "URL.Template", "URL.Template.Value", "URL.Template.VariableName"] {
                задать("Foundation.\(тип).hashValue(\(тип))", "Int", "{ $0.hashValue } as @Sendable (\(тип)) -> Int", .хешЗначения("URL"))
                if тип != "URL" {
                    for знак in ["==", "!="] {
                        задать("Foundation.\(тип).\(знак)(\(тип),\(тип))", "Bool",
                               "{ $0 \(знак) $1 } as @Sendable (\(тип), \(тип)) -> Bool", .компонентыURL)
                    }
                }
                if тип != "URL.DirectoryHint" {
                    задать("Foundation.\(тип).description(\(тип))", "String", "{ $0.description } as @Sendable (\(тип)) -> String", .компонентыURL)
                }
            }
            задать("Foundation.URL.Template.Value.init(stringLiteral:String)", "URL.Template.Value",
                   "{ URL.Template.Value(stringLiteral: $0) } as @Sendable (String) -> URL.Template.Value", .компонентыURL)
            задать("Foundation.URL.Template.Value.text(String)", "URL.Template.Value",
                   "{ URL.Template.Value.text($0) } as @Sendable (String) -> URL.Template.Value", .компонентыURL)
            задать("Foundation.URL.Template.VariableName.init(String)", "URL.Template.VariableName",
                   "{ URL.Template.VariableName($0) } as @Sendable (String) -> URL.Template.VariableName", .компонентыURL)
            задать("Foundation.URL.Template.init(String)", "URL.Template?",
                   "{ URL.Template($0) } as @Sendable (String) -> URL.Template?", .компонентыURL)
            задать("Foundation.URL.checkResourceIsReachable(URL) throws", "Bool",
                   "{ try $0.checkResourceIsReachable() } as @Sendable (URL) throws -> Bool", .чтениеРесурсаURL)
            задать("Foundation.URL.debugDescription(URL)", "String",
                   "{ $0.debugDescription } as @Sendable (URL) -> String", .компонентыURL)
            задать("Foundation.URL.homeDirectory()", "URL",
                   "{ URL.homeDirectory } as @Sendable () -> URL", .системныйКаталогURL)
            задать("Foundation.URL.homeDirectory(forUser:String)", "URL?",
                   "{ URL.homeDirectory(forUser: $0) } as @Sendable (String) -> URL?", .системныйКаталогURL)
            задать("Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])", "URL?",
                   "{ URL(template: $0, variables: $1) } as @Sendable (URL.Template, [URL.Template.VariableName : URL.Template.Value]) -> URL?", .разборURL)
            задать("Foundation.URL.removeAllCachedResourceValues(URL) mutating", "Void",
                   "{ $0.removeAllCachedResourceValues() } as @Sendable (inout URL) -> Void", .сбросКэшаURL, изменяет: true)
            задать("Foundation.URL.removeCachedResourceValue(URL,URLResourceKey) mutating", "Void",
                   "{ $0.removeCachedResourceValue(forKey: $1) } as @Sendable (inout URL, URLResourceKey) -> Void", .сбросКэшаURL, изменяет: true)
            задать("Foundation.URL.resourceValues(URL,Set<URLResourceKey>) throws", "URLResourceValues",
                   "{ try $0.resourceValues(forKeys: $1) } as @MainActor @Sendable (URL, Set<URLResourceKey>) throws -> URLResourceValues", .чтениеРесурсаURL)
            задать("Foundation.URL.setResourceValues(URL,URLResourceValues) mutating throws", "Void",
                   "{ try $0.setResourceValues($1) } as @MainActor @Sendable (inout URL, URLResourceValues) throws -> Void", .записьРесурсаURL, изменяет: true)
            задать("Foundation.URL.temporaryDirectory()", "URL",
                   "{ URL.temporaryDirectory } as @Sendable () -> URL", .системныйКаталогURL)
            func общиеКомпоненты(_ модуль: String) {
                задать("\(модуль).URL.append(URL,[URLQueryItem]) mutating", "Void", "{ $0.append(queryItems: $1) } as @Sendable (inout URL, [URLQueryItem]) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URL.appending(URL,[URLQueryItem])", "URL", "{ $0.appending(queryItems: $1) } as @Sendable (URL, [URLQueryItem]) -> URL", .компонентыURL)
                задать("\(модуль).URL.absoluteString(URL)", "String", "{ $0.absoluteString } as @Sendable (URL) -> String", .компонентыURL)
                задать("\(модуль).URL.absoluteURL(URL)", "URL", "{ $0.absoluteURL } as @Sendable (URL) -> URL", .компонентыURL)
                задать("\(модуль).URL.baseURL(URL)", "URL?", "{ $0.baseURL } as @Sendable (URL) -> URL?", .компонентыURL)
                задать("\(модуль).URL.fragment(URL,Bool)", "String?", "{ $0.fragment(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", .компонентыURL)
                задать("\(модуль).URL.hasDirectoryPath(URL)", "Bool", "{ $0.hasDirectoryPath } as @Sendable (URL) -> Bool", .компонентыURL)
                задать("\(модуль).URL.host(URL,Bool)", "String?", "{ $0.host(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", .компонентыURL)
                задать("\(модуль).URL.dataRepresentation(URL)", "Data", "{ $0.dataRepresentation } as @Sendable (URL) -> Data", .компонентыURL)
                задать("\(модуль).URL.init(dataRepresentation:Data,relativeTo:URL?,isAbsolute:Bool)", "URL?", "{ URL(dataRepresentation: $0, relativeTo: $1, isAbsolute: $2) } as @Sendable (Data, URL?, Bool) -> URL?", .разборURL)
                задать("\(модуль).URL.currentDirectory()", "URL", "{ URL.currentDirectory() } as @Sendable () -> URL", .рабочийКаталогURL)
                задать("\(модуль).URL.init(filePath:String,directoryHint:URL.DirectoryHint,relativeTo:URL?)",
                       "URL", "{ URL(filePath: $0, directoryHint: $1, relativeTo: $2) } as @Sendable (String, URL.DirectoryHint, URL?) -> URL",
                       .созданиеФайловогоURL)
                задать("\(модуль).URL.init(string:String)", "URL?", "{ URL(string: $0) } as @Sendable (String) -> URL?", .разборURL)
                задать("\(модуль).URL.init(string:String,encodingInvalidCharacters:Bool)", "URL?", "{ URL(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URL?", .разборURL)
                задать("\(модуль).URL.init(string:String,relativeTo:URL?)", "URL?", "{ URL(string: $0, relativeTo: $1) } as @Sendable (String, URL?) -> URL?", .разборURL)
                задать("\(модуль).URL.isFileURL(URL)", "Bool", "{ $0.isFileURL } as @Sendable (URL) -> Bool", .компонентыURL)
                задать("\(модуль).URL.lastPathComponent(URL)", "String", "{ $0.lastPathComponent } as @Sendable (URL) -> String", .компонентыURL)
                задать("\(модуль).URL.password(URL,Bool)", "String?", "{ $0.password(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", .компонентыURL)
                задать("\(модуль).URL.path(URL,Bool)", "String", "{ $0.path(percentEncoded: $1) } as @Sendable (URL, Bool) -> String", .компонентыURL)
                задать("\(модуль).URL.pathComponents(URL)", "[String]", "{ $0.pathComponents } as @Sendable (URL) -> [String]", .компонентыURL)
                задать("\(модуль).URL.pathExtension(URL)", "String", "{ $0.pathExtension } as @Sendable (URL) -> String", .компонентыURL)
                задать("\(модуль).URL.port(URL)", "Int?", "{ $0.port } as @Sendable (URL) -> Int?", .компонентыURL)
                задать("\(модуль).URL.query(URL,Bool)", "String?", "{ $0.query(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", .компонентыURL)
                задать("\(модуль).URL.relativePath(URL)", "String", "{ $0.relativePath } as @Sendable (URL) -> String", .компонентыURL)
                задать("\(модуль).URL.relativeString(URL)", "String", "{ $0.relativeString } as @Sendable (URL) -> String", .компонентыURL)
                задать("\(модуль).URL.scheme(URL)", "String?", "{ $0.scheme } as @Sendable (URL) -> String?", .компонентыURL)
                задать("\(модуль).URL.resolvingSymlinksInPath(URL)", "URL", "{ $0.resolvingSymlinksInPath() } as @Sendable (URL) -> URL", .файловыйURL(изменяет: false))
                задать("\(модуль).URL.resolveSymlinksInPath(URL) mutating", "Void", "{ $0.resolveSymlinksInPath() } as @Sendable (inout URL) -> Void", .файловыйURL(изменяет: true), изменяет: true)
                задать("\(модуль).URL.standardizedFileURL(URL)", "URL", "{ $0.standardizedFileURL } as @Sendable (URL) -> URL", .файловыйURL(изменяет: false))
                задать("\(модуль).URL.standardize(URL) mutating", "Void", "{ $0.standardize() } as @Sendable (inout URL) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URL.standardized(URL)", "URL", "{ $0.standardized } as @Sendable (URL) -> URL", .компонентыURL)
                задать("\(модуль).URL.user(URL,Bool)", "String?", "{ $0.user(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", .компонентыURL)
                задать("\(модуль).URL.!=(URL,URL)", "Bool", "{ $0 != $1 } as @Sendable (URL, URL) -> Bool", .компонентыURL)
                задать("\(модуль).URL.==(URL,URL)", "Bool", "{ $0 == $1 } as @Sendable (URL, URL) -> Bool", .компонентыURL)
                задать("\(модуль).URL.appendPathExtension(URL,String) mutating", "Void", "{ $0.appendPathExtension($1) } as @Sendable (inout URL, String) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URL.appendingPathExtension(URL,String)", "URL", "{ $0.appendingPathExtension($1) } as @Sendable (URL, String) -> URL", .компонентыURL)
                задать("\(модуль).URL.deleteLastPathComponent(URL) mutating", "Void", "{ $0.deleteLastPathComponent() } as @Sendable (inout URL) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URL.deletePathExtension(URL) mutating", "Void", "{ $0.deletePathExtension() } as @Sendable (inout URL) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URL.deletingLastPathComponent(URL)", "URL", "{ $0.deletingLastPathComponent() } as @Sendable (URL) -> URL", .компонентыURL)
                задать("\(модуль).URL.deletingPathExtension(URL)", "URL", "{ $0.deletingPathExtension() } as @Sendable (URL) -> URL", .компонентыURL)
                задать("\(модуль).URL.DirectoryHint.checkFileSystem()", "URL.DirectoryHint", "{ URL.DirectoryHint.checkFileSystem } as @Sendable () -> URL.DirectoryHint", .компонентыURL)
                задать("\(модуль).URL.DirectoryHint.inferFromPath()", "URL.DirectoryHint", "{ URL.DirectoryHint.inferFromPath } as @Sendable () -> URL.DirectoryHint", .компонентыURL)
                задать("\(модуль).URL.DirectoryHint.isDirectory()", "URL.DirectoryHint", "{ URL.DirectoryHint.isDirectory } as @Sendable () -> URL.DirectoryHint", .компонентыURL)
                задать("\(модуль).URL.DirectoryHint.notDirectory()", "URL.DirectoryHint", "{ URL.DirectoryHint.notDirectory } as @Sendable () -> URL.DirectoryHint", .компонентыURL)
                задать("\(модуль).URLComponents.!=(URLComponents,URLComponents)", "Bool", "{ $0 != $1 } as @Sendable (URLComponents, URLComponents) -> Bool", .компонентыURL)
                задать("\(модуль).URLComponents.==(URLComponents,URLComponents)", "Bool", "{ $0 == $1 } as @Sendable (URLComponents, URLComponents) -> Bool", .компонентыURL)
                задать("\(модуль).URLComponents.encodedHost(URLComponents)", "String?", "{ $0.encodedHost } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.fragment(URLComponents)", "String?", "{ $0.fragment } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.host(URLComponents)", "String?", "{ $0.host } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.init()", "URLComponents", "{ URLComponents() } as @Sendable () -> URLComponents", .компонентыURL)
                задать("\(модуль).URLComponents.init(string:String)", "URLComponents?", "{ URLComponents(string: $0) } as @Sendable (String) -> URLComponents?", .компонентыURL)
                задать("\(модуль).URLComponents.init(string:String,encodingInvalidCharacters:Bool)", "URLComponents?", "{ URLComponents(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URLComponents?", .компонентыURL)
                задать("\(модуль).URLComponents.password(URLComponents)", "String?", "{ $0.password } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.path(URLComponents)", "String", "{ $0.path } as @Sendable (URLComponents) -> String", .компонентыURL)
                задать("\(модуль).URLComponents.percentEncodedFragment(URLComponents)", "String?", "{ $0.percentEncodedFragment } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.percentEncodedPassword(URLComponents)", "String?", "{ $0.percentEncodedPassword } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.percentEncodedPath(URLComponents)", "String", "{ $0.percentEncodedPath } as @Sendable (URLComponents) -> String", .компонентыURL)
                задать("\(модуль).URLComponents.percentEncodedQuery(URLComponents)", "String?", "{ $0.percentEncodedQuery } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.percentEncodedUser(URLComponents)", "String?", "{ $0.percentEncodedUser } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.port(URLComponents)", "Int?", "{ $0.port } as @Sendable (URLComponents) -> Int?", .компонентыURL)
                задать("\(модуль).URLComponents.query(URLComponents)", "String?", "{ $0.query } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.scheme(URLComponents)", "String?", "{ $0.scheme } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.string(URLComponents)", "String?", "{ $0.string } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.url(URLComponents)", "URL?", "{ $0.url } as @Sendable (URLComponents) -> URL?", .компонентыURL)
                задать("\(модуль).URLComponents.url(URLComponents,URL?)", "URL?", "{ $0.url(relativeTo: $1) } as @Sendable (URLComponents, URL?) -> URL?", .компонентыURL)
                задать("\(модуль).URLComponents.user(URLComponents)", "String?", "{ $0.user } as @Sendable (URLComponents) -> String?", .компонентыURL)
                задать("\(модуль).URLComponents.fragment(URLComponents,String?) set", "Void", "{ $0.fragment = $1 } as @Sendable (inout URLComponents, String?) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URLComponents.host(URLComponents,String?) set", "Void", "{ $0.host = $1 } as @Sendable (inout URLComponents, String?) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URLComponents.password(URLComponents,String?) set", "Void", "{ $0.password = $1 } as @Sendable (inout URLComponents, String?) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URLComponents.path(URLComponents,String) set", "Void", "{ $0.path = $1 } as @Sendable (inout URLComponents, String) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URLComponents.query(URLComponents,String?) set", "Void", "{ $0.query = $1 } as @Sendable (inout URLComponents, String?) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URLComponents.user(URLComponents,String?) set", "Void", "{ $0.user = $1 } as @Sendable (inout URLComponents, String?) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URLComponents.init(url:URL,resolvingAgainstBaseURL:Bool)", "URLComponents?", "{ URLComponents(url: $0, resolvingAgainstBaseURL: $1) } as @Sendable (URL, Bool) -> URLComponents?", .компонентыURL)
                задать("\(модуль).URLComponents.queryItems(URLComponents)", "[URLQueryItem]?", "{ $0.queryItems } as @Sendable (URLComponents) -> [URLQueryItem]?", .компонентыURL)
                задать("\(модуль).URLComponents.percentEncodedQueryItems(URLComponents)", "[URLQueryItem]?", "{ $0.percentEncodedQueryItems } as @Sendable (URLComponents) -> [URLQueryItem]?", .компонентыURL)
                задать("\(модуль).URLComponents.queryItems(URLComponents,[URLQueryItem]?) set", "Void", "{ $0.queryItems = $1 } as @Sendable (inout URLComponents, [URLQueryItem]?) -> Void", .изменениеКомпонентовURL, изменяет: true)
                задать("\(модуль).URLQueryItem.!=(URLQueryItem,URLQueryItem)", "Bool", "{ $0 != $1 } as @Sendable (URLQueryItem, URLQueryItem) -> Bool", .компонентыURL)
                задать("\(модуль).URLQueryItem.==(URLQueryItem,URLQueryItem)", "Bool", "{ $0 == $1 } as @Sendable (URLQueryItem, URLQueryItem) -> Bool", .компонентыURL)
                задать("\(модуль).URLQueryItem.init(name:String,value:String?)", "URLQueryItem", "{ URLQueryItem(name: $0, value: $1) } as @Sendable (String, String?) -> URLQueryItem", .компонентыURL)
                задать("\(модуль).URLQueryItem.name(URLQueryItem)", "String", "{ $0.name } as @Sendable (URLQueryItem) -> String", .компонентыURL)
                задать("\(модуль).URLQueryItem.value(URLQueryItem)", "String?", "{ $0.value } as @Sendable (URLQueryItem) -> String?", .компонентыURL)
            }
            общиеКомпоненты("Foundation")
            for (поле, вход) in [("encodedHost", "String?"), ("port", "Int?"), ("scheme", "String?"),
                                 ("percentEncodedFragment", "String?"), ("percentEncodedPassword", "String?"),
                                 ("percentEncodedPath", "String"), ("percentEncodedQuery", "String?"),
                                 ("percentEncodedQueryItems", "[URLQueryItem]?"), ("percentEncodedUser", "String?")] {
                задать("Foundation.URLComponents.\(поле)(URLComponents,\(вход)) set", "Void",
                       "{ $0.\(поле) = $1 } as @Sendable (inout URLComponents, \(вход)) -> Void", .изменениеКомпонентовURL, изменяет: true)
            }
            #if FUMA_LINUX || FUMA_CHECKED_URL_COMPONENTS
            общиеКомпоненты("FoundationEssentials")
            for часть in ["Scheme", "User", "Password", "Host", "Port", "Path", "Query", "Fragment"] {
                let название = "rangeOf" + часть
                let выражение = "{ guard let bytes = $0.string?.utf8, let range = $0.\(название), let lower = range.lowerBound.samePosition(in: bytes), let upper = range.upperBound.samePosition(in: bytes) else { return nil }; return [bytes.distance(from: bytes.startIndex, to: lower), bytes.distance(from: bytes.startIndex, to: upper)] } as @Sendable (URLComponents) -> [Int]?"
                задать("FoundationEssentials.URLComponents.\(название)(URLComponents)",
                       "[Int]?", выражение, .компонентыURL)
            }
            do {
                let escape = "%[A-Fa-f0-9]{2}"
                let name = "(?:[A-Za-z0-9._~!$&'()*+,;=-]|\(escape))*"
                let address = "[A-Za-z0-9._~!$&'()*+,;=:-]*"
                let zone = "(?:[A-Za-z0-9._~-]|\(escape))*"
                let шаблон = #"\A(?:\#(name)|\[\#(address)(?:%25\#(zone))?\])\z"#
                let проверка = "if let value = $1 { guard value.range(of: \(String(reflecting: шаблон)), options: .regularExpression) != nil else { throw POSIXError(.EINVAL) } }"
                задать("FoundationEssentials.URLComponents.encodedHost(URLComponents,String?) set",
                       "Void", "{ \(проверка); $0.encodedHost = $1 } as @Sendable (inout URLComponents, String?) throws -> Void",
                       .кодировкаURL, изменяет: true)
            }
            задать("FoundationEssentials.URLComponents.port(URLComponents,Int?) set", "Void", portURL, .портURL, изменяет: true)
            for (имя, тип, разделители) in [
                ("percentEncodedUser", "String?", ""), ("percentEncodedPassword", "String?", ""),
                ("percentEncodedPath", "String", "@/"),
                ("percentEncodedQuery", "String?", "@/?"), ("percentEncodedFragment", "String?", "@/?")
            ] {
                let значение = тип == "String?" ? "value" : "$1"
                let шаблон = #"\A(?:[A-Za-z0-9._~!$&'()*+,;=:\#(разделители)-]|%[A-Fa-f0-9]{2})*\z"#
                let проверка = "\(значение).range(of: \(String(reflecting: шаблон)), options: .regularExpression) != nil"
                let условие = тип == "String?" ? "if let value = $1 { guard \(проверка) else { throw POSIXError(.EINVAL) } }"
                                               : "guard \(проверка) else { throw POSIXError(.EINVAL) }"
                let выражение = "{ \(условие); $0.\(имя) = $1 } as @Sendable (inout URLComponents, \(тип)) throws -> Void"
                задать("FoundationEssentials.URLComponents.\(имя)(URLComponents,\(тип)) set",
                       "Void", выражение, .кодировкаURL, изменяет: true)
            }
            задать("FoundationEssentials.URLComponents.scheme(URLComponents,String?) set", "Void", schemeURL, .схемаURL, изменяет: true)
            let шаблонИмени = #"\A(?:[A-Za-z0-9._~!$'()*+,;:@/?-]|%[A-Fa-f0-9]{2})*\z"#
            let шаблонЗначения = #"\A(?:[A-Za-z0-9._~!$&'()*+,;=:@/?-]|%[A-Fa-f0-9]{2})*\z"#
            let имяДопустимо = "item.name.range(of: \(String(reflecting: шаблонИмени)), options: .regularExpression) != nil"
            let значениеДопустимо = "item.value.map { $0.range(of: \(String(reflecting: шаблонЗначения)), options: .regularExpression) != nil } ?? true"
            let проверка = "guard $1?.allSatisfy({ item in \(имяДопустимо) && (\(значениеДопустимо)) }) ?? true else { throw POSIXError(.EINVAL) }"
            задать("FoundationEssentials.URLComponents.percentEncodedQueryItems(URLComponents,[URLQueryItem]?) set",
                   "Void", "{ \(проверка); $0.percentEncodedQueryItems = $1 } as @Sendable (inout URLComponents, [URLQueryItem]?) throws -> Void",
                   .кодировкаURL, изменяет: true)
            задать("FoundationEssentials.URL.Template.Value.associativeList([[String]])", "URL.Template.Value",
                   "{ guard $0.allSatisfy({ $0.count == 2 }) else { throw POSIXError(.EINVAL) }; let pairs = $0.map { (key: $0[0], value: $0[1]) }; guard Set(pairs.map { $0.key }).count == pairs.count else { throw POSIXError(.EEXIST) }; return URL.Template.Value.associativeList(pairs) } as @Sendable ([[String]]) throws -> URL.Template.Value", .парыШаблонаURL)
            задать("FoundationEssentials.URL.Template.Value.list([String])", "URL.Template.Value", "{ URL.Template.Value.list($0) } as @Sendable ([String]) -> URL.Template.Value", .компонентыURL)
            задать("FoundationEssentials.URL.append(URL,component:String,directoryHint:URL.DirectoryHint) mutating", "Void", "{ $0.append(component: $1, directoryHint: $2) } as @Sendable (inout URL, String, URL.DirectoryHint) -> Void", .изменениеПутиURL, изменяет: true)
            let подготовитьКомпоненты = "guard let last = $1.last else { throw POSIXError(.EINVAL) }; let base = $1.dropLast().reduce($0) { url, component in url.appending(component: component, directoryHint: .isDirectory) };"
            let добавитьПоследний = "base.appending(component: last, directoryHint: $2)"
            задать("FoundationEssentials.URL.append(URL,components:[String],directoryHint:URL.DirectoryHint) mutating", "Void",
                   "{ \(подготовитьКомпоненты) $0 = \(добавитьПоследний) } as @Sendable (inout URL, [String], URL.DirectoryHint) throws -> Void",
                   .списокПутиURL(изменяет: true), изменяет: true)
            задать("FoundationEssentials.URL.appending(URL,components:[String],directoryHint:URL.DirectoryHint)", "URL",
                   "{ \(подготовитьКомпоненты) return \(добавитьПоследний) } as @Sendable (URL, [String], URL.DirectoryHint) throws -> URL",
                   .списокПутиURL(изменяет: false))
            задать("FoundationEssentials.URL.append(URL,path:String,directoryHint:URL.DirectoryHint) mutating", "Void", "{ $0.append(path: $1, directoryHint: $2) } as @Sendable (inout URL, String, URL.DirectoryHint) -> Void", .изменениеПутиURL, изменяет: true)
            задать("FoundationEssentials.URL.appending(URL,component:String,directoryHint:URL.DirectoryHint)", "URL", "{ $0.appending(component: $1, directoryHint: $2) } as @Sendable (URL, String, URL.DirectoryHint) -> URL", .путьURL)
            задать("FoundationEssentials.URL.appending(URL,path:String,directoryHint:URL.DirectoryHint)", "URL", "{ $0.appending(path: $1, directoryHint: $2) } as @Sendable (URL, String, URL.DirectoryHint) -> URL", .путьURL)
            #endif
            #if FUMA_LINUX
            for имя in ["getpid", "getppid", "getuid", "geteuid", "getgid", "getegid"] {
                задать("Glibc.\(имя)()", "Int", "{ Int(Glibc.\(имя)()) } as @Sendable () -> Int", .контекстПроцесса)
            }
            задать("Glibc.getpagesize()", "Int32", "Glibc.getpagesize as @Sendable () -> Int32", .размерСтраницы)
            #endif
            #if FUMA_MACOS || FUMA_LINUX || FUMA_TUPLES
            КаталогAPI.правилаДеления10001 { имя, тип, выражение, диапазон in
                задать(имя, тип, выражение, .деление(возможенВыходЗаДиапазон: диапазон))
            }
            #endif
            return таблица
        }()

        #if FUMA_LINUX
        private static let функцииGlibc: [String: String] = [
                "getpid": "Int32", "getppid": "Int32", "getuid": "UInt32",
                "geteuid": "UInt32", "getgid": "UInt32", "getegid": "UInt32"
        ]
        #endif

        static func определить(_ имя: String, _ тип: String, _ выражение: String, изменяет: Bool) -> Эффект {
            #if FUMA_LINUX
            if имя.hasPrefix("Glibc."), !изменяет, let функция = функцииGlibc.first(where: { имя == "Glibc.\($0.key)()" }),
               тип == функция.value, выражение == "Glibc.\(функция.key) as @Sendable () -> \(тип)" {
                return .контекстПроцесса
            }
            #endif
            if имя == "FoundationEssentials.Date.timeIntervalBetween1970AndReferenceDate()",
               тип == "TimeInterval", выражение.hasSuffix(" -> TimeInterval") {
                let основнойТип = String(выражение.dropLast("TimeInterval".count)) + "Double"
                return определить(имя, "Double", основнойТип, изменяет: изменяет)
            }
            guard let правило = правила[имя], правило.тип == тип, правило.изменяет == изменяет,
                  правило.выражение.utf8.elementsEqual(выражение.utf8) else {
                return изменяет ? .изменение : .неизвестен
            }
            return правило.эффект
        }
    }

    private var эффекты: [String: Эффект] = [:]

    private struct Запись: Encodable, Sendable {
        let операция: String
        let короткоеИмя: String?
        let возвращает: String
        let требуетСохранения: Bool?
        let ссылки: [Int]?
        let главныйАктор: Bool?
        let начинаяСMacOS: String?
        var эффекты: [String: String]? = nil
        var отказы: [String: String]? = nil
        var разрешена: Bool? = nil
    }

    private struct Страница: Encodable {
        let всего: Int
        let функции: [Запись]
        let далее: Int?
    }

    static let общий = КаталогAPI()
    private var записи: [Запись] = []
    private var числоОсновныхЗаписей = 0
    #if FUMA_CHECKED_INTEGERS
    private var подключаютсяПроверенныеЦелые = false
    #endif
    private var полныеИмена: [String: String] = [:]

    private mutating func сократить(_ имя: String) -> String? {
        #if canImport(CryptoKit)
        guard имя.utf8.count >= 1024 else { return nil }
        let хеш = SHA256.hash(data: Data(имя.utf8))
        let ключ = "sha256:" + хеш.map { String(format: "%02x", $0) }.joined()
        // Не направляем неоднозначное сокращение ни к одному из вызовов.
        if let прежнее = полныеИмена[ключ], !прежнее.utf8.elementsEqual(имя.utf8) {
            полныеИмена[ключ] = ""
            return nil
        }
        полныеИмена[ключ] = имя
        return ключ
        #else
        return nil
        #endif
    }

    private func полноеИмя(_ ключ: String) throws -> String {
        guard ключ.hasPrefix("sha256:") else { return ключ }
        guard let имя = полныеИмена[ключ], !имя.isEmpty else { throw Отказ.имя }
        return имя
    }
    private typealias Инструкция = @Sendable () throws -> (модули: [String], код: String)
    private var инструкции: [String: Инструкция] = [:]
    private var импортыПереводаSDK: [String] = []
    private var ожидания = Set<String>()
    private var версияОбщихМодулей: String?
    private var функции: [String: @MainActor @Sendable (inout ПамятьAPI, [String: String]) async throws -> String] = [:]

#if FUMA_LINUX_EFFECT_AUDIT
private init(пустойКаталог: Void) {}

static func обзорКандидатовLinux() throws -> Data {
    var каталог = КаталогAPI(пустойКаталог: ())
    каталог.подключитьКандидатовLinux()
    var строки = каталог.записи
    for i in строки.indices {
        строки[i].эффекты = (каталог.эффекты[строки[i].операция] ?? .неизвестен).описание
    }
    let кодировщик = JSONEncoder()
    кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    return try кодировщик.encode(строки.sorted { $0.операция < $1.операция })
}
#endif

    private init() {
        заполнить()
        числоОсновныхЗаписей = записи.count
        // Именованный аргумент и строковый результат первого протокола FUMA.
        let имя = "тип-содержимого"
        инструкции[имя] = { (["Foundation"], "    try обработать(\"\(имя)\", определитьТипСодержимого)") }
        функции[имя] = { _, аргументы in try определитьТипСодержимого(аргументы) }
        #if FUMA_MACOS || FUMA_CTLINE
        подключитьБиблиотеки()
        #endif
        #if FUMA_MACOS || FUMA_LINUX
        подключитьФайлы()
        #endif
        #if FUMA_MACOS || FUMA_LINUX || FUMA_DATA
        подключитьBase64()
        подключитьКодировкиСтрок()
        #endif
        #if FUMA_MACOS && arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
        // Сохраняем исходные описания и доступность уже подключённых операций.
        let ужеПодключены = Set(инструкции.keys)
        #endif
        #if FUMA_CHECKED_FLOATS
        подключитьDoubleLinux()
        #endif
        #if FUMA_CHECKED_UUID
        подключитьUUIDLinux()
        #endif
        #if FUMA_CHECKED_DATE
        подключитьОбщиеDateLinux()
        подключитьИнтервалыDate()

        #endif
        #if FUMA_LINUX
        подключитьLinux()
        #endif
        #if FUMA_CHECKED_DATA
        подключитьОбщиеDataLinux()
        подключитьDataLinux()
        #endif
        #if FUMA_CHECKED_URL_COMPONENTS
        подключитьОбщиеURLLinux()
        подключитьURLComponentsLinux()
        подключитьСпискиШаблоновURL()
        #endif
        #if FUMA_MACOS
        подключитьХранилища(Double.self)
        подключитьХранилища(Float.self)
        подключитьХранилища(Float16.self)
        подключитьХранилища(Int.self)
        подключитьХранилища(Int8.self)
        подключитьХранилища(Int16.self)
        подключитьХранилища(Int32.self)
        подключитьХранилища(Int64.self)
        подключитьХранилища(UInt.self)
        подключитьХранилища(UInt8.self)
        подключитьХранилища(UInt16.self)
        подключитьХранилища(UInt32.self)
        подключитьХранилища(UInt64.self)
        #endif
        #if FUMA_MACOS || FUMA_TEXT || FUMA_SELECTION
        подключитьДиапазоныТекста()
        #endif
        #if FUMA_MACOS || FUMA_SELECTION
        подключитьВыделение()
        #if FUMA_UIKIT_SELECTION
        подключитьВыделениеUIKit()
        #endif
        #endif
        #if FUMA_MACOS || FUMA_EDITS
        подключитьПравки()
        #endif
        #if FUMA_MACOS || FUMA_SEQUENCE
        подключитьПоследовательности()
        #endif
        #if FUMA_MACOS || FUMA_LINUX || FUMA_TUPLES
        модуль10001()
        #endif
        #if FUMA_CHECKED_INTEGERS
        // Проверенный выпуск задаёт окончательную запись поверх совместимого общего исходника.
        подключаютсяПроверенныеЦелые = true
        подключитьОбщиеЦелыеLinux()
        подключитьОбычныеСдвиги()

        подключаютсяПроверенныеЦелые = false
        #endif
        #if FUMA_PORTABLE || FUMA_MACOS
        let известныйКод: @Sendable (Int) throws -> URLError.Code = { число in
            guard let код = Self.кодыОшибокURL.first(where: { $0.1.rawValue == число })?.1
            else { throw NSError(domain: "FUMA.URLError.Code", code: 1) }
            return код
        }
        добавить(Self.имяПроверенногоКодаURL, "URLError.Code", Self.кодПроверенногоКодаURL, известныйКод, импорт: "Foundation")
        #endif
        #if FUMA_PORTABLE && !FUMA_MACOS
        подключитьСловариFoundation()
        подключитьМножестваFoundation()
        #endif
        #if FUMA_MACOS
        подключитьОкно()
        подключитьСцену()
        подключитьБраузер()
        подключитьРастрMetal()
        основаVZ()
        #if compiler(>=6.4) && canImport(AccessoryAccess)
        if #available(macOS 27.3, *) {
            версияОбщихМодулей = "27.3"
            модуль513(); модуль514()
            версияОбщихМодулей = nil
            подключитьВыпускSDK()
            версияОбщихМодулей = "27.3"
            #if arch(arm64)
            подключитьНаследуемыеSDK()
            подключитьОбщиеМодули(пропустить: ужеПодключены)
            подключитьСловариFoundation()
            подключитьМножестваFoundation()
            подключитьКодыSDK()
            #endif
            модуль792(); модуль793(); модуль794(); модуль795(); модуль796()
            версияОбщихМодулей = nil
        }
        #endif
        #endif
    }

    private static func проверитьИндексМножества<T>(_ значение: T) throws -> T {
        guard let индекс = значение as? Int, индекс >= 0, индекс < Int.max - 1
        else { throw NSError(domain: "FUMA.IndexSet", code: 1) }
        return значение
    }

    private static func проверитьРесурс<T>(_ значение: T) throws -> T {
        guard let имя = значение as? String, !имя.isEmpty, !имя.utf8.contains(0),
              Bundle.main.url(forResource: имя, withExtension: nil) != nil
        else { throw NSError(domain: "FUMA.Bundle", code: 1) }
        return значение
    }

    #if FUMA_MACOS
    private mutating func подключитьХранилища<T: SIMDScalar>(_ тип: T.Type) {
        подключитьЗамену(T.SIMD2Storage.self)
        подключитьЗамену(T.SIMD4Storage.self)
        подключитьЗамену(T.SIMD8Storage.self)
        подключитьЗамену(T.SIMD16Storage.self)
        подключитьЗамену(T.SIMD32Storage.self)
        подключитьЗамену(T.SIMD64Storage.self)
    }

    private mutating func подключитьЗамену<S: SIMDStorage>(_ тип: S.Type) {
        let число = String(describing: S.Scalar.self)
        let имя = "\(число).SIMD\(S.scalarCount)Storage"
        let ключ = "FUMA.SIMD.replacing(\(имя),Int,\(число))"
        let выражение = "{ guard $1 >= 0, $1 < $0.scalarCount else { throw POSIXError(.ERANGE) }; var copy = $0; copy[$1] = $2; return copy } as @MainActor @Sendable (\(имя), Int, \(число)) throws -> \(имя)"
        добавить(ключ, имя, выражение, { (исходное: S, индекс: Int, значение: S.Scalar) throws -> S in
            guard индекс >= 0, индекс < исходное.scalarCount else { throw POSIXError(.ERANGE) }
            var копия = исходное
            копия[индекс] = значение
            return копия
        }, импорт: "Foundation", главныйАктор: true)
    }
    #endif

    mutating func добавить<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) throws -> Выход, импорт: String? = nil, зависимости: [String] = [],
        начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        if имя.hasPrefix("Foundation.DateInterval.init(start:"),
           let код = Эффект.защитаИнтервала(имя, тип, выражение, изменяет: false) {
            if имя == "Foundation.DateInterval.init(start:Date,duration:TimeInterval)" {
                let создать: @Sendable (Date, TimeInterval) throws -> DateInterval = { начало, длина in
                    guard длина.isFinite, длина >= 0, (начало.timeIntervalSinceReferenceDate + длина).isFinite
                    else { throw NSError(domain: "FUMA.DateInterval", code: 1) }
                    return DateInterval(start: начало, duration: длина)
                }
                добавить(имя, тип, код, создать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            } else {
                let создать: @Sendable (Date, Date) throws -> DateInterval = { начало, конец in
                    guard начало <= конец, конец.timeIntervalSince(начало).isFinite
                    else { throw NSError(domain: "FUMA.DateInterval", code: 1) }
                    return DateInterval(start: начало, end: конец)
                }
                добавить(имя, тип, код, создать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            }
            эффекты[имя] = .созданиеИнтервала
            return
        }
        if имя == "Foundation.IndexSet.init(integer:IndexSet.Element)",
           тип == "IndexSet", выражение == "{ IndexSet(integer: $0) } as @Sendable (IndexSet.Element) -> IndexSet" {
            let код = #"{ index in guard index >= 0, index < Int.max - 1 else { throw NSError(domain: "FUMA.IndexSet", code: 1) }; return IndexSet(integer: index) } as @Sendable (IndexSet.Element) throws -> IndexSet"#
            let проверенная: @Sendable (repeat each Вход) throws -> Выход = { (значения: repeat each Вход) in
                try функция(repeat Self.проверитьИндексМножества(each значения))
            }
            добавить(имя, тип, код, проверенная, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .проверкаIndexSet(.элемент)
            return
        }
        if let границаПоиска = Self.границыСтрогогоПоискаИндекса[имя],
           тип == "IndexSet.Element?",
           выражение == "{ $0.\(границаПоиска.метод)($1) } as @Sendable (IndexSet, IndexSet.Element) -> IndexSet.Element?" {
            let (метод, граница, число, поиск) = границаПоиска
            let проверенная: @Sendable (IndexSet, Int) -> Int? = { набор, индекс in
                индекс == число ? nil : поиск(набор, индекс)
            }
            let код = "{ $1 == \(граница) ? nil : $0.\(метод)($1) } as @Sendable (IndexSet, IndexSet.Element) -> IndexSet.Element?"
            добавить(имя, тип, код, проверенная, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .значениеМножестваИндексов
            return
        }
        if let переход = Self.переходыПредставленияИндексов[имя], тип == "IndexSet.RangeView.Index",
           выражение == "{ $0.index(\(переход.метка): $1) } as @Sendable (IndexSet.RangeView, IndexSet.RangeView.Index) -> IndexSet.RangeView.Index" {
            let проверенная: @Sendable (IndexSet.RangeView, Int) throws -> Int = { вид, индекс in
                let допустим = переход.вперёд
                    ? вид.startIndex <= индекс && индекс < вид.endIndex
                    : вид.startIndex < индекс && индекс <= вид.endIndex
                guard допустим else { throw NSError(domain: "FUMA.IndexSet", code: 1) }
                return переход.вперёд ? вид.index(after: индекс) : вид.index(before: индекс)
            }
            let границы = переход.вперёд
                ? "view.startIndex <= index, index < view.endIndex"
                : "view.startIndex < index, index <= view.endIndex"
            let код = #"{ view, index in guard \#(границы) else { throw NSError(domain: "FUMA.IndexSet", code: 1) }; return view.index(\#(переход.метка): index) } as @Sendable (IndexSet.RangeView, IndexSet.RangeView.Index) throws -> IndexSet.RangeView.Index"#
            добавить(имя, тип, код, проверенная, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .проверкаIndexSet(переход.вперёд ? .после : .до)
            return
        }
        #if FUMA_PORTABLE || FUMA_MACOS
        if let сравнение = Self.сравненияКурсоровIndexSet[имя], тип == "Bool",
           выражение == "{ $0 \(сравнение.знак) $1 } as @Sendable (IndexSet.Index, IndexSet.Index) -> Bool" {
            let проверить: @Sendable (КурсорIndexSet, КурсорIndexSet) throws -> Bool = { левый, правый in
                guard левый.снимок == правый.снимок else { throw NSError(domain: "FUMA.IndexSet", code: 1) }
                return сравнение.сравнить(левый.индекс, правый.индекс)
            }
            let код = #"{ (left, right) in guard left.снимок == right.снимок else { throw NSError(domain: "FUMA.IndexSet", code: 1) }; return left.индекс \#(сравнение.знак) right.индекс } as @Sendable (КурсорIndexSet, КурсорIndexSet) throws -> Bool"#
            добавить(имя, тип, код, проверить, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .проверкаIndexSet(.сравнение)
            return
        }
        if имя == "Foundation.IndexSet.Index.description(IndexSet.Index)", тип == "String",
           выражение == "{ $0.description } as @Sendable (IndexSet.Index) -> String" {
            let описать: @Sendable (КурсорIndexSet) -> String = { $0.индекс.description }
            let код = "{ $0.индекс.description } as @Sendable (КурсорIndexSet) -> String"
            добавить(имя, тип, код, описать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .значениеМножестваИндексов
            return
        }
        if let граница = Self.границыIndexSet[имя], тип == "IndexSet.Index",
           выражение == "{ $0.\(граница) } as @Sendable (IndexSet) -> IndexSet.Index" {
            let создать: @Sendable (IndexSet) -> КурсорIndexSet = { набор in
                КурсорIndexSet(снимок: набор, индекс: граница == "startIndex" ? набор.startIndex : набор.endIndex)
            }
            let код = "{ КурсорIndexSet(снимок: $0, индекс: $0.\(граница)) } as @Sendable (IndexSet) -> КурсорIndexSet"
            добавить(имя, тип, код, создать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .значениеМножестваИндексов
            return
        }
        if let переход = Self.переходыКурсораIndexSet[имя], тип == "IndexSet.Index",
           выражение == "{ $0.index(\(переход.метка): $1) } as @Sendable (IndexSet, IndexSet.Index) -> IndexSet.Index" {
            let переместить: @Sendable (IndexSet, КурсорIndexSet) throws -> КурсорIndexSet = { набор, курсор in
                let (снимок, индекс) = (курсор.снимок, курсор.индекс)
                guard набор == снимок, индекс != (переход.вперёд ? снимок.endIndex : снимок.startIndex)
                else { throw NSError(domain: "FUMA.IndexSet", code: 1) }
                return КурсорIndexSet(снимок: снимок, индекс: переход.вперёд ? снимок.index(after: индекс) : снимок.index(before: индекс))
            }
            let предел = переход.вперёд ? "endIndex" : "startIndex"
            let код = #"{ (set, cursor) in guard set == cursor.снимок, cursor.индекс != cursor.снимок.\#(предел) else { throw NSError(domain: "FUMA.IndexSet", code: 1) }; return КурсорIndexSet(снимок: cursor.снимок, индекс: cursor.снимок.index(\#(переход.метка): cursor.индекс)) } as @Sendable (IndexSet, КурсорIndexSet) throws -> КурсорIndexSet"#
            добавить(имя, тип, код, переместить, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .проверкаIndexSet(переход.вперёд ? .чтение : .назад)
            return
        }
        if имя == "Foundation.IndexSet.subscript(IndexSet,IndexSet.Index)", тип == "IndexSet.Element",
           выражение == "{ $0[$1] } as @Sendable (IndexSet, IndexSet.Index) -> IndexSet.Element" {
            let прочитать: @Sendable (IndexSet, КурсорIndexSet) throws -> Int = { набор, курсор in
                let (снимок, индекс) = (курсор.снимок, курсор.индекс)
                guard набор == снимок, индекс != снимок.endIndex else { throw NSError(domain: "FUMA.IndexSet", code: 1) }
                return снимок[индекс]
            }
            let код = #"{ (set, cursor) in guard set == cursor.снимок, cursor.индекс != cursor.снимок.endIndex else { throw NSError(domain: "FUMA.IndexSet", code: 1) }; return cursor.снимок[cursor.индекс] } as @Sendable (IndexSet, КурсорIndexSet) throws -> IndexSet.Element"#
            добавить(имя, тип, код, прочитать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .проверкаIndexSet(.чтение)
            return
        }
        #endif
        if имя == "Foundation.CharacterSet.init(charactersIn:String)", тип == "CharacterSet",
           выражение == "{ CharacterSet(charactersIn: $0) } as @Sendable (String) -> CharacterSet" {
            // В Ubuntu конструктор из смешанной строки теряет скаляры вне BMP.
            let создать: @Sendable (String) -> CharacterSet = { строка in
                var набор = CharacterSet()
                for скаляр in строка.unicodeScalars { набор.insert(скаляр) }
                return набор
            }
            let код = "{ string in var set = CharacterSet(); for scalar in string.unicodeScalars { set.insert(scalar) }; return set } as @Sendable (String) -> CharacterSet"
            добавить(имя, тип, код, создать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .значениеНабораСимволов
            return
        }
        if let правило = Self.разностиНаборовСимволов[имя], тип == "CharacterSet",
           выражение == "{ $0.\(правило.выражение)($1) } as @Sendable (CharacterSet, CharacterSet) -> CharacterSet" {
            let разность: @Sendable (CharacterSet, CharacterSet) -> CharacterSet = {
                Self.разностьНаборовСимволов($0, $1, симметрическая: правило.симметрическая)
            }
            let код = "{ разностьНаборовСимволов($0, $1, симметрическая: \(правило.симметрическая)) } as @Sendable (CharacterSet, CharacterSet) -> CharacterSet"
            добавить(имя, тип, код, разность, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .значениеНабораСимволов
            return
        }
        if имя == "Foundation.CharacterSet.isEmpty(CharacterSet)", тип == "Bool",
           выражение == "{ $0.isEmpty } as @Sendable (CharacterSet) -> Bool" {
            let пусто: @Sendable (CharacterSet) -> Bool = Self.пустойНаборСимволов
            let код = "{ пустойНаборСимволов($0) } as @Sendable (CharacterSet) -> Bool"
            добавить(имя, тип, код, пусто, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .значениеНабораСимволов
            return
        }
        if имя == "Foundation.CharacterSet.isDisjoint(CharacterSet,CharacterSet)", тип == "Bool",
           выражение == "{ $0.isDisjoint(with: $1) } as @Sendable (CharacterSet, CharacterSet) -> Bool" {
            let раздельны: @Sendable (CharacterSet, CharacterSet) -> Bool = {
                Self.пустойНаборСимволов($0.intersection($1))
            }
            let код = "{ пустойНаборСимволов($0.intersection($1)) } as @Sendable (CharacterSet, CharacterSet) -> Bool"
            добавить(имя, тип, код, раздельны, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .значениеНабораСимволов
            return
        }
        if let правило = Self.сравненияНаборовСимволов[имя], тип == "Bool",
           выражение == "{ \(правило.выражение) } as @Sendable (CharacterSet, CharacterSet) -> Bool" {
            let сравнить: @Sendable (CharacterSet, CharacterSet) -> Bool = { правило.сравнение.проверить($0, $1) }
            let код = "{ СравнениеНабораСимволов.\(правило.сравнение.rawValue).проверить($0, $1) } as @Sendable (CharacterSet, CharacterSet) -> Bool"
            добавить(имя, тип, код, сравнить, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .значениеНабораСимволов
            return
        }
        if имя == "Foundation.CharacterSet.hasMember(CharacterSet,UInt8)", тип == "Bool",
           выражение == "{ $0.hasMember(inPlane: $1) } as @Sendable (CharacterSet, UInt8) -> Bool" {
            let проверитьПлоскость: @Sendable (CharacterSet, UInt8) -> Bool = Self.плоскостьНабораСимволов
            let код = "{ плоскостьНабораСимволов($0, $1) } as @Sendable (CharacterSet, UInt8) -> Bool"
            добавить(имя, тип, код, проверитьПлоскость, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .значениеНабораСимволов
            return
        }
        // Foundation принудительно извлекает URL. Проверяем уже декодированное имя,
        // включая ссылки на ячейки. Комплект программы должен оставаться неизменным.
        if имя == Self.имяФайловогоЛитерала {
            let код = Self.кодФайловогоЛитерала(выражение)
            let проверенная: @Sendable (repeat each Вход) throws -> Выход = { (значения: repeat each Вход) in
                try функция(repeat Self.проверитьРесурс(each значения))
            }
            добавить(имя, тип, код, проверенная, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            return
        }
        добавить(имя, тип, выражение, функция, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }

    mutating func добавить<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) throws -> Выход, импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool,
        начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        // Старые полные выпуски SDK могут содержать этот конструктор.
        // Он вызывает fatalError и требует также цветовую модель.
        guard имя != "Accelerate.vImage.BufferType.init(rawValue:Int)" else { return }
        var ссылки: [Int] = []
        var номер = 0
        for типВхода in repeat (each Вход).self {
            номер += 1
            if !(типВхода is any Decodable.Type) { ссылки.append(номер) }
        }
        зарегистрировать(имя, тип, выражение, выход: Выход.self, ссылки: ссылки,
                          импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
        функции[имя] = { память, аргументы in try память.вызвать(аргументы, функция, операция: имя) }
    }

    mutating func добавитьОжидание<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) async throws -> Выход, импорт: String? = nil, зависимости: [String] = [],
        начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        добавитьОжидание(имя, тип, выражение, функция, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }

    mutating func добавитьОжидание<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) async throws -> Выход, импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool,
        начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        var ссылки: [Int] = []
        var номер = 0
        for типВхода in repeat (each Вход).self {
            номер += 1
            if !(типВхода is any Decodable.Type) { ссылки.append(номер) }
        }
        зарегистрировать(имя, тип, выражение, ожидает: true, выход: Выход.self, ссылки: ссылки,
                          импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
        функции[имя] = { память, аргументы in try await память.ожидать(аргументы, функция, операция: имя) }
    }

    // Начало выпуска защиты URL из поле.json
    private static func допускаетURL(_ value: String, _ level: UInt8) -> Bool {
        let classes: [UInt8] = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,1,5,1,1,1,1,1,1,1,1,1,3,2,2,2,2,2,2,2,2,2,2,1,1,0,1,0,4,3,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,1,0,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,1,0];
        var remaining = 0;
        for byte in value.utf8 {
            guard byte < 128 else { return false };
            let kind = classes[Int(byte)];
            if remaining > 0 {
                guard kind == 2 else { return false };
                remaining -= 1
            } else if kind == 5 {
                remaining = 2
            } else if kind == 0 || kind > level {
                return false
            }
        };
        return remaining == 0
    }
    private static let кодПроверкиURL = #"{ (value: String, level: UInt8) -> Bool in let classes: [UInt8] = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,1,5,1,1,1,1,1,1,1,1,1,3,2,2,2,2,2,2,2,2,2,2,1,1,0,1,0,4,3,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,1,0,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,1,0]; var remaining = 0; for byte in value.utf8 { guard byte < 128 else { return false }; let kind = classes[Int(byte)]; if remaining > 0 { guard kind == 2 else { return false }; remaining -= 1 } else if kind == 5 { remaining = 2 } else if kind == 0 || kind > level { return false } }; return remaining == 0 }"#
    // Конец выпуска защиты URL
    mutating func добавитьИзменение<Первый: Sendable, each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (inout Первый, repeat each Вход) throws -> Выход, импорт: String? = nil, зависимости: [String] = [],
        начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        if имя.hasPrefix("Foundation.URLComponents."), тип == "Void",
           Эффект.определить(имя, тип, выражение, изменяет: true) == .изменениеКомпонентовURL {
            // Начало регистраций полей URL
            if имя == "Foundation.URLComponents.percentEncodedUser(URLComponents,String?) set" {
                let задать: @Sendable (inout URLComponents, String?) throws -> Void = { url, value in
                    if let value, !Self.допускаетURL(value, 2) { throw NSError(domain: "FUMA.URLComponents", code: 3) }
                    url.percentEncodedUser = value
                }
                let код = "{ if let value = $1, !(\(Self.кодПроверкиURL))(value, 2) { throw NSError(domain: \"FUMA.URLComponents\", code: 3) }; $0.percentEncodedUser = $1 } as @Sendable (inout URLComponents, String?) throws -> Void"
                добавитьИзменение(имя, тип, код, задать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
                эффекты[имя] = .записьКодировкиURL
                return
            }
            if имя == "Foundation.URLComponents.percentEncodedPassword(URLComponents,String?) set" {
                let задать: @Sendable (inout URLComponents, String?) throws -> Void = { url, value in
                    if let value, !Self.допускаетURL(value, 2) { throw NSError(domain: "FUMA.URLComponents", code: 3) }
                    url.percentEncodedPassword = value
                }
                let код = "{ if let value = $1, !(\(Self.кодПроверкиURL))(value, 2) { throw NSError(domain: \"FUMA.URLComponents\", code: 3) }; $0.percentEncodedPassword = $1 } as @Sendable (inout URLComponents, String?) throws -> Void"
                добавитьИзменение(имя, тип, код, задать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
                эффекты[имя] = .записьКодировкиURL
                return
            }
            if имя == "Foundation.URLComponents.percentEncodedPath(URLComponents,String) set" {
                let задать: @Sendable (inout URLComponents, String) throws -> Void = { url, value in
                    if !Self.допускаетURL(value, 3) { throw NSError(domain: "FUMA.URLComponents", code: 3) }
                    url.percentEncodedPath = value
                }
                let код = "{ if !(\(Self.кодПроверкиURL))($1, 3) { throw NSError(domain: \"FUMA.URLComponents\", code: 3) }; $0.percentEncodedPath = $1 } as @Sendable (inout URLComponents, String) throws -> Void"
                добавитьИзменение(имя, тип, код, задать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
                эффекты[имя] = .записьКодировкиURL
                return
            }
            if имя == "Foundation.URLComponents.percentEncodedQuery(URLComponents,String?) set" {
                let задать: @Sendable (inout URLComponents, String?) throws -> Void = { url, value in
                    if let value, !Self.допускаетURL(value, 4) { throw NSError(domain: "FUMA.URLComponents", code: 3) }
                    url.percentEncodedQuery = value
                }
                let код = "{ if let value = $1, !(\(Self.кодПроверкиURL))(value, 4) { throw NSError(domain: \"FUMA.URLComponents\", code: 3) }; $0.percentEncodedQuery = $1 } as @Sendable (inout URLComponents, String?) throws -> Void"
                добавитьИзменение(имя, тип, код, задать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
                эффекты[имя] = .записьКодировкиURL
                return
            }
            if имя == "Foundation.URLComponents.percentEncodedFragment(URLComponents,String?) set" {
                let задать: @Sendable (inout URLComponents, String?) throws -> Void = { url, value in
                    if let value, !Self.допускаетURL(value, 4) { throw NSError(domain: "FUMA.URLComponents", code: 3) }
                    url.percentEncodedFragment = value
                }
                let код = "{ if let value = $1, !(\(Self.кодПроверкиURL))(value, 4) { throw NSError(domain: \"FUMA.URLComponents\", code: 3) }; $0.percentEncodedFragment = $1 } as @Sendable (inout URLComponents, String?) throws -> Void"
                добавитьИзменение(имя, тип, код, задать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
                эффекты[имя] = .записьКодировкиURL
                return
            }
            // Конец регистраций полей URL
            if имя == "Foundation.URLComponents.port(URLComponents,Int?) set" {
                let задать: @Sendable (inout URLComponents, Int?) throws -> Void = { url, порт in
                    if let порт, порт < 0 { throw NSError(domain: "FUMA.URLComponents", code: 2) }
                    url.port = порт
                }
                let код = Эффект.portURL.replacingOccurrences(of: "POSIXError(.ERANGE)", with: #"NSError(domain: "FUMA.URLComponents", code: 2)"#)
                добавитьИзменение(имя, тип, код, задать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
                эффекты[имя] = .записьПортаURL
                return
            }
            if имя == "Foundation.URLComponents.scheme(URLComponents,String?) set" {
                let задать: @Sendable (inout URLComponents, String?) throws -> Void = { url, схема in
                    if let схема {
                        let буква = { (b: UInt8) in (65...90).contains(b) || (97...122).contains(b) }
                        guard let первая = схема.utf8.first, буква(первая),
                              схема.utf8.dropFirst().allSatisfy({ буква($0) || (48...57).contains($0) || [43, 45, 46].contains($0) })
                        else { throw NSError(domain: "FUMA.URLComponents", code: 1) }
                    }
                    url.scheme = схема
                }
                let код = Эффект.schemeURL.replacingOccurrences(of: "POSIXError(.EINVAL)", with: #"NSError(domain: "FUMA.URLComponents", code: 1)"#)
                добавитьИзменение(имя, тип, код, задать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
                эффекты[имя] = .записьСхемыURL
                return
            }
        }
        if let код = Эффект.защитаИнтервала(имя, тип, выражение, изменяет: true) {
            if имя == "Foundation.DateInterval.duration(DateInterval,TimeInterval) set" {
                let задать: @Sendable (inout DateInterval, TimeInterval) throws -> Void = { интервал, длина in
                    guard интервал.duration >= 0, интервал.end.timeIntervalSinceReferenceDate.isFinite,
                          длина.isFinite, длина >= 0, (интервал.start.timeIntervalSinceReferenceDate + длина).isFinite
                    else { throw NSError(domain: "FUMA.DateInterval", code: 1) }
                    интервал.duration = длина
                }
                добавитьИзменение(имя, тип, код, задать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            } else {
                let задать: @Sendable (inout DateInterval, Date) throws -> Void = { интервал, конец in
                    guard интервал.duration >= 0, интервал.end.timeIntervalSinceReferenceDate.isFinite,
                          интервал.start <= конец, конец.timeIntervalSince(интервал.start).isFinite
                    else { throw NSError(domain: "FUMA.DateInterval", code: 1) }
                    интервал.end = конец
                }
                добавитьИзменение(имя, тип, код, задать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            }
            эффекты[имя] = .записьИнтервала
            return
        }
        if имя == "Foundation.CharacterSet.insert(CharacterSet,String) mutating", тип == "Void",
           выражение == "{ $0.insert(charactersIn: $1) } as @Sendable (inout CharacterSet, String) -> Void" {
            let вставить: @Sendable (inout CharacterSet, String) -> Void = { набор, строка in
                for скаляр in строка.unicodeScalars { набор.insert(скаляр) }
            }
            let код = "{ set, string in for scalar in string.unicodeScalars { set.insert(scalar) } } as @Sendable (inout CharacterSet, String) -> Void"
            добавитьИзменение(имя, тип, код, вставить, импорт: импорт, зависимости: зависимости, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .изменениеНабораСимволов
            return
        }
        if имя == "Foundation.CharacterSet.remove(CharacterSet,String) mutating", тип == "Void",
           выражение == "{ $0.remove(charactersIn: $1) } as @Sendable (inout CharacterSet, String) -> Void" {
            let удалить: @Sendable (inout CharacterSet, String) -> Void = { набор, строка in
                for скаляр in строка.unicodeScalars { набор.remove(скаляр) }
            }
            let код = "{ set, string in for scalar in string.unicodeScalars { set.remove(scalar) } } as @Sendable (inout CharacterSet, String) -> Void"
            добавитьИзменение(имя, тип, код, удалить, импорт: импорт, зависимости: зависимости, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .изменениеНабораСимволов
            return
        }
        if let правило = Self.разностиНаборовСимволов[имя], тип == "Void",
           выражение == "{ $0.\(правило.выражение)($1) } as @Sendable (inout CharacterSet, CharacterSet) -> Void" {
            let изменить: @Sendable (inout CharacterSet, CharacterSet) -> Void = {
                $0 = Self.разностьНаборовСимволов($0, $1, симметрическая: правило.симметрическая)
            }
            let код = "{ $0 = разностьНаборовСимволов($0, $1, симметрическая: \(правило.симметрическая)) } as @Sendable (inout CharacterSet, CharacterSet) -> Void"
            добавитьИзменение(имя, тип, код, изменить, импорт: импорт, зависимости: зависимости, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .изменениеНабораСимволов
            return
        }
        if имя == "Foundation.IndexSet.shift(IndexSet,IndexSet.Element,Int) mutating", тип == "Void",
           выражение == "{ $0.shift(startingAt: $1, by: $2) } as @Sendable (inout IndexSet, IndexSet.Element, Int) -> Void" {
            let проверенная: @Sendable (inout IndexSet, Int, Int) throws -> Void = { набор, индекс, сдвиг in
                let индекс = try Self.проверитьИндексМножества(индекс)
                guard сдвиг != Int.min else { throw NSError(domain: "FUMA.IndexSet", code: 1) }
                guard сдвиг != 0, let последний = набор.last else { return }
                if сдвиг > 0 {
                    guard последний >= индекс else { return }
                    guard сдвиг < (Int.max - 1) - последний else { throw NSError(domain: "FUMA.IndexSet", code: 1) }
                }
                набор.shift(startingAt: индекс, by: сдвиг)
            }
            let код = #"{ (set: inout IndexSet, start: IndexSet.Element, delta: Int) in guard start >= 0, start < Int.max - 1, delta != Int.min else { throw NSError(domain: "FUMA.IndexSet", code: 1) }; guard delta != 0, let last = set.last else { return }; if delta > 0 { guard last >= start else { return }; guard delta < (Int.max - 1) - last else { throw NSError(domain: "FUMA.IndexSet", code: 1) } }; set.shift(startingAt: start, by: delta) } as @Sendable (inout IndexSet, IndexSet.Element, Int) throws -> Void"#
            добавитьИзменение(имя, тип, код, проверенная, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .проверенноеИзменениеIndexSet(.сдвиг)
            return
        }
        if let действие = Self.измененияИндексаМножества[имя], тип == "IndexSet.Element?",
           выражение == "{ $0.\(действие.метод) } as @Sendable (inout IndexSet, IndexSet.Element) -> IndexSet.Element?" {
            let проверенная: @Sendable (inout IndexSet, Int) throws -> Int? = { набор, индекс in
                let индекс = try Self.проверитьИндексМножества(индекс)
                let прежний = набор.contains(индекс) ? индекс : nil
                действие.изменить(&набор, индекс)
                return прежний
            }
            let код = #"{ (set: inout IndexSet, index: IndexSet.Element) in guard index >= 0, index < Int.max - 1 else { throw NSError(domain: "FUMA.IndexSet", code: 1) }; let previous = set.contains(index) ? index : nil; _ = \#(действие.выражение); return previous } as @Sendable (inout IndexSet, IndexSet.Element) throws -> IndexSet.Element?"#
            добавитьИзменение(имя, тип, код, проверенная, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
            эффекты[имя] = .проверенноеИзменениеIndexSet(.элемент)
            return
        }
        добавитьИзменение(имя, тип, выражение, функция, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }

    mutating func добавитьИзменение<Первый, each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (inout Первый, repeat each Вход) throws -> Выход, импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool,
        начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        var ссылки: [Int] = [1]
        var номер = 1
        for типВхода in repeat (each Вход).self {
            номер += 1
            if !(типВхода is any Decodable.Type) { ссылки.append(номер) }
        }
        зарегистрировать(имя, тип, выражение, изменяет: true, выход: Выход.self, ссылки: ссылки,
                          импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
        функции[имя] = { память, аргументы in try память.изменить(аргументы, функция, операция: имя) }
    }

    #if FUMA_MACOS || FUMA_SEQUENCE
    private var сПредставлением = Set<String>()

    mutating func добавитьСПредставлением<each Вход: Decodable, Выход, Вид: Encodable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) throws -> Выход,
        _ представление: String, _ вид: @escaping @MainActor @Sendable (Выход) -> Вид
    ) {
        сПредставлением.insert(имя)
        let ключ = String(reflecting: имя)
        let команда = "    try обработать(\(ключ)) { args in try вызватьСПредставлением(&память, \(ключ), args, \(выражение), \(представление)) }"
        зарегистрировать(имя, тип, выражение, команда: команда, выход: Вид.self, ссылки: [],
                         импорт: "Swift", зависимости: [], главныйАктор: true, начинаяСMacOS: nil)
        функции[имя] = { память, аргументы in
            try вызватьСПредставлением(&память, имя, аргументы, функция, вид)
        }
    }
    #endif

    mutating func сИмпортамиПереводаSDK(_ импорты: [String], _ зарегистрировать: (inout Self) -> Void) {
        let прежние = импортыПереводаSDK
        импортыПереводаSDK += импорты
        defer { импортыПереводаSDK = прежние }
        зарегистрировать(&self)
    }

    mutating func добавитьНедоступную(_ имя: String) {
        // Перевод сохраняет место отказа в потоке. Каталог вызовов не объявляет этот ключ доступным.
        #if FUMA_MACOS
        let запись = ТекстВызоваAPI(имя: имя, доступен: false)
        инструкции[имя] = { ([], try запись.исходник()) }
        #else
        инструкции[имя] = { ([], "    \(Self.отказПеревода(имя))") }
        #endif
    }

    private static func отказПеревода(_ имя: String) -> String {
        "try обработать(\"\(имя)\") { _ in throw ПамятьAPI.Отказ.имя }"
    }

    private mutating func зарегистрировать(_ имя: String, _ тип: String, _ выражение: String, команда: String? = nil,
                                            изменяет: Bool = false, ожидает: Bool = false, выход: Any.Type, ссылки: [Int], импорт: String?, зависимости: [String],
                                            главныйАктор: Bool, начинаяСMacOS: String?, условиеApple: String? = nil) {
        let начинаяСMacOS = начинаяСMacOS ?? версияОбщихМодулей
        let эффект = Эффект.определить(имя, тип, выражение, изменяет: изменяет)
        эффекты[имя] = эффект == .неизвестен ? nil : эффект
        let короткое = сократить(имя)
        #if FUMA_LINUX
        // Порог Apple относится к переносу сгенерированного Swift, а не к каталогу Linux.
        let порогКаталога: String? = nil
        #else
        let порогКаталога = начинаяСMacOS
        #endif
        // TimeInterval и Double — один тип Swift. Сохраняем имя результата прежнего Linux-контракта.
        let типКаталога = имя == "FoundationEssentials.Date.timeIntervalBetween1970AndReferenceDate()"
            && тип == "Double" && выход == TimeInterval.self ? "TimeInterval" : тип

        let запись = Запись(операция: имя, короткоеИмя: короткое, возвращает: типКаталога,
                           требуетСохранения: выход == Void.self || выход is any Encodable.Type ? nil : true,
                           ссылки: ссылки.isEmpty ? nil : ссылки, главныйАктор: главныйАктор ? true : nil,
                           начинаяСMacOS: порогКаталога)
        #if FUMA_CHECKED_INTEGERS
        if подключаютсяПроверенныеЦелые, инструкции[имя] != nil,
           let индекс = записи.lastIndex(where: { $0.операция == имя }) {
            записи[индекс] = запись
            ожидания.remove(имя)
        } else {
            записи.append(запись)
        }
        #else
        записи.append(запись)
        #endif
        if ожидает { ожидания.insert(имя) }
        #if FUMA_MACOS
        let записьТекста = ТекстВызоваAPI(
            имя: имя, выражение: выражение, команда: команда,
            изменяет: изменяет, ожидает: ожидает, версия: начинаяСMacOS, условие: условиеApple)
        let пространство = String(имя.prefix { $0 != "." })
        let импортыSDK = импортыПереводаSDK
        #if canImport(FoundationEssentials)
        let foundationEssentials = true
        #else
        let foundationEssentials = false
        #endif
        инструкции[имя] = {
            let модули = try ТекстВызоваAPI.импорты(
                пространство: пространство, импорт: импорт, foundationEssentials: foundationEssentials,
                зависимости: зависимости, импортыSDK: импортыSDK)
            return (модули, try записьТекста.исходник())
        }
        #else
        let функция = ожидает ? "await выполнитьОжидание" : изменяет ? "выполнитьИзменение" : "выполнить"
        var вызов = команда ?? "    try \(функция)(&память, \"\(имя)\", \(выражение))"
        if let версия = начинаяСMacOS {
            let условие = условиеApple ?? "macOS \(версия)"
            вызов = """
                if #available(\(условие), *) {
                \(вызов)
                } else {
                    \(Self.отказПеревода(имя))
                }
            """
        }
        let текст = вызов
        let модуль = импорт ?? String(имя.prefix { $0 != "." })
        #if canImport(FoundationEssentials)
        let модульПеревода = модуль
        #else
        let модульПеревода = модуль == "FoundationEssentials" ? "Foundation" : модуль
        #endif
        let модули = [модульПеревода] + зависимости + импортыПереводаSDK
        инструкции[имя] = { (модули, текст) }
        #endif
    }

    /// В исходник попадают только выражения из собранных привязок.
    func перевести(_ операции: [String], блоки: [Int: Int] = [:]) throws -> String {
        try исходники(операции, раздельно: false, блоки: блоки)["main.swift"]!
    }

    func исходники(_ операции: [String], раздельно: Bool, блоки: [Int: Int] = [:]) throws -> [String: String] {
        guard !операции.isEmpty else { throw Отказ.аргументы }
        let сокращения = Set(операции.filter { $0.hasPrefix("sha256:") }).sorted()
        let операции = try операции.map(полноеИмя)
        var конецБлока = 0
        var последниеШаги: Set<Int> = []
        for (начало, число) in блоки.sorted(by: { $0.key < $1.key }) {
            guard начало >= конецБлока, операции.indices.contains(начало), (1...16).contains(число),
                  число <= операции.count - начало,
                  операции[начало..<начало + число].allSatisfy(синхронныйВызов)
            else { throw Отказ.аргументы }
            конецБлока = начало + число
            последниеШаги.insert(конецБлока - 1)
        }
        #if os(Linux)
        var модули: Set<String> = ["Foundation", "Glibc"]
        #else
        var модули: Set<String> = ["Foundation", "Darwin"]
        #endif
        var файлы: [[String]: [String]] = [:]
        var части: [String] = []
        let ожидает = операции.contains { ожидания.contains($0) }
        var предыдущая: [String]?
        for (индекс, имя) in операции.enumerated() {
            let инструкция: (модули: [String], код: String)
            if имя == "освободить-значение" {
                инструкция = (["Foundation"], "    try освободить(&память)")
            } else if let запись = инструкции[имя] {
                инструкция = try запись()
            } else { throw Отказ.имя }
            if !раздельно { модули.formUnion(инструкция.модули) }
            let группа = раздельно ? Set(инструкция.модули + ["Foundation"]).sorted() : []
            if группа != предыдущая || индекс.isMultiple(of: 48) {
                if let предыдущая { файлы[предыдущая, default: []].append("}") }
                файлы[группа, default: []].append("@MainActor func часть\(индекс)(_ память: inout ПамятьAPI)\(ожидает ? " async" : "") throws {")
                части.append("    try \(ожидает ? "await " : "")часть\(индекс)(&память)")
                предыдущая = группа
            }
            if let число = блоки[индекс] {
                let ключи = Array(операции[индекс..<индекс + число])
                файлы[группа, default: []].append("    try начатьСобытие(&память, ключи: \(String(reflecting: ключи)))")
            }
            файлы[группа, default: []].append(инструкция.код)
            if последниеШаги.contains(индекс) {
                файлы[группа, default: []].append("    try закончитьСобытие(&память)")
            }
        }
        if let предыдущая { файлы[предыдущая, default: []].append("}") }
        var результат: [String: String] = [:]
        var память = текстПамятиAPI
        // В самостоятельной программе Character может не иметь соответствия Codable.
        if операции.contains(where: { ключ in
            ключ.hasPrefix("Swift.") && ключ.split(whereSeparator: { !$0.isLetter && !$0.isNumber && $0 != "_" }).contains("Character")
        }) {
            let чтение = "guard let декодируемый = тип as? any Decodable.Type,"
            let запись = "guard let представление = результат as? any Encodable"
            let проверка = "!(выход is any Encodable.Type)"
            guard память.contains(чтение), память.contains(запись), память.contains(проверка)
            else { throw ПамятьAPI.Отказ.аргументы }
            память = память.replacingOccurrences(of: чтение, with: """
                if тип == Character.self {
                            guard let строка = try? JSONDecoder().decode(String.self, from: Data(текст.utf8)),
                                  строка.count == 1, let знак = строка.first as? T else { throw Отказ.аргументы }
                            return знак
                        }
                        \(чтение)
                """)
                .replacingOccurrences(of: проверка, with: "выход != Character.self && " + проверка)
                .replacingOccurrences(of: запись, with: """
                if let знак = результат as? Character { return try Self.строка(String(знак)) }
                        \(запись)
                """)
        }
        // Приведение к классовому протоколу может запустить мост Foundation.
        let проверитьТипВладельца = операции.contains { имя in
            #if os(Linux)
            имя.hasPrefix("FoundationEssentials.") || имя.hasPrefix("Foundation.DateInterval.")
            #else
            имя.hasPrefix("FoundationEssentials.DateInterval.") || имя.hasPrefix("Foundation.DateInterval.")
            #endif
        }
        if проверитьТипВладельца {
            for имя in ["значение", "вход"] {
                память = память.replacingOccurrences(
                    of: "if let владелец = \(имя) as?",
                    with: "if Swift.type(of: \(имя) as Any) is any СостояниеВладенияAPI.Type, let владелец = \(имя) as?")
            }
        }
        var строки = модули.sorted().map { "import " + $0 } + [память]
        if операции.contains("Foundation.CharacterSet.isEmpty(CharacterSet)") ||
            операции.contains("Foundation.CharacterSet.isDisjoint(CharacterSet,CharacterSet)") {
            строки.append("""
                private func пустойНаборСимволов(_ набор: CharacterSet) -> Bool {
                    набор.bitmapRepresentation.enumerated().allSatisfy { смещение, байт in
                        байт == 0 || (смещение >= 8192 && (смещение - 8192).isMultiple(of: 8193))
                    }
                }
                """)
        }

        if операции.contains(where: { Self.сравненияНаборовСимволов[$0] != nil || Self.разностиНаборовСимволов[$0] != nil }) {
            строки.append("""
                private func плоскостиНабораСимволов(_ набор: CharacterSet) -> [UInt8: Data] {
                    let биты = набор.bitmapRepresentation
                    var итог: [UInt8: Data] = [0: биты.prefix(8192)]
                    for заголовок in stride(from: 8192, to: биты.count, by: 8193) {
                        итог[биты[заголовок]] = биты.dropFirst(заголовок + 1).prefix(8192)
                    }
                    return итог
                }
                """)
        }
        if операции.contains(where: { Self.разностиНаборовСимволов[$0] != nil }) {
            строки.append("""
                private func разностьНаборовСимволов(
                    _ левый: CharacterSet, _ правый: CharacterSet, симметрическая: Bool
                ) -> CharacterSet {
                    let слева = плоскостиНабораСимволов(левый)
                    let справа = плоскостиНабораСимволов(правый)
                    let плоскости = симметрическая ? Set(слева.keys).union(справа.keys) : Set(слева.keys)
                    let нули = Data(repeating: 0, count: 8192)
                    var результат = Data()
                    for плоскость in плоскости.sorted() {
                        let а = слева[плоскость] ?? нули
                        let б = справа[плоскость] ?? нули
                        let биты = Data(zip(а, б).map { симметрическая ? $0 ^ $1 : $0 & ~$1 })
                        if плоскость != 0 {
                            guard биты.contains(where: { $0 != 0 }) else { continue }
                            результат.append(плоскость)
                        }
                        результат.append(биты)
                    }
                    return CharacterSet(bitmapRepresentation: результат)
                }
                """)
        }
        if операции.contains(where: { Self.сравненияНаборовСимволов[$0] != nil }) {
            строки.append("""
                private enum СравнениеНабораСимволов: Sendable {
                    case равны, различны, часть, содержащий, строгаяЧасть, строгоСодержащий

                    private static func включено(_ часть: [UInt8: Data], в целое: [UInt8: Data]) -> Bool {
                        часть.allSatisfy { плоскость, биты in
                            guard let другиеБиты = целое[плоскость] else { return !биты.contains { $0 != 0 } }
                            return zip(биты, другиеБиты).allSatisfy { $0 & $1 == $0 }
                        }
                    }

                    func проверить(_ левый: CharacterSet, _ правый: CharacterSet) -> Bool {
                        let слева = плоскостиНабораСимволов(левый)
                        let справа = плоскостиНабораСимволов(правый)
                        let левоВПравом = Self.включено(слева, в: справа)
                        switch self {
                        case .часть: return левоВПравом
                        case .содержащий: return Self.включено(справа, в: слева)
                        case .равны: return левоВПравом && Self.включено(справа, в: слева)
                        case .различны: return !левоВПравом || !Self.включено(справа, в: слева)
                        case .строгаяЧасть: return левоВПравом && !Self.включено(справа, в: слева)
                        case .строгоСодержащий: return !левоВПравом && Self.включено(справа, в: слева)
                        }
                    }
                }
                """)
        }
        if операции.contains("Foundation.CharacterSet.hasMember(CharacterSet,UInt8)") {
            строки.append("""
                private func плоскостьНабораСимволов(_ набор: CharacterSet, _ плоскость: UInt8) -> Bool {
                    guard плоскость <= 16 else { return false }
                    let биты = набор.bitmapRepresentation
                    if плоскость == 0 { return биты.prefix(8192).contains { $0 != 0 } }
                    for заголовок in stride(from: 8192, to: биты.count, by: 8193) where биты[заголовок] == плоскость {
                        return биты.dropFirst(заголовок + 1).prefix(8192).contains { $0 != 0 }
                    }
                    return false
                }
                """)
        }

        #if FUMA_PORTABLE || FUMA_MACOS
        if операции.contains(where: {
            Self.границыIndexSet[$0] != nil || Self.переходыКурсораIndexSet[$0] != nil ||
                Self.сравненияКурсоровIndexSet[$0] != nil ||
                $0 == "Foundation.IndexSet.subscript(IndexSet,IndexSet.Index)" ||
                $0 == "Foundation.IndexSet.Index.description(IndexSet.Index)"
        }) {
            строки.append("""
                struct КурсорIndexSet: Sendable {
                    let снимок: IndexSet
                    let индекс: IndexSet.Index
                }
                """)
        }
        #endif
        if !сокращения.isEmpty {
            строки += ["private func полноеИмя(_ ключ: String) -> String {", "    switch ключ {"]
            for ключ in сокращения {
                let имя = try полноеИмя(ключ)
                строки.append("    case \(String(reflecting: ключ)): return \(String(reflecting: имя))")
            }
            строки += ["    default: return ключ", "    }", "}"]
        }
        let типСодержимого = операции.contains("тип-содержимого")
        if типСодержимого { строки.append(текстТипаСодержимогоAPI) }
        let имяЗапроса = сокращения.isEmpty ? "запрос.операция" : "полноеИмя(запрос.операция)"
        if !блоки.isEmpty { строки.append(текстАргументовСобытияAPI) }
        строки.append(Self.обработчик(имяЗапроса, типСодержимого: типСодержимого, события: !блоки.isEmpty))
        #if FUMA_MACOS || FUMA_EDITS
        let редактор = операции.contains { $0.hasPrefix("FUMA.Editor.") }
        #if FUMA_MACOS || FUMA_SELECTION
        if редактор { строки.append(текстРедактораAPI) }
        #endif
        if редактор || операции.contains(where: { $0.hasPrefix("FUMA.Edit.") }) {
            строки.append(текстПравкиAPI)
        }
        #endif
        #if FUMA_MACOS || FUMA_SEQUENCE
        if операции.contains(where: сПредставлением.contains) { строки.append(текстПредставленияAPI) }
        if операции.contains(where: {
            $0.hasPrefix("FUMA.Function.") || $0.hasPrefix("Swift.Sequence.") ||
            (($0.hasPrefix("Swift.Dictionary.") || $0.hasPrefix("Swift.Optional.")) && $0.contains("->")) ||
            (($0.hasPrefix("Swift.Collection.") || $0.hasPrefix("Swift.BidirectionalCollection.")) && $0.contains("->"))
        }) {
            строки.append(текстФункцииAPI)
        }
        #endif
        #if FUMA_MACOS || FUMA_SELECTION
        #if FUMA_UIKIT_SELECTION
        let выделение = операции.contains { ключиВыделенияAPI.contains($0) || ключиВыделенияUIKit.contains($0) }
        #else
        let выделение = операции.contains(where: ключиВыделенияAPI.contains)
        #endif
        if выделение { строки.append(текстВыделенияAPI) }
        #elseif FUMA_TEXT
        let выделение = false
        #endif
        #if FUMA_MACOS || FUMA_TEXT || FUMA_SELECTION
        if выделение || операции.contains(where: ключиДиапазонаТекстаAPI.contains) {
            строки.append(текстДиапазонаТекстаAPI)
        }
        #endif
        #if FUMA_MACOS
        if операции.contains(where: { $0.hasPrefix("FUMA.Metal.") }) {
            строки.append(текстРастраMetal)
        }
        if операции.contains(where: { $0.hasPrefix("FUMA.Web.") }) {
            строки.append(текстБраузераAPI)
        }
        if операции.contains(where: { $0.hasPrefix("FUMA.Codex.") }) {
            строки.append(текстОкнаAPI)
        }
        #endif
        if раздельно {
            let группы = файлы.keys.sorted { $0.lexicographicallyPrecedes($1) }
            for (номер, группа) in группы.enumerated() {
                let импорты = группа.map { "import " + $0 }
                результат["часть-\(номер).swift"] = (импорты + файлы[группа]!).joined(separator: "\n") + "\n"
            }
        } else {
            строки += файлы[[]]!
        }
        строки += ["do {", "    var память = ПамятьAPI()"] + части
        строки += ["    guard getchar() == EOF else { throw Отказ.поток }",
                   "} catch {", "    exit(2)", "}", ""]
        результат["main.swift"] = строки.joined(separator: "\n")
        return результат.mapValues { "// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.\n" + $0 }
    }

    private static func обработчик(_ операция: String, типСодержимого: Bool, события: Bool) -> String {
        let дополнительныйОтказ = типСодержимого ? "\n    } catch let отказ as ОтказТипаСодержимого {\n        ответ.ошибка = отказ.rawValue" : ""
        let типЗапроса = события ? "typealias Запрос = ЗапросПотокаAPI" : """
        struct Запрос: Decodable {
            let id: String
            let операция: String
            let аргументы: [String: String]
        }
        """
        let актор = события ? "@MainActor " : ""
        let получитьЗапрос = события ? "guard let запрос = try прочитать(имя) else { return }" : "let запрос = try прочитать(имя)"
        let общийОтказ = события ? "\n    } catch {\n        ответ.ошибка = \"ошибка-вызова\"" : ""
        let учестьОтвет = события ? "\n    if let значение = ответ.результат { событие?.ответы.append(значение) }\n    else { событие?.остановлено = true }" : ""
        let чтение = события ? чтениеСобытий(операция) : """
        func прочитать(_ имя: String) throws -> Запрос {
            var строка = Data()
            while true {
                let байт = getchar()
                if байт == 10 { break }
                guard байт != EOF, строка.count < \(ПотокНативныхВызовов.пределСтроки) else { throw Отказ.поток }
                строка.append(UInt8(байт))
            }
            let декодер = JSONDecoder()
            let запрос = try декодер.decode(Запрос.self, from: строка)
            guard \(операция) == имя, !запрос.id.isEmpty else { throw Отказ.поток }

            return запрос
        }
        """
        return """
        \(типЗапроса)
        struct Ответ: Encodable {
            let id: String
            let процесс = getpid()
            var результат: String?
            var ошибка: String?
            var сбой: ПамятьAPI.Сбой?
        }
        enum Отказ: Error { case поток }

        \(чтение)

        \(актор)func обработать(_ имя: String, _ действие: ([String: String]) throws -> String) throws {
            \(получитьЗапрос)
            try отправить(запрос, Result { try действие(запрос.аргументы) })
        }

        \(актор)func отправить(_ запрос: Запрос, _ результат: Result<String, any Error>) throws {
            let кодировщик = JSONEncoder()
            кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
            var ответ = Ответ(id: запрос.id)
            do {
                ответ.результат = try результат.get()
            } catch let причина as ПамятьAPI.Сбой {
                ответ.ошибка = "ошибка-api"
                ответ.сбой = причина
            } catch let отказ as ПамятьAPI.Отказ {
                ответ.ошибка = отказ.rawValue\(дополнительныйОтказ)\(общийОтказ)
            }\(учестьОтвет)
            try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(ответ) + Data([10]))
        }

        @MainActor func выполнить<each Вход, Выход>(
            _ память: inout ПамятьAPI, _ имя: String, _ функция: @MainActor @Sendable (repeat each Вход) throws -> Выход
        ) throws {
            try обработать(имя) { try память.вызвать($0, функция, операция: имя) }
        }

        @MainActor func выполнитьОжидание<each Вход, Выход>(
            _ память: inout ПамятьAPI, _ имя: String, _ функция: @MainActor @Sendable (repeat each Вход) async throws -> Выход
        ) async throws {
            \(получитьЗапрос)
            let результат: Result<String, any Error>
            do { результат = .success(try await память.ожидать(запрос.аргументы, функция, операция: имя)) }
            catch { результат = .failure(error) }
            try отправить(запрос, результат)
        }

        @MainActor func выполнитьИзменение<Первый, each Вход, Выход>(
            _ память: inout ПамятьAPI, _ имя: String,
            _ функция: @MainActor @Sendable (inout Первый, repeat each Вход) throws -> Выход
        ) throws {
            try обработать(имя) { try память.изменить($0, функция, операция: имя) }
        }

        @MainActor func освободить(_ память: inout ПамятьAPI) throws {
            try обработать("освободить-значение") { try память.освободить($0) }
        }
        """
    }

    private static func чтениеСобытий(_ операция: String) -> String {
        let разрешить = операция == "запрос.операция" ? "{ $0 }" : "полноеИмя"
        return """
        private struct ИсполняемоеСобытие {
            let план: СобытиеПотокаAPI
            let исходнаяПамять: ПамятьAPI
            var индекс = 0
            var ответы: [String] = []
            var остановлено = false
        }

        private var событие: ИсполняемоеСобытие?

        private func прочитатьСтроку(_ предел: Int) throws -> СтрокаПотокаAPI {
            var данные = Data()
            while true {
                let байт = getchar()
                if байт == 10 { break }
                guard байт != EOF, данные.count < предел else { throw Отказ.поток }
                данные.append(UInt8(байт))
            }
            return try JSONDecoder().decode(СтрокаПотокаAPI.self, from: данные)
        }

        @MainActor func начатьСобытие(_ память: inout ПамятьAPI, ключи: [String]) throws {
            guard событие == nil,
                  case .событие(let пакет) = try прочитатьСтроку(ПакетСобытияAPI.пределСтроки)
            else { throw Отказ.поток }
            let план = try СобытиеПотокаAPI(пакет, разрешить: \(разрешить))
            guard план.операции == ключи else { throw Отказ.поток }
            событие = ИсполняемоеСобытие(план: план, исходнаяПамять: память)
        }

        @MainActor func закончитьСобытие(_ память: inout ПамятьAPI) throws {
            guard let текущее = событие, текущее.индекс == текущее.план.числоШагов else { throw Отказ.поток }
            память = текущее.исходнаяПамять
            событие = nil
        }

        @MainActor func прочитать(_ имя: String) throws -> Запрос? {
            if let текущее = событие {
                guard текущее.индекс < текущее.план.числоШагов else { throw Отказ.поток }
                событие?.индекс += 1
                guard !текущее.остановлено else { return nil }
                let запрос = try текущее.план.запрос(текущее.индекс, ответы: текущее.ответы)
                guard запрос.операция == имя else { throw Отказ.поток }
                return запрос
            }
            guard case .вызов(let запрос) = try прочитатьСтроку(\(ПотокНативныхВызовов.пределСтроки)),
                  \(операция) == имя, !запрос.id.isEmpty else { throw Отказ.поток }
            return запрос
        }
        """
    }

    // Сокращение и полное имя всегда проверяются по одному разрешению.
    func ключВызова(_ ключ: String) throws -> String {
        let имя = try полноеИмя(ключ)
        guard функции[имя] != nil else { throw Отказ.имя }
        return имя
    }

    func синхронныйВызов(_ полныйКлюч: String) -> Bool {
        функции[полныйКлюч] != nil && !ожидания.contains(полныйКлюч)
    }

    func допускаетПересчёт(_ полныйКлюч: String) -> Bool {
        синхронныйВызов(полныйКлюч) && эффекты[полныйКлюч]?.допускаетПересчёт == true
    }

    // Группа разворачивается по фактическому каталогу только при открытии сеанса.
    func разрешенияСеанса(_ запросы: [String]) throws -> Set<String> {
        let цикл = "AppKit.NSApplication.run(NSApplication)"
        var разрешены = Set<String>()
        for запрос in Set(запросы) {
            if запрос.hasSuffix(".*") {
                let префикс = String(запрос.dropLast())
                guard префикс.count > 1, !префикс.contains("*") else { throw Отказ.имя }
                var найдено = false
                for запись in записи where запись.операция.hasPrefix(префикс) && запись.операция != цикл {
                    разрешены.insert(запись.операция)
                    найдено = true
                }
                guard найдено else { throw Отказ.имя }
            } else {
                let имя = try ключВызова(запрос)
                guard имя != цикл else { throw Отказ.имя }
                разрешены.insert(имя)
            }
        }
        return разрешены
    }

    @MainActor func страница(_ аргументы: [String: String], разрешения: Set<String>? = nil) throws -> String {
        let набор = аргументы["набор"] ?? "полный"
        guard Set(аргументы.keys).isSubset(of: ["начало", "префикс", "эффекты", "отказы", "набор"]),
              ["полный", "основной"].contains(набор),
              ["да", "нет"].contains(аргументы["эффекты"] ?? "нет"),
              ["да", "нет"].contains(аргументы["отказы"] ?? "нет"),
              let начало = Int(аргументы["начало"] ?? "0"), начало >= 0
        else { throw Отказ.аргументы }
        let префикс = аргументы["префикс"] ?? ""
        let выбранные = набор == "основной" ? записи.prefix(числоОсновныхЗаписей) : записи[...]
        let список = префикс.isEmpty ? выбранные : ArraySlice(выбранные.filter { $0.операция.hasPrefix(префикс) })
        guard начало <= список.count else { throw Отказ.аргументы }
        let конец = начало + min(32, список.count - начало)
        var страница = Array(список[начало..<конец])
        if let разрешения {
            for i in страница.indices { страница[i].разрешена = разрешения.contains(страница[i].операция) }
        }
        let нужныЭффекты = аргументы["эффекты"] == "да"
        let нужныОтказы = аргументы["отказы"] == "да"
        if нужныЭффекты || нужныОтказы {
            for i in страница.indices {
                let эффект = эффекты[страница[i].операция] ?? .неизвестен
                if нужныЭффекты { страница[i].эффекты = эффект.описание }
                if нужныОтказы { страница[i].отказы = эффект.отказы }
            }
        }
        return try ПамятьAPI.строка(Страница(
            всего: список.count, функции: страница, далее: конец < список.count ? конец : nil))
    }

    @MainActor func вызвать(_ имя: String, аргументы: [String: String], память: inout ПамятьAPI) async throws -> String {
        let имя = try полноеИмя(имя)
        if имя == "освободить-значение" { return try память.освободить(аргументы) }
        if имя == "каталог-функций" { return try страница(аргументы) }
        guard let функция = функции[имя] else { throw Отказ.имя }
        return try await функция(&память, аргументы)
    }
}
