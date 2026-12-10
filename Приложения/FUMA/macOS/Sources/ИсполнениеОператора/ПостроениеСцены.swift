#if FUMA_MACOS
import AppKit
import Foundation

struct КадрПостроенияСцены: Codable {
    let событие: String
    let элемент: String
    let новаяСерия: String?
}

struct СнимокПостроенияСцены: Codable {
    let версия: String
    let прежняя: String?
    let восстановленИз: String?
    let программа: [ШагСобытияFUMA]
    let редакцииОбработчиков: [String: String]
    struct СсылкаНаЗначения: Codable {
        let версия: String
        let хэш: String
    }

    var значения: СнимокЗначенийСцены?
    var источникЗначений: СсылкаНаЗначения? = nil
    let кадр: КадрПостроенияСцены?
    let вызовыОткрытия: [ВыполненныйВызовСцены]?
}

@MainActor struct ПостроениеСцены {
    enum Отказ: String, Error {
        case профиль = "вызов-вне-профиля-построения"
        case зависимость = "зависимость-вне-построения"
        case нетОкна = "нет-построенного-окна"
        case сеансИспользован = "построению-нужен-новый-сеанс"
        case нетСнимка = "неизвестный-снимок-сцены"
        case запись = "снимок-сцены-не-подтверждён"
        case обработчик = "нет-связанного-обработчика"
        case кадр = "кадр-вне-построения-сцены"
    }

    private static let созданиеОкна = "FUMA.Scene.window(CGRect)"
    private static let профиль: Set<String> = [
        созданиеОкна,
        СнимокКадраСцены.операцияПолотна,
        СнимокКадраСцены.операцияОчереди,
        "FUMA.Scene.mount(NSWindow,NSScrollView)",
        "AppKit.NSTextView.scrollableTextView()",
        "AppKit.NSScrollView(NSScrollView)->NSView",
        "AppKit.NSWindow.title(NSWindow,String) set",
        "AppKit.NSButton.init(frame:Foundation.NSRect)",
        "AppKit.NSButton(NSButton)->NSControl",
        "AppKit.NSButton.title(NSButton,String) set",
        "AppKit.NSButton.isBordered(NSButton,Bool) set",
        "AppKit.NSButton.bezelColor(NSButton,NSColor?) set",
        "AppKit.NSSlider.init(frame:Foundation.NSRect)",
        "AppKit.NSSlider(NSSlider)->NSControl",
        "AppKit.NSSlider.minValue(NSSlider,Double) set",
        "AppKit.NSSlider.maxValue(NSSlider,Double) set",
        "AppKit.NSControl(NSControl)->NSView",
        "AppKit.NSControl.doubleValue(NSControl,Double) set",
        "AppKit.NSView.init(frame:Foundation.NSRect)",
        "AppKit.NSView.addSubview(NSView,NSView)",
        "AppKit.NSView.layer(NSView,QuartzCore.CALayer?) set",
        "AppKit.NSView.wantsLayer(NSView,Bool) set",
        "AppKit.NSColor.systemRed()",
        "AppKit.NSColor.systemGreen()",
        "AppKit.NSColor.cgColor(NSColor)",
        "QuartzCore.CALayer.init()",
        "QuartzCore.CALayer.backgroundColor(CALayer,CoreGraphics.CGColor?) set",
        "QuartzCore.CALayer.cornerRadius(CALayer,CGFloat) set",
        "QuartzCore.CALayer.masksToBounds(CALayer,Bool) set"
    ]

    let программа: [ШагСобытияFUMA]
    let имяОкна: String
    let имена: Set<String>

    init(_ вызовы: [ШагСобытияFUMA], каталог: КаталогAPI, разрешены: Set<String>) throws {
        guard (1...64).contains(вызовы.count), try JSONEncoder().encode(вызовы).count <= 32_768,
              let имяОкна = вызовы.first?.аргументы["сохранить"] else { throw ПамятьAPI.Отказ.аргументы }
        var имена: Set<String> = []
        программа = try вызовы.enumerated().map { номер, шаг in
            let ключ = try каталог.ключВызова(шаг.операция)
            guard Self.профиль.contains(ключ), разрешены.contains(ключ), каталог.синхронныйВызов(ключ),
                  (номер == 0) == (ключ == Self.созданиеОкна) else { throw Отказ.профиль }
            try Self.проверитьЗависимости(шаг, имена: &имена)
            return ШагСобытияFUMA(операция: ключ, аргументы: шаг.аргументы)
        }
        self.имяОкна = имяОкна
        self.имена = имена
    }

    func подготовить(значения: (ЗначенияСцены, СнимокЗначенийСцены)?,
                     заливка: [String: String]?, выполнение: inout ВыполнениеВызововСцены)
        async throws -> (окно: NSWindow, память: ПамятьAPI) {
        var память = ПамятьAPI()
        _ = try await выполнение.вызвать(программа[0], память: &память)
        let окно = try память.прочитать(NSWindow.self, имяОкна)
        do {
            for шаг in программа.dropFirst() {
                _ = try await выполнение.вызвать(шаг, память: &память)
            }
            if let (профиль, снимок) = значения {
                try await профиль.восстановить(снимок, память: &память, выполнение: &выполнение)
            }
            if let заливка {
                guard let ссылка = заливка["1"], ссылка.hasPrefix("@") else { throw Отказ.кадр }
                let полотно = try память.прочитать(NSView.self, String(ссылка.dropFirst()))
                guard полотно.window === окно else { throw Отказ.кадр }
                _ = try await выполнение.вызвать(.init(операция: СнимокКадраСцены.операцияЗаливки,
                    аргументы: заливка), память: &память)
            }
            return (окно, память)
        } catch {
            окно.close()
            throw error
        }
    }

    func проверитьКадр(элемент: String, версия: ВерсииКадраСцены.Версия) throws {
        let ссылка = "@" + элемент
        guard версия.заливка["1"] == ссылка,
              программа.contains(where: {
                  $0.операция == СнимокКадраСцены.операцияПолотна &&
                  $0.аргументы["сохранить"] == элемент && $0.аргументы["1"] == "@" + имяОкна
              }),
              let очередь = версия.заливка["2"], программа.contains(where: {
                  $0.операция == СнимокКадраСцены.операцияОчереди &&
                  $0.аргументы["сохранить"].map({ "@" + $0 }) == очередь && $0.аргументы["1"] == ссылка
              }) else { throw Отказ.кадр }
    }

    func проверитьОбработчик(_ программа: [ШагСобытияFUMA]) throws {
        var доступныеИмена = имена
        for шаг in программа {
            try Self.проверитьЗависимости(шаг, имена: &доступныеИмена)
        }
    }

    private static func проверитьЗависимости(_ шаг: ШагСобытияFUMA, имена: inout Set<String>) throws {
        for (ключ, значение) in шаг.аргументы where ключ != "сохранить" && значение.hasPrefix("@") {
            let необязательная = значение.hasPrefix("@?") || значение.hasPrefix("@!")
            let имя = String(значение.dropFirst(необязательная ? 2 : 1))
            guard имена.contains(имя) else { throw Отказ.зависимость }
        }
        if let имя = шаг.аргументы["сохранить"] {
            guard (1...128).contains(имя.utf8.count),
                  имя.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "_" || $0 == "-" }),
                  имена.insert(имя).inserted else { throw ПамятьAPI.Отказ.аргументы }
        }
    }
}
#endif
