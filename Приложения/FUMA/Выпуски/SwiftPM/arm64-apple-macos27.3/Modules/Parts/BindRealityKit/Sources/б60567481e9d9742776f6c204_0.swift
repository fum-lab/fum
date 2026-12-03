// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б60567481e9d9742776f6c204_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityKit.MultipeerConnectivityService.setHandshake(MultipeerConnectivityService,UInt32,UInt32)", "Void", "{ $0.setHandshake(count: $1, timeoutMs: $2) } as @MainActor @Sendable (MultipeerConnectivityService, UInt32, UInt32) -> Void", { $0.setHandshake(count: $1, timeoutMs: $2) } as @MainActor @Sendable (MultipeerConnectivityService, UInt32, UInt32) -> Void, главныйАктор: true)
        добавить("RealityKit.MultipeerConnectivityService.startSync(MultipeerConnectivityService)", "Void", "{ $0.startSync() } as @MainActor @Sendable (MultipeerConnectivityService) -> Void", { $0.startSync() } as @MainActor @Sendable (MultipeerConnectivityService) -> Void, главныйАктор: true)
        добавить("RealityKit.MultipeerConnectivityService.stopSync(MultipeerConnectivityService)", "Void", "{ $0.stopSync() } as @MainActor @Sendable (MultipeerConnectivityService) -> Void", { $0.stopSync() } as @MainActor @Sendable (MultipeerConnectivityService) -> Void, главныйАктор: true)
    }
}
#endif
