// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import PushKit

@MainActor func примерPushKit(_ значения: inout [String: String]) {
    значения["PushKit.PKPushType.init(rawValue:String)"] = String(PKPushType.fileProvider.rawValue as String)
}
