// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б42a5ba98395698f555ec65c3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.PhotogrammetrySample.Camera.calibrationData(PhotogrammetrySample.Camera)", "AVFoundation.AVCameraCalibrationData?", "{ $0.calibrationData } as @MainActor @Sendable (PhotogrammetrySample.Camera) -> AVFoundation.AVCameraCalibrationData?", { $0.calibrationData } as @MainActor @Sendable (PhotogrammetrySample.Camera) -> AVFoundation.AVCameraCalibrationData?, импорт: "RealityKit", зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
#endif
