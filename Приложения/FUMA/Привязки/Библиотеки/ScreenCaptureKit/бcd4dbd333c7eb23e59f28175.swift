// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ScreenCaptureKit

extension КаталогAPI {
    mutating func бcd4dbd333c7eb23e59f28175() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCContentFilter.isMicrophoneEnabled(SCContentFilter)", "Bool", "{ $0.isMicrophoneEnabled } as @MainActor @Sendable (SCContentFilter) -> Bool", { $0.isMicrophoneEnabled } as @MainActor @Sendable (SCContentFilter) -> Bool, главныйАктор: true)
        добавить("ScreenCaptureKit.SCContentSharingPicker.present(SCContentSharingPicker)", "Void", "{ $0.present() } as @MainActor @Sendable (SCContentSharingPicker) -> Void", { $0.present() } as @MainActor @Sendable (SCContentSharingPicker) -> Void, главныйАктор: true)
        добавить("ScreenCaptureKit.SCShareableContentStyle.display()", "SCShareableContentStyle", "{ SCShareableContentStyle.display } as @Sendable () -> SCShareableContentStyle", { SCShareableContentStyle.display } as @Sendable () -> SCShareableContentStyle)
        добавить("ScreenCaptureKit.SCStreamFrameInfo.videoOrientation()", "SCStreamFrameInfo", "{ SCStreamFrameInfo.videoOrientation } as @Sendable () -> SCStreamFrameInfo", { SCStreamFrameInfo.videoOrientation } as @Sendable () -> SCStreamFrameInfo)
        добавить("ScreenCaptureKit.SCStreamOutputType.microphone()", "SCStreamOutputType", "{ SCStreamOutputType.microphone } as @Sendable () -> SCStreamOutputType", { SCStreamOutputType.microphone } as @Sendable () -> SCStreamOutputType)
    }
}
