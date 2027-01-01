#if os(macOS)
import Darwin
import Foundation
import FUMStructuringOperatorMemory
import Testing

private struct СнимокЗадачи: Codable {
    let адресноеПространствоБайт, резидентноБайт, физическийСледБайт: UInt64

    static func прочитать() throws -> Self {
        var info = task_vm_info_data_t()
        let capacity = mach_msg_type_number_t(MemoryLayout.size(ofValue: info) / MemoryLayout<integer_t>.size)
        var count = capacity
        let status = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(capacity)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        guard status == KERN_SUCCESS, count == capacity else { throw POSIXError(.EIO) }
        return Self(адресноеПространствоБайт: info.virtual_size,
                    резидентноБайт: info.resident_size, физическийСледБайт: info.phys_footprint)
    }
}

private struct Измерение: Codable {
    let глубина: Int
    let до, после: СнимокЗадачи
    let наносекунды: UInt64
}

@Test func измерениеИсполнителя() throws {
    let снимок = try СнимокЗадачи.прочитать()
    #expect(снимок.адресноеПространствоБайт >= снимок.резидентноБайт)
    #expect(снимок.резидентноБайт > 0)
    #expect(снимок.физическийСледБайт > 0)
    guard let каталог = ProcessInfo.processInfo.environment["FUMA_MEASURE"],
          let метка = ProcessInfo.processInfo.environment["FUMA_DEPTH"],
          let глубина = Int(метка) else { return }
    let папка = URL(fileURLWithPath: каталог, isDirectory: true)
    let граф = try ОпределениеОператора.разобрать(Data(contentsOf: папка.appendingPathComponent("оператор")))
    let вход = try String(contentsOf: папка.appendingPathComponent("\(глубина).in"), encoding: .utf8)
    let до = try СнимокЗадачи.прочитать()
    let начало = DispatchTime.now().uptimeNanoseconds
    let ответ = try AutomationExecutor.выполнить(граф, вход: .текст(вход))
    let время = DispatchTime.now().uptimeNanoseconds - начало
    let после = try СнимокЗадачи.прочитать()
    guard case let .текст(строка) = ответ.результат else { throw POSIXError(.EINVAL) }
    let образец = try String(contentsOf: папка.appendingPathComponent("\(глубина).out"), encoding: .utf8)
    try #require(строка.utf8.elementsEqual(образец.utf8))
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    let данные = try encoder.encode(Измерение(глубина: глубина, до: до, после: после, наносекунды: время))
    print("FUMA_MEASURE", String(decoding: данные, as: UTF8.self))
}
#endif
