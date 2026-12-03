// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImmersiveMediaSupport
import ModelIO

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б41ce1b0ab53ddefff8c6c61c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImmersiveMediaSupport.ImmersiveCameraViewModel.environmentBackdrop(ImmersiveCameraViewModel)", "ModelIO.MDLAsset?", "{ $0.environmentBackdrop } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLAsset?", { $0.environmentBackdrop } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLAsset?, зависимости: ["ModelIO"], главныйАктор: true)
        добавить("ImmersiveMediaSupport.ImmersiveCameraViewModel.leftEye(ImmersiveCameraViewModel)", "ModelIO.MDLMesh", "{ $0.leftEye } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLMesh", { $0.leftEye } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLMesh, зависимости: ["ModelIO"], главныйАктор: true)
        добавить("ImmersiveMediaSupport.ImmersiveCameraViewModel.rightEye(ImmersiveCameraViewModel)", "ModelIO.MDLMesh", "{ $0.rightEye } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLMesh", { $0.rightEye } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLMesh, зависимости: ["ModelIO"], главныйАктор: true)
    }
}
#endif
