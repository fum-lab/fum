// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVKit
import Foundation

extension КаталогAPI {
    mutating func бf93f24fe3877a73e070955ec() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVCaptureDeviceDescriptor.localizedName(AVCaptureDeviceDescriptor)", "String", "{ $0.localizedName } as @Sendable (AVCaptureDeviceDescriptor) -> String", { $0.localizedName } as @Sendable (AVCaptureDeviceDescriptor) -> String)
        добавить("AVKit.AVCaptureDeviceDescriptor.uniqueID(AVCaptureDeviceDescriptor)", "String", "{ $0.uniqueID } as @Sendable (AVCaptureDeviceDescriptor) -> String", { $0.uniqueID } as @Sendable (AVCaptureDeviceDescriptor) -> String)
        добавить("AVKit.AVCaptureDeviceDirectionCoordinator.deviceDirections(AVCaptureDeviceDirectionCoordinator)", "AVCaptureDeviceDirectionMap", "{ $0.deviceDirections } as @MainActor @Sendable (AVCaptureDeviceDirectionCoordinator) -> AVCaptureDeviceDirectionMap", { $0.deviceDirections } as @MainActor @Sendable (AVCaptureDeviceDirectionCoordinator) -> AVCaptureDeviceDirectionMap, главныйАктор: true)
        добавить("AVKit.AVCaptureDeviceDirectionMap.backwardFacingDeviceDescriptors(AVCaptureDeviceDirectionMap)", "[AVCaptureDeviceDescriptor]", "{ $0.backwardFacingDeviceDescriptors } as @Sendable (AVCaptureDeviceDirectionMap) -> [AVCaptureDeviceDescriptor]", { $0.backwardFacingDeviceDescriptors } as @Sendable (AVCaptureDeviceDirectionMap) -> [AVCaptureDeviceDescriptor])
        добавить("AVKit.AVCaptureDeviceDirectionMap.forwardFacingDeviceDescriptors(AVCaptureDeviceDirectionMap)", "[AVCaptureDeviceDescriptor]", "{ $0.forwardFacingDeviceDescriptors } as @Sendable (AVCaptureDeviceDirectionMap) -> [AVCaptureDeviceDescriptor]", { $0.forwardFacingDeviceDescriptors } as @Sendable (AVCaptureDeviceDirectionMap) -> [AVCaptureDeviceDescriptor])
        добавить("AVKit.AVInterstitialTimeRange.init(coder:Foundation.NSCoder)", "AVInterstitialTimeRange?", "{ AVInterstitialTimeRange(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> AVInterstitialTimeRange?", { AVInterstitialTimeRange(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> AVInterstitialTimeRange?, главныйАктор: true)
        добавить("AVKit.AVKitError.!=(AVKitError,AVKitError)", "Bool", "{ $0 != $1 } as @Sendable (AVKitError, AVKitError) -> Bool", { $0 != $1 } as @Sendable (AVKitError, AVKitError) -> Bool)
        добавить("AVKit.AVKitError.==(AVKitError,AVKitError)", "Bool", "{ $0 == $1 } as @Sendable (AVKitError, AVKitError) -> Bool", { $0 == $1 } as @Sendable (AVKitError, AVKitError) -> Bool)
        добавить("AVKit.AVKitError.Code.!=(AVKitError.Code,AVKitError.Code)", "Bool", "{ $0 != $1 } as @Sendable (AVKitError.Code, AVKitError.Code) -> Bool", { $0 != $1 } as @Sendable (AVKitError.Code, AVKitError.Code) -> Bool)
        добавить("AVKit.AVKitError.Code.hashValue(AVKitError.Code)", "Int", "{ $0.hashValue } as @Sendable (AVKitError.Code) -> Int", { $0.hashValue } as @Sendable (AVKitError.Code) -> Int)
        добавить("AVKit.AVKitError.Code.init(rawValue:Int)", "AVKitError.Code?", "{ AVKitError.Code(rawValue: $0) } as @Sendable (Int) -> AVKitError.Code?", { AVKitError.Code(rawValue: $0) } as @Sendable (Int) -> AVKitError.Code?)
        добавить("AVKit.AVKitError.Code.pictureInPictureStartFailed()", "AVKitError.Code", "{ AVKitError.Code.pictureInPictureStartFailed } as @Sendable () -> AVKitError.Code", { AVKitError.Code.pictureInPictureStartFailed } as @Sendable () -> AVKitError.Code)
        добавить("AVKit.AVKitError.Code.unknown()", "AVKitError.Code", "{ AVKitError.Code.unknown } as @Sendable () -> AVKitError.Code", { AVKitError.Code.unknown } as @Sendable () -> AVKitError.Code)
        добавить("AVKit.AVKitError.errorCode(AVKitError)", "Int", "{ $0.errorCode } as @Sendable (AVKitError) -> Int", { $0.errorCode } as @Sendable (AVKitError) -> Int)
        добавить("AVKit.AVKitError.errorDomain()", "String", "{ AVKitError.errorDomain } as @Sendable () -> String", { AVKitError.errorDomain } as @Sendable () -> String)
        добавить("AVKit.AVKitError.hashValue(AVKitError)", "Int", "{ $0.hashValue } as @Sendable (AVKitError) -> Int", { $0.hashValue } as @Sendable (AVKitError) -> Int)
        добавить("AVKit.AVKitError.localizedDescription(AVKitError)", "String", "{ $0.localizedDescription } as @Sendable (AVKitError) -> String", { $0.localizedDescription } as @Sendable (AVKitError) -> String)
        добавить("AVKit.AVKitError.pictureInPictureStartFailed()", "AVKitError.Code", "{ AVKitError.pictureInPictureStartFailed } as @Sendable () -> AVKitError.Code", { AVKitError.pictureInPictureStartFailed } as @Sendable () -> AVKitError.Code)
        добавить("AVKit.AVKitError.unknown()", "AVKitError.Code", "{ AVKitError.unknown } as @Sendable () -> AVKitError.Code", { AVKitError.unknown } as @Sendable () -> AVKitError.Code)
        добавить("AVKit.AVKitErrorDomain() get", "String", "{ AVKit.AVKitErrorDomain } as @Sendable () -> String", { AVKit.AVKitErrorDomain } as @Sendable () -> String)
        добавить("AVKit.AVPlayerViewController.allowsPictureInPicturePlayback(AVPlayerViewController)", "Bool", "{ $0.allowsPictureInPicturePlayback } as @MainActor @Sendable (AVPlayerViewController) -> Bool", { $0.allowsPictureInPicturePlayback } as @MainActor @Sendable (AVPlayerViewController) -> Bool, главныйАктор: true)
        добавитьИзменение("AVKit.AVPlayerViewController.allowsPictureInPicturePlayback(AVPlayerViewController,Bool) set", "Void", "{ $0.allowsPictureInPicturePlayback = $1 } as @MainActor @Sendable (inout AVPlayerViewController, Bool) -> Void", { $0.allowsPictureInPicturePlayback = $1 } as @MainActor @Sendable (inout AVPlayerViewController, Bool) -> Void, главныйАктор: true)
        добавить("AVKit.AVPlayerViewController.requiresLinearPlayback(AVPlayerViewController)", "Bool", "{ $0.requiresLinearPlayback } as @MainActor @Sendable (AVPlayerViewController) -> Bool", { $0.requiresLinearPlayback } as @MainActor @Sendable (AVPlayerViewController) -> Bool, главныйАктор: true)
        добавитьИзменение("AVKit.AVPlayerViewController.requiresLinearPlayback(AVPlayerViewController,Bool) set", "Void", "{ $0.requiresLinearPlayback = $1 } as @MainActor @Sendable (inout AVPlayerViewController, Bool) -> Void", { $0.requiresLinearPlayback = $1 } as @MainActor @Sendable (inout AVPlayerViewController, Bool) -> Void, главныйАктор: true)
        добавить("AVKit.AVPlayerViewController.selectSpeed(AVPlayerViewController,AVPlaybackSpeed)", "Void", "{ $0.selectSpeed($1) } as @MainActor @Sendable (AVPlayerViewController, AVPlaybackSpeed) -> Void", { $0.selectSpeed($1) } as @MainActor @Sendable (AVPlayerViewController, AVPlaybackSpeed) -> Void, главныйАктор: true)
        добавить("AVKit.AVPlayerViewController.selectedSpeed(AVPlayerViewController)", "AVPlaybackSpeed?", "{ $0.selectedSpeed } as @MainActor @Sendable (AVPlayerViewController) -> AVPlaybackSpeed?", { $0.selectedSpeed } as @MainActor @Sendable (AVPlayerViewController) -> AVPlaybackSpeed?, главныйАктор: true)
        добавить("AVKit.AVPlayerViewController.showsPlaybackControls(AVPlayerViewController)", "Bool", "{ $0.showsPlaybackControls } as @MainActor @Sendable (AVPlayerViewController) -> Bool", { $0.showsPlaybackControls } as @MainActor @Sendable (AVPlayerViewController) -> Bool, главныйАктор: true)
        добавитьИзменение("AVKit.AVPlayerViewController.showsPlaybackControls(AVPlayerViewController,Bool) set", "Void", "{ $0.showsPlaybackControls = $1 } as @MainActor @Sendable (inout AVPlayerViewController, Bool) -> Void", { $0.showsPlaybackControls = $1 } as @MainActor @Sendable (inout AVPlayerViewController, Bool) -> Void, главныйАктор: true)
        добавить("AVKit.AVPlayerViewController.speeds(AVPlayerViewController)", "[AVPlaybackSpeed]", "{ $0.speeds } as @MainActor @Sendable (AVPlayerViewController) -> [AVPlaybackSpeed]", { $0.speeds } as @MainActor @Sendable (AVPlayerViewController) -> [AVPlaybackSpeed], главныйАктор: true)
        добавитьИзменение("AVKit.AVPlayerViewController.speeds(AVPlayerViewController,[AVPlaybackSpeed]) set", "Void", "{ $0.speeds = $1 } as @MainActor @Sendable (inout AVPlayerViewController, [AVPlaybackSpeed]) -> Void", { $0.speeds = $1 } as @MainActor @Sendable (inout AVPlayerViewController, [AVPlaybackSpeed]) -> Void, главныйАктор: true)
    }
}
