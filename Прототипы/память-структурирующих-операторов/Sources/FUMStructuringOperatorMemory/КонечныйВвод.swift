import Foundation

public enum КонечныйВвод {
  public static func входДиагностики(_ план: Data) throws -> String {
    typealias О = ОпределениеОператора
    let поля = try О.фрагментыJSON(О.компактноеЗначениеJSON(план))
    guard let контракт = поля["contract"], let тип = try О.фрагментыJSON(контракт.utf8)["вход"],
          let состав = поля["definitions"], состав.first == "[",
          let связи = поля["create"], связи.first == "[",
          let примеры = поля["cases"], примеры.first == "[",
          let пример = try О.фрагментыJSON(примеры.utf8)["0"],
          let вход = try О.фрагментыJSON(пример.utf8)["вход"]
    else { throw CocoaError(.fileReadCorruptFile) }
    let строки = try О.фрагментыJSON(связи.utf8)
    let пары = try (0..<строки.count).map { номер -> [String] in
      guard let запись = строки[String(номер)], запись.first == "[" else { throw CocoaError(.fileReadCorruptFile) }
      let пара = try О.фрагментыJSON(запись.utf8)
      guard пара.count == 2, let ключ = пара["0"] else { throw CocoaError(.fileReadCorruptFile) }
      return [try JSONDecoder().decode(String.self, from: Data(ключ.utf8)), запись]
    }
    let данные = try JSONSerialization.data(withJSONObject: [тип, состав, пары, вход] as [Any], options: .withoutEscapingSlashes)
    return String(decoding: данные, as: UTF8.self)
  }

  public static func исполнитьСоСнимком(
    _ поток: FileHandle, пути: [String], проверка: String?, дополнение: () throws -> Data?
  ) throws -> String {
    return try исполнитьСоСнимком(поток, пути: пути, проверка: проверка, загрузка: {
      try ОпределениеОператора.разобрать(определение($0))
    }, дополнение: дополнение)
  }

  public static func исполнитьСоСнимком(
    _ поток: FileHandle, пути: [String], проверка: String?,
    загрузка: (String) throws -> ОпределениеОператора, дополнение: () throws -> Data?
  ) throws -> String {
    try исполнитьСоСнимком(источник: { try прочитать(поток, предел: 262_144) },
      пути: пути, проверка: проверка, загрузка: загрузка, дополнение: дополнение)
  }

  public static func исполнитьСоСнимком(
    источник: () throws -> Data, пути: [String], проверка: String?,
    загрузка: (String) throws -> ОпределениеОператора, дополнение: () throws -> Data?
  ) throws -> String {
    func загрузить(_ путь: String) throws -> ПодготовленныйГрафJSON {
      let описание = try загрузка(путь)
      guard let граф = try ПодготовленныйГрафJSON(описание) else {
        throw CocoaError(.fileReadCorruptFile)
      }
      return граф
    }
    guard пути.count >= 2, let начало = пути.first, let конец = пути.last else {
      throw CocoaError(.fileReadInvalidFileName)
    }
    let приём = try проверка.map(загрузить)
    let первый = try загрузить(начало)
    let промежуточные = try пути.dropFirst().dropLast().map(загрузить)
    let последний = try загрузить(конец)
    var пара = try соСнимком(источник(), граф: первый, промежуточные: промежуточные)
    if let данные = try дополнение() { пара = try дополнить(пара, данными: данные) }
    let ответ = try последний.ответ(пара)
    if let приём { try требоватьПодтверждение(приём.ответ(ответ)) }
    return ответ
  }

  package static func требоватьПодтверждение(_ ответ: String) throws {
    guard ответ == "true" else {
      throw ОшибкаИсполнения("отказ-проверки", "Граф проверки не подтвердил результат")
    }
  }

  package static func дополнить(_ пара: String, из поток: FileHandle) throws -> String {
    let данные = try прочитать(поток, предел: 262_144)
    return try дополнить(пара, данными: данные)
  }

  private static func дополнить(_ пара: String, данными данные: Data) throws -> String {
    guard данные.count <= 262_144 else {
      throw ОшибкаИсполнения("предел-ввода", "Ввод превышает конечный предел")
    }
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
    return try соСнимком(прочитать(поток, предел: 262_144), граф: граф, промежуточные: промежуточные)
  }

  private static func соСнимком(_ данные: Data, граф: ПодготовленныйГрафJSON,
                               промежуточные: [ПодготовленныйГрафJSON]) throws -> String {
    guard данные.count <= 262_144 else {
      throw ОшибкаИсполнения("предел-ввода", "Ввод превышает конечный предел")
    }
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
