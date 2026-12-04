public enum ОшибкаКомандногоИсполнения: String, Error {
    case аргументы, приватныйКаталог, кодировка, записьПовтора, расхождениеПовтора
}
import Foundation
#if FUMA_LINUX_EFFECT_AUDIT
try FileHandle.standardOutput.write(contentsOf: КаталогAPI.обзорКандидатовLinux())
#else
let аргументы = Array(CommandLine.arguments.dropFirst())
#if FUMA_LINUX
import Glibc
if аргументы.first == "--mcp" {
    guard аргументы.count == 2, ["getpid","getppid","getuid","geteuid","getgid","getegid"].contains(аргументы[1])
    else { throw ОшибкаКомандногоИсполнения.аргументы }
    var память = ПамятьAPI()
    let имя = "Glibc." + аргументы[1] + "()"
    let ответ = try await КаталогAPI.общий.вызвать(имя, аргументы: [:], память: &память)
    let данные = try JSONSerialization.data(withJSONObject: ["операция": имя, "процесс": getpid(), "результат": ответ], options: [.sortedKeys])
    print(String(decoding: данные, as: UTF8.self))
    exit(0)
}
#endif
do {
    try await ПотокНативныхВызовов.обслужить(аргументы: аргументы)
} catch {
    let сообщение = "FUMA: отказ потока нативных вызовов: \(error)\n"
    try? FileHandle.standardError.write(contentsOf: Data(сообщение.utf8))
    exit(2)
}
#endif
