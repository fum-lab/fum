// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CloudKit
import Foundation
import UIKit

extension КаталогAPI {
    mutating func бfad20314c64f8e86b9f22ca1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.UICloudSharingController.init(share:CloudKit.CKShare,container:CloudKit.CKContainer)", "UICloudSharingController", "{ UICloudSharingController(share: $0, container: $1) } as @MainActor @Sendable (CloudKit.CKShare, CloudKit.CKContainer) -> UICloudSharingController", { UICloudSharingController(share: $0, container: $1) } as @MainActor @Sendable (CloudKit.CKShare, CloudKit.CKContainer) -> UICloudSharingController, зависимости: ["CloudKit"], главныйАктор: true)
        добавить("UIKit.UICloudSharingController.share(UICloudSharingController)", "CloudKit.CKShare?", "{ $0.share } as @MainActor @Sendable (UICloudSharingController) -> CloudKit.CKShare?", { $0.share } as @MainActor @Sendable (UICloudSharingController) -> CloudKit.CKShare?, зависимости: ["CloudKit"], главныйАктор: true)
    }
}
