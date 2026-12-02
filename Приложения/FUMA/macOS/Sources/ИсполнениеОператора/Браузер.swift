import Foundation
import WebKit

@MainActor final class Браузер: NSObject, WKNavigationDelegate {
    enum Ошибка: Int, CustomNSError {
        case адрес = 1, закрыт = 2, занят = 3, время = 4, страница = 5, история = 6
        static var errorDomain: String { "FUMA.Web" }
        var errorCode: Int { rawValue }
    }
    struct Страница: Codable {
        let адрес: String
        let заголовок: String
        let текст: String
        let ссылки: [String]
        let сокращено: Bool
    }
    private static let адреса = ["https://www.kernel.org/", "https://www.kernel.org/category/releases.html"]
    private var вид: WKWebView?
    private var цель: String?
    private var переход: WKNavigation?
    private var итог: Result<Void, Error>?
    private var история: [String] = []
    private(set) var текущая: Страница?

    static func создать() async throws -> Браузер {
        let браузер = Браузер()
        try await браузер.настроить()
        return браузер
    }

    private func настроить() async throws {
        let настройки = WKWebViewConfiguration()
        настройки.websiteDataStore = .nonPersistent()
        настройки.defaultWebpagePreferences.allowsContentJavaScript = false
        var правила = [["trigger": ["url-filter": ".*"], "action": ["type": "block"]]]
        for адрес in Self.адреса {
            let шаблон = "^" + адрес.replacingOccurrences(of: ".", with: "[.]") + "$"
            правила.append(["trigger": ["url-filter": шаблон], "action": ["type": "ignore-previous-rules"]])
        }
        let данные = try JSONEncoder().encode(правила)
        let список = try await WKContentRuleListStore.default().compileContentRuleList(
            forIdentifier: "fum.kernel.1", encodedContentRuleList: String(decoding: данные, as: UTF8.self))
        guard let список else { throw Ошибка.страница }
        настройки.userContentController.add(список)
        вид = WKWebView(frame: .zero, configuration: настройки)
        вид?.navigationDelegate = self
    }

    func закрыть() {
        вид?.navigationDelegate = nil
        вид?.stopLoading()
        вид = nil
        текущая = nil
        история.removeAll()
    }

    func открыть(_ адрес: String) async throws -> Страница {
        try await загрузить(адрес, назад: false)
    }

    func перейти(_ адрес: String) async throws -> Страница {
        guard вид != nil else { throw Ошибка.закрыт }
        guard текущая?.ссылки.contains(адрес) == true else { throw Ошибка.адрес }
        return try await открыть(адрес)
    }

    func назад() async throws -> Страница {
        guard вид != nil else { throw Ошибка.закрыт }
        guard история.count >= 2 else { throw Ошибка.история }
        return try await загрузить(история[история.count - 2], назад: true)
    }

    private func загрузить(_ адрес: String, назад: Bool) async throws -> Страница {
        guard let вид else { throw Ошибка.закрыт }
        guard цель == nil else { throw Ошибка.занят }
        guard Self.адреса.contains(адрес), let url = URL(string: адрес) else { throw Ошибка.адрес }
        try Task.checkCancellation()
        цель = адрес
        defer { цель = nil; переход = nil; итог = nil; вид.stopLoading() }
        переход = вид.load(URLRequest(url: url, timeoutInterval: 20))
        guard переход != nil else { throw Ошибка.страница }
        let срок = ContinuousClock.now.advanced(by: .seconds(25))
        while итог == nil {
            guard self.вид != nil else { throw Ошибка.закрыт }
            guard ContinuousClock.now < срок else { throw Ошибка.время }
            try await Task.sleep(for: .milliseconds(50))
        }
        try итог?.get()
        let запрос = """
        (() => {
            const text = document.body.innerText, links = document.links, urls = [];
            let cut = text.length > 8192 || links.length > 64 || document.title.length > 512;
            for (let i = 0; i < Math.min(links.length, 64); i++) {
                const url = links[i].href;
                if (url.length > 1024) cut = true;
                else urls.push(url);
            }
            return JSON.stringify({адрес: location.href, заголовок: document.title.slice(0,512),
                текст: text.slice(0,8192), ссылки: urls, сокращено: cut});
        })()
        """
        guard let ответ = try await вид.evaluateJavaScript(запрос, in: nil, contentWorld: .defaultClient) as? String
        else { throw Ошибка.страница }
        let страница = try JSONDecoder().decode(Страница.self, from: Data(ответ.utf8))
        try Task.checkCancellation()
        guard self.вид != nil else { throw Ошибка.закрыт }
        guard страница.адрес == адрес, вид.url == url else { throw Ошибка.адрес }
        if назад { история.removeLast() }
        else {
            if история.count == 32 { история.removeFirst() }
            история.append(адрес)
        }
        текущая = страница
        return страница
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard let цель, action.targetFrame?.isMainFrame == true,
              action.request.httpMethod == "GET", action.request.url?.absoluteString == цель else { return .cancel }
        return .allow
    }
    func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse) async -> WKNavigationResponsePolicy {
        guard let цель, response.isForMainFrame, let http = response.response as? HTTPURLResponse,
              http.url?.absoluteString == цель, http.statusCode == 200, http.mimeType == "text/html" else { return .cancel }
        return .allow
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        if переход === navigation { итог = .success(()) }
    }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        if переход === navigation { итог = .failure(error) }
    }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        if переход === navigation { итог = .failure(error) }
    }
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        if цель != nil { итог = .failure(Ошибка.страница) }
    }
}
