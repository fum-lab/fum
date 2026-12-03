// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AuthenticationServices
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd1fc356e6b6f4e072a5f5f39_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AuthenticationServices.ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor.Transport.rawAttachmentValueRepresentation(ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor.Transport)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor.Transport) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor.Transport) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AuthenticationServices.ASAuthorizationWebBrowserPublicKeyCredentialManager.AuthorizationState.rawAttachmentValueRepresentation(ASAuthorizationWebBrowserPublicKeyCredentialManager.AuthorizationState)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ASAuthorizationWebBrowserPublicKeyCredentialManager.AuthorizationState) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ASAuthorizationWebBrowserPublicKeyCredentialManager.AuthorizationState) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AuthenticationServices.ASPublicKeyCredentialClientDataCrossOriginValue.rawAttachmentValueRepresentation(ASPublicKeyCredentialClientDataCrossOriginValue)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ASPublicKeyCredentialClientDataCrossOriginValue) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ASPublicKeyCredentialClientDataCrossOriginValue) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
