import AppKit
import Foundation
import ScreenCaptureKit
@available(macOS 15, *)
public struct ВыборИсточника: Sendable {
    private let граф: ВыпускЭфира

    public init(выпуск: Data) throws {
        граф = try ВыпускЭфира(выпуск: выпуск)
    }

    public struct Окно: Sendable {
        public let номер: CGWindowID
        public let процесс: pid_t
        public let экземпляр: String

        init(номер: CGWindowID, процесс: pid_t, экземпляр: String) {
            self.номер = номер
            self.процесс = процесс
            self.экземпляр = экземпляр
        }

        public init(_ окно: SCWindow, экземпляр: String) throws {
            guard let владелец = окно.owningApplication else { throw ИсточникЭфира.Ошибка.отказ }
            self.init(номер: окно.windowID, процесс: владелец.processID, экземпляр: экземпляр)
        }

        fileprivate var поля: [Any] { [номер, процесс, экземпляр] }
    }

    public func сверить(_ выбор: Окно, с наблюдением: Окно, микрофон: String,
                        ширина: Int, высота: Int, частота: Int32) throws -> ИсточникЭфира {
        let поля: [Any] = [выбор.поля, наблюдением.поля, микрофон, ширина, высота, частота]
        return try граф.исполнить(JSONSerialization.data(withJSONObject: поля))
    }
}


@available(macOS 15, *)
public struct ИсточникЭфира: Decodable, Sendable {
    public enum Ошибка: Error { case отказ, подмена }
    let номер: CGWindowID
    let процесс: pid_t
    let экземпляр, микрофон: String
    let ширина, высота: Int
    let частота: Int32

    public init(from decoder: Decoder) throws {
        var поля = try decoder.unkeyedContainer()
        guard try поля.decode(Bool.self) else { throw Ошибка.отказ }
        номер = try поля.decode(CGWindowID.self)
        процесс = try поля.decode(pid_t.self)
        экземпляр = try поля.decode(String.self)
        микрофон = try поля.decode(String.self)
        ширина = try поля.decode(Int.self)
        высота = try поля.decode(Int.self)
        частота = try поля.decode(Int32.self)
        guard поля.isAtEnd, номер != 0, процесс > 0, !экземпляр.isEmpty,
              !микрофон.isEmpty, ширина > 0, высота > 0, частота > 0 else { throw Ошибка.отказ }
    }

    @MainActor
    func настройки() -> SCStreamConfiguration {
        let c = SCStreamConfiguration()
        c.width = ширина
        c.pixelFormat = kCVPixelFormatType_32BGRA
        c.height = высота
        c.minimumFrameInterval = CMTime(value: 1, timescale: частота)
        c.includeChildWindows = false
        c.ignoreShadowsSingleWindow = true
        c.showsCursor = false
        c.capturesAudio = false
        c.captureMicrophone = true
        c.microphoneCaptureDeviceID = микрофон
        return c
    }

    @MainActor
    public func подготовить(окно: SCWindow, метка: String, открытие: Int64, шкала: CMTimeScale,
                            принять: @escaping @Sendable (ПриёмЭфира.Событие) -> Void) throws -> СеансЭфира {
        try подготовить(фильтр: SCContentFilter(desktopIndependentWindow: окно), окно: окно,
                        метка: метка, открытие: открытие, шкала: шкала, принять: принять)
    }

    @MainActor
    func подготовить(фильтр: SCContentFilter, окно: SCWindow, метка: String, открытие: Int64,
                     шкала: CMTimeScale, принять: @escaping @Sendable (ПриёмЭфира.Событие) -> Void) throws -> СеансЭфира {
        guard окно.windowID == номер, окно.owningApplication?.processID == процесс,
              метка.utf8.elementsEqual(экземпляр.utf8) else { throw Ошибка.подмена }
        let конфигурация = настройки()
        let выход = try ПриёмЭфира(источник: self, открытие: открытие, шкала: шкала,
                                  глубина: конфигурация.queueDepth, принять: принять)
        let поток = SCStream(filter: фильтр,
                             configuration: конфигурация, delegate: выход)
        let очередь = DispatchQueue(label: "fum.rehearsal")
        try поток.addStreamOutput(выход, type: .screen, sampleHandlerQueue: очередь)
        try поток.addStreamOutput(выход, type: .microphone, sampleHandlerQueue: очередь)
        return СеансЭфира(поток: поток, приём: выход)
    }
}

@available(macOS 15, *)
@MainActor
public final class СеансЭфира {
    private let пуск: @MainActor () async throws -> Void
    private let стоп: @MainActor () async throws -> Void
    private let приём: ПриёмЭфира

    fileprivate convenience init(поток: SCStream, приём: ПриёмЭфира) {
        self.init(приём: приём, пуск: { try await поток.startCapture() },
                  стоп: { try await поток.stopCapture() })
    }

    init(приём: ПриёмЭфира, пуск: @escaping @MainActor () async throws -> Void,
         стоп: @escaping @MainActor () async throws -> Void) {
        self.приём = приём
        self.пуск = пуск
        self.стоп = стоп
    }

    public var буферы: БуферыЭфира { приём.буферы }
    var выбор: СнимокУправления.Открытие { приём.выбор }
    public nonisolated var команды: КомандыЭфира { приём.команды }
    private var запуск: Task<Void, Error>?
    private var остановка: Task<Void, Error>?

    public func журнал(_ снимок: СнимокУправления) throws -> ЖурналВыдачи {
        try приём.журнал(снимок)
    }

    @available(macOS 26, *)
    func записать(_ адрес: URL, ширина: Int, высота: Int, графы: ГрафыЗаписи,
                  канал: (stream: AsyncStream<ПриёмЭфира.Событие>, continuation: AsyncStream<ПриёмЭфира.Событие>.Continuation),
                  стоп: AsyncStream<Void>, сцена: ЗаписьЭфира.Сцена, архив: СборкаРепетиции? = nil, принято: @escaping @MainActor @Sendable () -> Void = {}) async throws {
        let конец = Task {
            for await _ in стоп {}
            guard !Task.isCancelled else { return }
            буферы.закрыть()
            канал.continuation.finish()
        }
        defer {
            конец.cancel()
            канал.continuation.finish()
        }
        do {
            try await начать()
            try await ЗаписьЭфира.вести(адрес, ширина: ширина, высота: высота, графы: графы, сцена: сцена,
                                      приём: приём, события: канал.stream, архив: архив, принято: принято)
        } catch {
            try await остановить()
            throw error
        }
        try await остановить()
    }

    public func начать() async throws {
        guard запуск == nil, !буферы.закрыто else { throw БуферыЭфира.Ошибка.закрыто }
        let задача = Task { [пуск] in try await пуск() }
        запуск = задача
        do {
            try await задача.value
            guard !буферы.закрыто else { throw БуферыЭфира.Ошибка.закрыто }
        }
        catch {
            буферы.закрыть()
            throw error
        }
    }

    @discardableResult
    public func разместитьПаузу(в окно: NSWindow,
                                завершение: @escaping @MainActor (Result<Void, Error>) -> Void) -> NSButton {
        let кнопка = кнопкаПаузы(завершение: завершение)
        ПаузаЭфира.разместить(кнопка, в: окно)
        return кнопка
    }

    public func кнопкаПаузы(завершение: @escaping @MainActor (Result<Void, Error>) -> Void) -> NSButton {
        ПаузаЭфира(приём: приём) { [self] in
            Task {
                do {
                    try await остановить()
                    завершение(.success(()))
                } catch {
                    завершение(.failure(error))
                }
            }
        }
    }

    public func остановить() async throws {
        буферы.закрыть()
        guard let запуск else { return }
        if let остановка { return try await остановка.value }
        let задача = Task { [стоп] in
            try await запуск.value
            try await стоп()
        }
        остановка = задача
        try await задача.value
    }
}


@available(macOS 15, *)
@MainActor
final class ПаузаЭфира: NSButton {
    private let действие: @MainActor () -> Void

    init(приём: ПриёмЭфира,
         время: @escaping @MainActor () -> CMTime = { CMClockGetTime(CMClockGetHostTimeClock()) },
         остановить: @escaping @MainActor () -> Void) {
        действие = {
            приём.пауза(время())
            остановить()
        }
        super.init(frame: .zero)
        title = "Пауза записи"
        bezelStyle = .push
        target = self
        action = #selector(пауза)
        sizeToFit()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    static func разместить(_ кнопка: NSButton, в окно: NSWindow) {
        let панель = NSTitlebarAccessoryViewController()
        панель.layoutAttribute = .right
        панель.view = кнопка
        окно.addTitlebarAccessoryViewController(панель)
    }

    @objc private func пауза() {
        guard isEnabled else { return }
        isEnabled = false
        действие()
    }
}
