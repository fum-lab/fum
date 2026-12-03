// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import PencilKit

@MainActor func примерPencilKit(_ значения: inout [String: String]) {
    значения["PencilKit.PKContentVersion.init(rawValue:Int)"] = String(PKContentVersion.latest.rawValue as Int)
    значения["PencilKit.PKInkingTool.InkType.init(rawValue:String)"] = String(PKInkingTool.InkType.crayon.rawValue as String)
}
