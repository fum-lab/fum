import Foundation
import Virtualization

@MainActor enum ГостьLinux {
    static let операции = ["getpid","getppid","getuid","geteuid","getgid","getegid"].map { "Linux.\($0)()" }
    enum Отказ: Error { case запрос, установка, срок, ответ }

    static func выполнить(_ имя: String) async throws -> String {
        guard операции.contains(имя) else { throw Отказ.запрос }
        let вызов = String(имя.dropFirst(6).dropLast(2))
        guard let бинарник = Bundle.main.executableURL else { throw Отказ.установка }
        let папка = бинарник.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("linux")
        let загрузчик = VZLinuxBootLoader(kernelURL: папка.appendingPathComponent("Image"))
        загрузчик.initialRamdiskURL = папка.appendingPathComponent("fum.cpio.gz")
        загрузчик.commandLine = "console=hvc0 quiet panic=1 rdinit=/init -- --mcp " + вызов
        let порт = VZVirtioConsoleDeviceSerialPortConfiguration()
        let канал = Pipe()
        let fd = канал.fileHandleForReading.fileDescriptor
        guard fcntl(fd, F_SETFL, O_NONBLOCK) == 0 else { throw Отказ.установка }
        порт.attachment = VZFileHandleSerialPortAttachment(fileHandleForReading: nil, fileHandleForWriting: канал.fileHandleForWriting)
        let профиль = VZVirtualMachineConfiguration()
        профиль.bootLoader = загрузчик
        профиль.serialPorts = [порт]
        профиль.cpuCount = 1
        профиль.memorySize = 256 * 1024 * 1024

        var память = ПамятьAPI()
        let каталог = КаталогAPI.общий
        _ = try память.вызвать(["сохранить":"cfg"], { профиль })
        _ = try await каталог.вызвать("Virtualization.VZVirtualMachineConfiguration.validate(VZVirtualMachineConfiguration) throws", аргументы: ["1":"@cfg"], память: &память)
        _ = try await каталог.вызвать("Virtualization.VZVirtualMachine.init(configuration:VZVirtualMachineConfiguration)", аргументы: ["1":"@cfg","сохранить":"vm"], память: &память)
        let ссылка = ["1":"@vm"]
        _ = try await каталог.вызвать("Virtualization.VZVirtualMachine.start(VZVirtualMachine) async throws", аргументы: ссылка, память: &память)
        let срок = ContinuousClock.now.advanced(by: .seconds(45))
        var данные = Data()
        var буфер = [UInt8](repeating: 0, count: 4096)
        do {
            while true {
                let завершено = try память.вызвать(ссылка, { (vm: VZVirtualMachine) in vm.state == .stopped })
                let n = read(fd, &буфер, буфер.count)
                if n > 0 {
                    guard данные.count + n <= 8192 else { throw Отказ.ответ }
                    данные.append(contentsOf: буфер.prefix(n))
                } else if n < 0 && errno != EAGAIN && errno != EINTR { throw Отказ.ответ }
                else if завершено == "true" && (n == 0 || errno == EAGAIN) { break }
                guard ContinuousClock.now < срок else { throw Отказ.срок }
                try await Task.sleep(for: .milliseconds(25))
            }
        } catch {
            _ = try? await каталог.вызвать("Virtualization.VZVirtualMachine.stop(VZVirtualMachine) async throws", аргументы: ссылка, память: &память)
            throw error
        }
        return try разобрать(данные, вызов)
    }

    static func разобрать(_ данные: Data, _ вызов: String) throws -> String {
        guard let текст = String(data: данные, encoding: .utf8) else { throw Отказ.ответ }
        var строки = текст.split(whereSeparator: \.isNewline)
        if строки.last == "reboot: Power down" { строки.removeLast() }
        guard строки.count == 2, строки[1] == "FUMA:OK" else { throw Отказ.ответ }
        struct Ответ: Decodable { let операция: String; let процесс: Int; let результат: String }
        let ответ = try JSONDecoder().decode(Ответ.self, from: Data(строки[0].utf8))
        guard ответ.операция == "Glibc.\(вызов)()", ответ.процесс > 1,
              UInt32(ответ.результат) != nil else { throw Отказ.ответ }
        return String(строки[0])
    }
}
