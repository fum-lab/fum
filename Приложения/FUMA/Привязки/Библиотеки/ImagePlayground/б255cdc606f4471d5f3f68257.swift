// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImagePlayground

extension КаталогAPI {
    mutating func б255cdc606f4471d5f3f68257() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImagePlayground.ImagePlaygroundViewController.isModalInPresentation(ImagePlaygroundViewController)", "Bool", "{ $0.isModalInPresentation } as @MainActor @Sendable (ImagePlaygroundViewController) -> Bool", { $0.isModalInPresentation } as @MainActor @Sendable (ImagePlaygroundViewController) -> Bool, главныйАктор: true)
        добавитьИзменение("ImagePlayground.ImagePlaygroundViewController.isModalInPresentation(ImagePlaygroundViewController,Bool) set", "Void", "{ $0.isModalInPresentation = $1 } as @MainActor @Sendable (inout ImagePlaygroundViewController, Bool) -> Void", { $0.isModalInPresentation = $1 } as @MainActor @Sendable (inout ImagePlaygroundViewController, Bool) -> Void, главныйАктор: true)
        добавить("ImagePlayground.ImagePlaygroundViewController.preferredContentSize(ImagePlaygroundViewController)", "CGSize", "{ $0.preferredContentSize } as @MainActor @Sendable (ImagePlaygroundViewController) -> CGSize", { $0.preferredContentSize } as @MainActor @Sendable (ImagePlaygroundViewController) -> CGSize, главныйАктор: true)
        добавитьИзменение("ImagePlayground.ImagePlaygroundViewController.preferredContentSize(ImagePlaygroundViewController,CGSize) set", "Void", "{ $0.preferredContentSize = $1 } as @MainActor @Sendable (inout ImagePlaygroundViewController, CGSize) -> Void", { $0.preferredContentSize = $1 } as @MainActor @Sendable (inout ImagePlaygroundViewController, CGSize) -> Void, главныйАктор: true)
        добавить("ImagePlayground.ImagePlaygroundViewController.viewDidDisappear(ImagePlaygroundViewController,Bool)", "Void", "{ $0.viewDidDisappear($1) } as @MainActor @Sendable (ImagePlaygroundViewController, Bool) -> Void", { $0.viewDidDisappear($1) } as @MainActor @Sendable (ImagePlaygroundViewController, Bool) -> Void, главныйАктор: true)
    }
}
