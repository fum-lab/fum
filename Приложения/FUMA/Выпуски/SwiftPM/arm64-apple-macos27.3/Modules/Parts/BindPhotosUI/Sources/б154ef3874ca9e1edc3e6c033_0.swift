// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import PhotosUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б154ef3874ca9e1edc3e6c033_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PhotosUI.PHLivePhotoView.contentsRect(PHLivePhotoView)", "CGRect", "{ $0.contentsRect } as @MainActor @Sendable (PHLivePhotoView) -> CGRect", { $0.contentsRect } as @MainActor @Sendable (PHLivePhotoView) -> CGRect, главныйАктор: true)
        добавитьИзменение("PhotosUI.PHLivePhotoView.contentsRect(PHLivePhotoView,CGRect) set", "Void", "{ $0.contentsRect = $1 } as @MainActor @Sendable (inout PHLivePhotoView, CGRect) -> Void", { $0.contentsRect = $1 } as @MainActor @Sendable (inout PHLivePhotoView, CGRect) -> Void, главныйАктор: true)
        добавить("PhotosUI.PHLivePhotoView.isMuted(PHLivePhotoView)", "Bool", "{ $0.isMuted } as @MainActor @Sendable (PHLivePhotoView) -> Bool", { $0.isMuted } as @MainActor @Sendable (PHLivePhotoView) -> Bool, главныйАктор: true)
        добавитьИзменение("PhotosUI.PHLivePhotoView.isMuted(PHLivePhotoView,Bool) set", "Void", "{ $0.isMuted = $1 } as @MainActor @Sendable (inout PHLivePhotoView, Bool) -> Void", { $0.isMuted = $1 } as @MainActor @Sendable (inout PHLivePhotoView, Bool) -> Void, главныйАктор: true)
        добавить("PhotosUI.PHLivePhotoView.startPlayback(PHLivePhotoView,PHLivePhotoViewPlaybackStyle)", "Void", "{ $0.startPlayback(with: $1) } as @MainActor @Sendable (PHLivePhotoView, PHLivePhotoViewPlaybackStyle) -> Void", { $0.startPlayback(with: $1) } as @MainActor @Sendable (PHLivePhotoView, PHLivePhotoViewPlaybackStyle) -> Void, главныйАктор: true)
        добавить("PhotosUI.PHLivePhotoView.stopPlayback(PHLivePhotoView)", "Void", "{ $0.stopPlayback() } as @MainActor @Sendable (PHLivePhotoView) -> Void", { $0.stopPlayback() } as @MainActor @Sendable (PHLivePhotoView) -> Void, главныйАктор: true)
        добавить("PhotosUI.PHLivePhotoViewPlaybackStyle.!=(PHLivePhotoViewPlaybackStyle,PHLivePhotoViewPlaybackStyle)", "Bool", "{ $0 != $1 } as @Sendable (PHLivePhotoViewPlaybackStyle, PHLivePhotoViewPlaybackStyle) -> Bool", { $0 != $1 } as @Sendable (PHLivePhotoViewPlaybackStyle, PHLivePhotoViewPlaybackStyle) -> Bool)
        добавить("PhotosUI.PHLivePhotoViewPlaybackStyle.full()", "PHLivePhotoViewPlaybackStyle", "{ PHLivePhotoViewPlaybackStyle.full } as @Sendable () -> PHLivePhotoViewPlaybackStyle", { PHLivePhotoViewPlaybackStyle.full } as @Sendable () -> PHLivePhotoViewPlaybackStyle)
        добавить("PhotosUI.PHLivePhotoViewPlaybackStyle.hashValue(PHLivePhotoViewPlaybackStyle)", "Int", "{ $0.hashValue } as @Sendable (PHLivePhotoViewPlaybackStyle) -> Int", { $0.hashValue } as @Sendable (PHLivePhotoViewPlaybackStyle) -> Int)
        добавить("PhotosUI.PHLivePhotoViewPlaybackStyle.hint()", "PHLivePhotoViewPlaybackStyle", "{ PHLivePhotoViewPlaybackStyle.hint } as @Sendable () -> PHLivePhotoViewPlaybackStyle", { PHLivePhotoViewPlaybackStyle.hint } as @Sendable () -> PHLivePhotoViewPlaybackStyle)
        добавить("PhotosUI.PHLivePhotoViewPlaybackStyle.init(rawValue:Int)", "PHLivePhotoViewPlaybackStyle?", "{ PHLivePhotoViewPlaybackStyle(rawValue: $0) } as @Sendable (Int) -> PHLivePhotoViewPlaybackStyle?", { PHLivePhotoViewPlaybackStyle(rawValue: $0) } as @Sendable (Int) -> PHLivePhotoViewPlaybackStyle?)
        добавить("PhotosUI.PHLivePhotoViewPlaybackStyle.undefined()", "PHLivePhotoViewPlaybackStyle", "{ PHLivePhotoViewPlaybackStyle.undefined } as @Sendable () -> PHLivePhotoViewPlaybackStyle", { PHLivePhotoViewPlaybackStyle.undefined } as @Sendable () -> PHLivePhotoViewPlaybackStyle)
    }
}
#endif
