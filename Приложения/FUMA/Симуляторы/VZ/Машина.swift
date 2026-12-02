import CryptoKit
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

    private static func принятьОбраз() throws {
        var данные = Data()
        while let блок = try FileHandle.standardInput.read(upToCount: 65536), !блок.isEmpty {
            guard данные.count + блок.count <= 5 * 1024 * 1024 else { throw Отказ.машина }
            данные.append(блок)
        }
        guard let текст = String(data: данные, encoding: .ascii) else { throw Отказ.машина }
        var строки = текст.split(whereSeparator: \.isNewline)
        if строки.last == "reboot: Power down" { строки.removeLast() }
        if строки.count > 1 && строки[1] == "FUMA:CLOCK" { строки.remove(at: 1) }
        var шаг = 100
        while строки.count > 1 && строки[1] == "FUMA:STEP \(шаг)" {
            строки.remove(at: 1)
            шаг += 100
        }
        guard строки.count >= 5, строки[0] == "BUILD 6.12.120-fuma 13.3.0",
              строки[1] == "FUMA:IMAGE", строки.suffix(2).elementsEqual(["FUMA:END","FUMA:OK"]),
              let образ = Data(base64Encoded: строки.dropFirst(2).dropLast(2).joined()),
              SHA256.hash(data: образ).map({ String(format: "%02x", $0) }).joined()
                == "776921191685ca4d1cfccde69d5905aad3cd0cec238ef93f7edd199f9ece1125"
        else { throw Отказ.машина }
        try FileHandle.standardOutput.write(contentsOf: образ)
    }

    @MainActor static func выполнить(_ пути: [String]) async throws {
        if пути == ["--принять-образ"] { return try принятьОбраз() }
        guard пути.count == 3, ["", "--поток-нативных-вызовов", "--собрать-ядро"].contains(пути[2]),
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
        let сборка = пути[2] == "--собрать-ядро"
        конфигурация.cpuCount = сборка ? 6 : 1
        конфигурация.memorySize = (сборка ? 6144 : 256) * 1024 * 1024
        конфигурация.serialPorts = [порт]
        try конфигурация.validate()

        let машина = VZVirtualMachine(configuration: конфигурация)
        try await машина.start()
        let срок = ContinuousClock.now.advanced(by: .seconds(сборка ? 1800 : 45))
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
