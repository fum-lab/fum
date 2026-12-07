import Foundation
import CryptoKit
import Testing
@testable import СнимокАгентскойЗадачи

@MainActor @Suite
struct ПрофильИПредставлениеTests {
    @Test
    func testПрофильИзмеряетНастоящееХранениеИПовторыБезПрироста() async throws {
        let корень = try временныйКорень()
        defer { try? FileManager.default.removeItem(at: корень) }
        let профиль = try await измеритьСнимок(корень: корень, количество: 4)
        #expect(профиль.наблюдений == 4)
        #expect(профиль.повторов == 32)
        #expect(профиль.приростБайтовПриПовторах == 0)
        #expect(профиль.замеры.count == 5)
        #expect(профиль.замеры.allSatisfy { $0.наносекунды > 0 && $0.исход == "успех" })
        let байты = try Data(contentsOf: корень.appendingPathComponent("сегмент.fumobs"))
        #expect(профиль.байтовХранения == байты.count)
        #expect(профиль.хэшКонтейнера == SHA256.hash(data: байты).map { String(format: "%02x", $0) }.joined())
        let до = байты
        await ожидаетсяОтказ { _ = try await измеритьСнимок(корень: корень, количество: 4) }
        #expect(try Data(contentsOf: корень.appendingPathComponent("сегмент.fumobs")) == до)
    }
    @Test
    func testMarkdownНеИнтерпретируетИсходныйТекст() throws {
        let вход = запись(1, .значение(поле: .текущаяРабота, контекст: "", текст: "<script> | [ссылка](https://invalid.example) `"))
        let снимок = try свернуть([вход])
        let текст = try читаемыйТекст(снимок)
        let markdown = try читаемыйMarkdown(снимок)
        #expect(текст.contains("свидетельство"))
        #expect(markdown.split(separator: "\n").dropFirst().allSatisfy { $0.hasPrefix("    ") })
        #expect(снимок.неизвестныеПоля.count == Поле.allCases.count - 1)
        #expect(текст.contains("Поля без свидетельств"))
        #expect(try читаемыйMarkdown(снимок) == markdown)
    }
}
