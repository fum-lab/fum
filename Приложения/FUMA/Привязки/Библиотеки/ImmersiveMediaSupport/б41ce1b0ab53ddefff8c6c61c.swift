// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImmersiveMediaSupport
import ModelIO

extension КаталогAPI {
    mutating func б41ce1b0ab53ddefff8c6c61c() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImmersiveMediaSupport.ImmersiveCameraViewModel.environmentBackdrop(ImmersiveCameraViewModel)", "ModelIO.MDLAsset?", "{ $0.environmentBackdrop } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLAsset?", { $0.environmentBackdrop } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLAsset?, зависимости: ["ModelIO"], главныйАктор: true)
        добавить("ImmersiveMediaSupport.ImmersiveCameraViewModel.leftEye(ImmersiveCameraViewModel)", "ModelIO.MDLMesh", "{ $0.leftEye } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLMesh", { $0.leftEye } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLMesh, зависимости: ["ModelIO"], главныйАктор: true)
        добавить("ImmersiveMediaSupport.ImmersiveCameraViewModel.rightEye(ImmersiveCameraViewModel)", "ModelIO.MDLMesh", "{ $0.rightEye } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLMesh", { $0.rightEye } as @MainActor @Sendable (ImmersiveCameraViewModel) -> ModelIO.MDLMesh, зависимости: ["ModelIO"], главныйАктор: true)
    }
}
