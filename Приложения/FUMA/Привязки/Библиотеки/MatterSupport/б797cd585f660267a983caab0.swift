// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Matter
import MatterSupport

extension КаталогAPI {
    mutating func б797cd585f660267a983caab0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MatterSupport.MatterAddDeviceRequest.init(topology:MatterAddDeviceRequest.Topology,setupPayload:Matter.MTRSetupPayload?,showing:MatterAddDeviceRequest.DeviceCriteria)", "MatterAddDeviceRequest", "{ MatterAddDeviceRequest(topology: $0, setupPayload: $1, showing: $2) } as @MainActor @Sendable (MatterAddDeviceRequest.Topology, Matter.MTRSetupPayload?, MatterAddDeviceRequest.DeviceCriteria) -> MatterAddDeviceRequest", { MatterAddDeviceRequest(topology: $0, setupPayload: $1, showing: $2) } as @MainActor @Sendable (MatterAddDeviceRequest.Topology, Matter.MTRSetupPayload?, MatterAddDeviceRequest.DeviceCriteria) -> MatterAddDeviceRequest, зависимости: ["Matter"], главныйАктор: true)
        добавить("MatterSupport.MatterAddDeviceRequest.init(topology:MatterAddDeviceRequest.Topology,setupPayload:Matter.MTRSetupPayload?,showing:MatterAddDeviceRequest.DeviceCriteria,shouldScanNetworks:Bool)", "MatterAddDeviceRequest", "{ MatterAddDeviceRequest(topology: $0, setupPayload: $1, showing: $2, shouldScanNetworks: $3) } as @MainActor @Sendable (MatterAddDeviceRequest.Topology, Matter.MTRSetupPayload?, MatterAddDeviceRequest.DeviceCriteria, Bool) -> MatterAddDeviceRequest", { MatterAddDeviceRequest(topology: $0, setupPayload: $1, showing: $2, shouldScanNetworks: $3) } as @MainActor @Sendable (MatterAddDeviceRequest.Topology, Matter.MTRSetupPayload?, MatterAddDeviceRequest.DeviceCriteria, Bool) -> MatterAddDeviceRequest, зависимости: ["Matter"], главныйАктор: true)
        добавить("MatterSupport.MatterAddDeviceRequest.setupPayload(MatterAddDeviceRequest)", "Matter.MTRSetupPayload?", "{ $0.setupPayload } as @MainActor @Sendable (MatterAddDeviceRequest) -> Matter.MTRSetupPayload?", { $0.setupPayload } as @MainActor @Sendable (MatterAddDeviceRequest) -> Matter.MTRSetupPayload?, зависимости: ["Matter"], главныйАктор: true)
    }
}
