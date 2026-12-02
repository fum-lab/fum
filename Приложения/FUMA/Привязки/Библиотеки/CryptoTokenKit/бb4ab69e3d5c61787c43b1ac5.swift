// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CryptoTokenKit
import Foundation

extension КаталогAPI {
    mutating func бb4ab69e3d5c61787c43b1ac5() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CryptoTokenKit.TKSmartCardSlotNFCSession.end(TKSmartCardSlotNFCSession)", "Void", "{ $0.end() } as @Sendable (TKSmartCardSlotNFCSession) -> Void", { $0.end() } as @Sendable (TKSmartCardSlotNFCSession) -> Void)
        добавить("CryptoTokenKit.TKSmartCardSlotNFCSession.slotName(TKSmartCardSlotNFCSession)", "String?", "{ $0.slotName } as @Sendable (TKSmartCardSlotNFCSession) -> String?", { $0.slotName } as @Sendable (TKSmartCardSlotNFCSession) -> String?)
        добавить("CryptoTokenKit.TKSmartCardSlotNFCSession.update(TKSmartCardSlotNFCSession,String) throws", "Void", "{ try $0.update(message: $1) } as @Sendable (TKSmartCardSlotNFCSession, String) throws -> Void", { try $0.update(message: $1) } as @Sendable (TKSmartCardSlotNFCSession, String) throws -> Void)
        добавить("CryptoTokenKit.TKSmartCardTokenRegistrationManager.default()", "TKSmartCardTokenRegistrationManager", "{ TKSmartCardTokenRegistrationManager.default } as @Sendable () -> TKSmartCardTokenRegistrationManager", { TKSmartCardTokenRegistrationManager.default } as @Sendable () -> TKSmartCardTokenRegistrationManager)
        добавить("CryptoTokenKit.TKSmartCardTokenRegistrationManager.registerSmartCard(TKSmartCardTokenRegistrationManager,String,String) throws", "Void", "{ try $0.registerSmartCard(tokenID: $1, promptMessage: $2) } as @Sendable (TKSmartCardTokenRegistrationManager, String, String) throws -> Void", { try $0.registerSmartCard(tokenID: $1, promptMessage: $2) } as @Sendable (TKSmartCardTokenRegistrationManager, String, String) throws -> Void)
        добавить("CryptoTokenKit.TKSmartCardTokenRegistrationManager.registeredSmartCardTokens(TKSmartCardTokenRegistrationManager)", "[String]", "{ $0.registeredSmartCardTokens } as @Sendable (TKSmartCardTokenRegistrationManager) -> [String]", { $0.registeredSmartCardTokens } as @Sendable (TKSmartCardTokenRegistrationManager) -> [String])
        добавить("CryptoTokenKit.TKSmartCardTokenRegistrationManager.unregisterSmartCard(TKSmartCardTokenRegistrationManager,String) throws", "Void", "{ try $0.unregisterSmartCard(tokenID: $1) } as @Sendable (TKSmartCardTokenRegistrationManager, String) throws -> Void", { try $0.unregisterSmartCard(tokenID: $1) } as @Sendable (TKSmartCardTokenRegistrationManager, String) throws -> Void)
    }
}
