// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation

extension КаталогAPI {
    mutating func б0969fcccc8dccda4d9875174() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.NSUserActivity.isEligibleForPrediction(NSUserActivity)", "Bool", "{ $0.isEligibleForPrediction } as @MainActor @Sendable (NSUserActivity) -> Bool", { $0.isEligibleForPrediction } as @MainActor @Sendable (NSUserActivity) -> Bool, главныйАктор: true)
        добавитьИзменение("Foundation.NSUserActivity.isEligibleForPrediction(NSUserActivity,Bool) set", "Void", "{ $0.isEligibleForPrediction = $1 } as @MainActor @Sendable (inout NSUserActivity, Bool) -> Void", { $0.isEligibleForPrediction = $1 } as @MainActor @Sendable (inout NSUserActivity, Bool) -> Void, главныйАктор: true)
        добавить("Foundation.URLSessionConfiguration.MultipathServiceType.!=(URLSessionConfiguration.MultipathServiceType,URLSessionConfiguration.MultipathServiceType)", "Bool", "{ $0 != $1 } as @Sendable (URLSessionConfiguration.MultipathServiceType, URLSessionConfiguration.MultipathServiceType) -> Bool", { $0 != $1 } as @Sendable (URLSessionConfiguration.MultipathServiceType, URLSessionConfiguration.MultipathServiceType) -> Bool)
        добавить("Foundation.URLSessionConfiguration.MultipathServiceType.aggregate()", "URLSessionConfiguration.MultipathServiceType", "{ URLSessionConfiguration.MultipathServiceType.aggregate } as @Sendable () -> URLSessionConfiguration.MultipathServiceType", { URLSessionConfiguration.MultipathServiceType.aggregate } as @Sendable () -> URLSessionConfiguration.MultipathServiceType)
        добавить("Foundation.URLSessionConfiguration.MultipathServiceType.handover()", "URLSessionConfiguration.MultipathServiceType", "{ URLSessionConfiguration.MultipathServiceType.handover } as @Sendable () -> URLSessionConfiguration.MultipathServiceType", { URLSessionConfiguration.MultipathServiceType.handover } as @Sendable () -> URLSessionConfiguration.MultipathServiceType)
        добавить("Foundation.URLSessionConfiguration.MultipathServiceType.hashValue(URLSessionConfiguration.MultipathServiceType)", "Int", "{ $0.hashValue } as @Sendable (URLSessionConfiguration.MultipathServiceType) -> Int", { $0.hashValue } as @Sendable (URLSessionConfiguration.MultipathServiceType) -> Int)
        добавить("Foundation.URLSessionConfiguration.MultipathServiceType.init(rawValue:Int)", "URLSessionConfiguration.MultipathServiceType?", "{ URLSessionConfiguration.MultipathServiceType(rawValue: $0) } as @Sendable (Int) -> URLSessionConfiguration.MultipathServiceType?", { URLSessionConfiguration.MultipathServiceType(rawValue: $0) } as @Sendable (Int) -> URLSessionConfiguration.MultipathServiceType?)
        добавить("Foundation.URLSessionConfiguration.MultipathServiceType.interactive()", "URLSessionConfiguration.MultipathServiceType", "{ URLSessionConfiguration.MultipathServiceType.interactive } as @Sendable () -> URLSessionConfiguration.MultipathServiceType", { URLSessionConfiguration.MultipathServiceType.interactive } as @Sendable () -> URLSessionConfiguration.MultipathServiceType)
        добавить("Foundation.URLSessionConfiguration.MultipathServiceType.none()", "URLSessionConfiguration.MultipathServiceType", "{ URLSessionConfiguration.MultipathServiceType.none } as @Sendable () -> URLSessionConfiguration.MultipathServiceType", { URLSessionConfiguration.MultipathServiceType.none } as @Sendable () -> URLSessionConfiguration.MultipathServiceType)
        добавить("Foundation.URLSessionConfiguration.multipathServiceType(URLSessionConfiguration)", "URLSessionConfiguration.MultipathServiceType", "{ $0.multipathServiceType } as @Sendable (URLSessionConfiguration) -> URLSessionConfiguration.MultipathServiceType", { $0.multipathServiceType } as @Sendable (URLSessionConfiguration) -> URLSessionConfiguration.MultipathServiceType)
        добавитьИзменение("Foundation.URLSessionConfiguration.multipathServiceType(URLSessionConfiguration,URLSessionConfiguration.MultipathServiceType) set", "Void", "{ $0.multipathServiceType = $1 } as @Sendable (inout URLSessionConfiguration, URLSessionConfiguration.MultipathServiceType) -> Void", { $0.multipathServiceType = $1 } as @Sendable (inout URLSessionConfiguration, URLSessionConfiguration.MultipathServiceType) -> Void)
    }
}
