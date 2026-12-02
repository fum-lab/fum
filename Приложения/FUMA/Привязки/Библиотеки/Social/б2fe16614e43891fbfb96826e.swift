// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Social

extension КаталогAPI {
    mutating func б2fe16614e43891fbfb96826e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Social.SLComposeServiceViewController.popConfigurationViewController(SLComposeServiceViewController)", "Void", "{ $0.popConfigurationViewController() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void", { $0.popConfigurationViewController() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void, главныйАктор: true)
        добавить("Social.SLComposeServiceViewController.reloadConfigurationItems(SLComposeServiceViewController)", "Void", "{ $0.reloadConfigurationItems() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void", { $0.reloadConfigurationItems() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void, главныйАктор: true)
        добавить("Social.SLComposeSheetConfigurationItem.valuePending(SLComposeSheetConfigurationItem)", "Bool", "{ $0.valuePending } as @MainActor @Sendable (SLComposeSheetConfigurationItem) -> Bool", { $0.valuePending } as @MainActor @Sendable (SLComposeSheetConfigurationItem) -> Bool, главныйАктор: true)
        добавитьИзменение("Social.SLComposeSheetConfigurationItem.valuePending(SLComposeSheetConfigurationItem,Bool) set", "Void", "{ $0.valuePending = $1 } as @MainActor @Sendable (inout SLComposeSheetConfigurationItem, Bool) -> Void", { $0.valuePending = $1 } as @MainActor @Sendable (inout SLComposeSheetConfigurationItem, Bool) -> Void, главныйАктор: true)
        добавить("Social.SLComposeViewController.removeAllImages(SLComposeViewController)", "Bool", "{ $0.removeAllImages() } as @MainActor @Sendable (SLComposeViewController) -> Bool", { $0.removeAllImages() } as @MainActor @Sendable (SLComposeViewController) -> Bool, главныйАктор: true)
        добавить("Social.SLComposeViewController.removeAllURLs(SLComposeViewController)", "Bool", "{ $0.removeAllURLs() } as @MainActor @Sendable (SLComposeViewController) -> Bool", { $0.removeAllURLs() } as @MainActor @Sendable (SLComposeViewController) -> Bool, главныйАктор: true)
        добавить("Social.SLComposeViewControllerResult.!=(SLComposeViewControllerResult,SLComposeViewControllerResult)", "Bool", "{ $0 != $1 } as @Sendable (SLComposeViewControllerResult, SLComposeViewControllerResult) -> Bool", { $0 != $1 } as @Sendable (SLComposeViewControllerResult, SLComposeViewControllerResult) -> Bool)
        добавить("Social.SLComposeViewControllerResult.cancelled()", "SLComposeViewControllerResult", "{ SLComposeViewControllerResult.cancelled } as @Sendable () -> SLComposeViewControllerResult", { SLComposeViewControllerResult.cancelled } as @Sendable () -> SLComposeViewControllerResult)
        добавить("Social.SLComposeViewControllerResult.done()", "SLComposeViewControllerResult", "{ SLComposeViewControllerResult.done } as @Sendable () -> SLComposeViewControllerResult", { SLComposeViewControllerResult.done } as @Sendable () -> SLComposeViewControllerResult)
        добавить("Social.SLComposeViewControllerResult.hashValue(SLComposeViewControllerResult)", "Int", "{ $0.hashValue } as @Sendable (SLComposeViewControllerResult) -> Int", { $0.hashValue } as @Sendable (SLComposeViewControllerResult) -> Int)
        добавить("Social.SLComposeViewControllerResult.init(rawValue:Int)", "SLComposeViewControllerResult?", "{ SLComposeViewControllerResult(rawValue: $0) } as @Sendable (Int) -> SLComposeViewControllerResult?", { SLComposeViewControllerResult(rawValue: $0) } as @Sendable (Int) -> SLComposeViewControllerResult?)
    }
}
