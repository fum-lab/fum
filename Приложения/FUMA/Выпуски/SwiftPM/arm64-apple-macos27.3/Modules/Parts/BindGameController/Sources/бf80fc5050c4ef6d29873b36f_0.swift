// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import GameController

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf80fc5050c4ef6d29873b36f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameController.GCControllerHomeButtonSettingCustomizationStatus.rawAttachmentValueRepresentation(GCControllerHomeButtonSettingCustomizationStatus)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GCControllerHomeButtonSettingCustomizationStatus) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GCControllerHomeButtonSettingCustomizationStatus) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("GameController.GCControllerHomeButtonSettingInAppAction.rawAttachmentValueRepresentation(GCControllerHomeButtonSettingInAppAction)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GCControllerHomeButtonSettingInAppAction) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GCControllerHomeButtonSettingInAppAction) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("GameController.GCControllerHomeButtonSettingSystemAction.rawAttachmentValueRepresentation(GCControllerHomeButtonSettingSystemAction)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GCControllerHomeButtonSettingSystemAction) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GCControllerHomeButtonSettingSystemAction) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("GameController.GCControllerHomeButtonSettingsCustomizationActivity.rawAttachmentValueRepresentation(GCControllerHomeButtonSettingsCustomizationActivity)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GCControllerHomeButtonSettingsCustomizationActivity) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GCControllerHomeButtonSettingsCustomizationActivity) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
