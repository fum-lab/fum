// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppIntents
import Foundation
import MediaPlayer

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7b1be360fbb6dc741495f9b3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaPlayer.MPAppEntityIdentifier.description(MPAppEntityIdentifier)", "String", "{ $0.description } as @MainActor @Sendable (MPAppEntityIdentifier) -> String", { $0.description } as @MainActor @Sendable (MPAppEntityIdentifier) -> String, зависимости: ["AppIntents"], главныйАктор: true)
        добавить("MediaPlayer.MPAppEntityIdentifier.encode(MPAppEntityIdentifier,Foundation.NSCoder)", "Void", "{ $0.encode(with: $1) } as @MainActor @Sendable (MPAppEntityIdentifier, Foundation.NSCoder) -> Void", { $0.encode(with: $1) } as @MainActor @Sendable (MPAppEntityIdentifier, Foundation.NSCoder) -> Void, зависимости: ["AppIntents"], главныйАктор: true)
        добавить("MediaPlayer.MPAppEntityIdentifier.hash(MPAppEntityIdentifier)", "Int", "{ $0.hash } as @MainActor @Sendable (MPAppEntityIdentifier) -> Int", { $0.hash } as @MainActor @Sendable (MPAppEntityIdentifier) -> Int, зависимости: ["AppIntents"], главныйАктор: true)
        добавить("MediaPlayer.MPAppEntityIdentifier.init(coder:Foundation.NSCoder)", "MPAppEntityIdentifier?", "{ MPAppEntityIdentifier(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> MPAppEntityIdentifier?", { MPAppEntityIdentifier(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> MPAppEntityIdentifier?, зависимости: ["AppIntents"], главныйАктор: true)
        добавить("MediaPlayer.MPAppEntityIdentifier.init(entityIdentifier:AppIntents.EntityIdentifier)", "MPAppEntityIdentifier?", "{ MPAppEntityIdentifier(entityIdentifier: $0) } as @MainActor @Sendable (AppIntents.EntityIdentifier) -> MPAppEntityIdentifier?", { MPAppEntityIdentifier(entityIdentifier: $0) } as @MainActor @Sendable (AppIntents.EntityIdentifier) -> MPAppEntityIdentifier?, зависимости: ["AppIntents"], главныйАктор: true)
        добавить("MediaPlayer.MPAppEntityIdentifier.supportsSecureCoding()", "Bool", "{ MPAppEntityIdentifier.supportsSecureCoding } as @Sendable () -> Bool", { MPAppEntityIdentifier.supportsSecureCoding } as @Sendable () -> Bool, зависимости: ["AppIntents"])
    }
}
#endif
