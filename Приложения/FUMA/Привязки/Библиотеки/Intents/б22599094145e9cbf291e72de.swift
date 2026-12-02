// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import Intents

extension КаталогAPI {
    mutating func б22599094145e9cbf291e72de() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Intents.INCar.color(INCar)", "CoreGraphics.CGColor?", "{ $0.color } as @MainActor @Sendable (INCar) -> CoreGraphics.CGColor?", { $0.color } as @MainActor @Sendable (INCar) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("Intents.INCar.init(carIdentifier:String,displayName:String?,year:String?,make:String?,model:String?,color:CoreGraphics.CGColor?,headUnit:INCar.HeadUnit?,supportedChargingConnectors:[INCar.ChargingConnectorType])", "INCar", "{ INCar(carIdentifier: $0, displayName: $1, year: $2, make: $3, model: $4, color: $5, headUnit: $6, supportedChargingConnectors: $7) } as @MainActor @Sendable (String, String?, String?, String?, String?, CoreGraphics.CGColor?, INCar.HeadUnit?, [INCar.ChargingConnectorType]) -> INCar", { INCar(carIdentifier: $0, displayName: $1, year: $2, make: $3, model: $4, color: $5, headUnit: $6, supportedChargingConnectors: $7) } as @MainActor @Sendable (String, String?, String?, String?, String?, CoreGraphics.CGColor?, INCar.HeadUnit?, [INCar.ChargingConnectorType]) -> INCar, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
