import Foundation
import CoreGraphics
import FUMStructuringOperatorMemory
import КонтейнерНаблюдений

/// Геометрия нижнего слоя собственной сцены FUMA в пикселях исходного снимка.
struct СценаДляУвеличения: Codable {
    struct Рендер {
        let ширина, высота: Int
        let bgra: Data
    }

    enum Ошибка: Error {
        case адрес, размер
    }

    struct Окно: Codable, Equatable {
        let pid, номер: Int
    }

    let снимок: UUID
    let окно: Окно
    let кадр: Int?
    let полотно: ОбластьДисплея.Пиксели
    let сцена: СнимокСлояСцены
    let редакция: Int
    var текст: РастрMetal.КонтурыТекста? = nil

    private static func ключ(_ снимок: UUID, _ окно: Окно) -> String {
        "геометрия-сцены/\(снимок.uuidString)/\(окно.pid)/\(окно.номер)"
    }

    func сохранить(в сегмент: Сегмент) throws {
        _ = try сегмент.добавить(.init(идентификатор: Self.ключ(снимок, окно), тип: "область-сцены-fuma"),
                                 данные: PropertyListEncoder().encode(self))
    }

    static func прочитать(_ адрес: UUID, окно: Окно, из сегмента: Сегмент) throws -> Self {
        let данные = try сегмента.извлечь(ключ(адрес, окно))
        let сцена = try PropertyListDecoder().decode(Self.self, from: данные)
        guard сцена.снимок == адрес, сцена.окно == окно else { throw Ошибка.адрес }
        return сцена
    }

    func перерисовать(_ адрес: ОбластьДисплея.Адрес, масштаб: Int) throws -> Рендер {
        let область = адрес.область
        guard адрес.снимок == снимок,
              0 <= полотно.слева, полотно.справа <= 16_384, 0 <= полотно.сверху, полотно.снизу <= 16_384,
              полотно.содержит(область)
        else { throw Ошибка.адрес }
        guard (1...8).contains(масштаб) else { throw Ошибка.размер }
        let ширина = (область.справа - область.слева) * масштаб
        let высота = (область.снизу - область.сверху) * масштаб
        guard ширина * высота <= 8_388_608 else { throw Ошибка.размер }
        let палитра = try сцена.цвета(редакция: редакция)
        let ширинаПолотна = Double(полотно.справа - полотно.слева)
        let началоСлоя = полотно.сверху + (полотно.снизу - полотно.сверху) / 2
        let высотаСлоя = Double(полотно.снизу - началоСлоя)
        let белый: [UInt8] = [255, 255, 255, 255]
        var пиксели = Data()
        пиксели.reserveCapacity(ширина * высота * 4)
        for y in 0..<высота {
            let строка = Double(область.сверху - началоСлоя) + (Double(y) + 0.5) / Double(масштаб)
            let кнопкаПоВысоте = сцена.кнопка != nil && ГеометрияКнопкиСцены.поВысотеСлоя.contains(строка / высотаСлоя)
            for x in 0..<ширина {
                let столбец = Double(область.слева - полотно.слева) + (Double(x) + 0.5) / Double(масштаб)
                let цвет = кнопкаПоВысоте && ГеометрияКнопкиСцены.поШирине.contains(столбец / ширинаПолотна)
                    ? палитра.кнопка : (строка < 0 ? белый : палитра.фон)
                пиксели.append(contentsOf: цвет)
            }
        }
        if let текст {
            let маска = try маскаТекста(текст, область: область, ширина: ширина, высота: высота, масштаб: масштаб)
            пиксели.withUnsafeMutableBytes { (байты: UnsafeMutableRawBufferPointer) in
                for (i, тон) in маска.enumerated() where тон != 0 {
                    for канал in 0..<3 {
                        let j = i * 4 + канал
                        байты[j] = UInt8((Int(байты[j]) * (255 - Int(тон)) + 127) / 255)
                    }
                }
            }
        }
        return .init(ширина: ширина, высота: высота, bgra: пиксели)
    }

    private func маскаТекста(_ текст: РастрMetal.КонтурыТекста, область: ОбластьДисплея.Пиксели,
                             ширина: Int, высота: Int, масштаб: Int) throws -> [UInt8] {
        let рамка = текст.рамка
        let полная = CGRect(x: 0, y: 0, width: полотно.справа - полотно.слева,
                           height: полотно.снизу - полотно.сверху)
        guard (1...16_384).contains(текст.ширина), (1...16_384).contains(текст.высота),
              !рамка.isEmpty, полная.contains(рамка),
              текст.контуры.reduce(0, { $0 + $1.count }) <= 262_144
        else { throw Ошибка.размер }
        let путь = CGMutablePath()
        func точка(_ x: Float, _ y: Float) -> CGPoint {
            CGPoint(x: рамка.minX + CGFloat(x) * рамка.width / CGFloat(текст.ширина),
                    y: рамка.maxY - CGFloat(y) * рамка.height / CGFloat(текст.высота))
        }
        for контур in текст.контуры {
            guard контур.count >= 2, контур.count.isMultiple(of: 2), контур.allSatisfy({
                [$0.x, $0.y, $0.z, $0.w].allSatisfy { $0.isFinite && abs($0) <= 16_384 }
            }) else { throw Ошибка.адрес }
            путь.move(to: точка(контур[0].x, контур[0].y))
            for i in stride(from: 0, to: контур.count, by: 2) {
                let ребро = контур[i]
                let управление = контур[i + 1]
                let конец = точка(ребро.z, ребро.w)
                if управление.z == 1 {
                    путь.addQuadCurve(to: конец, control: точка(управление.x, управление.y))
                } else {
                    путь.addLine(to: конец)
                }
            }
            путь.closeSubpath()
        }
        var маска = [UInt8](repeating: 0, count: ширина * высота)
        try маска.withUnsafeMutableBytes { байты in
            guard let контекст = CGContext(data: байты.baseAddress, width: ширина, height: высота,
                bitsPerComponent: 8, bytesPerRow: ширина, space: CGColorSpaceCreateDeviceGray(),
                bitmapInfo: CGImageAlphaInfo.none.rawValue) else { throw Ошибка.размер }
            контекст.translateBy(x: 0, y: CGFloat(высота))
            контекст.scaleBy(x: CGFloat(масштаб), y: -CGFloat(масштаб))
            контекст.translateBy(x: CGFloat(полотно.слева - область.слева), y: CGFloat(полотно.сверху - область.сверху))
            контекст.clip(to: рамка)
            контекст.setFillColor(gray: 1, alpha: 1)
            контекст.addPath(путь)
            контекст.fillPath(using: .winding)
        }
        return маска
    }

}
