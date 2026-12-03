// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Dispatch
import Foundation

@MainActor func примерDispatch(_ числа: inout [String: String]) {
    числа["Dispatch.DispatchConcurrentQueue.Attributes.init(rawValue:UInt64)"] = String(DispatchConcurrentQueue.Attributes.initiallyInactive.rawValue as UInt64)
    числа["Dispatch.DispatchIO.CloseFlags.init(rawValue:UInt)"] = String(DispatchIO.CloseFlags.stop.rawValue as UInt)
    числа["Dispatch.DispatchIO.IntervalFlags.init(rawValue:UInt)"] = String(DispatchIO.IntervalFlags.strictInterval.rawValue as UInt)
    числа["Dispatch.DispatchIO.StreamType.init(rawValue:UInt)"] = String(DispatchIO.StreamType.random.rawValue as UInt)
    числа["Dispatch.DispatchQueue.Attributes.init(rawValue:UInt64)"] = String(DispatchQueue.Attributes.concurrent.rawValue as UInt64)
    числа["Dispatch.DispatchSerialQueue.Attributes.init(rawValue:UInt64)"] = String(DispatchSerialQueue.Attributes.initiallyInactive.rawValue as UInt64)
    числа["Dispatch.DispatchSource.FileSystemEvent.init(rawValue:UInt)"] = String(DispatchSource.FileSystemEvent.all.rawValue as UInt)
    числа["Dispatch.DispatchSource.MachSendEvent.init(rawValue:UInt)"] = String(DispatchSource.MachSendEvent.dead.rawValue as UInt)
    числа["Dispatch.DispatchSource.MemoryPressureEvent.init(rawValue:UInt)"] = String(DispatchSource.MemoryPressureEvent.all.rawValue as UInt)
    числа["Dispatch.DispatchSource.ProcessEvent.init(rawValue:UInt)"] = String(DispatchSource.ProcessEvent.all.rawValue as UInt)
    числа["Dispatch.DispatchSource.TimerFlags.init(rawValue:UInt)"] = String(DispatchSource.TimerFlags.strict.rawValue as UInt)
    числа["Dispatch.DispatchWorkItemFlags.init(rawValue:UInt)"] = String(DispatchWorkItemFlags.assignCurrentContext.rawValue as UInt)
    числа["Dispatch.DispatchWorkloop.Attributes.init(rawValue:UInt64)"] = подобрать { (n: UInt64) -> UInt64? in DispatchWorkloop.Attributes(rawValue: n).rawValue }
}
