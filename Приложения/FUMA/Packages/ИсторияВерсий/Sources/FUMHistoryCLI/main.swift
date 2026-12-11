import Foundation
import ИсторияВерсий

let аргументы = Array(CommandLine.arguments.dropFirst())
if аргументы == ["--help"] {
    print("""
    fum-history --история-вызовов ДЕЙСТВИЕ КАТАЛОГ ФАЙЛ [АРГУМЕНТЫ]
    Действия: начать, сохранить, вызвать, вызвать-с-записью-отказа,
      повторить, определение, причины, преобразовать.
    Каталог архива должен существовать и быть доступен только владельцу.
    """)
} else {
    do {
        try FileHandle.standardOutput.write(contentsOf: КомандыИсторииВызововFUMA.выполнить(аргументы))
    } catch {
        try? FileHandle.standardError.write(contentsOf: Data("FUMA: отказ истории вызовов: \(error)\n".utf8))
        exit(1)
    }
}
