// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Contacts
import ContactsUI
import Foundation
import UIKit

extension КаталогAPI {
    mutating func модуль131() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ContactsUI.UIApplicationShortcutIcon.init(contact:Contacts.CNContact)", "UIKit.UIApplicationShortcutIcon", "{ UIKit.UIApplicationShortcutIcon(contact: $0) } as @MainActor @Sendable (Contacts.CNContact) -> UIKit.UIApplicationShortcutIcon", { UIKit.UIApplicationShortcutIcon(contact: $0) } as @MainActor @Sendable (Contacts.CNContact) -> UIKit.UIApplicationShortcutIcon, зависимости: ["Contacts", "UIKit"], главныйАктор: true)
    }
}
