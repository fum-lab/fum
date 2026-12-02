// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ManagedSettings
import ManagedSettingsUI

extension КаталогAPI {
    mutating func бf333f8027c91d09e50a3389f() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ManagedSettingsUI.ShieldConfigurationDataSource.configuration(ShieldConfigurationDataSource,ManagedSettings.Application)", "ShieldConfiguration", "{ $0.configuration(shielding: $1) } as @MainActor @Sendable (ShieldConfigurationDataSource, ManagedSettings.Application) -> ShieldConfiguration", { $0.configuration(shielding: $1) } as @MainActor @Sendable (ShieldConfigurationDataSource, ManagedSettings.Application) -> ShieldConfiguration, зависимости: ["ManagedSettings"], главныйАктор: true)
        добавить("ManagedSettingsUI.ShieldConfigurationDataSource.configuration(ShieldConfigurationDataSource,ManagedSettings.Application,ManagedSettings.ActivityCategory)", "ShieldConfiguration", "{ $0.configuration(shielding: $1, in: $2) } as @MainActor @Sendable (ShieldConfigurationDataSource, ManagedSettings.Application, ManagedSettings.ActivityCategory) -> ShieldConfiguration", { $0.configuration(shielding: $1, in: $2) } as @MainActor @Sendable (ShieldConfigurationDataSource, ManagedSettings.Application, ManagedSettings.ActivityCategory) -> ShieldConfiguration, зависимости: ["ManagedSettings"], главныйАктор: true)
        добавить("ManagedSettingsUI.ShieldConfigurationDataSource.configuration(ShieldConfigurationDataSource,ManagedSettings.WebDomain)", "ShieldConfiguration", "{ $0.configuration(shielding: $1) } as @MainActor @Sendable (ShieldConfigurationDataSource, ManagedSettings.WebDomain) -> ShieldConfiguration", { $0.configuration(shielding: $1) } as @MainActor @Sendable (ShieldConfigurationDataSource, ManagedSettings.WebDomain) -> ShieldConfiguration, зависимости: ["ManagedSettings"], главныйАктор: true)
        добавить("ManagedSettingsUI.ShieldConfigurationDataSource.configuration(ShieldConfigurationDataSource,ManagedSettings.WebDomain,ManagedSettings.ActivityCategory)", "ShieldConfiguration", "{ $0.configuration(shielding: $1, in: $2) } as @MainActor @Sendable (ShieldConfigurationDataSource, ManagedSettings.WebDomain, ManagedSettings.ActivityCategory) -> ShieldConfiguration", { $0.configuration(shielding: $1, in: $2) } as @MainActor @Sendable (ShieldConfigurationDataSource, ManagedSettings.WebDomain, ManagedSettings.ActivityCategory) -> ShieldConfiguration, зависимости: ["ManagedSettings"], главныйАктор: true)
    }
}
