// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import ScreenCaptureKit

extension КаталогAPI {
    mutating func модуль671() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ScreenCaptureKit.SCRecordingEditor.present(SCRecordingEditor,AppKit.NSWindow) async throws", "Void", "{ try await $0.present(from: $1) } as @MainActor @Sendable (SCRecordingEditor, AppKit.NSWindow) async throws -> Void", { try await $0.present(from: $1) } as @MainActor @Sendable (SCRecordingEditor, AppKit.NSWindow) async throws -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
