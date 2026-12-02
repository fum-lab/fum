// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import PermissionKit

extension КаталогAPI {
    mutating func б98a2f45ff836f9283d7be2d8() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PermissionKit.CommunicationTopic.PersonInformation.avatarImage(CommunicationTopic.PersonInformation)", "CoreGraphics.CGImage?", "{ $0.avatarImage } as @MainActor @Sendable (CommunicationTopic.PersonInformation) -> CoreGraphics.CGImage?", { $0.avatarImage } as @MainActor @Sendable (CommunicationTopic.PersonInformation) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PermissionKit.CommunicationTopic.PersonInformation.init(handle:CommunicationHandle,nameComponents:Foundation.PersonNameComponents?,avatarImage:CoreGraphics.CGImage?)", "CommunicationTopic.PersonInformation", "{ CommunicationTopic.PersonInformation(handle: $0, nameComponents: $1, avatarImage: $2) } as @MainActor @Sendable (CommunicationHandle, Foundation.PersonNameComponents?, CoreGraphics.CGImage?) -> CommunicationTopic.PersonInformation", { CommunicationTopic.PersonInformation(handle: $0, nameComponents: $1, avatarImage: $2) } as @MainActor @Sendable (CommunicationHandle, Foundation.PersonNameComponents?, CoreGraphics.CGImage?) -> CommunicationTopic.PersonInformation, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
