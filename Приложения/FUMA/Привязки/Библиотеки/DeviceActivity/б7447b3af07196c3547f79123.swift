// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DeviceActivity
import Foundation
import SwiftUI

extension КаталогAPI {
    mutating func б7447b3af07196c3547f79123() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DeviceActivity.DeviceActivityReport.Context.!=(DeviceActivityReport.Context,DeviceActivityReport.Context)", "Bool", "{ $0 != $1 } as @Sendable (DeviceActivityReport.Context, DeviceActivityReport.Context) -> Bool", { $0 != $1 } as @Sendable (DeviceActivityReport.Context, DeviceActivityReport.Context) -> Bool, зависимости: ["SwiftUI"])
        добавить("DeviceActivity.DeviceActivityReport.Context.hashValue(DeviceActivityReport.Context)", "Int", "{ $0.hashValue } as @Sendable (DeviceActivityReport.Context) -> Int", { $0.hashValue } as @Sendable (DeviceActivityReport.Context) -> Int, зависимости: ["SwiftUI"])
        добавить("DeviceActivity.DeviceActivityReport.Context.init(String)", "DeviceActivityReport.Context", "{ DeviceActivityReport.Context($0) } as @Sendable (String) -> DeviceActivityReport.Context", { DeviceActivityReport.Context($0) } as @Sendable (String) -> DeviceActivityReport.Context, зависимости: ["SwiftUI"])
        добавить("DeviceActivity.DeviceActivityReport.Context.init(rawValue:String)", "DeviceActivityReport.Context", "{ DeviceActivityReport.Context(rawValue: $0) } as @Sendable (String) -> DeviceActivityReport.Context", { DeviceActivityReport.Context(rawValue: $0) } as @Sendable (String) -> DeviceActivityReport.Context, зависимости: ["SwiftUI"])
        добавить("DeviceActivity.DeviceActivityReport.Context.rawValue(DeviceActivityReport.Context)", "String", "{ $0.rawValue } as @Sendable (DeviceActivityReport.Context) -> String", { $0.rawValue } as @Sendable (DeviceActivityReport.Context) -> String, зависимости: ["SwiftUI"])
    }
}
