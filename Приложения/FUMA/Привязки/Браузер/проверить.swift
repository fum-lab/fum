import Foundation

@main struct ПроверкаБраузера {
    @MainActor static func main() async throws {
        let браузер = try await Браузер.создать()
        defer { браузер.закрыть() }
        do {
            _ = try await браузер.открыть("http://www.kernel.org/")
            throw Проверка.сбой
        } catch Браузер.Ошибка.адрес {}
        let начало = try await браузер.открыть("https://www.kernel.org/")
        guard начало.заголовок.contains("Linux"), !начало.текст.isEmpty,
              let ссылка = начало.ссылки.first(where: { $0 == "https://www.kernel.org/category/releases.html" })
        else { throw Проверка.сбой }
        let выпуски = try await браузер.перейти(ссылка)
        let возврат = try await браузер.назад()
        guard выпуски.адрес == ссылка, !выпуски.текст.isEmpty,
              возврат.адрес == начало.адрес, возврат.заголовок == начало.заголовок
        else { throw Проверка.сбой }
        браузер.закрыть()
        do {
            _ = try await браузер.назад()
            throw Проверка.сбой
        } catch Браузер.Ошибка.закрыт {}
        print("HTTPS, текст, ссылка, переход, возврат, отказ HTTP и закрытие проверены")
    }
    enum Проверка: Error { case сбой }
}
