// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import UIKit

extension КаталогAPI {
    mutating func модуль0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.UIEdgeInsets.bottom(UIEdgeInsets)", "CGFloat", "{ $0.bottom } as @Sendable (UIEdgeInsets) -> CGFloat", { $0.bottom } as @Sendable (UIEdgeInsets) -> CGFloat)
        добавить("UIKit.UIEdgeInsets.init(top:CGFloat,left:CGFloat,bottom:CGFloat,right:CGFloat)", "UIEdgeInsets", "{ UIEdgeInsets(top: $0, left: $1, bottom: $2, right: $3) } as @Sendable (CGFloat, CGFloat, CGFloat, CGFloat) -> UIEdgeInsets", { UIEdgeInsets(top: $0, left: $1, bottom: $2, right: $3) } as @Sendable (CGFloat, CGFloat, CGFloat, CGFloat) -> UIEdgeInsets)
        добавить("UIKit.UIEdgeInsets.left(UIEdgeInsets)", "CGFloat", "{ $0.left } as @Sendable (UIEdgeInsets) -> CGFloat", { $0.left } as @Sendable (UIEdgeInsets) -> CGFloat)
        добавить("UIKit.UIEdgeInsets.right(UIEdgeInsets)", "CGFloat", "{ $0.right } as @Sendable (UIEdgeInsets) -> CGFloat", { $0.right } as @Sendable (UIEdgeInsets) -> CGFloat)
        добавить("UIKit.UIEdgeInsets.top(UIEdgeInsets)", "CGFloat", "{ $0.top } as @Sendable (UIEdgeInsets) -> CGFloat", { $0.top } as @Sendable (UIEdgeInsets) -> CGFloat)
    }
}
