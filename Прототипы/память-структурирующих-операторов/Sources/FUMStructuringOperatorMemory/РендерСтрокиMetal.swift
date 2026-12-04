#if canImport(Metal)
import Foundation
import МодельГлифа

/// Нативная граница между командами FUMA и растеризатором Metal.
public struct РендерСтрокиMetal {
    private struct ЗапросРазмещения: Encodable {
        let продвижения: [Int32]
        let единицНаEm, размер, х, база, начало, конец: Int
    }

    private struct Размещение: Decodable {
        let позиции: [Int]
        let контуры: [[[Int]]]
    }

    private let шрифт: КонтурыSFNT
    private let метрики, контур, размещение: ОпределениеОператора
    private let растр: РастрMetal

    public init(шрифт: Data, метрики: ОпределениеОператора, контур: ОпределениеОператора,
                размещение: ОпределениеОператора, шейдер: ОпределениеОператора) throws {
        self.шрифт = try КонтурыSFNT(Array(шрифт))
        self.метрики = метрики
        self.контур = контур
        self.размещение = размещение
        растр = try РастрMetal(программа: шейдер, сетка: 4)
    }

    public func маска(_ текст: String, выделение: Range<Int>, ширина: Int, высота: Int,
                     размер: Int, х: Int, база: Int) throws -> [UInt8] {
        try кадр(текст, выделение: выделение, ширина: ширина, высота: высота,
            размер: размер, х: х, база: база).прочитатьМаску()
    }

    public func кадр(_ текст: String, выделение: Range<Int>, ширина: Int, высота: Int,
                    размер: Int, х: Int, база: Int) throws -> РастрMetal.Кадр {
        guard текст.utf8.count <= 8192, (1...2048).contains(ширина), (1...2048).contains(высота)
        else { throw РастрMetal.Ошибка.предел }

        var границы = [0]
        var конец = 0
        for графема in текст {
            конец += String(графема).unicodeScalars.count
            границы.append(конец)
        }
        guard границы.indices.contains(выделение.lowerBound), границы.indices.contains(выделение.upperBound)
        else { throw РастрMetal.Ошибка.предел }

        let модель = try шрифт.модель(текст, метрики: метрики)
        let глифы = try текст.unicodeScalars.map { символ in
            guard let номер = шрифт.карта.глиф(символ),
                  let глиф = модель.найтиГлиф(идентификатор: .init(UInt32(номер)))
            else { throw КонтурыSFNT.Ошибка.отсутствует }
            return глиф
        }
        let запрос = ЗапросРазмещения(
            продвижения: глифы.map { $0.метрики.ширинаПродвижения },
            единицНаEm: шрифт.единицНаEm, размер: размер, х: х, база: база,
            начало: границы[выделение.lowerBound], конец: границы[выделение.upperBound])
        let вход = String(decoding: try каноническиеДанные(запрос), as: UTF8.self)
        let ответ = try AutomationExecutor.выполнить(размещение, вход: .текст(вход)).результат
        guard case .текст(let json) = ответ else { throw РастрMetal.Ошибка.команда }
        let план = try JSONDecoder().decode(Размещение.self, from: Data(json.utf8))
        guard план.позиции.count == глифы.count + 1 else { throw РастрMetal.Ошибка.команда }

        let масштаб = Double(размер) / Double(шрифт.единицНаEm)
        var сцена = РастрMetal.Сцена()
        for (глиф, позиция) in zip(глифы, план.позиции) {
            for линия in глиф.контурнаяМодель.контуры {
                let точки = линия.точки.map { [Int($0.икс), Int($0.игрек), $0.наКривой ? 1 : 0] }
                let команды = try КонтурыSFNT.команды(точки, программа: контур)
                try сцена.добавить(команды, масштаб: масштаб, x: Double(позиция), y: Double(база))
            }
        }
        for команды in план.контуры {
            try сцена.добавить(команды, масштаб: 1, x: 0, y: 0)
        }
        return try растр.кадр(сцена, ширина: ширина, высота: высота)
    }
}
#endif
