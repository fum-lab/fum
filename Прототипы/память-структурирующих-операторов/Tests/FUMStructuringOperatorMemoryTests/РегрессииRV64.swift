import Foundation
import Testing

@Suite struct РегрессииRV64 {
  private final class ПакетПроверки: NSObject {}

  @Test func хостовыйКаталог() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let сценарий = корень.appendingPathComponent(
      "fuma/packages/три-исполнителя/RISC-V/проверить-регрессии.sh")
    let пакет = Bundle(for: ПакетПроверки.self).bundleURL
    let проба = пакет.deletingLastPathComponent().appendingPathComponent("FUMStructuringOperatorMemoryProbe")
    try #require(FileManager.default.isExecutableFile(atPath: проба.path))
    let запуск = try ЗапускПроверки(
      URL(fileURLWithPath: "/usr/bin/env"),
      ["FUMA_REGRESSION_PROBE=\(проба.path)", "/bin/bash", сценарий.path],
      папка: корень)
    let вывод = String(decoding: запуск.вывод, as: UTF8.self)
    #expect(запуск.код == 0, "\(вывод)")
    #expect(вывод.contains("Историческое деление: -1"))
    #expect(вывод.contains("Неизвестный числовой профиль отклонён до исполнения"))
    #expect(вывод.contains("RV64: 6 хостовых регрессий и 1 контрольная подмена"))
  }
}
