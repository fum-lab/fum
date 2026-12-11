import Foundation
import FUMStructuringOperatorMemory

struct СнимокСлояСцены: Codable {
    enum Ошибка: Error { case неверныйСнимок }

    struct КнопкаСцены: Codable {
        let адрес: String
        let подпись: String
    }

    let схема: String
    let цвет: [Double]
    let кнопка: КнопкаСцены?

    func цвета(редакция: Int) throws -> (фон: [UInt8], кнопка: [UInt8]) {
        guard схема == "fum.снимок-кадра-сцены.1", цвет.count == 3,
              редакция >= 0, цвет.allSatisfy({ (0...1).contains($0) }) else { throw Ошибка.неверныйСнимок }
        let фон = цвет.reversed().map { UInt8(($0 * 255).rounded()) } + [255]
        let цветКнопки = ЦветКнопкиСцены(редакция: редакция)
        return (фон, [цветКнопки.синий, цветКнопки.зелёный, цветКнопки.красный, 255])
    }
}

struct СобытиеСнимкаДисплея: Codable, Equatable, Sendable {
    let событие: UUID
    let времяНс: UInt64
    let дисплей: UInt32
}

/// Геометрия подтверждённого кадра в глобальных координатах Accessibility.
struct ГеометрияПредъявленнойСцены: Codable {
    let pid: Int
    let запрос: СобытиеСнимкаДисплея
    let кадр, ширина, высота: Int
    let рамка: CGRect
    let редакция: Int
    let сцена: СнимокСлояСцены
    var текст: РастрMetal.КонтурыТекста? = nil
}
