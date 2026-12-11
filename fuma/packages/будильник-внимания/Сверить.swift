import Foundation

@main
struct Сверить {
    @MainActor static func main() async throws {
        let аргументы = CommandLine.arguments
        let корень = URL(filePath: аргументы[2], directoryHint: .isDirectory)
        let цель = БудильникВнимания.Наблюдение(тип: "составное", адрес: "obs:attention/1", части: [
            .init(тип: "число", адрес: "obs:temperature/2"),
            .init(тип: "положение", адрес: "obs:scene/3"),
        ])
        if аргументы[1] == "повтор" {
            for (имя, число) in [("живой", 2), ("одноразовый", 1), ("управление", 2)] {
                let возвращения = try БудильникВнимания.повторить(каталог: корень.appending(path: имя))
                precondition(возвращения == Array(repeating: цель, count: число))
            }
            print("Повтор: 5 возвращений внимания, три архива")
            return
        }

        let граф = try Data(contentsOf: URL(filePath: аргументы[3]))
        func создать(_ имя: String, срок: Int64, период: Int64 = 0) throws -> БудильникВнимания {
            let каталог = корень.appending(path: имя, directoryHint: .isDirectory)
            try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
            return try БудильникВнимания(каталог: каталог, определение: граф, цель: цель, срок: срок, период: период)
        }
        let живой = try создать("живой", срок: БудильникВнимания.сейчас() + 10_000_000, период: 10_000_000)
        for _ in 0..<2 {
            let выбор = try await живой.ждать()
            precondition(выбор == цель)
        }
        let ожидание = Task { try await живой.ждать() }
        try живой.принять(.отменить, в: БудильникВнимания.сейчас())
        let отмена = try await ожидание.value
        precondition(отмена == nil)

        let один = try создать("одноразовый", срок: БудильникВнимания.сейчас() + 5_000_000)
        let первое = try await один.ждать()
        let повторное = try await один.ждать()
        precondition(первое == цель && повторное == nil)

        let управляемый = try создать("управление", срок: 100, период: 20)
        let входы: [(БудильникВнимания.Действие, Int64, Bool)] = [
            (.время, 50, false), (.пауза, 80, false), (.время, 150, false),
            (.продолжить, 200, false), (.время, 219, false), (.время, 220, true),
            (.время, 500, true), (.время, 519, false), (.отменить, 519, false),
            (.время, 520, false), (.продолжить, 700, false), (.время, 800, false),
        ]
        for (действие, время, срабатывает) in входы {
            let выбор = try управляемый.принять(действие, в: время)
            precondition(выбор == (срабатывает ? цель : nil))
        }
        do {
            try управляемый.принять(.время, в: 799)
            preconditionFailure("Запоздавшее событие принято")
        } catch БудильникВнимания.Ошибка.вход {}
        print("Запись: 3 живых и 2 контрольных возвращения внимания")
    }
}
