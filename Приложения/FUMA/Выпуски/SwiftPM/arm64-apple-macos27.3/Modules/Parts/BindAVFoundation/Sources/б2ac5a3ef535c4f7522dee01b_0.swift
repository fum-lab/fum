// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2ac5a3ef535c4f7522dee01b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVContentKeyRequest.respondByRequestingPersistableContentKeyRequest(AVContentKeyRequest) throws", "Void", "{ try $0.respondByRequestingPersistableContentKeyRequest() } as @Sendable (AVContentKeyRequest) throws -> Void", { try $0.respondByRequestingPersistableContentKeyRequest() } as @Sendable (AVContentKeyRequest) throws -> Void)
    }
}
#endif
