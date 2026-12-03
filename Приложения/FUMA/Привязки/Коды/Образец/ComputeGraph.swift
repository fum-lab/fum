// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import ComputeGraph
import Foundation

@MainActor func примерComputeGraph(_ числа: inout [String: String]) {
    числа["ComputeGraph.ComputeNodeGraph.Port.Options.init(rawValue:UInt)"] = String(ComputeNodeGraph.Port.Options.argument.rawValue as UInt)
    числа["ComputeGraph.ComputeNodeGraph.StateDefinition.Options.init(rawValue:UInt)"] = String(ComputeNodeGraph.StateDefinition.Options.read.rawValue as UInt)
    числа["ComputeGraph.ComputeNodeGraph.SwizzleChannels.Swizzle.init(rawValue:UInt8)"] = String(ComputeNodeGraph.SwizzleChannels.Swizzle.alpha.rawValue as UInt8)
}
