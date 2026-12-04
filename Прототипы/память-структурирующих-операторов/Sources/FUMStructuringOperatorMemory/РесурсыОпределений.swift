import Foundation

public enum РесурсыОпределений {
  public static func прочитать(_ имя: String) throws -> Data {
    guard ["UTF-8-в-UTF-32LE", "нормализация"].contains(имя),
      let адрес = Bundle.module.url(
        forResource: имя, withExtension: "json", subdirectory: "Определения")
    else { throw ОшибкаИсполнения("ресурс", "Нет сохранённого определения") }
    return try КонечныйВвод.определение(адрес.path)
  }
}
