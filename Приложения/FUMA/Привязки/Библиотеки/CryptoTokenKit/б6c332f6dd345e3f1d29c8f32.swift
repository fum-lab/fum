// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CryptoTokenKit
import Foundation

extension КаталогAPI {
    mutating func б6c332f6dd345e3f1d29c8f32() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("CryptoTokenKit.TKSmartCardSlotManager.createNFCSlot(TKSmartCardSlotManager,String?) async throws", "TKSmartCardSlotNFCSession", "{ try await $0.createNFCSlot(message: $1) } as @MainActor @Sendable (TKSmartCardSlotManager, String?) async throws -> TKSmartCardSlotNFCSession", { try await $0.createNFCSlot(message: $1) } as @MainActor @Sendable (TKSmartCardSlotManager, String?) async throws -> TKSmartCardSlotNFCSession, главныйАктор: true)
        добавить("CryptoTokenKit.TKSmartCardSlotManager.isNFCSupported(TKSmartCardSlotManager)", "Bool", "{ $0.isNFCSupported() } as @MainActor @Sendable (TKSmartCardSlotManager) -> Bool", { $0.isNFCSupported() } as @MainActor @Sendable (TKSmartCardSlotManager) -> Bool, главныйАктор: true)
    }
}
