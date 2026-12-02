// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import ScreenCaptureKit

extension КаталогAPI {
    mutating func бa87aacb330b8848425df7d5b() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCVideoEffectOutput.cameraDevice(SCVideoEffectOutput)", "AVFoundation.AVCaptureDevice", "{ $0.cameraDevice } as @MainActor @Sendable (SCVideoEffectOutput) -> AVFoundation.AVCaptureDevice", { $0.cameraDevice } as @MainActor @Sendable (SCVideoEffectOutput) -> AVFoundation.AVCaptureDevice, зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьИзменение("ScreenCaptureKit.SCVideoEffectOutput.cameraDevice(SCVideoEffectOutput,AVFoundation.AVCaptureDevice) set", "Void", "{ $0.cameraDevice = $1 } as @MainActor @Sendable (inout SCVideoEffectOutput, AVFoundation.AVCaptureDevice) -> Void", { $0.cameraDevice = $1 } as @MainActor @Sendable (inout SCVideoEffectOutput, AVFoundation.AVCaptureDevice) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCVideoEffectOutput.init(cameraDevice:AVFoundation.AVCaptureDevice)", "SCVideoEffectOutput", "{ SCVideoEffectOutput(cameraDevice: $0) } as @MainActor @Sendable (AVFoundation.AVCaptureDevice) -> SCVideoEffectOutput", { SCVideoEffectOutput(cameraDevice: $0) } as @MainActor @Sendable (AVFoundation.AVCaptureDevice) -> SCVideoEffectOutput, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
