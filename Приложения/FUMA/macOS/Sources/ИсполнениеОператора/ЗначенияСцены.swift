#if FUMA_MACOS
import Foundation

struct СохранённыеЗначенияСцены: Codable, Equatable {
    let имя: String
    let свойства: [String: String]
}

struct СнимокЗначенийСцены: Codable {
    let профиль: String
    let объекты: [СохранённыеЗначенияСцены]
}

@MainActor struct ЗначенияСцены {
    enum Отказ: String, Error {
        case допуск = "свойство-сцены-недоступно"
        case формат = "неверные-значения-сцены"
        case расхождение = "значения-сцены-не-совпали"
    }

    private enum ТипЗначения {
        case текст, рамка, число, флаг

        func проверить(_ текст: String) throws {
            guard (1...4096).contains(текст.utf8.count) else { throw Отказ.формат }
            let данные = Data(текст.utf8)
            let json = JSONDecoder()
            switch self {
            case .текст: _ = try json.decode(String.self, from: данные)
            case .рамка: _ = try json.decode(CGRect.self, from: данные)
            case .число: _ = try json.decode(Double.self, from: данные)
            case .флаг: _ = try json.decode(Bool.self, from: данные)
            }
        }
    }

    private struct Поле {
        let имя: String
        let тип: ТипЗначения
        let читать: String
        let писать: String
        var дополнительные: [String: String] = [:]
    }

    private struct Объект {
        let имя: String
        let поля: [Поле]
    }

    private static let минимум = Поле(имя: "минимум", тип: .число,
        читать: "AppKit.NSSlider.minValue(NSSlider)", писать: "AppKit.NSSlider.minValue(NSSlider,Double) set")
    private static let максимум = Поле(имя: "максимум", тип: .число,
        читать: "AppKit.NSSlider.maxValue(NSSlider)", писать: "AppKit.NSSlider.maxValue(NSSlider,Double) set")
    private static let изменитьРазмер = "AppKit.NSView.setFrameSize(NSView,Foundation.NSSize)"
    private static let изменитьНачало = "AppKit.NSView.setFrameOrigin(NSView,Foundation.NSPoint)"
    static let записьЗаголовкаОкна = "AppKit.NSWindow.title(NSWindow,String) set"
    private static let рамкаВида = Поле(имя: "рамка", тип: .рамка, читать: "AppKit.NSView.frame(NSView)",
        писать: "AppKit.NSView.frame(NSView,Foundation.NSRect) set")

    private static let таблица: [String: [Поле]] = [
        "FUMA.Scene.window(CGRect)": [
            Поле(имя: "рамка", тип: .рамка, читать: "AppKit.NSWindow.frame(NSWindow)",
                писать: "AppKit.NSWindow.setFrame(NSWindow,Foundation.NSRect,Bool)", дополнительные: ["3": "false"]),
            Поле(имя: "заголовок", тип: .текст, читать: "AppKit.NSWindow.title(NSWindow)",
                писать: записьЗаголовкаОкна)
        ],
        "AppKit.NSView.init(frame:Foundation.NSRect)": [рамкаВида],
        "AppKit.NSControl(NSControl)->NSView": [рамкаВида],
        "AppKit.NSButton.init(frame:Foundation.NSRect)": [
            Поле(имя: "заголовок", тип: .текст, читать: "AppKit.NSButton.title(NSButton)",
                писать: "AppKit.NSButton.title(NSButton,String) set")
        ],
        "AppKit.NSSlider.init(frame:Foundation.NSRect)": [минимум, максимум],
        "AppKit.NSSlider(NSSlider)->NSControl": [
            Поле(имя: "значение", тип: .число, читать: "AppKit.NSControl.doubleValue(NSControl)",
                писать: "AppKit.NSControl.doubleValue(NSControl,Double) set")
        ],
        "QuartzCore.CALayer.init()": [
            Поле(имя: "радиус", тип: .число, читать: "QuartzCore.CALayer.cornerRadius(CALayer)",
                писать: "QuartzCore.CALayer.cornerRadius(CALayer,CGFloat) set"),
            Поле(имя: "обрезка", тип: .флаг, читать: "QuartzCore.CALayer.masksToBounds(CALayer)",
                писать: "QuartzCore.CALayer.masksToBounds(CALayer,Bool) set"),
            Поле(имя: "непрозрачность", тип: .число, читать: "QuartzCore.CALayer.opacity(CALayer)",
                писать: "QuartzCore.CALayer.opacity(CALayer,Float) set")
        ]
    ]

    private static let профиль = "fum.значения-сцены-appkit.1"
    private let объекты: [Объект]

    init(_ постройка: ПостроениеСцены, разрешены: Set<String>?) throws {
        объекты = постройка.программа.compactMap { шаг in
            guard let имя = шаг.аргументы["сохранить"], let поля = Self.таблица[шаг.операция] else { return nil }
            return Объект(имя: имя, поля: поля)
        }
        let каталог = КаталогAPI.общий
        guard объекты.allSatisfy({ объект in
            объект.поля.allSatisfy { поле in
                (разрешены.map { $0.contains(поле.читать) && $0.contains(поле.писать) } ?? true) &&
                каталог.синхронныйВызов(поле.читать) && каталог.синхронныйВызов(поле.писать)
            }
        }) else { throw Отказ.допуск }
    }

    func отслеживаетИзменение(_ шаг: ШагСобытияFUMA) -> Bool {
        guard let цель = шаг.аргументы["1"],
              let объект = объекты.first(where: { "@" + $0.имя == цель }),
              шаг.аргументы["сохранить"] == nil else { return false }
        let операция = шаг.операция == Self.изменитьРазмер || шаг.операция == Self.изменитьНачало
            ? Self.рамкаВида.писать : шаг.операция
        return объект.поля.contains { поле in
            поле.писать == операция && поле.дополнительные.allSatisfy { шаг.аргументы[$0.key] == $0.value }
        }
    }

    func нуженСнимокПосле(_ программа: [ШагСобытияFUMA]) -> Bool {
        let каталог = КаталогAPI.общий
        return программа.contains { шаг in
            let операция = шаг.операция
            if каталог.допускаетПересчёт(операция) ||
                операция == "CoreGraphics.CGSize.init(width:Double,height:Double)" ||
                операция == СнимокКадраСцены.операцияЗаливки ||
                операция == Self.изменитьРазмер || операция == Self.изменитьНачало ||
                операция == Self.рамкаВида.писать {
                return false
            }
            return !объекты.contains { объект in
                объект.поля.contains { $0.читать == операция || ($0.тип == .текст && $0.писать == операция) }
            }
        }
    }

    /// Восстанавливает значения по записанным вызовам, без исполнения внешних действий.
    func снимокПослеОбработчика(программа: [ШагСобытияFUMA], значения: СнимокЗначенийСцены,
                              наблюдение: ЖурналСобытийСцены.Наблюдение)
        throws -> СнимокЗначенийСцены {
        typealias Отказ = ПроверкаСобытияВСцене.Отказ
        let вход = наблюдение.вход
        guard let исход = наблюдение.исход, let след = наблюдение.след else { throw Отказ.вход }
        let каталог = КаталогAPI.общий
        let декодировщик = JSONDecoder()
        let числоОтветов = исход.ответы.count
        if исход.ошибка == nil {
            guard числоОтветов == вход.программа.count, след.count == числоОтветов else { throw Отказ.вход }
        } else {
            // След без ответа допускает восстановление префикса только при чистом последнем вызове.
            guard исход.кадр == nil, след.count == числоОтветов + 1,
                  вход.программа.indices.contains(числоОтветов),
                  вход.чистыеШаги?.contains(числоОтветов + 1) == true,
                  каталог.допускаетПересчёт(вход.программа[числоОтветов].операция),
                  let последний = след.last, последний.ответ == nil,
                  let текст = последний.аргументы.результат,
                  let аргументы = try? декодировщик.decode([String: String].self, from: Data(текст.utf8)),
                  аргументы["сохранить"] == nil, !аргументы.values.contains(where: { $0.hasPrefix("@") })
            else { throw Отказ.вход }
        }
        let кодировщик = JSONEncoder()
        var объекты = значения.объекты
        switch вход.источник {
        case "control":
            guard вход.кадр == nil, исход.кадр == nil,
                  let текстЧисла = вход.поля["значение"], let число = Double(текстЧисла), число.isFinite,
                  let псевдоним = программа.first(where: {
                      $0.операция == "AppKit.NSSlider(NSSlider)->NSControl" &&
                          $0.аргументы["сохранить"] == вход.элемент
                  }), let ссылка = псевдоним.аргументы["1"], ссылка.hasPrefix("@"),
                  let ползунок = объекты.first(where: { $0.имя == String(ссылка.dropFirst()) }),
                  let минимум = ползунок.свойства["минимум"].flatMap(Double.init),
                  let максимум = ползунок.свойства["максимум"].flatMap(Double.init),
                  (минимум...максимум).contains(число),
                  let индекс = объекты.firstIndex(where: { $0.имя == вход.элемент }),
                  объекты[индекс].свойства["значение"] != nil
            else { throw Отказ.вход }
            обновить(индекс, "значение", String(decoding: try кодировщик.encode(число), as: UTF8.self))
        case "pointer":
            guard let место = вход.кадр, место.выбранная == nil,
                  Set(вход.поля.keys) == УказательСцены.именаПолей,
                  вход.поля.values.allSatisfy({ (1...64).contains($0.utf8.count) && Double($0)?.isFinite == true }),
                  программа.contains(where: { $0.аргументы["сохранить"] == вход.элемент })
            else { throw Отказ.вход }
        default:
            throw Отказ.вход
        }

        for (индекс, (шаг, запись)) in zip(вход.программа, след.prefix(числоОтветов)).enumerated() {
            guard let текстАргументов = запись.аргументы.результат, let ответ = запись.ответ
            else { throw Отказ.вход }
            let аргументы = try декодировщик.decode([String: String].self, from: Data(текстАргументов.utf8))
            if шаг.операция == СнимокКадраСцены.операцияЗаливки {
                guard let кадр = исход.кадр, кадр.шаг == индекс + 1,
                      кадр.заливка == аргументы,
                      try ответ.совпадает(ПамятьAPI.строка(кадр.наблюдённыеПиксели))
                else { throw Отказ.вход }
                continue
            }
            let записанЧистым = вход.чистыеШаги?.contains(индекс + 1) ?? true
            if (записанЧистым && каталог.допускаетПересчёт(шаг.операция)) ||
                шаг.операция == "CoreGraphics.CGSize.init(width:Double,height:Double)" {
                guard аргументы["сохранить"] == nil, !аргументы.values.contains(where: { $0.hasPrefix("@") })
                else { throw Отказ.операция }
                continue
            }
            if Set(аргументы.keys) == ["1"], let цель = аргументы["1"],
               let индекс = self.объекты.firstIndex(where: { "@" + $0.имя == цель }),
               let поле = self.объекты[индекс].поля.first(where: { $0.читать == шаг.операция }) {
                guard let значение = объекты[индекс].свойства[поле.имя], ответ.совпадает(значение)
                else { throw Self.Отказ.расхождение }
                continue
            }
            if Set(аргументы.keys) == ["1", "2"],
               let цель = аргументы["1"],
               let индекс = self.объекты.firstIndex(where: { "@" + $0.имя == цель }),
               let поле = self.объекты[индекс].поля.first(where: {
                   $0.тип == .текст && $0.писать == шаг.операция && $0.дополнительные.isEmpty
               }),
               let значение = аргументы["2"] {
                guard ответ.совпадает("null") else { throw Отказ.вход }
                try поле.тип.проверить(значение)
                let заголовок = try декодировщик.decode(String.self, from: Data(значение.utf8))
                обновить(индекс, поле.имя, try ПамятьAPI.строка(заголовок))
                continue
            }
            let меняетРазмер = шаг.операция == Self.изменитьРазмер
            let переносит = шаг.операция == Self.изменитьНачало
            guard меняетРазмер || переносит || шаг.операция == Self.рамкаВида.писать,
                  Set(аргументы.keys) == ["1", "2"],
                  let цель = аргументы["1"], цель.hasPrefix("@"),
                  let индексРамки = объекты.firstIndex(where: { $0.имя == String(цель.dropFirst()) }),
                  let рамка = объекты[индексРамки].свойства[Self.рамкаВида.имя], let значение = аргументы["2"],
                  программа.contains(where: {
                      $0.операция == "AppKit.NSView.init(frame:Foundation.NSRect)" &&
                          $0.аргументы["сохранить"] == String(цель.dropFirst())
                  }) else { throw Отказ.операция }
            guard ответ.совпадает("null") else { throw Отказ.вход }
            var итог = try декодировщик.decode(CGRect.self, from: Data(рамка.utf8))
            let байты = Data(значение.utf8)
            if меняетРазмер {
                итог.size = try декодировщик.decode(CGSize.self, from: байты)
            } else if переносит {
                итог.origin = try декодировщик.decode(CGPoint.self, from: байты)
            } else {
                итог = try декодировщик.decode(CGRect.self, from: байты)
            }
            guard итог.origin.x.isFinite, итог.origin.y.isFinite,
                  итог.size.width.isFinite, итог.size.height.isFinite,
                  итог.size.width >= 0, итог.size.height >= 0
            else { throw Отказ.вход }
            обновить(индексРамки, Self.рамкаВида.имя, String(decoding: try кодировщик.encode(итог), as: UTF8.self))
        }

        let результат = СнимокЗначенийСцены(профиль: значения.профиль, объекты: объекты)
        try проверить(результат)
        return результат

        func обновить(_ индекс: Int, _ поле: String, _ значение: String) {
            let объект = объекты[индекс]
            var свойства = объект.свойства
            свойства[поле] = значение
            объекты[индекс] = .init(имя: объект.имя, свойства: свойства)
        }
    }

    func прочитать(_ память: inout ПамятьAPI,
                   выполнение: inout ВыполнениеВызововСцены) async throws -> СнимокЗначенийСцены {
        var результат: [СохранённыеЗначенияСцены] = []
        for объект in объекты {
            var свойства: [String: String] = [:]
            for поле in объект.поля {
                свойства[поле.имя] = try await выполнение.вызвать(
                    ШагСобытияFUMA(операция: поле.читать, аргументы: ["1": "@" + объект.имя]), память: &память)
            }
            результат.append(СохранённыеЗначенияСцены(имя: объект.имя, свойства: свойства))
        }
        let снимок = СнимокЗначенийСцены(профиль: Self.профиль, объекты: результат)
        try проверить(снимок)
        return снимок
    }

    func проверить(_ снимок: СнимокЗначенийСцены) throws {
        guard снимок.профиль == Self.профиль, снимок.объекты.count == объекты.count,
              try JSONEncoder().encode(снимок).count <= 32_768 else { throw Отказ.формат }
        for (объект, сохранённый) in zip(объекты, снимок.объекты) {
            guard сохранённый.имя == объект.имя, сохранённый.свойства.count == объект.поля.count
            else { throw Отказ.формат }
            for поле in объект.поля {
                guard let текст = сохранённый.свойства[поле.имя] else { throw Отказ.формат }
                do { try поле.тип.проверить(текст) }
                catch { throw Отказ.формат }
            }
            if let минимум = сохранённый.свойства[Self.минимум.имя],
               let максимум = сохранённый.свойства[Self.максимум.имя],
               try Self.число(минимум) > Self.число(максимум) {
                throw Отказ.формат
            }
        }
    }

    func восстановить(_ снимок: СнимокЗначенийСцены, память: inout ПамятьAPI,
                      выполнение: inout ВыполнениеВызововСцены) async throws {
        for (объект, сохранённый) in zip(объекты, снимок.объекты) {
            let ссылка = "@" + объект.имя
            var поля = объект.поля
            if let минимум = сохранённый.свойства[Self.минимум.имя] {
                let прежнийМаксимум = try await выполнение.вызвать(
                    ШагСобытияFUMA(операция: Self.максимум.читать, аргументы: ["1": ссылка]), память: &память)
                if try Self.число(минимум) > Self.число(прежнийМаксимум) { поля.reverse() }
            }
            for поле in поля {
                guard let значение = сохранённый.свойства[поле.имя] else { throw Отказ.формат }
                var аргументы = поле.дополнительные
                аргументы["1"] = ссылка
                аргументы["2"] = значение
                _ = try await выполнение.вызвать(
                    ШагСобытияFUMA(операция: поле.писать, аргументы: аргументы), память: &память)
            }
        }
        let проверка = try await прочитать(&память, выполнение: &выполнение)
        guard проверка.объекты == снимок.объекты else { throw Отказ.расхождение }
    }

    private static func число(_ текст: String) throws -> Double {
        guard let значение = try? JSONDecoder().decode(Double.self, from: Data(текст.utf8)), значение.isFinite
        else { throw Отказ.формат }
        return значение
    }
}
#endif
