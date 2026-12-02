import Foundation
import Virtualization

@main
struct Машина {
    enum Отказ: Error { case аргументы, нетВиртуализации, машина, срок }

    @MainActor static func main() async {
        do { try await выполнить(Array(CommandLine.arguments.dropFirst())) }
        catch {
            FileHandle.standardError.write(Data("Linux VM — \(error)\n".utf8))
            exit(1)
        }
    }

    @MainActor static func выполнить(_ пути: [String]) async throws {
        guard пути.count == 3, ["", "--поток-нативных-вызовов"].contains(пути[2]),
              пути.prefix(2).allSatisfy({ FileManager.default.isReadableFile(atPath: $0) })
        else { throw Отказ.аргументы }
        guard VZVirtualMachine.isSupported else { throw Отказ.нетВиртуализации }
        let загрузчик = VZLinuxBootLoader(kernelURL: URL(fileURLWithPath: пути[0]))
        загрузчик.initialRamdiskURL = URL(fileURLWithPath: пути[1])
        загрузчик.commandLine = "console=hvc0 quiet panic=1 rdinit=/init -- " + пути[2]

        let порт = VZVirtioConsoleDeviceSerialPortConfiguration()
        порт.attachment = VZFileHandleSerialPortAttachment(fileHandleForReading: nil, fileHandleForWriting: .standardOutput)
        let конфигурация = VZVirtualMachineConfiguration()
        конфигурация.bootLoader = загрузчик
        конфигурация.cpuCount = 1
        конфигурация.memorySize = 256 * 1024 * 1024
        конфигурация.serialPorts = [порт]
        try конфигурация.validate()

        let машина = VZVirtualMachine(configuration: конфигурация)
        try await машина.start()
        let срок = ContinuousClock.now.advanced(by: .seconds(45))
        while машина.state != .stopped {
            if машина.state == .error { throw Отказ.машина }
            if ContinuousClock.now >= срок {
                if машина.canStop { try await машина.stop() }
                throw Отказ.срок
            }
            try await Task.sleep(for: .milliseconds(25))
        }
    }
}
