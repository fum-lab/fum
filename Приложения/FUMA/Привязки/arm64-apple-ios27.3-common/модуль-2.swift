// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import UIKit

extension КаталогAPI {
    mutating func модуль2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.NSAttributedString.init(attachment:UIKit.NSTextAttachment)", "Foundation.NSAttributedString", "{ Foundation.NSAttributedString(attachment: $0) } as @MainActor @Sendable (UIKit.NSTextAttachment) -> Foundation.NSAttributedString", { Foundation.NSAttributedString(attachment: $0) } as @MainActor @Sendable (UIKit.NSTextAttachment) -> Foundation.NSAttributedString, главныйАктор: true)
        добавить("UIKit.NSTextAttachment.init(data:Foundation.Data?,ofType:String?)", "NSTextAttachment", "{ NSTextAttachment(data: $0, ofType: $1) } as @MainActor @Sendable (Foundation.Data?, String?) -> NSTextAttachment", { NSTextAttachment(data: $0, ofType: $1) } as @MainActor @Sendable (Foundation.Data?, String?) -> NSTextAttachment, главныйАктор: true)
    }
}
