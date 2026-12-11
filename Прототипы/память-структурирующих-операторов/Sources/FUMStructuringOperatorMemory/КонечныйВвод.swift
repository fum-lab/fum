import Foundation

public enum КонечныйВвод {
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
