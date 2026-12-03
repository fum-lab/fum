// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import ScreenCaptureKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1537cd2309009c5da9c9be73_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ScreenCaptureKit.SCRecordingEditor.present(SCRecordingEditor,AppKit.NSWindow) async throws", "Void", "{ try await $0.present(from: $1) } as @MainActor @Sendable (SCRecordingEditor, AppKit.NSWindow) async throws -> Void", { try await $0.present(from: $1) } as @MainActor @Sendable (SCRecordingEditor, AppKit.NSWindow) async throws -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
