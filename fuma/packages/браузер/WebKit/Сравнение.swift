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
            let вход = try JSONEncoder().encode(страницы.map { [$0] }) + Data([10])
            let начало = DispatchTime.now().uptimeNanoseconds
            let адаптер = АдаптерWebKit()
            let эталон = try await адаптер.заголовки(страницы)
            let первый = DispatchTime.now().uptimeNanoseconds - начало
            let старт = DispatchTime.now().uptimeNanoseconds
            let процесс = Process(), ввод = Pipe(), вывод = Pipe()
            процесс.executableURL = URL(fileURLWithPath: "/bin/bash")
            процесс.arguments = Array(аргументы.dropFirst()) + ["--сеанс"]
            процесс.standardInput = ввод
            процесс.standardOutput = вывод
            let завершение = AsyncStream<Int32>.makeStream()
            процесс.terminationHandler = { задача in
                завершение.continuation.yield(задача.terminationStatus)
                завершение.continuation.finish()
            }
            try процесс.run()
            func запуск(_ вход: Data) throws -> [String] {
                try ввод.fileHandleForWriting.write(contentsOf: вход)
                var данные = Data()
                var получено = 0
                while получено < страницы.count {
                    let часть = вывод.fileHandleForReading.availableData
                    guard !часть.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
                    получено += часть.filter { $0 == 10 }.count
                    данные.append(часть)
                }
                let строки = try данные.split(separator: UInt8(10)).map { запись in
                    let поля = try JSONDecoder().decode([String].self, from: запись)
                    guard поля.count == 1 else { throw CocoaError(.fileReadCorruptFile) }
                    return поля[0]
                }
                guard строки.count == страницы.count else { throw CocoaError(.fileReadCorruptFile) }
                return строки
            }
            let ответ = try запуск(вход)
            let первыйЗапуск = DispatchTime.now().uptimeNanoseconds - старт
            var ф = [UInt64](), в = [UInt64]()
            func совпадают(_ а: [String], _ б: [String]) -> Bool {
                а.elementsEqual(б) { $0.utf8.elementsEqual($1.utf8) }
            }
            guard совпадают(ответ, эталон) else { throw CocoaError(.fileReadCorruptFile) }
            for номер in 1...5 {
                let новые = пакет ? страницы.map { $0.replacingOccurrences(of: "page", with: "pag\(номер)") } : страницы
                let ожидание = пакет ? новые.indices.map { "pag\(номер) & \($0)" } : ответ
                let данные = try JSONEncoder().encode(новые.map { [$0] }) + Data([10])
                let до = DispatchTime.now().uptimeNanoseconds
                let текст = try запуск(данные)
                let между = DispatchTime.now().uptimeNanoseconds
                let другой = try await адаптер.заголовки(новые)
                let после = DispatchTime.now().uptimeNanoseconds
                guard совпадают(текст, ожидание), совпадают(другой, ожидание)
                    else { throw CocoaError(.fileReadCorruptFile) }
                ф.append(между - до)
                в.append(после - между)
            }
            try ввод.fileHandleForWriting.close()
            let хвост = вывод.fileHandleForReading.readDataToEndOfFile()
            var исход = завершение.stream.makeAsyncIterator()
            guard await исход.next() == 0, хвост.isEmpty else { throw CocoaError(.executableRuntimeMismatch) }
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
