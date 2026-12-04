import Foundation
import ИсторияВерсий

guard CommandLine.arguments.count == 2 else { exit(64) }
let каталог = URL(filePath: CommandLine.arguments[1], directoryHint: .isDirectory)
let узел = try ИсторияПарногоУзлаFUMA(открыть: каталог)
let до = try узел.снимок()
let предел = 262_144
var вход = Data()
while вход.count <= предел,
      let часть = try FileHandle.standardInput.read(upToCount: предел + 1 - вход.count), !часть.isEmpty {
    вход.append(часть)
}
guard вход.count <= предел else { exit(65) }
let ответ = try узел.принять(вход)
guard ответ.статус == "применено" else { exit(66) }
try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode([до, ответ.память]))
