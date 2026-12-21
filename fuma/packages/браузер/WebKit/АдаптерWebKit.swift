#if os(macOS)
import WebKit

/// Только встроенные документы стенда. Код страницы не исполняется.
@MainActor
final class АдаптерWebKit {
    private let вид: WKWebView

    init() {
        let настройки = WKWebViewConfiguration()
        настройки.websiteDataStore = .nonPersistent()
        вид = WKWebView(frame: .zero, configuration: настройки)
        if #available(macOS 13.3, *) { вид.isInspectable = false }
    }

    func заголовки(_ документы: [String]) async throws -> [String] {
        let значение = try await вид.callAsyncJavaScript(
            """
            const parser = new DOMParser();
            return pages.map(html => parser.parseFromString(html, 'text/html').title);
            """, arguments: ["pages": документы], in: nil, contentWorld: .defaultClient)
        guard let строки = значение as? [String], строки.count == документы.count else {
            throw CocoaError(.fileReadCorruptFile)
        }
        return строки
    }
}
#endif
