import os
import Foundation
import ScreenCaptureKit

@available(macOS 26, *)
@MainActor
public final class ВыборОкна: NSObject, SCContentSharingPickerObserver {
    public struct Источник: Sendable {
        private let хранилище: OSAllocatedUnfairLock<SCContentFilter>
        public let выбор: ВыборИсточника.Окно

        fileprivate init(_ фильтр: SCContentFilter) throws {
            guard фильтр.style == .window, фильтр.includedWindows.count == 1,
                  let окно = фильтр.includedWindows.first else { throw ИсточникЭфира.Ошибка.отказ }
            self.хранилище = OSAllocatedUnfairLock(uncheckedState: фильтр)
            выбор = try .init(окно, экземпляр: UUID().uuidString)
        }

        @MainActor
        public func подготовить(граф: ВыборИсточника, микрофон: String, ширина: Int, высота: Int,
                               частота: Int32, открытие: Int64, шкала: CMTimeScale,
                               принять: @escaping @Sendable (ПриёмЭфира.Событие) -> Void) throws -> СеансЭфира {
            try подготовить(открытие: открытие, шкала: шкала, принять: принять) { окно in
                try граф.сверить(выбор, с: .init(окно, экземпляр: выбор.экземпляр), микрофон: микрофон,
                                ширина: ширина, высота: высота, частота: частота)
            }
        }

        @MainActor
        func подготовить(открытие: Int64, шкала: CMTimeScale,
                         принять: @escaping @Sendable (ПриёмЭфира.Событие) -> Void,
                         проверить: (SCWindow) throws -> ИсточникЭфира) throws -> СеансЭфира {
            try хранилище.withLockUnchecked { фильтр in
                guard фильтр.style == .window, фильтр.includedWindows.count == 1,
                      let окно = фильтр.includedWindows.first else { throw ИсточникЭфира.Ошибка.подмена }
                let источник = try проверить(окно)
                return try источник.подготовить(фильтр: фильтр, окно: окно, метка: выбор.экземпляр,
                                                открытие: открытие, шкала: шкала, принять: принять)
            }
        }
    }

    private static var текущий: ВыборОкна?
    private var прежние: SCContentSharingPickerConfiguration?
    private var ответ: ((Result<Источник?, Error>) -> Void)?

    public init(ответ: @escaping (Result<Источник?, Error>) -> Void) {
        self.ответ = ответ
    }

    static func настройки() -> SCContentSharingPickerConfiguration {
        var параметры = SCContentSharingPickerConfiguration()
        параметры.allowedPickerModes = .singleWindow
        параметры.allowsChangingSelectedContent = false
        return параметры
    }

    public func показать() throws {
        let панель = SCContentSharingPicker.shared
        guard ответ != nil, Self.текущий == nil, !панель.isActive else { throw ИсточникЭфира.Ошибка.отказ }
        Self.текущий = self
        прежние = панель.defaultConfiguration
        панель.defaultConfiguration = Self.настройки()
        панель.add(self)
        панель.isActive = true
        панель.present(using: .window)
    }

    func завершить(_ результат: Result<Источник?, Error>) {
        guard let ответ else { return }
        self.ответ = nil
        if Self.текущий === self {
            let панель = SCContentSharingPicker.shared
            панель.remove(self)
            панель.isActive = false
            if let прежние { панель.defaultConfiguration = прежние }
            Self.текущий = nil
        }
        ответ(результат)
    }

    nonisolated public func contentSharingPicker(_ picker: SCContentSharingPicker, didCancelFor stream: SCStream?) {
        guard stream == nil else { return }
        Task { @MainActor in завершить(.success(nil)) }
    }

    nonisolated public func contentSharingPickerStartDidFailWithError(_ error: Error) {
        Task { @MainActor in завершить(.failure(error)) }
    }

    nonisolated public func contentSharingPicker(_ picker: SCContentSharingPicker,
        didUpdateWith filter: SCContentFilter, for stream: SCStream?) {
        guard stream == nil else { return }
        let итог = Result<Источник?, Error> { try Источник(filter) }
        Task { @MainActor in завершить(итог) }
    }
}
