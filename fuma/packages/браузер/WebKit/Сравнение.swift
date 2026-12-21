import Foundation
#if os(macOS)
import AppKit
import WebKit

private struct Замер: Encodable {
    let fuma, webkit: String
    let fumaNS, webkitNS: [UInt64]
    let первыйWebKitNS, первыйFUMANS: UInt64
}

@main @MainActor
struct Сравнение {
    static func main() async throws {
        let аргументы = CommandLine.arguments
        guard аргументы.count == 3 else { throw CocoaError(.fileReadInvalidFileName) }
        let документы = [
            "<title>start</title>",
            String(repeating: "<meta>", count: 640) + "<title>late</title>",
            "<!--<title>fake</title>--><script>let x='<title>fake</title>'</script><title>real</title>",
            "<title>A &amp; B</title>",
            "<title>&amp;lt; &lt; &copy; &AMP;</title>",
            "<title>&#65;&#x451;&#X1F600;&#x80;&#38;lt;</title>",
            "<title>&#0;&#xD800;&#1114112;&#99999999999999999999999;</title>",
            "<title>&#65z &#x42! &#67</title>"
        ]
        _ = NSApplication.shared
        for документ in документы {
            let вход = try JSONEncoder().encode([документ])
            let начало = DispatchTime.now().uptimeNanoseconds
            let настройки = WKWebViewConfiguration()
            настройки.websiteDataStore = .nonPersistent()
            let вид = WKWebView(frame: .zero, configuration: настройки)
            if #available(macOS 13.3, *) { вид.isInspectable = false }
            func заголовок() async throws -> String {
                let значение = try await вид.callAsyncJavaScript(
                    "return new DOMParser().parseFromString(html, 'text/html').title",
                    arguments: ["html": документ], in: nil, contentWorld: .defaultClient)
                guard let текст = значение as? String else { throw CocoaError(.fileReadCorruptFile) }
                return текст
            }
            let эталон = try await заголовок()
            let первый = DispatchTime.now().uptimeNanoseconds - начало
            func запуск() async throws -> String {
                let процесс = Process(), ввод = Pipe(), вывод = Pipe()
                процесс.executableURL = URL(fileURLWithPath: "/bin/bash")
                процесс.arguments = Array(аргументы.dropFirst())
                процесс.standardInput = ввод
                процесс.standardOutput = вывод
                let завершение = AsyncStream<Int32>.makeStream()
                процесс.terminationHandler = { задача in
                    завершение.continuation.yield(задача.terminationStatus)
                    завершение.continuation.finish()
                }
                try процесс.run()
                try ввод.fileHandleForWriting.write(contentsOf: вход)
                try ввод.fileHandleForWriting.close()
                let данные = вывод.fileHandleForReading.readDataToEndOfFile()
                var исход = завершение.stream.makeAsyncIterator()
                guard await исход.next() == 0 else { throw CocoaError(.executableRuntimeMismatch) }
                let строки = try JSONDecoder().decode([String].self, from: данные)
                guard строки.count == 1 else { throw CocoaError(.fileReadCorruptFile) }
                return строки[0]
            }
            let старт = DispatchTime.now().uptimeNanoseconds
            let ответ = try await запуск()
            let первыйЗапуск = DispatchTime.now().uptimeNanoseconds - старт
            var ф = [UInt64](), в = [UInt64]()
            for _ in 0..<5 {
                let до = DispatchTime.now().uptimeNanoseconds
                let текст = try await запуск()
                let между = DispatchTime.now().uptimeNanoseconds
                let другой = try await заголовок()
                let после = DispatchTime.now().uptimeNanoseconds
                guard текст.utf8.elementsEqual(ответ.utf8), другой.utf8.elementsEqual(эталон.utf8)
                    else { throw CocoaError(.fileReadCorruptFile) }
                ф.append(между - до)
                в.append(после - между)
            }
            let итог = Замер(fuma: ответ, webkit: эталон, fumaNS: ф, webkitNS: в, первыйWebKitNS: первый, первыйFUMANS: первыйЗапуск)
            print(String(decoding: try JSONEncoder().encode(итог), as: UTF8.self))
        }
    }
}
#else
@main struct НетWebKit {
    static func main() { exit(2) }
}
#endif
