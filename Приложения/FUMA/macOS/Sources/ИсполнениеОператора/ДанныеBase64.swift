// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation

extension КаталогAPI {
    mutating func подключитьBase64() {
        добавить("Foundation.Data.base64EncodedString(Data)", "String", "{ $0.base64EncodedString() } as @Sendable (Data) -> String", { $0.base64EncodedString() } as @Sendable (Data) -> String)
        добавить("Foundation.Data.init(base64Encoded:String)", "Data?", "{ Data(base64Encoded: $0) } as @Sendable (String) -> Data?", { Data(base64Encoded: $0) } as @Sendable (String) -> Data?)
        добавить("Foundation.Data.base64EncodedData(Data)", "Data", "{ $0.base64EncodedData() } as @Sendable (Data) -> Data", { $0.base64EncodedData() } as @Sendable (Data) -> Data)
        добавить("Foundation.Data.init(base64Encoded:Data)", "Data?", "{ Data(base64Encoded: $0) } as @Sendable (Data) -> Data?", { Data(base64Encoded: $0) } as @Sendable (Data) -> Data?)
    }
}
