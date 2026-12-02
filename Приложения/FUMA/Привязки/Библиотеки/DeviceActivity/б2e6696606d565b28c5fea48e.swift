// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DeviceActivity
import Foundation
import ManagedSettings

extension КаталогAPI {
    mutating func б2e6696606d565b28c5fea48e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DeviceActivity.DeviceActivityData.ApplicationActivity.application(DeviceActivityData.ApplicationActivity)", "ManagedSettings.Application", "{ $0.application } as @MainActor @Sendable (DeviceActivityData.ApplicationActivity) -> ManagedSettings.Application", { $0.application } as @MainActor @Sendable (DeviceActivityData.ApplicationActivity) -> ManagedSettings.Application, зависимости: ["ManagedSettings"], главныйАктор: true)
        добавить("DeviceActivity.DeviceActivityData.CategoryActivity.category(DeviceActivityData.CategoryActivity)", "ManagedSettings.ActivityCategory", "{ $0.category } as @MainActor @Sendable (DeviceActivityData.CategoryActivity) -> ManagedSettings.ActivityCategory", { $0.category } as @MainActor @Sendable (DeviceActivityData.CategoryActivity) -> ManagedSettings.ActivityCategory, зависимости: ["ManagedSettings"], главныйАктор: true)
        добавить("DeviceActivity.DeviceActivityData.WebDomainActivity.webDomain(DeviceActivityData.WebDomainActivity)", "ManagedSettings.WebDomain", "{ $0.webDomain } as @MainActor @Sendable (DeviceActivityData.WebDomainActivity) -> ManagedSettings.WebDomain", { $0.webDomain } as @MainActor @Sendable (DeviceActivityData.WebDomainActivity) -> ManagedSettings.WebDomain, зависимости: ["ManagedSettings"], главныйАктор: true)
    }
}
