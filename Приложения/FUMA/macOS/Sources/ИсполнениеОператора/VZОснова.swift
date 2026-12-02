// @generated привязки-VZ.sh | Правьте выпуск SDK или сценарий генерации.
import Virtualization
extension КаталогAPI {
    mutating func основаVZ() {
        добавить("Virtualization.VZVirtualMachine.init(configuration:VZVirtualMachineConfiguration)", "VZVirtualMachine", "{ VZVirtualMachine(configuration: $0) } as @MainActor @Sendable (VZVirtualMachineConfiguration) -> VZVirtualMachine", { VZVirtualMachine(configuration: $0) } as @MainActor @Sendable (VZVirtualMachineConfiguration) -> VZVirtualMachine, главныйАктор: true)
        добавить("Virtualization.VZVirtualMachine.isSupported()", "Bool", "{ VZVirtualMachine.isSupported } as @Sendable () -> Bool", { VZVirtualMachine.isSupported } as @Sendable () -> Bool)
        добавитьОжидание("Virtualization.VZVirtualMachine.start(VZVirtualMachine) async throws", "Void", "{ try await $0.start() } as @MainActor @Sendable (VZVirtualMachine) async throws -> Void", { try await $0.start() } as @MainActor @Sendable (VZVirtualMachine) async throws -> Void, главныйАктор: true)
        добавитьОжидание("Virtualization.VZVirtualMachine.stop(VZVirtualMachine) async throws", "Void", "{ try await $0.stop() } as @MainActor @Sendable (VZVirtualMachine) async throws -> Void", { try await $0.stop() } as @MainActor @Sendable (VZVirtualMachine) async throws -> Void, главныйАктор: true)
        добавить("Virtualization.VZVirtualMachineConfiguration.validate(VZVirtualMachineConfiguration) throws", "Void", "{ try $0.validate() } as @MainActor @Sendable (VZVirtualMachineConfiguration) throws -> Void", { try $0.validate() } as @MainActor @Sendable (VZVirtualMachineConfiguration) throws -> Void, главныйАктор: true)
    }
}
