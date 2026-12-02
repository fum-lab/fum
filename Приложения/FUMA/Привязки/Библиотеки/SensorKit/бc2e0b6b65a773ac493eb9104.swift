// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import SensorKit

extension КаталогAPI {
    mutating func бc2e0b6b65a773ac493eb9104() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SensorKit.SRAbsoluteTime.init(CoreFoundation.CFTimeInterval)", "SRAbsoluteTime", "{ SRAbsoluteTime($0) } as @Sendable (CoreFoundation.CFTimeInterval) -> SRAbsoluteTime", { SRAbsoluteTime($0) } as @Sendable (CoreFoundation.CFTimeInterval) -> SRAbsoluteTime, зависимости: ["CoreFoundation"])
        добавить("SensorKit.SRAbsoluteTime.init(rawValue:CoreFoundation.CFTimeInterval)", "SRAbsoluteTime", "{ SRAbsoluteTime(rawValue: $0) } as @Sendable (CoreFoundation.CFTimeInterval) -> SRAbsoluteTime", { SRAbsoluteTime(rawValue: $0) } as @Sendable (CoreFoundation.CFTimeInterval) -> SRAbsoluteTime, зависимости: ["CoreFoundation"])
    }
}
