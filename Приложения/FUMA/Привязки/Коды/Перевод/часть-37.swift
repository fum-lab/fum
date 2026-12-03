// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import ComputeGraph
import Foundation
@MainActor func часть4986(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.BinaryOperation.add()", { BinaryOperation.add } as @Sendable () -> BinaryOperation)
    } else {
        try обработать("ComputeGraph.BinaryOperation.add()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.BinaryOperation.rawValue(BinaryOperation)", { $0.rawValue } as @Sendable (BinaryOperation) -> String)
    } else {
        try обработать("ComputeGraph.BinaryOperation.rawValue(BinaryOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4989(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.BinaryOperation.init(rawValue:String)", { BinaryOperation(rawValue: $0) } as @Sendable (String) -> BinaryOperation?)
    } else {
        try обработать("ComputeGraph.BinaryOperation.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.BinaryOperation.rawValue(BinaryOperation)", { $0.rawValue } as @Sendable (BinaryOperation) -> String)
    } else {
        try обработать("ComputeGraph.BinaryOperation.rawValue(BinaryOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4992(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeGraphSimulation.SimulationRate.Mode.fixedFrequency()", { ComputeGraphSimulation.SimulationRate.Mode.fixedFrequency } as @Sendable () -> ComputeGraphSimulation.SimulationRate.Mode)
    } else {
        try обработать("ComputeGraph.ComputeGraphSimulation.SimulationRate.Mode.fixedFrequency()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeGraphSimulation.SimulationRate.Mode.rawValue(ComputeGraphSimulation.SimulationRate.Mode)", { $0.rawValue } as @Sendable (ComputeGraphSimulation.SimulationRate.Mode) -> String)
    } else {
        try обработать("ComputeGraph.ComputeGraphSimulation.SimulationRate.Mode.rawValue(ComputeGraphSimulation.SimulationRate.Mode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4995(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeGraphSimulation.SimulationRate.Mode.init(rawValue:String)", { ComputeGraphSimulation.SimulationRate.Mode(rawValue: $0) } as @Sendable (String) -> ComputeGraphSimulation.SimulationRate.Mode?)
    } else {
        try обработать("ComputeGraph.ComputeGraphSimulation.SimulationRate.Mode.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeGraphSimulation.SimulationRate.Mode.rawValue(ComputeGraphSimulation.SimulationRate.Mode)", { $0.rawValue } as @Sendable (ComputeGraphSimulation.SimulationRate.Mode) -> String)
    } else {
        try обработать("ComputeGraph.ComputeGraphSimulation.SimulationRate.Mode.rawValue(ComputeGraphSimulation.SimulationRate.Mode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4998(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Port.Kind.context()", { ComputeNodeGraph.Port.Kind.context } as @Sendable () -> ComputeNodeGraph.Port.Kind)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Port.Kind.context()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Port.Kind.rawValue(ComputeNodeGraph.Port.Kind)", { $0.rawValue } as @Sendable (ComputeNodeGraph.Port.Kind) -> String)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Port.Kind.rawValue(ComputeNodeGraph.Port.Kind)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5001(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Port.Kind.init(rawValue:String)", { ComputeNodeGraph.Port.Kind(rawValue: $0) } as @Sendable (String) -> ComputeNodeGraph.Port.Kind?)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Port.Kind.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Port.Kind.rawValue(ComputeNodeGraph.Port.Kind)", { $0.rawValue } as @Sendable (ComputeNodeGraph.Port.Kind) -> String)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Port.Kind.rawValue(ComputeNodeGraph.Port.Kind)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5004(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Port.Options.argument()", { ComputeNodeGraph.Port.Options.argument } as @Sendable () -> ComputeNodeGraph.Port.Options)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Port.Options.argument()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Port.Options.rawValue(ComputeNodeGraph.Port.Options)", { $0.rawValue } as @Sendable (ComputeNodeGraph.Port.Options) -> UInt)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Port.Options.rawValue(ComputeNodeGraph.Port.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5007(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Port.Options.init(rawValue:UInt)", { ComputeNodeGraph.Port.Options(rawValue: $0) } as @Sendable (UInt) -> ComputeNodeGraph.Port.Options)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Port.Options.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Port.Options.rawValue(ComputeNodeGraph.Port.Options)", { $0.rawValue } as @Sendable (ComputeNodeGraph.Port.Options) -> UInt)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Port.Options.rawValue(ComputeNodeGraph.Port.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5010(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.StateDefinition.Options.read()", { ComputeNodeGraph.StateDefinition.Options.read } as @Sendable () -> ComputeNodeGraph.StateDefinition.Options)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.StateDefinition.Options.read()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.StateDefinition.Options.rawValue(ComputeNodeGraph.StateDefinition.Options)", { $0.rawValue } as @Sendable (ComputeNodeGraph.StateDefinition.Options) -> UInt)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.StateDefinition.Options.rawValue(ComputeNodeGraph.StateDefinition.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5013(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.StateDefinition.Options.init(rawValue:UInt)", { ComputeNodeGraph.StateDefinition.Options(rawValue: $0) } as @Sendable (UInt) -> ComputeNodeGraph.StateDefinition.Options)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.StateDefinition.Options.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.StateDefinition.Options.rawValue(ComputeNodeGraph.StateDefinition.Options)", { $0.rawValue } as @Sendable (ComputeNodeGraph.StateDefinition.Options) -> UInt)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.StateDefinition.Options.rawValue(ComputeNodeGraph.StateDefinition.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5016(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.SwizzleChannels.Swizzle.alpha()", { ComputeNodeGraph.SwizzleChannels.Swizzle.alpha } as @Sendable () -> ComputeNodeGraph.SwizzleChannels.Swizzle)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.SwizzleChannels.Swizzle.alpha()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.SwizzleChannels.Swizzle.rawValue(ComputeNodeGraph.SwizzleChannels.Swizzle)", { $0.rawValue } as @Sendable (ComputeNodeGraph.SwizzleChannels.Swizzle) -> UInt8)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.SwizzleChannels.Swizzle.rawValue(ComputeNodeGraph.SwizzleChannels.Swizzle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5019(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.SwizzleChannels.Swizzle.init(rawValue:UInt8)", { ComputeNodeGraph.SwizzleChannels.Swizzle(rawValue: $0) } as @Sendable (UInt8) -> ComputeNodeGraph.SwizzleChannels.Swizzle?)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.SwizzleChannels.Swizzle.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.SwizzleChannels.Swizzle.rawValue(ComputeNodeGraph.SwizzleChannels.Swizzle)", { $0.rawValue } as @Sendable (ComputeNodeGraph.SwizzleChannels.Swizzle) -> UInt8)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.SwizzleChannels.Swizzle.rawValue(ComputeNodeGraph.SwizzleChannels.Swizzle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5022(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Topology.instances()", { ComputeNodeGraph.Topology.instances } as @Sendable () -> ComputeNodeGraph.Topology)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Topology.instances()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Topology.rawValue(ComputeNodeGraph.Topology)", { $0.rawValue } as @Sendable (ComputeNodeGraph.Topology) -> String)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Topology.rawValue(ComputeNodeGraph.Topology)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5025(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Topology.init(rawValue:String)", { ComputeNodeGraph.Topology(rawValue: $0) } as @Sendable (String) -> ComputeNodeGraph.Topology?)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Topology.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ComputeNodeGraph.Topology.rawValue(ComputeNodeGraph.Topology)", { $0.rawValue } as @Sendable (ComputeNodeGraph.Topology) -> String)
    } else {
        try обработать("ComputeGraph.ComputeNodeGraph.Topology.rawValue(ComputeNodeGraph.Topology)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5028(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.CoordinateSpace.local()", { CoordinateSpace.local } as @Sendable () -> CoordinateSpace)
    } else {
        try обработать("ComputeGraph.CoordinateSpace.local()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.CoordinateSpace.rawValue(CoordinateSpace)", { $0.rawValue } as @Sendable (CoordinateSpace) -> String)
    } else {
        try обработать("ComputeGraph.CoordinateSpace.rawValue(CoordinateSpace)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5031(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.CoordinateSpace.init(rawValue:String)", { CoordinateSpace(rawValue: $0) } as @Sendable (String) -> CoordinateSpace?)
    } else {
        try обработать("ComputeGraph.CoordinateSpace.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.CoordinateSpace.rawValue(CoordinateSpace)", { $0.rawValue } as @Sendable (CoordinateSpace) -> String)
    } else {
        try обработать("ComputeGraph.CoordinateSpace.rawValue(CoordinateSpace)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5034(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ElementGrouping.grouped()", { ElementGrouping.grouped } as @Sendable () -> ElementGrouping)
    } else {
        try обработать("ComputeGraph.ElementGrouping.grouped()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ElementGrouping.rawValue(ElementGrouping)", { $0.rawValue } as @Sendable (ElementGrouping) -> String)
    } else {
        try обработать("ComputeGraph.ElementGrouping.rawValue(ElementGrouping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5037(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ElementGrouping.init(rawValue:String)", { ElementGrouping(rawValue: $0) } as @Sendable (String) -> ElementGrouping?)
    } else {
        try обработать("ComputeGraph.ElementGrouping.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.ElementGrouping.rawValue(ElementGrouping)", { $0.rawValue } as @Sendable (ElementGrouping) -> String)
    } else {
        try обработать("ComputeGraph.ElementGrouping.rawValue(ElementGrouping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5040(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.Sorting.age()", { Sorting.age } as @Sendable () -> Sorting)
    } else {
        try обработать("ComputeGraph.Sorting.age()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.Sorting.rawValue(Sorting)", { $0.rawValue } as @Sendable (Sorting) -> String)
    } else {
        try обработать("ComputeGraph.Sorting.rawValue(Sorting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5043(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.Sorting.init(rawValue:String)", { Sorting(rawValue: $0) } as @Sendable (String) -> Sorting?)
    } else {
        try обработать("ComputeGraph.Sorting.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.Sorting.rawValue(Sorting)", { $0.rawValue } as @Sendable (Sorting) -> String)
    } else {
        try обработать("ComputeGraph.Sorting.rawValue(Sorting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5046(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.StandardLibraryFunction.abs()", { StandardLibraryFunction.abs } as @Sendable () -> StandardLibraryFunction)
    } else {
        try обработать("ComputeGraph.StandardLibraryFunction.abs()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.StandardLibraryFunction.rawValue(StandardLibraryFunction)", { $0.rawValue } as @Sendable (StandardLibraryFunction) -> String)
    } else {
        try обработать("ComputeGraph.StandardLibraryFunction.rawValue(StandardLibraryFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5049(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.StandardLibraryFunction.init(rawValue:String)", { StandardLibraryFunction(rawValue: $0) } as @Sendable (String) -> StandardLibraryFunction?)
    } else {
        try обработать("ComputeGraph.StandardLibraryFunction.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.StandardLibraryFunction.rawValue(StandardLibraryFunction)", { $0.rawValue } as @Sendable (StandardLibraryFunction) -> String)
    } else {
        try обработать("ComputeGraph.StandardLibraryFunction.rawValue(StandardLibraryFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5052(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.StripOrientation.auto()", { StripOrientation.auto } as @Sendable () -> StripOrientation)
    } else {
        try обработать("ComputeGraph.StripOrientation.auto()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.StripOrientation.rawValue(StripOrientation)", { $0.rawValue } as @Sendable (StripOrientation) -> String)
    } else {
        try обработать("ComputeGraph.StripOrientation.rawValue(StripOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5055(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.StripOrientation.init(rawValue:String)", { StripOrientation(rawValue: $0) } as @Sendable (String) -> StripOrientation?)
    } else {
        try обработать("ComputeGraph.StripOrientation.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.StripOrientation.rawValue(StripOrientation)", { $0.rawValue } as @Sendable (StripOrientation) -> String)
    } else {
        try обработать("ComputeGraph.StripOrientation.rawValue(StripOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5058(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.UnaryOperation.bitwiseNot()", { UnaryOperation.bitwiseNot } as @Sendable () -> UnaryOperation)
    } else {
        try обработать("ComputeGraph.UnaryOperation.bitwiseNot()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.UnaryOperation.rawValue(UnaryOperation)", { $0.rawValue } as @Sendable (UnaryOperation) -> String)
    } else {
        try обработать("ComputeGraph.UnaryOperation.rawValue(UnaryOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5061(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.UnaryOperation.init(rawValue:String)", { UnaryOperation(rawValue: $0) } as @Sendable (String) -> UnaryOperation?)
    } else {
        try обработать("ComputeGraph.UnaryOperation.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ComputeGraph.UnaryOperation.rawValue(UnaryOperation)", { $0.rawValue } as @Sendable (UnaryOperation) -> String)
    } else {
        try обработать("ComputeGraph.UnaryOperation.rawValue(UnaryOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
