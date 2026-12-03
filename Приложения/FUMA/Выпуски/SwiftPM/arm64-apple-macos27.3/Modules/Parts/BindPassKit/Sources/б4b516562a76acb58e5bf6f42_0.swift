// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import PassKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4b516562a76acb58e5bf6f42_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PassKit.PKAddPassMetadataPreview.init(passThumbnail:CoreGraphics.CGImage,localizedDescription:String)", "PKAddPassMetadataPreview", "{ PKAddPassMetadataPreview(passThumbnail: $0, localizedDescription: $1) } as @MainActor @Sendable (CoreGraphics.CGImage, String) -> PKAddPassMetadataPreview", { PKAddPassMetadataPreview(passThumbnail: $0, localizedDescription: $1) } as @MainActor @Sendable (CoreGraphics.CGImage, String) -> PKAddPassMetadataPreview, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PassKit.PKAddPassMetadataPreview.passThumbnailImage(PKAddPassMetadataPreview)", "CoreGraphics.CGImage?", "{ $0.passThumbnailImage } as @MainActor @Sendable (PKAddPassMetadataPreview) -> CoreGraphics.CGImage?", { $0.passThumbnailImage } as @MainActor @Sendable (PKAddPassMetadataPreview) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PassKit.PKIssuerProvisioningExtensionPassEntry.art(PKIssuerProvisioningExtensionPassEntry)", "CoreGraphics.CGImage", "{ $0.art } as @MainActor @Sendable (PKIssuerProvisioningExtensionPassEntry) -> CoreGraphics.CGImage", { $0.art } as @MainActor @Sendable (PKIssuerProvisioningExtensionPassEntry) -> CoreGraphics.CGImage, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PassKit.PKIssuerProvisioningExtensionPaymentPassEntry.init(identifier:String,title:String,art:CoreGraphics.CGImage,addRequestConfiguration:PKAddPaymentPassRequestConfiguration)", "PKIssuerProvisioningExtensionPaymentPassEntry?", "{ PKIssuerProvisioningExtensionPaymentPassEntry(identifier: $0, title: $1, art: $2, addRequestConfiguration: $3) } as @MainActor @Sendable (String, String, CoreGraphics.CGImage, PKAddPaymentPassRequestConfiguration) -> PKIssuerProvisioningExtensionPaymentPassEntry?", { PKIssuerProvisioningExtensionPaymentPassEntry(identifier: $0, title: $1, art: $2, addRequestConfiguration: $3) } as @MainActor @Sendable (String, String, CoreGraphics.CGImage, PKAddPaymentPassRequestConfiguration) -> PKIssuerProvisioningExtensionPaymentPassEntry?, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
