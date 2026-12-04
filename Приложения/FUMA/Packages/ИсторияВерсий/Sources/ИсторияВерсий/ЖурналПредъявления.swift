import Foundation
import FUMStructuringOperatorMemory
import КонтейнерНаблюдений

public struct ПредъявлениеFUMA: Codable, Equatable, Sendable {
    public let сеанс: UUID
    public let кадр: Int
    public let версия: СсылкаНаВерсиюFUMA
    public let ширина, высота: Int
    public let масштаб, времяMetalСекунды: Double
    public let сборка: String?

    fileprivate func проверить() throws {
        guard кадр > 0, версия.номер >= 0, ширина > 0, высота > 0,
              версия.хэшЗаписи.utf8.count == 64,
              версия.хэшЗаписи.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }),
              масштаб.isFinite, масштаб > 0, времяMetalСекунды.isFinite, времяMetalСекунды > 0,
              сборка.map({ !$0.isEmpty && $0.utf8.count <= 256 }) ?? true else {
            throw ОтказИстории.неверныйВход
        }
    }
}

/// Отдельный сегмент на сеанс. Исчерпание его лимита не расходует записи истории текста.
public final class ЖурналПредъявленияFUMA {
    private let корень: URL
    private let сеанс: UUID
    private var носитель: Сегмент?
    private var следующий = 0

    public init(каталог: URL, сеанс: UUID) {
        self.сеанс = сеанс
        корень = Self.путь(каталог, сеанс: сеанс)
    }

    public func записать(кадр: Int, версия: СсылкаНаВерсиюFUMA, ширина: Int, высота: Int,
                         масштаб: Double, времяMetalСекунды: Double, сборка: String?) throws {
        let наблюдение = ПредъявлениеFUMA(сеанс: сеанс, кадр: кадр, версия: версия,
            ширина: ширина, высота: высота, масштаб: масштаб, времяMetalСекунды: времяMetalСекунды, сборка: сборка)
        try наблюдение.проверить()
        let данные = try каноническиеДанные(наблюдение)
        let носитель = try открытьДляЗаписи()
        _ = try носитель.добавить(Self.описание(следующий), данные: данные)
        следующий += 1
    }

    public static func прочитать(каталог: URL, сеанс: UUID) throws -> [ПредъявлениеFUMA] {
        let носитель = try открытьДляЧтения(каталог, сеанс: сеанс)
        return try носитель.записи.enumerated().map { номер, квитанция in
            try прочитать(носитель, квитанция: квитанция, номер: номер, сеанс: сеанс)
        }
    }

    public static func причины<Снимок>(
        каталог: URL, сеанс: UUID, запись: Int, история: ХранилищеВерсийFUMA<Снимок>
    ) throws -> ЗамыканиеЗависимостейFUMA.Результат {
        guard запись >= 0 else { throw ОтказИстории.неверныйВход }
        let носитель = try открытьДляЧтения(каталог, сеанс: сеанс)
        let квитанции = носитель.записи
        let адрес = "предъявление:\(сеанс.uuidString):\(запись)"
        return try ЗамыканиеЗависимостейFUMA.вычислить([адрес]) { цель in
            if цель == адрес {
                guard квитанции.indices.contains(запись) else { return nil }
                let кадр = try прочитать(носитель, квитанция: квитанции[запись], номер: запись, сеанс: сеанс)
                return [кадр.версия.адрес]
            }
            return try история.зависимостиВерсии(цель)
        }
    }

    private static func открытьДляЧтения(_ каталог: URL, сеанс: UUID) throws -> Сегмент {
        let носитель = try Сегмент(кореньДанных: путь(каталог, сеанс: сеанс), запись: false, создать: false)
        guard !носитель.естьХвост else { throw ОшибкаКонтейнера.неполныйХвост }
        return носитель
    }

    private static func прочитать(_ носитель: Сегмент, квитанция: Квитанция, номер: Int, сеанс: UUID)
        throws -> ПредъявлениеFUMA {
        guard квитанция.описание == описание(номер) else { throw ОтказИстории.невернаяЗапись(номер) }
        let данные = try носитель.извлечь(квитанция.описание.идентификатор)
        let наблюдение = try JSONDecoder().decode(ПредъявлениеFUMA.self, from: данные)
        guard наблюдение.сеанс == сеанс, try каноническиеДанные(наблюдение) == данные else {
            throw ОтказИстории.невернаяЗапись(номер)
        }
        try наблюдение.проверить()
        return наблюдение
    }

    private func открытьДляЗаписи() throws -> Сегмент {
        if let носитель { return носитель }
        try FileManager.default.createDirectory(at: корень, withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700])
        let новый = try Сегмент(кореньДанных: корень, запись: true)
        guard новый.записи.isEmpty, !новый.естьХвост else { throw ОтказИстории.несовместимыйСегмент }
        носитель = новый
        return новый
    }

    private static func путь(_ каталог: URL, сеанс: UUID) -> URL {
        каталог.appendingPathComponent("Предъявление", isDirectory: true)
            .appendingPathComponent(сеанс.uuidString, isDirectory: true)
    }

    private static func описание(_ номер: Int) -> ОписаниеНаблюдения {
        ОписаниеНаблюдения(идентификатор: "предъявление-\(номер)", тип: "fuma.предъявление-metal",
            источник: "Metal.presentedTime", время: "порядок-\(номер)",
            спецификация: Data("fuma.предъявление-metal.1".utf8))
    }
}
