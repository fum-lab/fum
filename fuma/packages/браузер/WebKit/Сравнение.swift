import Foundation
#if os(macOS)
import AppKit

private struct Замер<T: Encodable>: Encodable {
    let fuma, webkit: T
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
        let серия = (0..<20).map { "<title>page &amp; \($0)</title>" }
        for страницы in [серия] + документы.map({ [$0] }) {
            let пакет = страницы.count > 1
            let вход = пакет ? try JSONEncoder().encode(страницы.map { [$0] }) : try JSONEncoder().encode(страницы)
            let начало = DispatchTime.now().uptimeNanoseconds
            let адаптер = АдаптерWebKit()
            let эталон = try await адаптер.заголовки(страницы)
            let первый = DispatchTime.now().uptimeNanoseconds - начало
            func запуск() async throws -> [String] {
                let процесс = Process(), ввод = Pipe(), вывод = Pipe()
                процесс.executableURL = URL(fileURLWithPath: "/bin/bash")
                процесс.arguments = Array(аргументы.dropFirst()) + (пакет ? ["--серия"] : [])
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
                let строки = try данные.split(separator: UInt8(10)).map { запись in
                    let поля = try JSONDecoder().decode([String].self, from: запись)
                    guard поля.count == 1 else { throw CocoaError(.fileReadCorruptFile) }
                    return поля[0]
                }
                guard строки.count == страницы.count else { throw CocoaError(.fileReadCorruptFile) }
                return строки
            }
            let старт = DispatchTime.now().uptimeNanoseconds
            let ответ = try await запуск()
            let первыйЗапуск = DispatchTime.now().uptimeNanoseconds - старт
            var ф = [UInt64](), в = [UInt64]()
            func совпадают(_ а: [String], _ б: [String]) -> Bool {
                а.elementsEqual(б) { $0.utf8.elementsEqual($1.utf8) }
            }
            guard совпадают(ответ, эталон) else { throw CocoaError(.fileReadCorruptFile) }
            for _ in 0..<5 {
                let до = DispatchTime.now().uptimeNanoseconds
                let текст = try await запуск()
                let между = DispatchTime.now().uptimeNanoseconds
                let другой = try await адаптер.заголовки(страницы)
                let после = DispatchTime.now().uptimeNanoseconds
                guard совпадают(текст, ответ), совпадают(другой, эталон)
                    else { throw CocoaError(.fileReadCorruptFile) }
                ф.append(между - до)
                в.append(после - между)
            }
            func вывести<T: Encodable>(_ a: T, _ b: T) throws {
                let итог = Замер(fuma: a, webkit: b, fumaNS: ф, webkitNS: в, первыйWebKitNS: первый, первыйFUMANS: первыйЗапуск)
                print(String(decoding: try JSONEncoder().encode(итог), as: UTF8.self))
            }
            if пакет { try вывести(ответ, эталон) }
            else { try вывести(ответ[0], эталон[0]) }
        }
    }
}
#else
@main struct НетWebKit {
    static func main() { exit(2) }
}
#endif
