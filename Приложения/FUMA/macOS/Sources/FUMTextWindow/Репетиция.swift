import AppKit
import AVFoundation
import FUMRehearsal

@available(macOS 26, *)
@MainActor
final class ОкноРепетиции: NSObject, NSWindowDelegate {
    private static let команда = ОкноРепетиции()
    private var окно: NSWindow?
    private var показ: Task<Void, Never>?

    static func добавить(в меню: NSMenu, русский: Bool) {
        меню.addItem(withTitle: русский ? "Открыть репетицию…" : "Open Rehearsal…",
                     action: #selector(открыть), keyEquivalent: "").target = команда
    }

    @objc private func открыть() {
        let выбор = NSOpenPanel()
        выбор.canChooseDirectories = true
        выбор.canChooseFiles = true
        выбор.allowsMultipleSelection = false
        guard выбор.runModal() == .OK, let адрес = выбор.url else { return }
        окно?.close()
        let новое = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 960, height: 540),
                            styleMask: [.titled, .closable, .resizable, .miniaturizable],
                            backing: .buffered, defer: false)
        новое.isReleasedWhenClosed = false
        новое.delegate = self
        новое.backgroundColor = .black
        let холст = NSImageView()
        холст.imageScaling = .scaleProportionallyUpOrDown
        новое.contentView = холст
        новое.title = адрес.lastPathComponent
        новое.center()
        окно = новое
        новое.makeKeyAndOrderFront(nil)
        показ = Task {
            do {
                let двигатель = AVAudioEngine()
                let плеер = try await Self.подготовить(адрес, двигатель)
                defer {
                    плеер.остановить(на: холст)
                    двигатель.stop()
                }
                try Task.checkCancellation()
                try двигатель.start()
                плеер.начать()
                var показан = false
                let (поток, выход) = AsyncStream<Void>.makeStream(bufferingPolicy: .bufferingNewest(1))
                let связь = холст.displayLink(target: Такт(выход), selector: #selector(Такт.обновить(_:)))
                связь.add(to: .main, forMode: .common)
                defer { связь.invalidate(); выход.finish() }
                for await _ in поток {
                    try Task.checkCancellation()
                    if try await плеер.обновить(на: холст) != nil {
                        показан = true
                        новое.title = [адрес.lastPathComponent, плеер.текущаяСцена].compactMap { $0 }.joined(separator: " — ")
                    } else if показан { break }
                }
                if окно === новое { новое.close() }
            } catch {
                guard !Task.isCancelled, окно === новое else { return }
                новое.close()
                NSAlert(error: error).runModal()
            }
        }
    }

    private static func подготовить(_ адрес: URL, _ двигатель: AVAudioEngine) async throws -> ПроигрывательАрхива {
        func граф(_ имя: String) throws -> Data {
            guard let путь = Bundle.main.url(forResource: имя, withExtension: "json")
            else { throw CocoaError(.fileNoSuchFile) }
            return try Data(contentsOf: путь)
        }
        let шкала = try граф("шкала-повтора"), размер = try граф("размер-архива"), позиция = try граф("кадр-по-звуку")
        if try адрес.resourceValues(forKeys: [.isDirectoryKey]).isDirectory == true {
            return try await ПроигрывательАрхива(каталог: адрес, двигатель: двигатель,
                стыки: граф("стыки-архива"), шкала: шкала, размер: размер, позиция: позиция)
        }
        let архив = try await прочитать(адрес)
        return try await ПроигрывательАрхива(архив: архив, двигатель: двигатель,
            шкала: шкала, размер: размер, позиция: позиция)
    }

    @concurrent
    private static func прочитать(_ адрес: URL) async throws -> АрхивРепетиции {
        try АрхивРепетиции.прочитать(из: адрес)
    }

    func windowWillClose(_ notification: Notification) {
        показ?.cancel()
        показ = nil
        окно = nil
    }

    private final class Такт: NSObject {
        let поток: AsyncStream<Void>.Continuation
        init(_ поток: AsyncStream<Void>.Continuation) { self.поток = поток }
        @objc func обновить(_ sender: CADisplayLink) { поток.yield(()) }
    }

}
