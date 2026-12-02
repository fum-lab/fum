// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ReplayKit

extension КаталогAPI {
    mutating func модуль363() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ReplayKit.RPPreviewViewControllerMode.!=(RPPreviewViewControllerMode,RPPreviewViewControllerMode)", "Bool", "{ $0 != $1 } as @Sendable (RPPreviewViewControllerMode, RPPreviewViewControllerMode) -> Bool", { $0 != $1 } as @Sendable (RPPreviewViewControllerMode, RPPreviewViewControllerMode) -> Bool)
        добавить("ReplayKit.RPPreviewViewControllerMode.hashValue(RPPreviewViewControllerMode)", "Int", "{ $0.hashValue } as @Sendable (RPPreviewViewControllerMode) -> Int", { $0.hashValue } as @Sendable (RPPreviewViewControllerMode) -> Int)
        добавить("ReplayKit.RPPreviewViewControllerMode.init(rawValue:Int)", "RPPreviewViewControllerMode?", "{ RPPreviewViewControllerMode(rawValue: $0) } as @Sendable (Int) -> RPPreviewViewControllerMode?", { RPPreviewViewControllerMode(rawValue: $0) } as @Sendable (Int) -> RPPreviewViewControllerMode?)
        добавить("ReplayKit.RPPreviewViewControllerMode.preview()", "RPPreviewViewControllerMode", "{ RPPreviewViewControllerMode.preview } as @Sendable () -> RPPreviewViewControllerMode", { RPPreviewViewControllerMode.preview } as @Sendable () -> RPPreviewViewControllerMode)
        добавить("ReplayKit.RPPreviewViewControllerMode.share()", "RPPreviewViewControllerMode", "{ RPPreviewViewControllerMode.share } as @Sendable () -> RPPreviewViewControllerMode", { RPPreviewViewControllerMode.share } as @Sendable () -> RPPreviewViewControllerMode)
        добавить("ReplayKit.SCStreamErrorDomain() get", "String", "{ ReplayKit.SCStreamErrorDomain } as @Sendable () -> String", { ReplayKit.SCStreamErrorDomain } as @Sendable () -> String)
    }
}
