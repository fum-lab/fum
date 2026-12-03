// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import DiscRecording
import DiscRecordingUI
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б854821f9077f64f76826c30d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DiscRecordingUI.DRBurnSessionSetBurn(DRBurnSession,DiscRecording.DRBurnRef)", "Void", "DiscRecordingUI.DRBurnSessionSetBurn as @MainActor @Sendable (DRBurnSession, DiscRecording.DRBurnRef) -> Void", DiscRecordingUI.DRBurnSessionSetBurn as @MainActor @Sendable (DRBurnSession, DiscRecording.DRBurnRef) -> Void, зависимости: ["DiscRecording"], главныйАктор: true)
        добавить("DiscRecordingUI.DRBurnSetupPanel.burnObject(DRBurnSetupPanel)", "DiscRecording.DRBurn?", "{ $0.burnObject() } as @MainActor @Sendable (DRBurnSetupPanel) -> DiscRecording.DRBurn?", { $0.burnObject() } as @MainActor @Sendable (DRBurnSetupPanel) -> DiscRecording.DRBurn?, зависимости: ["DiscRecording"], главныйАктор: true)
        добавить("DiscRecordingUI.DREraseSessionSetErase(DREraseSession,DiscRecording.DREraseRef)", "Void", "DiscRecordingUI.DREraseSessionSetErase as @MainActor @Sendable (DREraseSession, DiscRecording.DREraseRef) -> Void", DiscRecordingUI.DREraseSessionSetErase as @MainActor @Sendable (DREraseSession, DiscRecording.DREraseRef) -> Void, зависимости: ["DiscRecording"], главныйАктор: true)
        добавить("DiscRecordingUI.DREraseSetupPanel.eraseObject(DREraseSetupPanel)", "DiscRecording.DRErase?", "{ $0.eraseObject() } as @MainActor @Sendable (DREraseSetupPanel) -> DiscRecording.DRErase?", { $0.eraseObject() } as @MainActor @Sendable (DREraseSetupPanel) -> DiscRecording.DRErase?, зависимости: ["DiscRecording"], главныйАктор: true)
    }
}
#endif
