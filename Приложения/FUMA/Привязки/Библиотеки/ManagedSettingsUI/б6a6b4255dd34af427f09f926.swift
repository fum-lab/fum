// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ManagedSettingsUI

extension КаталогAPI {
    mutating func б6a6b4255dd34af427f09f926() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ManagedSettingsUI.ShieldConfiguration.Label.text(ShieldConfiguration.Label)", "String", "{ $0.text } as @MainActor @Sendable (ShieldConfiguration.Label) -> String", { $0.text } as @MainActor @Sendable (ShieldConfiguration.Label) -> String, главныйАктор: true)
        добавить("ManagedSettingsUI.ShieldConfiguration.primaryButtonLabel(ShieldConfiguration)", "ShieldConfiguration.Label?", "{ $0.primaryButtonLabel } as @MainActor @Sendable (ShieldConfiguration) -> ShieldConfiguration.Label?", { $0.primaryButtonLabel } as @MainActor @Sendable (ShieldConfiguration) -> ShieldConfiguration.Label?, главныйАктор: true)
        добавить("ManagedSettingsUI.ShieldConfiguration.secondaryButtonLabel(ShieldConfiguration)", "ShieldConfiguration.Label?", "{ $0.secondaryButtonLabel } as @MainActor @Sendable (ShieldConfiguration) -> ShieldConfiguration.Label?", { $0.secondaryButtonLabel } as @MainActor @Sendable (ShieldConfiguration) -> ShieldConfiguration.Label?, главныйАктор: true)
        добавить("ManagedSettingsUI.ShieldConfiguration.secondaryButtonSubmenuItems(ShieldConfiguration)", "[String]?", "{ $0.secondaryButtonSubmenuItems } as @MainActor @Sendable (ShieldConfiguration) -> [String]?", { $0.secondaryButtonSubmenuItems } as @MainActor @Sendable (ShieldConfiguration) -> [String]?, главныйАктор: true)
        добавить("ManagedSettingsUI.ShieldConfiguration.subtitle(ShieldConfiguration)", "ShieldConfiguration.Label?", "{ $0.subtitle } as @MainActor @Sendable (ShieldConfiguration) -> ShieldConfiguration.Label?", { $0.subtitle } as @MainActor @Sendable (ShieldConfiguration) -> ShieldConfiguration.Label?, главныйАктор: true)
        добавить("ManagedSettingsUI.ShieldConfiguration.title(ShieldConfiguration)", "ShieldConfiguration.Label?", "{ $0.title } as @MainActor @Sendable (ShieldConfiguration) -> ShieldConfiguration.Label?", { $0.title } as @MainActor @Sendable (ShieldConfiguration) -> ShieldConfiguration.Label?, главныйАктор: true)
        добавить("ManagedSettingsUI.ShieldConfigurationDataSource.init()", "ShieldConfigurationDataSource", "{ ShieldConfigurationDataSource() } as @MainActor @Sendable () -> ShieldConfigurationDataSource", { ShieldConfigurationDataSource() } as @MainActor @Sendable () -> ShieldConfigurationDataSource, главныйАктор: true)
    }
}
