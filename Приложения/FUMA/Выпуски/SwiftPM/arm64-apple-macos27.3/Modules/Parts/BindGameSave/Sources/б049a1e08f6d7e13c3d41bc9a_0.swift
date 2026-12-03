// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import GameSave

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б049a1e08f6d7e13c3d41bc9a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("GameSave.GSSyncedDirectory.finishSyncing(GSSyncedDirectory,AppKit.NSWindow) async", "Void", "{ await $0.finishSyncing($1) } as @MainActor @Sendable (GSSyncedDirectory, AppKit.NSWindow) async -> Void", { await $0.finishSyncing($1) } as @MainActor @Sendable (GSSyncedDirectory, AppKit.NSWindow) async -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавитьОжидание("GameSave.GameSaveSyncedDirectory.finishSyncing(GameSaveSyncedDirectory,AppKit.NSWindow) async", "Void", "{ await $0.finishSyncing(statusDisplay: $1) } as @Sendable (GameSaveSyncedDirectory, AppKit.NSWindow) async -> Void", { await $0.finishSyncing(statusDisplay: $1) } as @Sendable (GameSaveSyncedDirectory, AppKit.NSWindow) async -> Void, зависимости: ["AppKit"])
    }
}
#endif
