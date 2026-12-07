import Foundation
import StateCoverage

let аргументы = CommandLine.arguments.dropFirst()
guard аргументы.count == 1, let путь = аргументы.first else {
    FileHandle.standardError.write(Data("Нужен путь к корню FUM\n".utf8))
    exit(2)
}
do {
    let корень = URL(fileURLWithPath: путь, isDirectory: true)
    let реестр = "fuma/packages/источники-состояния/источники.json"
    let результат = try проверить(реестр: Data(contentsOf: корень.appendingPathComponent(реестр))) {
        try Data(contentsOf: корень.appendingPathComponent($0))
    }
    guard результат.расхождения.isEmpty else {
        for строка in результат.расхождения {
            FileHandle.standardError.write(Data((строка + "\n").utf8))
        }
        exit(1)
    }
    print("Проверены \(результат.границ) границ и \(результат.членов) членов")
} catch {
    FileHandle.standardError.write(Data("Проверка источников: \(error)\n".utf8))
    exit(2)
}
