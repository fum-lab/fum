// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import ComputeGraph
import Foundation

@MainActor func примерComputeGraph(_ значения: inout [String: String]) {
    значения["ComputeGraph.BinaryOperation.init(rawValue:String)"] = String(BinaryOperation.add.rawValue as String)
    значения["ComputeGraph.ComputeGraphSimulation.SimulationRate.Mode.init(rawValue:String)"] = String(ComputeGraphSimulation.SimulationRate.Mode.fixedFrequency.rawValue as String)
    значения["ComputeGraph.ComputeNodeGraph.Port.Kind.init(rawValue:String)"] = String(ComputeNodeGraph.Port.Kind.context.rawValue as String)
    значения["ComputeGraph.ComputeNodeGraph.Port.Options.init(rawValue:UInt)"] = String(ComputeNodeGraph.Port.Options.argument.rawValue as UInt)
    значения["ComputeGraph.ComputeNodeGraph.StateDefinition.Options.init(rawValue:UInt)"] = String(ComputeNodeGraph.StateDefinition.Options.read.rawValue as UInt)
    значения["ComputeGraph.ComputeNodeGraph.SwizzleChannels.Swizzle.init(rawValue:UInt8)"] = String(ComputeNodeGraph.SwizzleChannels.Swizzle.alpha.rawValue as UInt8)
    значения["ComputeGraph.ComputeNodeGraph.Topology.init(rawValue:String)"] = String(ComputeNodeGraph.Topology.instances.rawValue as String)
    значения["ComputeGraph.CoordinateSpace.init(rawValue:String)"] = String(CoordinateSpace.local.rawValue as String)
    значения["ComputeGraph.ElementGrouping.init(rawValue:String)"] = String(ElementGrouping.grouped.rawValue as String)
    значения["ComputeGraph.Sorting.init(rawValue:String)"] = String(Sorting.age.rawValue as String)
    значения["ComputeGraph.StandardLibraryFunction.init(rawValue:String)"] = String(StandardLibraryFunction.abs.rawValue as String)
    значения["ComputeGraph.StripOrientation.init(rawValue:String)"] = String(StripOrientation.auto.rawValue as String)
    значения["ComputeGraph.UnaryOperation.init(rawValue:String)"] = String(UnaryOperation.bitwiseNot.rawValue as String)
}
