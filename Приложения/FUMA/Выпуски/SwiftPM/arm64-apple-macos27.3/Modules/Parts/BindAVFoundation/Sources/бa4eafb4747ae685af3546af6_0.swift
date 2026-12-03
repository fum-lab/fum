// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import QuartzCore

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa4eafb4747ae685af3546af6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCaptureDevice.RotationCoordinator.init(device:AVCaptureDevice,previewLayer:QuartzCore.CALayer?)", "AVCaptureDevice.RotationCoordinator", "{ AVCaptureDevice.RotationCoordinator(device: $0, previewLayer: $1) } as @MainActor @Sendable (AVCaptureDevice, QuartzCore.CALayer?) -> AVCaptureDevice.RotationCoordinator", { AVCaptureDevice.RotationCoordinator(device: $0, previewLayer: $1) } as @MainActor @Sendable (AVCaptureDevice, QuartzCore.CALayer?) -> AVCaptureDevice.RotationCoordinator, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("AVFoundation.AVCaptureDevice.RotationCoordinator.previewLayer(AVCaptureDevice.RotationCoordinator)", "QuartzCore.CALayer?", "{ $0.previewLayer } as @MainActor @Sendable (AVCaptureDevice.RotationCoordinator) -> QuartzCore.CALayer?", { $0.previewLayer } as @MainActor @Sendable (AVCaptureDevice.RotationCoordinator) -> QuartzCore.CALayer?, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("AVFoundation.AVCaptureExternalDisplayConfigurator.init(device:AVCaptureDevice,previewLayer:QuartzCore.CALayer,configuration:AVCaptureExternalDisplayConfiguration)", "AVCaptureExternalDisplayConfigurator", "{ AVCaptureExternalDisplayConfigurator(device: $0, previewLayer: $1, configuration: $2) } as @MainActor @Sendable (AVCaptureDevice, QuartzCore.CALayer, AVCaptureExternalDisplayConfiguration) -> AVCaptureExternalDisplayConfigurator", { AVCaptureExternalDisplayConfigurator(device: $0, previewLayer: $1, configuration: $2) } as @MainActor @Sendable (AVCaptureDevice, QuartzCore.CALayer, AVCaptureExternalDisplayConfiguration) -> AVCaptureExternalDisplayConfigurator, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("AVFoundation.AVCaptureExternalDisplayConfigurator.previewLayer(AVCaptureExternalDisplayConfigurator)", "QuartzCore.CALayer?", "{ $0.previewLayer } as @MainActor @Sendable (AVCaptureExternalDisplayConfigurator) -> QuartzCore.CALayer?", { $0.previewLayer } as @MainActor @Sendable (AVCaptureExternalDisplayConfigurator) -> QuartzCore.CALayer?, зависимости: ["QuartzCore"], главныйАктор: true)
    }
}
#endif
