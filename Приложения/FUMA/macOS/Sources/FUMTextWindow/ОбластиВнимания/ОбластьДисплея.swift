import Foundation
import CoreGraphics
import FUMStructuringOperatorMemory

struct ОбластьДисплея {
    struct Пиксели: Codable, Equatable, Sendable {
        let слева, сверху, справа, снизу: Int

        func пересечение(_ область: Self) -> Self? {
            let итог = Self(слева: max(слева, область.слева), сверху: max(сверху, область.сверху),
                            справа: min(справа, область.справа), снизу: min(снизу, область.снизу))
            return содержит(итог) ? итог : nil
        }

        func содержит(_ область: Self) -> Bool {
            слева <= область.слева && область.слева < область.справа && область.справа <= справа
                && сверху <= область.сверху && область.сверху < область.снизу && область.снизу <= снизу
        }
    }

    enum Проекция: Equatable, Sendable {
        case нетДоступа
        case внеДисплея
        case область(Пиксели)

        func адрес(снимок: UUID) -> Адрес? {
            guard case .область(let пиксели) = self else { return nil }
            return .init(снимок: снимок, область: пиксели)
        }
    }

    struct Адрес: Codable, Equatable, Sendable {
        let снимок: UUID
        let область: Пиксели
    }

    private struct Вход: Encodable {
        let ax, x0, y0, x1, y1, dx0, dy0, dx1, dy1, px, py: Int
    }

    enum Ошибка: Error {
        case геометрия, ответ
    }

    private let граф: ОпределениеОператора

    init(определение: Data) throws {
        граф = try ОпределениеОператора.разобрать(определение)
    }

    func вычислить(_ рамка: CGRect?, дисплей: CGRect, пикселей: SIMD2<Int>) throws -> Проекция {
        guard (1...16_384).contains(пикселей.x), (1...16_384).contains(пикселей.y),
              дисплей.width > 0, дисплей.height > 0 else { throw Ошибка.геометрия }
        let d = try Self.границы(дисплей)
        let a = try рамка.map(Self.границы)
        let вход = Вход(ax: a == nil ? 0 : 1, x0: a?.слева ?? 0, y0: a?.сверху ?? 0,
            x1: a?.справа ?? 0, y1: a?.снизу ?? 0, dx0: d.слева, dy0: d.сверху,
            dx1: d.справа, dy1: d.снизу, px: пикселей.x, py: пикселей.y)
        let данные = try JSONEncoder().encode(вход)
        let результат = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: данные, as: UTF8.self)))
        guard case .текст(let ответ) = результат.результат else { throw Ошибка.ответ }
        let поля = try JSONDecoder().decode([Int].self, from: Data(ответ.utf8))
        switch поля {
        case [0]: return .нетДоступа
        case [1]: return .внеДисплея
        default:
            guard поля.count == 5, поля[0] == 2,
                  0 <= поля[1], поля[1] < поля[3], поля[3] <= пикселей.x,
                  0 <= поля[2], поля[2] < поля[4], поля[4] <= пикселей.y
            else { throw Ошибка.ответ }
            return .область(.init(слева: поля[1], сверху: поля[2], справа: поля[3], снизу: поля[4]))
        }
    }

    private static func границы(_ рамка: CGRect) throws -> (слева: Int, сверху: Int, справа: Int, снизу: Int) {
        guard рамка.width >= 0, рамка.height >= 0 else { throw Ошибка.геометрия }
        func квант(_ значение: CGFloat) throws -> Int {
            let масштаб = значение * 1024
            guard масштаб.isFinite, abs(масштаб) <= 1_073_741_824 else { throw Ошибка.геометрия }
            return Int(масштаб.rounded())
        }
        return try (квант(рамка.minX), квант(рамка.minY), квант(рамка.maxX), квант(рамка.maxY))
    }
}
