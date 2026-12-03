// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppleArchive
import CryptoKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1ca96af9b87766277fc928e1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppleArchive.ArchiveEncryptionContext.generateSymmetricKey(ArchiveEncryptionContext) throws", "CryptoKit.SymmetricKey", "{ try $0.generateSymmetricKey() } as @MainActor @Sendable (ArchiveEncryptionContext) throws -> CryptoKit.SymmetricKey", { try $0.generateSymmetricKey() } as @MainActor @Sendable (ArchiveEncryptionContext) throws -> CryptoKit.SymmetricKey, зависимости: ["CryptoKit"], главныйАктор: true)
        добавить("AppleArchive.ArchiveEncryptionContext.mainKey(ArchiveEncryptionContext)", "CryptoKit.SymmetricKey?", "{ $0.mainKey } as @MainActor @Sendable (ArchiveEncryptionContext) -> CryptoKit.SymmetricKey?", { $0.mainKey } as @MainActor @Sendable (ArchiveEncryptionContext) -> CryptoKit.SymmetricKey?, зависимости: ["CryptoKit"], главныйАктор: true)
        добавитьИзменение("AppleArchive.ArchiveEncryptionContext.mainKey(ArchiveEncryptionContext,CryptoKit.SymmetricKey?) set", "Void", "{ $0.mainKey = $1 } as @MainActor @Sendable (inout ArchiveEncryptionContext, CryptoKit.SymmetricKey?) -> Void", { $0.mainKey = $1 } as @MainActor @Sendable (inout ArchiveEncryptionContext, CryptoKit.SymmetricKey?) -> Void, зависимости: ["CryptoKit"], главныйАктор: true)
        добавить("AppleArchive.ArchiveEncryptionContext.setSymmetricKey(ArchiveEncryptionContext,CryptoKit.SymmetricKey) throws", "Void", "{ try $0.setSymmetricKey($1) } as @MainActor @Sendable (ArchiveEncryptionContext, CryptoKit.SymmetricKey) throws -> Void", { try $0.setSymmetricKey($1) } as @MainActor @Sendable (ArchiveEncryptionContext, CryptoKit.SymmetricKey) throws -> Void, зависимости: ["CryptoKit"], главныйАктор: true)
        добавить("AppleArchive.ArchiveEncryptionContext.signatureEncryptionKey(ArchiveEncryptionContext)", "CryptoKit.SymmetricKey?", "{ $0.signatureEncryptionKey } as @MainActor @Sendable (ArchiveEncryptionContext) -> CryptoKit.SymmetricKey?", { $0.signatureEncryptionKey } as @MainActor @Sendable (ArchiveEncryptionContext) -> CryptoKit.SymmetricKey?, зависимости: ["CryptoKit"], главныйАктор: true)
        добавитьИзменение("AppleArchive.ArchiveEncryptionContext.signatureEncryptionKey(ArchiveEncryptionContext,CryptoKit.SymmetricKey?) set", "Void", "{ $0.signatureEncryptionKey = $1 } as @MainActor @Sendable (inout ArchiveEncryptionContext, CryptoKit.SymmetricKey?) -> Void", { $0.signatureEncryptionKey = $1 } as @MainActor @Sendable (inout ArchiveEncryptionContext, CryptoKit.SymmetricKey?) -> Void, зависимости: ["CryptoKit"], главныйАктор: true)
        добавить("AppleArchive.ArchiveEncryptionContext.symmetricKey(ArchiveEncryptionContext)", "CryptoKit.SymmetricKey?", "{ $0.symmetricKey } as @MainActor @Sendable (ArchiveEncryptionContext) -> CryptoKit.SymmetricKey?", { $0.symmetricKey } as @MainActor @Sendable (ArchiveEncryptionContext) -> CryptoKit.SymmetricKey?, зависимости: ["CryptoKit"], главныйАктор: true)
        добавитьИзменение("AppleArchive.ArchiveEncryptionContext.symmetricKey(ArchiveEncryptionContext,CryptoKit.SymmetricKey?) set", "Void", "{ $0.symmetricKey = $1 } as @MainActor @Sendable (inout ArchiveEncryptionContext, CryptoKit.SymmetricKey?) -> Void", { $0.symmetricKey = $1 } as @MainActor @Sendable (inout ArchiveEncryptionContext, CryptoKit.SymmetricKey?) -> Void, зависимости: ["CryptoKit"], главныйАктор: true)
    }
}
#endif
