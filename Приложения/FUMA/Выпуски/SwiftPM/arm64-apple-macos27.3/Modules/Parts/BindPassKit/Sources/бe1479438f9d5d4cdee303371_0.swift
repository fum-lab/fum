// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import PassKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe1479438f9d5d4cdee303371_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PassKit.PKShareablePassMetadata.init(provisioningCredentialIdentifier:String,cardConfigurationIdentifier:String,sharingInstanceIdentifier:String,passThumbnailImage:CoreGraphics.CGImage,ownerDisplayName:String,localizedDescription:String)", "PKShareablePassMetadata?", "{ PKShareablePassMetadata(provisioningCredentialIdentifier: $0, cardConfigurationIdentifier: $1, sharingInstanceIdentifier: $2, passThumbnailImage: $3, ownerDisplayName: $4, localizedDescription: $5) } as @MainActor @Sendable (String, String, String, CoreGraphics.CGImage, String, String) -> PKShareablePassMetadata?", { PKShareablePassMetadata(provisioningCredentialIdentifier: $0, cardConfigurationIdentifier: $1, sharingInstanceIdentifier: $2, passThumbnailImage: $3, ownerDisplayName: $4, localizedDescription: $5) } as @MainActor @Sendable (String, String, String, CoreGraphics.CGImage, String, String) -> PKShareablePassMetadata?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PassKit.PKShareablePassMetadata.init(provisioningCredentialIdentifier:String,sharingInstanceIdentifier:String,passThumbnailImage:CoreGraphics.CGImage,ownerDisplayName:String,localizedDescription:String,accountHash:String,templateIdentifier:String,relyingPartyIdentifier:String,requiresUnifiedAccessCapableDevice:Bool)", "PKShareablePassMetadata", "{ PKShareablePassMetadata(provisioningCredentialIdentifier: $0, sharingInstanceIdentifier: $1, passThumbnailImage: $2, ownerDisplayName: $3, localizedDescription: $4, accountHash: $5, templateIdentifier: $6, relyingPartyIdentifier: $7, requiresUnifiedAccessCapableDevice: $8) } as @MainActor @Sendable (String, String, CoreGraphics.CGImage, String, String, String, String, String, Bool) -> PKShareablePassMetadata", { PKShareablePassMetadata(provisioningCredentialIdentifier: $0, sharingInstanceIdentifier: $1, passThumbnailImage: $2, ownerDisplayName: $3, localizedDescription: $4, accountHash: $5, templateIdentifier: $6, relyingPartyIdentifier: $7, requiresUnifiedAccessCapableDevice: $8) } as @MainActor @Sendable (String, String, CoreGraphics.CGImage, String, String, String, String, String, Bool) -> PKShareablePassMetadata, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PassKit.PKShareablePassMetadata.passThumbnailImage(PKShareablePassMetadata)", "CoreGraphics.CGImage", "{ $0.passThumbnailImage } as @MainActor @Sendable (PKShareablePassMetadata) -> CoreGraphics.CGImage", { $0.passThumbnailImage } as @MainActor @Sendable (PKShareablePassMetadata) -> CoreGraphics.CGImage, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
