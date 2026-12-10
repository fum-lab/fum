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
    let описание = try КонечныйВвод.определение(аргументы[2])
    let каталогКэша = URL(filePath: аргументы[4], directoryHint: .isDirectory)
    let путьКэша = каталогКэша.appending(path: "\(адрес).bin")
    let кэш = try? КонечныйВвод.определение(путьКэша.path)
    func прочитатьГраф(_ имя: String) throws -> Data {
      let части = имя.split(separator: "/", omittingEmptySubsequences: false)
      guard части.allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." })
      else { throw CocoaError(.fileReadInvalidFileName) }
      let путь = корень.appending(path: имя).resolvingSymlinksInPath()
      guard путь.path.hasPrefix(корень.path + "/") else { throw CocoaError(.fileReadInvalidFileName) }
      return try КонечныйВвод.определение(путь.path)
    }
    let результат: ВосстановлениеСтраницыFUMA.Результат
    if аргументы[0] == "восстановить-страницу-из-каталога" {
      let каталог = URL(filePath: аргументы[2]).deletingLastPathComponent()
      результат = try ВосстановлениеСтраницыFUMA.прочитать(
        адрес: адрес, каталог: описание, отпечатокКаталога: аргументы[3], кэш: кэш,
        прочитатьСегмент: { хэш in
          try КонечныйВвод.определение(каталог.appending(path: "\(хэш).json").path)
        }, прочитатьГраф: прочитатьГраф)
    } else {
      результат = try ВосстановлениеСтраницыFUMA.прочитать(адрес: адрес, профиль: описание,
        отпечатокПрофиля: аргументы[3], кэш: кэш, прочитатьГраф: прочитатьГраф)
    }
    if результат.вычислений > 0 {
      try результат.байты.write(to: путьКэша, options: .atomic)
    }
    let отчёт = Отчёт(адресРезультата: адрес, страницаSHA256: результат.sha256, вычислений: результат.вычислений)
    try FileHandle.standardOutput.write(contentsOf: каноническиеДанные(отчёт) + Data([10]))
  }
}
