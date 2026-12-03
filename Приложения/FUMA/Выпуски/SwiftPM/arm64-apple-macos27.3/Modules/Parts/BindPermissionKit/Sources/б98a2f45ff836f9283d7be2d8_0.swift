// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import PermissionKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б98a2f45ff836f9283d7be2d8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PermissionKit.CommunicationTopic.PersonInformation.avatarImage(CommunicationTopic.PersonInformation)", "CoreGraphics.CGImage?", "{ $0.avatarImage } as @MainActor @Sendable (CommunicationTopic.PersonInformation) -> CoreGraphics.CGImage?", { $0.avatarImage } as @MainActor @Sendable (CommunicationTopic.PersonInformation) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PermissionKit.CommunicationTopic.PersonInformation.init(handle:CommunicationHandle,nameComponents:Foundation.PersonNameComponents?,avatarImage:CoreGraphics.CGImage?)", "CommunicationTopic.PersonInformation", "{ CommunicationTopic.PersonInformation(handle: $0, nameComponents: $1, avatarImage: $2) } as @MainActor @Sendable (CommunicationHandle, Foundation.PersonNameComponents?, CoreGraphics.CGImage?) -> CommunicationTopic.PersonInformation", { CommunicationTopic.PersonInformation(handle: $0, nameComponents: $1, avatarImage: $2) } as @MainActor @Sendable (CommunicationHandle, Foundation.PersonNameComponents?, CoreGraphics.CGImage?) -> CommunicationTopic.PersonInformation, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
