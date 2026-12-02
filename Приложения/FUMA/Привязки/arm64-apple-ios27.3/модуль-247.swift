// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import FamilyControls
import Foundation
import ManagedSettings

extension КаталогAPI {
    mutating func модуль247() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FamilyControls.FamilyActivitySelection.applications(FamilyActivitySelection)", "Set<ManagedSettings.Application>", "{ $0.applications } as @MainActor @Sendable (FamilyActivitySelection) -> Set<ManagedSettings.Application>", { $0.applications } as @MainActor @Sendable (FamilyActivitySelection) -> Set<ManagedSettings.Application>, зависимости: ["ManagedSettings"], главныйАктор: true)
        добавить("FamilyControls.FamilyActivitySelection.categories(FamilyActivitySelection)", "Set<ManagedSettings.ActivityCategory>", "{ $0.categories } as @MainActor @Sendable (FamilyActivitySelection) -> Set<ManagedSettings.ActivityCategory>", { $0.categories } as @MainActor @Sendable (FamilyActivitySelection) -> Set<ManagedSettings.ActivityCategory>, зависимости: ["ManagedSettings"], главныйАктор: true)
        добавить("FamilyControls.FamilyActivitySelection.webDomains(FamilyActivitySelection)", "Set<ManagedSettings.WebDomain>", "{ $0.webDomains } as @MainActor @Sendable (FamilyActivitySelection) -> Set<ManagedSettings.WebDomain>", { $0.webDomains } as @MainActor @Sendable (FamilyActivitySelection) -> Set<ManagedSettings.WebDomain>, зависимости: ["ManagedSettings"], главныйАктор: true)
    }
}
