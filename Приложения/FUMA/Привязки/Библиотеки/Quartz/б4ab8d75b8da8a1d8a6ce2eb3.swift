// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import Quartz

extension КаталогAPI {
    mutating func б4ab8d75b8da8a1d8a6ce2eb3() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Quartz.IKFilterUIView.objectController(IKFilterUIView)", "AppKit.NSObjectController?", "{ $0.objectController() } as @MainActor @Sendable (IKFilterUIView) -> AppKit.NSObjectController?", { $0.objectController() } as @MainActor @Sendable (IKFilterUIView) -> AppKit.NSObjectController?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("Quartz.IKPictureTaker.inputImage(IKPictureTaker)", "AppKit.NSImage?", "{ $0.inputImage() } as @MainActor @Sendable (IKPictureTaker) -> AppKit.NSImage?", { $0.inputImage() } as @MainActor @Sendable (IKPictureTaker) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("Quartz.IKPictureTaker.outputImage(IKPictureTaker)", "AppKit.NSImage?", "{ $0.outputImage() } as @MainActor @Sendable (IKPictureTaker) -> AppKit.NSImage?", { $0.outputImage() } as @MainActor @Sendable (IKPictureTaker) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("Quartz.QuartzFilterManager.filterPanel(QuartzFilterManager)", "AppKit.NSPanel?", "{ $0.filterPanel() } as @MainActor @Sendable (QuartzFilterManager) -> AppKit.NSPanel?", { $0.filterPanel() } as @MainActor @Sendable (QuartzFilterManager) -> AppKit.NSPanel?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
