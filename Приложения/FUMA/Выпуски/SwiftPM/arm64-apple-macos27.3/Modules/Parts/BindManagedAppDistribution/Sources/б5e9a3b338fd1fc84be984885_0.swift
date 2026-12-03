// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ManagedAppDistribution

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5e9a3b338fd1fc84be984885_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ManagedAppDistribution.ManagedPackage.!=(ManagedPackage,ManagedPackage)", "Bool", "{ $0 != $1 } as @Sendable (ManagedPackage, ManagedPackage) -> Bool", { $0 != $1 } as @Sendable (ManagedPackage, ManagedPackage) -> Bool)
        добавить("ManagedAppDistribution.ManagedPackage.==(ManagedPackage,ManagedPackage)", "Bool", "{ $0 == $1 } as @Sendable (ManagedPackage, ManagedPackage) -> Bool", { $0 == $1 } as @Sendable (ManagedPackage, ManagedPackage) -> Bool)
        добавить("ManagedAppDistribution.ManagedPackage.hashValue(ManagedPackage)", "Int", "{ $0.hashValue } as @Sendable (ManagedPackage) -> Int", { $0.hashValue } as @Sendable (ManagedPackage) -> Int)
        добавить("ManagedAppDistribution.ManagedPackage.id(ManagedPackage)", "String", "{ $0.id } as @Sendable (ManagedPackage) -> String", { $0.id } as @Sendable (ManagedPackage) -> String)
        добавить("ManagedAppDistribution.ManagedPackage.name(ManagedPackage)", "String", "{ $0.name } as @Sendable (ManagedPackage) -> String", { $0.name } as @Sendable (ManagedPackage) -> String)
        добавить("ManagedAppDistribution.ManagedPackage.subtitle(ManagedPackage)", "String?", "{ $0.subtitle } as @Sendable (ManagedPackage) -> String?", { $0.subtitle } as @Sendable (ManagedPackage) -> String?)
        добавить("ManagedAppDistribution.ManagedPackageLibrary.ManagedPackages.makeAsyncIterator(ManagedPackageLibrary.ManagedPackages)", "ManagedPackageLibrary.ManagedPackages.AsyncIterator", "{ $0.makeAsyncIterator() } as @MainActor @Sendable (ManagedPackageLibrary.ManagedPackages) -> ManagedPackageLibrary.ManagedPackages.AsyncIterator", { $0.makeAsyncIterator() } as @MainActor @Sendable (ManagedPackageLibrary.ManagedPackages) -> ManagedPackageLibrary.ManagedPackages.AsyncIterator, главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedPackageLibrary.availablePackages(ManagedPackageLibrary)", "ManagedPackageLibrary.ManagedPackages", "{ $0.availablePackages } as @MainActor @Sendable (ManagedPackageLibrary) -> ManagedPackageLibrary.ManagedPackages", { $0.availablePackages } as @MainActor @Sendable (ManagedPackageLibrary) -> ManagedPackageLibrary.ManagedPackages, главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedPackageLibrary.currentDistributor()", "ManagedPackageLibrary", "{ ManagedPackageLibrary.currentDistributor } as @Sendable () -> ManagedPackageLibrary", { ManagedPackageLibrary.currentDistributor } as @Sendable () -> ManagedPackageLibrary)
    }
}
#endif
