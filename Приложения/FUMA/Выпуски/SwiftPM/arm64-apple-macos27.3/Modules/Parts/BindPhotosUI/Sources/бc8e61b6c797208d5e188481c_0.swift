// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Photos
import PhotosUI
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc8e61b6c797208d5e188481c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PhotosUI.PHLivePhoto.suggestedFilename(Photos.PHLivePhoto)", "String?", "{ $0.suggestedFilename } as @Sendable (Photos.PHLivePhoto) -> String?", { $0.suggestedFilename } as @Sendable (Photos.PHLivePhoto) -> String?, зависимости: ["Photos", "SwiftUI"])
    }
}
#endif
