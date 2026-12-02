// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Social

extension КаталогAPI {
    mutating func модуль617() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Social.SLComposeServiceViewController.cancel(SLComposeServiceViewController)", "Void", "{ $0.cancel() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void", { $0.cancel() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void, главныйАктор: true)
        добавить("Social.SLComposeServiceViewController.didSelectCancel(SLComposeServiceViewController)", "Void", "{ $0.didSelectCancel() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void", { $0.didSelectCancel() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void, главныйАктор: true)
        добавить("Social.SLComposeServiceViewController.didSelectPost(SLComposeServiceViewController)", "Void", "{ $0.didSelectPost() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void", { $0.didSelectPost() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void, главныйАктор: true)
        добавить("Social.SLComposeServiceViewController.isContentValid(SLComposeServiceViewController)", "Bool", "{ $0.isContentValid() } as @MainActor @Sendable (SLComposeServiceViewController) -> Bool", { $0.isContentValid() } as @MainActor @Sendable (SLComposeServiceViewController) -> Bool, главныйАктор: true)
        добавить("Social.SLComposeServiceViewController.popConfigurationViewController(SLComposeServiceViewController)", "Void", "{ $0.popConfigurationViewController() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void", { $0.popConfigurationViewController() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void, главныйАктор: true)
        добавить("Social.SLComposeServiceViewController.presentationAnimationDidFinish(SLComposeServiceViewController)", "Void", "{ $0.presentationAnimationDidFinish() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void", { $0.presentationAnimationDidFinish() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void, главныйАктор: true)
        добавить("Social.SLComposeServiceViewController.reloadConfigurationItems(SLComposeServiceViewController)", "Void", "{ $0.reloadConfigurationItems() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void", { $0.reloadConfigurationItems() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void, главныйАктор: true)
        добавить("Social.SLComposeServiceViewController.validateContent(SLComposeServiceViewController)", "Void", "{ $0.validateContent() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void", { $0.validateContent() } as @MainActor @Sendable (SLComposeServiceViewController) -> Void, главныйАктор: true)
        добавить("Social.SLComposeSheetConfigurationItem.valuePending(SLComposeSheetConfigurationItem)", "Bool", "{ $0.valuePending } as @MainActor @Sendable (SLComposeSheetConfigurationItem) -> Bool", { $0.valuePending } as @MainActor @Sendable (SLComposeSheetConfigurationItem) -> Bool, главныйАктор: true)
        добавитьИзменение("Social.SLComposeSheetConfigurationItem.valuePending(SLComposeSheetConfigurationItem,Bool) set", "Void", "{ $0.valuePending = $1 } as @MainActor @Sendable (inout SLComposeSheetConfigurationItem, Bool) -> Void", { $0.valuePending = $1 } as @MainActor @Sendable (inout SLComposeSheetConfigurationItem, Bool) -> Void, главныйАктор: true)
        добавить("Social.SLComposeViewController.removeAllImages(SLComposeViewController)", "Bool", "{ $0.removeAllImages() } as @MainActor @Sendable (SLComposeViewController) -> Bool", { $0.removeAllImages() } as @MainActor @Sendable (SLComposeViewController) -> Bool, главныйАктор: true)
        добавить("Social.SLComposeViewController.removeAllURLs(SLComposeViewController)", "Bool", "{ $0.removeAllURLs() } as @MainActor @Sendable (SLComposeViewController) -> Bool", { $0.removeAllURLs() } as @MainActor @Sendable (SLComposeViewController) -> Bool, главныйАктор: true)
        добавить("Social.SLComposeViewControllerResult.!=(SLComposeViewControllerResult,SLComposeViewControllerResult)", "Bool", "{ $0 != $1 } as @Sendable (SLComposeViewControllerResult, SLComposeViewControllerResult) -> Bool", { $0 != $1 } as @Sendable (SLComposeViewControllerResult, SLComposeViewControllerResult) -> Bool)
        добавить("Social.SLComposeViewControllerResult.cancelled()", "SLComposeViewControllerResult", "{ SLComposeViewControllerResult.cancelled } as @Sendable () -> SLComposeViewControllerResult", { SLComposeViewControllerResult.cancelled } as @Sendable () -> SLComposeViewControllerResult)
        добавить("Social.SLComposeViewControllerResult.done()", "SLComposeViewControllerResult", "{ SLComposeViewControllerResult.done } as @Sendable () -> SLComposeViewControllerResult", { SLComposeViewControllerResult.done } as @Sendable () -> SLComposeViewControllerResult)
        добавить("Social.SLComposeViewControllerResult.hashValue(SLComposeViewControllerResult)", "Int", "{ $0.hashValue } as @Sendable (SLComposeViewControllerResult) -> Int", { $0.hashValue } as @Sendable (SLComposeViewControllerResult) -> Int)
        добавить("Social.SLComposeViewControllerResult.init(rawValue:Int)", "SLComposeViewControllerResult?", "{ SLComposeViewControllerResult(rawValue: $0) } as @Sendable (Int) -> SLComposeViewControllerResult?", { SLComposeViewControllerResult(rawValue: $0) } as @Sendable (Int) -> SLComposeViewControllerResult?)
        добавить("Social.SLRequest.preparedURLRequest(SLRequest)", "Foundation.URLRequest?", "{ $0.preparedURLRequest() } as @MainActor @Sendable (SLRequest) -> Foundation.URLRequest?", { $0.preparedURLRequest() } as @MainActor @Sendable (SLRequest) -> Foundation.URLRequest?, главныйАктор: true)
        добавить("Social.SLRequest.requestMethod(SLRequest)", "SLRequestMethod", "{ $0.requestMethod } as @MainActor @Sendable (SLRequest) -> SLRequestMethod", { $0.requestMethod } as @MainActor @Sendable (SLRequest) -> SLRequestMethod, главныйАктор: true)
        добавить("Social.SLRequestMethod.!=(SLRequestMethod,SLRequestMethod)", "Bool", "{ $0 != $1 } as @Sendable (SLRequestMethod, SLRequestMethod) -> Bool", { $0 != $1 } as @Sendable (SLRequestMethod, SLRequestMethod) -> Bool)
        добавить("Social.SLRequestMethod.DELETE()", "SLRequestMethod", "{ SLRequestMethod.DELETE } as @Sendable () -> SLRequestMethod", { SLRequestMethod.DELETE } as @Sendable () -> SLRequestMethod)
        добавить("Social.SLRequestMethod.GET()", "SLRequestMethod", "{ SLRequestMethod.GET } as @Sendable () -> SLRequestMethod", { SLRequestMethod.GET } as @Sendable () -> SLRequestMethod)
        добавить("Social.SLRequestMethod.POST()", "SLRequestMethod", "{ SLRequestMethod.POST } as @Sendable () -> SLRequestMethod", { SLRequestMethod.POST } as @Sendable () -> SLRequestMethod)
        добавить("Social.SLRequestMethod.PUT()", "SLRequestMethod", "{ SLRequestMethod.PUT } as @Sendable () -> SLRequestMethod", { SLRequestMethod.PUT } as @Sendable () -> SLRequestMethod)
        добавить("Social.SLRequestMethod.hashValue(SLRequestMethod)", "Int", "{ $0.hashValue } as @Sendable (SLRequestMethod) -> Int", { $0.hashValue } as @Sendable (SLRequestMethod) -> Int)
        добавить("Social.SLRequestMethod.init(rawValue:Int)", "SLRequestMethod?", "{ SLRequestMethod(rawValue: $0) } as @Sendable (Int) -> SLRequestMethod?", { SLRequestMethod(rawValue: $0) } as @Sendable (Int) -> SLRequestMethod?)
    }
}
