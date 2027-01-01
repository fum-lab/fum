import Foundation

public enum КонечныйВвод {
  package static func требоватьПодтверждение(_ ответ: String) throws {
    guard ответ == "true" else {
      throw ОшибкаИсполнения("отказ-проверки", "Граф проверки не подтвердил результат")
    }
  }

  package static func дополнить(_ пара: String, из поток: FileHandle) throws -> String {
    let данные = try прочитать(поток, предел: 262_144)
    guard let текст = String(data: данные, encoding: .utf8) else {
      throw CocoaError(.fileReadInapplicableStringEncoding)
    }
    let вставка = пара.utf8.count + данные.count + 3 <= 262_144
      ? текст
      : String(decoding: try ОпределениеОператора.компактноеЗначениеJSON(данные), as: UTF8.self)
    let вход = "[\(пара),\(вставка)]"
    guard вход.utf8.count <= 262_144 else {
      throw ОшибкаИсполнения("предел-ввода", "Пара с данными превышает предел ввода")
    }
    return вход
  }

  package static func соСнимком(
    _ поток: FileHandle, граф: ПодготовленныйГрафJSON,
    промежуточные: [ПодготовленныйГрафJSON] = []
  ) throws -> String {
    let данные = try прочитать(поток, предел: 262_144)
    guard let вход = String(data: данные, encoding: .utf8) else {
      throw CocoaError(.fileReadInapplicableStringEncoding)
    }
    var ответ = try граф.ответ(вход)
    for следующий in промежуточные {
      ответ = try следующий.ответ("[\(вход),\(ответ)]")
    }
    return "[\(вход),\(ответ)]"
  }

  public static func прочитать(_ поток: FileHandle, предел: Int) throws -> Data {
    guard (0...1_048_576).contains(предел) else {
      throw ОшибкаИсполнения("предел-ввода", "Неверный предел загрузки")
    }
    return try прочитатьДоПредела(поток, предел: предел)
  }

  public static func прочитатьШрифт(_ поток: FileHandle) throws -> Data {
    try прочитатьДоПредела(поток, предел: 64 * 1024 * 1024)
  }

  private static func прочитатьДоПредела(_ поток: FileHandle, предел: Int) throws -> Data {
    var данные = Data()
    while данные.count <= предел {
      let часть = try поток.read(upToCount: min(8192, предел + 1 - данные.count)) ?? Data()
      if часть.isEmpty { return данные }
      данные.append(часть)
    }
    throw ОшибкаИсполнения("предел-ввода", "Ввод превышает конечный предел")
  }

  public static func определение(_ путь: String) throws -> Data {
    let поток = try FileHandle(forReadingFrom: URL(fileURLWithPath: путь))
    defer { try? поток.close() }
    return try прочитать(поток, предел: 65_536)
  }
}
