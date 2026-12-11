import Foundation

public enum РесурсыОпределений {
  public static func прочитать(_ имя: String) throws -> Data {
    guard ["UTF-8-в-UTF-32LE", "нормализация", "составной-глиф", "инструкции-глифа", "заголовок-глифа", "выбор-восстановления-страницы",
          "переход-составного-глифа", "смещения-глифов", "параметры-глифов", "флаги-точек-глифа",
          "координаты-глифа", "метрики-ttf", "каталог-sfnt", "каталог-cmap", "заголовок-cmap4", "сегменты-cmap4", "сопоставления-cmap4",
          "сектор-страницы", "восстановление-выборки-v1"].contains(имя),
      let корень = Bundle.module.resourceURL
    else { throw ОшибкаИсполнения("ресурс", "Нет сохранённого определения") }
    let адрес = корень.appendingPathComponent("Определения", isDirectory: true)
      .appendingPathComponent(имя + ".json", isDirectory: false)
    return try КонечныйВвод.определение(адрес.path)
  }
}
