// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import AVKit
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAVKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("AVKit.AVCaptureViewControlsStyle.rawValue(AVCaptureViewControlsStyle)", "Int", "{ $0.rawValue } as @Sendable (AVCaptureViewControlsStyle) -> Int", { $0.rawValue } as @Sendable (AVCaptureViewControlsStyle) -> Int)
        добавить("AVKit.AVDisplayDynamicRange.rawValue(AVDisplayDynamicRange)", "Int", "{ $0.rawValue } as @Sendable (AVDisplayDynamicRange) -> Int", { $0.rawValue } as @Sendable (AVDisplayDynamicRange) -> Int)
        добавить("AVKit.AVLegibleMediaOptionsMenuController.MenuContents.rawValue(AVLegibleMediaOptionsMenuController.MenuContents)", "Int", "{ $0.rawValue } as @Sendable (AVLegibleMediaOptionsMenuController.MenuContents) -> Int", { $0.rawValue } as @Sendable (AVLegibleMediaOptionsMenuController.MenuContents) -> Int)
        добавить("AVKit.AVLegibleMediaOptionsMenuController.StateChangeReason.rawValue(AVLegibleMediaOptionsMenuController.StateChangeReason)", "Int", "{ $0.rawValue } as @Sendable (AVLegibleMediaOptionsMenuController.StateChangeReason) -> Int", { $0.rawValue } as @Sendable (AVLegibleMediaOptionsMenuController.StateChangeReason) -> Int)
        добавить("AVKit.AVPlayerViewControlsStyle.rawValue(AVPlayerViewControlsStyle)", "Int", "{ $0.rawValue } as @Sendable (AVPlayerViewControlsStyle) -> Int", { $0.rawValue } as @Sendable (AVPlayerViewControlsStyle) -> Int)
        добавить("AVKit.AVPlayerViewTrimResult.rawValue(AVPlayerViewTrimResult)", "Int", "{ $0.rawValue } as @Sendable (AVPlayerViewTrimResult) -> Int", { $0.rawValue } as @Sendable (AVPlayerViewTrimResult) -> Int)
        добавить("AVKit.AVRoutePickerView.ButtonState.rawValue(AVRoutePickerView.ButtonState)", "Int", "{ $0.rawValue } as @Sendable (AVRoutePickerView.ButtonState) -> Int", { $0.rawValue } as @Sendable (AVRoutePickerView.ButtonState) -> Int)
        добавить("AVKit.AVVideoFrameAnalysisType.rawValue(AVVideoFrameAnalysisType)", "UInt", "{ $0.rawValue } as @Sendable (AVVideoFrameAnalysisType) -> UInt", { $0.rawValue } as @Sendable (AVVideoFrameAnalysisType) -> UInt)
    }
}
#endif
