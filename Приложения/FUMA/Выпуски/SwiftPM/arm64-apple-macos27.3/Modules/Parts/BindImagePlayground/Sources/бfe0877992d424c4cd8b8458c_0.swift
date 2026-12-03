// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImagePlayground

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfe0877992d424c4cd8b8458c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImagePlayground.ImagePlaygroundViewController.viewDidDisappear(ImagePlaygroundViewController)", "Void", "{ $0.viewDidDisappear() } as @MainActor @Sendable (ImagePlaygroundViewController) -> Void", { $0.viewDidDisappear() } as @MainActor @Sendable (ImagePlaygroundViewController) -> Void, главныйАктор: true)
        добавить("ImagePlayground.ImagePlaygroundViewController.viewWillAppear(ImagePlaygroundViewController)", "Void", "{ $0.viewWillAppear() } as @MainActor @Sendable (ImagePlaygroundViewController) -> Void", { $0.viewWillAppear() } as @MainActor @Sendable (ImagePlaygroundViewController) -> Void, главныйАктор: true)
    }
}
#endif
