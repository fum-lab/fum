#if FUMA_MACOS
import Foundation

/// Переносимое описание заливки и команда построения нового полотна из этого описания.
@MainActor struct СнимокКадраСцены: Encodable {
    static let операцияЗаливки = "FUMA.Scene.metalClear(NSView,any MTLCommandQueue,Double,Double,Double)"

    enum Отказ: Error {
        case исходНеПринят
        case профильНеПоддержан
        case недостаточноЗначений
    }

    struct Вызов: Encodable {
        let id: String
        let операция: String
        let аргументы: [String: String]
    }

    let схема = "fum.снимок-кадра-сцены.1"
    let событие: String
    let шаг: Int
    let размерыВПунктах: [Double]
    let наблюдённыеПиксели: [Int]
    let цвет: [Double]
    let поток: [Вызов]

    init(_ запись: ЖурналСобытийСцены.Наблюдение, каталог: КаталогAPI) throws {
        let вход = запись.вход
        guard let исход = запись.исход, исход.ошибка == nil, исход.ответы.count == вход.программа.count
        else { throw Отказ.исходНеПринят }
        guard вход.источник == "pointer", (1...16).contains(вход.программа.count),
              вход.программа.last?.операция == Self.операцияЗаливки,
              вход.программа.dropLast().allSatisfy({ каталог.допускаетПересчёт($0.операция) })
        else { throw Отказ.профильНеПоддержан }

        let номер = вход.программа.count - 1
        let поля: [String: String]
        do { поля = try ЖурналСобытийСцены.аргументы(запись, номер: номер) }
        catch { throw Отказ.недостаточноЗначений }
        guard Set(поля.keys) == ["1", "2", "3", "4", "5"], поля["1"] == "@" + вход.элемент
        else { throw Отказ.профильНеПоддержан }
        let декодировщик = JSONDecoder()
        func число(_ строка: String?, _ предел: ClosedRange<Double>) throws -> Double {
            guard let строка, let значение = try? декодировщик.decode(Double.self, from: Data(строка.utf8)),
                  предел.contains(значение) else { throw Отказ.недостаточноЗначений }
            return значение
        }
        let ширина = try число(вход.поля["width"], 1...4096)
        let высота = try число(вход.поля["height"], 1...4096)
        let цвет = try ["3", "4", "5"].map { try число(поля[$0], 0...1) }
        guard let ответ = исход.ответы.last?.результат,
              let пиксели = try? декодировщик.decode([Int].self, from: Data(ответ.utf8)),
              пиксели.count == 2, пиксели.allSatisfy({ (1...8192).contains($0) })
        else { throw Отказ.недостаточноЗначений }

        событие = вход.событие
        шаг = номер + 1
        размерыВПунктах = [ширина, высота]
        наблюдённыеПиксели = пиксели
        self.цвет = цвет
        поток = [
            Вызов(id: "app", операция: "AppKit.NSApplication.shared()", аргументы: ["сохранить": "app"]),
            Вызов(id: "window", операция: "FUMA.Scene.window(CGRect)",
                  аргументы: ["1": try ПамятьAPI.строка([[150, 150], [ширина, высота]]), "сохранить": "window"]),
            Вызов(id: "caption", операция: "AppKit.NSWindow.title(NSWindow,String) set",
                  аргументы: ["1": "@window", "2": try ПамятьAPI.строка("FUMA · Восстановленный кадр")]),
            Вызов(id: "surface", операция: "FUMA.Scene.metalMount(NSWindow)",
                  аргументы: ["1": "@window", "сохранить": "surface"]),
            Вызов(id: "queue", операция: "FUMA.Scene.metalQueue(NSView)",
                  аргументы: ["1": "@surface", "сохранить": "queue"]),
            Вызов(id: "activate", операция: "AppKit.NSApplication.activate(NSApplication)", аргументы: ["1": "@app"]),
            Вызов(id: "show", операция: "AppKit.NSWindow.orderFrontRegardless(NSWindow)", аргументы: ["1": "@window"]),
            Вызов(id: "fill", операция: Self.операцияЗаливки,
                  аргументы: ["1": "@surface", "2": "@queue", "3": try ПамятьAPI.строка(цвет[0]),
                              "4": try ПамятьAPI.строка(цвет[1]), "5": try ПамятьAPI.строка(цвет[2])])
        ]
    }
}

extension ЖурналСобытийСцены {
    public static func снимокКадра(каталог: URL, событие: UUID) throws -> Data {
        let снимок = try СнимокКадраСцены(наблюдение(каталог: каталог, событие: событие), каталог: .общий)
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
        return try кодировщик.encode(снимок)
    }
}
#endif
