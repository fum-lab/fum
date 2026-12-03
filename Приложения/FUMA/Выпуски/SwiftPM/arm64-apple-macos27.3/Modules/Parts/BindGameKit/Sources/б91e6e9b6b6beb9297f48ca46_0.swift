// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import GameKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б91e6e9b6b6beb9297f48ca46_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameKit.GKAccessPoint.parentWindow(GKAccessPoint)", "AppKit.NSWindow?", "{ $0.parentWindow } as @Sendable (GKAccessPoint) -> AppKit.NSWindow?", { $0.parentWindow } as @Sendable (GKAccessPoint) -> AppKit.NSWindow?, зависимости: ["AppKit"])
        добавитьИзменение("GameKit.GKAccessPoint.parentWindow(GKAccessPoint,AppKit.NSWindow?) set", "Void", "{ $0.parentWindow = $1 } as @Sendable (inout GKAccessPoint, AppKit.NSWindow?) -> Void", { $0.parentWindow = $1 } as @Sendable (inout GKAccessPoint, AppKit.NSWindow?) -> Void, зависимости: ["AppKit"])
        добавить("GameKit.GKAchievementDescription.incompleteAchievementImage()", "AppKit.NSImage", "{ GKAchievementDescription.incompleteAchievementImage() } as @Sendable () -> AppKit.NSImage", { GKAchievementDescription.incompleteAchievementImage() } as @Sendable () -> AppKit.NSImage, зависимости: ["AppKit"])
        добавитьОжидание("GameKit.GKAchievementDescription.loadImage(GKAchievementDescription) async throws", "AppKit.NSImage", "{ try await $0.loadImage() } as @MainActor @Sendable (GKAchievementDescription) async throws -> AppKit.NSImage", { try await $0.loadImage() } as @MainActor @Sendable (GKAchievementDescription) async throws -> AppKit.NSImage, зависимости: ["AppKit"], главныйАктор: true)
        добавить("GameKit.GKAchievementDescription.placeholderCompletedAchievementImage()", "AppKit.NSImage", "{ GKAchievementDescription.placeholderCompletedAchievementImage() } as @Sendable () -> AppKit.NSImage", { GKAchievementDescription.placeholderCompletedAchievementImage() } as @Sendable () -> AppKit.NSImage, зависимости: ["AppKit"])
        добавитьОжидание("GameKit.GKChallengeDefinition.image(GKChallengeDefinition) async throws", "AppKit.NSImage?", "{ try await $0.image } as @Sendable (GKChallengeDefinition) async throws -> AppKit.NSImage?", { try await $0.image } as @Sendable (GKChallengeDefinition) async throws -> AppKit.NSImage?, зависимости: ["AppKit"])
        добавить("GameKit.GKDialogController.parentWindow(GKDialogController)", "AppKit.NSWindow?", "{ $0.parentWindow } as @MainActor @Sendable (GKDialogController) -> AppKit.NSWindow?", { $0.parentWindow } as @MainActor @Sendable (GKDialogController) -> AppKit.NSWindow?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("GameKit.GKDialogController.parentWindow(GKDialogController,AppKit.NSWindow?) set", "Void", "{ $0.parentWindow = $1 } as @MainActor @Sendable (inout GKDialogController, AppKit.NSWindow?) -> Void", { $0.parentWindow = $1 } as @MainActor @Sendable (inout GKDialogController, AppKit.NSWindow?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавитьОжидание("GameKit.GKGameActivityDefinition.image(GKGameActivityDefinition) async throws", "AppKit.NSImage?", "{ try await $0.image } as @Sendable (GKGameActivityDefinition) async throws -> AppKit.NSImage?", { try await $0.image } as @Sendable (GKGameActivityDefinition) async throws -> AppKit.NSImage?, зависимости: ["AppKit"])
        добавитьОжидание("GameKit.GKLeaderboard.loadImage(GKLeaderboard) async throws", "AppKit.NSImage", "{ try await $0.loadImage() } as @MainActor @Sendable (GKLeaderboard) async throws -> AppKit.NSImage", { try await $0.loadImage() } as @MainActor @Sendable (GKLeaderboard) async throws -> AppKit.NSImage, зависимости: ["AppKit"], главныйАктор: true)
        добавитьОжидание("GameKit.GKLeaderboardSet.loadImage(GKLeaderboardSet) async throws", "AppKit.NSImage", "{ try await $0.loadImage() } as @MainActor @Sendable (GKLeaderboardSet) async throws -> AppKit.NSImage", { try await $0.loadImage() } as @MainActor @Sendable (GKLeaderboardSet) async throws -> AppKit.NSImage, зависимости: ["AppKit"], главныйАктор: true)
        добавить("GameKit.GKLocalPlayer.presentFriendRequestCreator(GKLocalPlayer,AppKit.NSWindow?) throws", "Void", "{ try $0.presentFriendRequestCreator(from: $1) } as @MainActor @Sendable (GKLocalPlayer, AppKit.NSWindow?) throws -> Void", { try $0.presentFriendRequestCreator(from: $1) } as @MainActor @Sendable (GKLocalPlayer, AppKit.NSWindow?) throws -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавитьОжидание("GameKit.GKPlayer.loadPhoto(GKPlayer,GKPlayer.PhotoSize) async throws", "AppKit.NSImage", "{ try await $0.loadPhoto(for: $1) } as @MainActor @Sendable (GKPlayer, GKPlayer.PhotoSize) async throws -> AppKit.NSImage", { try await $0.loadPhoto(for: $1) } as @MainActor @Sendable (GKPlayer, GKPlayer.PhotoSize) async throws -> AppKit.NSImage, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
