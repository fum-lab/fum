// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import UIKit

extension КаталогAPI {
    mutating func модуль2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.NSCollectionLayoutSection.interGroupSpacing(NSCollectionLayoutSection)", "CGFloat", "{ $0.interGroupSpacing } as @MainActor @Sendable (NSCollectionLayoutSection) -> CGFloat", { $0.interGroupSpacing } as @MainActor @Sendable (NSCollectionLayoutSection) -> CGFloat, главныйАктор: true)
        добавитьИзменение("UIKit.NSCollectionLayoutSection.interGroupSpacing(NSCollectionLayoutSection,CGFloat) set", "Void", "{ $0.interGroupSpacing = $1 } as @MainActor @Sendable (inout NSCollectionLayoutSection, CGFloat) -> Void", { $0.interGroupSpacing = $1 } as @MainActor @Sendable (inout NSCollectionLayoutSection, CGFloat) -> Void, главныйАктор: true)
    }
}
