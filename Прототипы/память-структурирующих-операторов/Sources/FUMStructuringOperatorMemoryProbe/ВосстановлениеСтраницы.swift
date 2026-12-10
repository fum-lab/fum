import Foundation
import FUMStructuringOperatorMemory

enum ВосстановлениеСтраницы {
  private struct Отчёт: Encodable {
    let адресРезультата: UInt64
    let страницаSHA256: String
    let вычислений: Int
  }

  static func выполнить(_ аргументы: [String]) throws {
    guard аргументы.count == 6, let адрес = UInt64(аргументы[5])
    else { throw CocoaError(.fileReadInvalidFileName) }
    let корень = URL(filePath: аргументы[1], directoryHint: .isDirectory).resolvingSymlinksInPath()
    let профиль = try КонечныйВвод.определение(аргументы[2])
    let каталогКэша = URL(filePath: аргументы[4], directoryHint: .isDirectory)
    let путьКэша = каталогКэша.appending(path: "\(адрес).bin")
    let кэш = try? КонечныйВвод.определение(путьКэша.path)
    let результат = try ВосстановлениеСтраницыFUMA.прочитать(
      адрес: адрес, профиль: профиль, отпечатокПрофиля: аргументы[3], кэш: кэш
    ) { имя in
      let части = имя.split(separator: "/", omittingEmptySubsequences: false)
      guard части.allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." })
      else { throw CocoaError(.fileReadInvalidFileName) }
      let путь = корень.appending(path: имя).resolvingSymlinksInPath()
      guard путь.path.hasPrefix(корень.path + "/") else { throw CocoaError(.fileReadInvalidFileName) }
      return try КонечныйВвод.определение(путь.path)
    }
    if результат.вычислений > 0 {
      try результат.байты.write(to: путьКэша, options: .atomic)
    }
    let отчёт = Отчёт(адресРезультата: адрес, страницаSHA256: результат.sha256, вычислений: результат.вычислений)
    try FileHandle.standardOutput.write(contentsOf: каноническиеДанные(отчёт) + Data([10]))
  }
}
