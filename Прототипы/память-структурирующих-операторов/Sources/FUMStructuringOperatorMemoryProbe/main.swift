import FUMStructuringOperatorMemory
import Foundation
#if canImport(CoreText) && !FUMA_NO_CORETEXT && !FUMA_ONLY_METAL
import CoreText
#endif
#if canImport(CoreGraphics) && canImport(ImageIO)
import CoreGraphics
import ImageIO

private func пути(_ данные: Data, _ строка: String, _ размер: Int,
  _ метрики: ОпределениеОператора, _ контур: ОпределениеОператора,
  рисовать: ([[[Int]]], CGFloat, CGFloat) throws -> Void
) throws {
  let шрифт = try КонтурыSFNT(Array(данные))
  let модель = try шрифт.модель(строка, метрики: метрики)
  let глифы = try строка.unicodeScalars.map { символ in
    guard let номер = шрифт.карта.глиф(символ),
          let глиф = модель.найтиГлиф(идентификатор: .init(UInt32(номер)))
    else { throw CocoaError(.fileReadCorruptFile) }
    return глиф
  }
  let масштаб = CGFloat(размер) / CGFloat(шрифт.единицНаEm)
  let ширина = CGFloat(глифы.reduce(0) { $0 + Int($1.метрики.ширинаПродвижения) }) * масштаб
  guard ширина > 0, ширина < 920 else { throw CocoaError(.fileReadCorruptFile) }
  var x = (960 - ширина) / 2
  for глиф in глифы {
    let пути = try глиф.контурнаяМодель.контуры.map { линия in
      let точки = линия.точки.map { [Int($0.икс), Int($0.игрек), $0.наКривой ? 1 : 0] }
      return try КонтурыSFNT.команды(точки, программа: контур)
    }
    try рисовать(пути, масштаб, x)
    x += CGFloat(глиф.метрики.ширинаПродвижения) * масштаб
  }
}

private let строкиОбразца = [("FUMA   Живая строка", 60, 115), ("Ёжик   Йй   Дд   Щщ   Юю   Яя", 40, 41)]

#if canImport(Metal)
private func металл(_ аргументы: [String]) throws {
  guard аргументы.count == 6 else { throw CocoaError(.fileReadInvalidFileName) }
  let данные = try Data(contentsOf: URL(fileURLWithPath: аргументы[1]))
  func граф(_ i: Int) throws -> ОпределениеОператора {
    try ОпределениеОператора.разобрать(КонечныйВвод.определение(аргументы[i]))
  }
  let метрики = try граф(2), контур = try граф(3)
  let растр = try РастрMetal(программа: граф(4), сетка: 4)
  var сцена = РастрMetal.Сцена()
  for (строка, размер, высота) in строкиОбразца {
    try пути(данные, строка, размер, метрики, контур) { линии, масштаб, x in
      for линия in линии {
        try сцена.добавить(линия, масштаб: Double(масштаб), x: Double(x), y: Double(высота))
      }
    }
  }
  let маска = try растр.маска(сцена, ширина: 960, высота: 220)
  guard маска.contains(255) else { throw CocoaError(.fileWriteUnknown) }
  let изображение = try РастрMetal.изображениеМаски(маска, ширина: 960, высота: 220)
  try записатьPNG(изображение, аргументы[5])
  print("Metal", растр.устройство, "пикселей", маска.count, "ненулевых", маска.filter { $0 > 0 }.count)
}
#endif

#if !FUMA_ONLY_METAL
private func образецШрифта(_ вход: String, _ выход: String, графы: (ОпределениеОператора, ОпределениеОператора)? = nil) throws {
  let данные = try Data(contentsOf: URL(fileURLWithPath: вход))
  guard let холст = CGContext(data: nil, width: 960, height: 220, bitsPerComponent: 8,
          bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
  else { throw CocoaError(.fileReadCorruptFile) }
  холст.setFillColor(red: 0.06, green: 0.10, blue: 0.16, alpha: 1)
  холст.fill(CGRect(x: 0, y: 0, width: 960, height: 220))
  холст.setFillColor(red: 0.82, green: 0.97, blue: 0.91, alpha: 1)
  for (строка, размер, высота) in строкиОбразца {
    if let (метрики, контур) = графы {
      try пути(данные, строка, размер, метрики, контур) { линии, масштаб, x in
        холст.beginPath()
        for линия in линии {
          for команда in линия {
            func точка(_ i: Int) -> CGPoint {
              CGPoint(x: x + CGFloat(команда[i]) * масштаб / 2,
                      y: CGFloat(высота) + CGFloat(команда[i+1]) * масштаб / 2)
            }
            switch команда[0] {
            case 0: холст.move(to: точка(1))
            case 1: холст.addLine(to: точка(1))
            case 2: холст.addQuadCurve(to: точка(3), control: точка(1))
            case 3: холст.closePath()
            default: throw CocoaError(.fileReadCorruptFile)
            }
          }
        }
        холст.fillPath()
      }
      continue
    }
    #if canImport(CoreText) && !FUMA_NO_CORETEXT && !FUMA_ONLY_METAL
    let карта = try КартаSFNT(Array(данные))
    guard let источник = CGDataProvider(data: данные as CFData), let лицо = CGFont(источник)
    else { throw CocoaError(.fileReadCorruptFile) }
    let шрифт = CTFontCreateWithGraphicsFont(лицо, CGFloat(размер), nil, nil)
    let номера: [CGGlyph] = try строка.unicodeScalars.map {
      guard let номер = карта.глиф($0), номер != 0 else { throw CocoaError(.fileReadCorruptFile) }
      return номер
    }
    var шаги = Array(repeating: CGSize.zero, count: номера.count)
    let ширина = CTFontGetAdvancesForGlyphs(шрифт, .horizontal, номера, &шаги, номера.count)
    guard ширина > 0, ширина < 920 else { throw CocoaError(.fileReadCorruptFile) }
    var x = (960 - CGFloat(ширина)) / 2
    let точки = шаги.map { шаг in
      defer { x += шаг.width }
      return CGPoint(x: x, y: CGFloat(высота))
    }
    CTFontDrawGlyphs(шрифт, номера, точки, номера.count, холст)
    #else
    throw CocoaError(.featureUnsupported)
    #endif
  }
  guard let изображение = холст.makeImage() else { throw CocoaError(.fileWriteUnknown) }
  try записатьPNG(изображение, выход)
}
#endif

func записатьPNG(_ изображение: CGImage, _ выход: String) throws {
  let png = NSMutableData()
  guard let приёмник = CGImageDestinationCreateWithData(png, "public.png" as CFString, 1, nil)
  else { throw CocoaError(.fileWriteUnknown) }
  CGImageDestinationAddImage(приёмник, изображение, nil)
  guard CGImageDestinationFinalize(приёмник) else { throw CocoaError(.fileWriteUnknown) }
  try (png as Data).write(to: URL(fileURLWithPath: выход), options: .withoutOverwriting)
}
#endif

// Привязка плана FUMA к стенду. Первые две строки — определение хоста
// и граф гостя, далее пары входа и ожидания без преобразования чисел.
private func эталоныГостя(_ путь: String, _ правило: String) throws {
  typealias О = ОпределениеОператора
  let план = try КонечныйВвод.определение(путь)
  let имя = URL(fileURLWithPath: путь).deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping
  let выпуск = try О.развернутьПравило(имя, план, О.разобрать(КонечныйВвод.определение(правило)))
  func поле(_ текст: String, _ ключ: String) throws -> String {
    guard let значение = try О.фрагментыJSON(текст.utf8)[ключ] else { throw CocoaError(.fileReadCorruptFile) }
    return значение.trimmingCharacters(in: CharacterSet(charactersIn: " \t\r\n"))
  }
  let определение = String(decoding: выпуск, as: UTF8.self)
  let граф = try поле(поле(поле(поле(определение, "шаги"), "0"), "аргументы"), "граф")
  let примеры = try поле(String(decoding: план, as: UTF8.self), "cases")
  let ряд = try О.фрагментыJSON(примеры.utf8)
  guard примеры.first == "[", !ряд.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
  func строка(_ json: String) -> String {
    String(decoding: json.utf8.filter { $0 != 9 && $0 != 10 && $0 != 13 }, as: UTF8.self)
  }
  var строки = [строка(определение), строка(граф)]
  for i in 0..<ряд.count {
    guard let пример = ряд[String(i)] else { throw CocoaError(.fileReadCorruptFile) }
    let ожидание = try О.компактноеЗначениеJSON(Data(поле(пример, "ожидание").utf8))
    строки.append(try строка(поле(пример, "вход")) + "\t" + String(decoding: ожидание, as: UTF8.self))
  }
  print(строки.joined(separator: "\n"))
}

@main
struct FUMStructuringOperatorMemoryProbe {
  static func main() async {
    do {
      let arguments = Array(CommandLine.arguments.dropFirst())
      if arguments.first == "суффикс-nfc", arguments.count == 2 {
        let снимок = try Data(contentsOf: URL(fileURLWithPath: arguments[1]))
        let разделы = try ПрофильГрафемFUMA.разделыNFC(снимок)
        try FileHandle.standardOutput.write(contentsOf: Data(разделы.суффикс.utf8))
        return
      }
      if arguments.first == "эталоны-гостя", arguments.count == 3 {
        try эталоныГостя(arguments[1], arguments[2])
        return
      }
      if arguments.first == "открыть-страницу-образа" {
        try ПереносимаяСтраница.выполнить(arguments)
        return
      }

      if arguments.first == "оценить-расход-адресов" {
        let числа = arguments.dropFirst().compactMap { UInt64($0) }
        guard arguments.count == 6, числа.count == 5, числа[3] > 0 else {
          throw ЛогическийАдресFUMOS.Отказ.неверноеОкноРасхода
        }
        let (запас, переполнение) = числа[3].multipliedReportingOverflow(by: числа[4])
        guard !переполнение else { throw ЛогическийАдресFUMOS.Отказ.неверноеОкноРасхода }
        let прежняя = ЛогическийАдресFUMOS(смещение: числа[0])
        let текущая = ЛогическийАдресFUMOS(смещение: числа[1])
        print(try прежняя.оценитьРасход(до: текущая, тиков: числа[2], запасТиков: запас).rawValue)
        return
      }
      if arguments.first == "восстановить-логическую-страницу" {
        try ВосстановлениеСтраницы.выполнитьЛогическийАдрес(arguments)
        return
      }
      if let команда = arguments.first,
         ["восстановить-страницу", "восстановить-страницу-из-каталога"].contains(команда) {
        try ВосстановлениеСтраницы.выполнить(arguments)
        return
      }
      if let команда = arguments.first,
         ["проекция-индекса-apple-vm", "полный-индекс-apple-vm"].contains(команда) {
        try ВосстановлениеСтраницы.вывестиИндексAppleVM(arguments)
        return
      }
      if arguments.first == "дописать-каталог-страниц" {
        try ВосстановлениеСтраницы.дописатьКаталог(arguments)
        return
      }
      if let команда = arguments.first, ["экспорт-ttf", "экспорт-редакции-ttf"].contains(команда) {
        try ВыпускTrueType.выполнить(arguments)
        return
      }
      if arguments.first == "происхождение-sfnt" {
        guard arguments.count == 1 else { throw CocoaError(.fileReadInvalidFileName) }
        let данные = try КонечныйВвод.прочитатьШрифт(.standardInput)
        do {
          try вывестиОтчёт(ОператорРазбораSFNT.выполнитьСПроисхождением(Array(данные)))
        } catch let отказ as ДиагностикаКаталогаSFNT {
          try FileHandle.standardError.write(contentsOf: байтыОтчёта(отказ))
          exit(EXIT_FAILURE)
        }
        return
      }
      if arguments.first == "происхождение-глифа-sfnt" {
        let профилировать = arguments.count == 3 && arguments[2] == "--профиль"
        guard arguments.count == 2 || профилировать,
              arguments[1].unicodeScalars.count == 1,
              let символ = arguments[1].unicodeScalars.first else { throw CocoaError(.fileReadInvalidFileName) }
        var замеры: [ЗамерИсполнения] = []
        defer {
          for замер in замеры {
            if let данные = try? каноническиеДанные(замер) {
              FileHandle.standardError.write(данные + Data([10]))
            }
          }
        }
        let начало = DispatchTime.now().uptimeNanoseconds
        let данные = try КонечныйВвод.прочитатьШрифт(.standardInput)
        let байты = Array(данные)
        let профиль: ((ЗамерИсполнения) -> Void)? = профилировать ? { замеры.append($0) } : nil
        профиль?(.init(стадия: "загрузка-шрифта", наносекунды: DispatchTime.now().uptimeNanoseconds - начало,
          исход: "успешно"))
        let отчёт = try КонтурыSFNT.прочитатьСПроисхождением(байты, скаляр: символ, профиль: профиль)
        let началоКодирования = DispatchTime.now().uptimeNanoseconds
        let вывод = try байтыОтчёта(отчёт)
        профиль?(.init(стадия: "кодирование-отчёта",
          наносекунды: DispatchTime.now().uptimeNanoseconds - началоКодирования, исход: "успешно"))
        try FileHandle.standardOutput.write(contentsOf: вывод)
        return
      }
      if arguments.first == "перенос-страницы" {
        try ФайловыйПеренос.выполнить(arguments)
        return
      }
      #if canImport(Metal) && canImport(CoreGraphics) && canImport(ImageIO)
      if arguments.first == "текстовый-профиль-часов" {
        try показатьПодписьЧасов(arguments)
        return
      }
      if arguments.first == "металл-шрифта" {
        try металл(arguments)
        return
      }
      #endif
      #if canImport(CoreGraphics) && canImport(ImageIO) && !FUMA_ONLY_METAL
      if arguments.first == "контуры-шрифта" {
        guard arguments.count == 5 else { throw CocoaError(.fileReadInvalidFileName) }
        let метрики = try ОпределениеОператора.разобрать(КонечныйВвод.определение(arguments[2]))
        let контур = try ОпределениеОператора.разобрать(КонечныйВвод.определение(arguments[3]))
        try образецШрифта(arguments[1], arguments[4], графы: (метрики, контур))
        return
      }
      #endif
      #if canImport(CoreText) && !FUMA_NO_CORETEXT && !FUMA_ONLY_METAL
      if arguments.first == "контроль-шрифта" {
        guard arguments.count == 3 else { throw CocoaError(.fileReadInvalidFileName) }
        try образецШрифта(arguments[1], arguments[2])
        return
      }
      #endif
      if arguments == ["операции-json"] {
        try вывестиОтчёт(ГрафJSON.именаОпераций)
        return
      }
      let проверять = arguments.first == "проверить-со-снимком"
      if проверять || arguments.first == "исполнить-со-снимком" {
        guard arguments.count >= (проверять ? 4 : 3) else { throw CocoaError(.fileReadInvalidFileName) }
        let сДанными = arguments[arguments.count - 2] == "--с-данными"
        let пути = arguments.dropFirst(проверять ? 2 : 1).dropLast(сДанными ? 2 : 0)
        let ответ = try КонечныйВвод.исполнитьСоСнимком(
          .standardInput, пути: Array(пути), проверка: проверять ? arguments[1] : nil
        ) {
          guard сДанными else { return nil }
          let файл = try FileHandle(forReadingFrom: URL(fileURLWithPath: arguments[arguments.count - 1]))
          defer { try? файл.close() }
          return try КонечныйВвод.прочитать(файл, предел: 262_144)
        }
        try FileHandle.standardOutput.write(contentsOf: Data((ответ + "\n").utf8))
        return
      }
      if let команда = arguments.first, ["исполнить-блоки", "исполнить-серию", "исполнить-сеанс"].contains(команда) {
        guard arguments.count == 4, let начало = Int(arguments[2]), let конец = Int(arguments[3]),
              начало != конец else { throw CocoaError(.fileReadInvalidFileName) }
        try исполнитьБлоки(arguments[1], начало: начало, конец: конец, серия: команда != "исполнить-блоки", сеанс: команда == "исполнить-сеанс")
        return
      }
      if arguments.first == "сохранить-запрос", arguments.count == 2 {
        let ввод = try КонечныйВвод.прочитать(.standardInput, предел: 504)
        let ключ = try АрхивЗапросовFUMA.сохранить(ввод, в: URL(fileURLWithPath: arguments[1]))
        print(ключ)
        return
      }
      if arguments.first == "прочитать-запрос", arguments.count == 3 {
        let данные = try АрхивЗапросовFUMA.прочитать(arguments[2], из: URL(fileURLWithPath: arguments[1]))
        try FileHandle.standardOutput.write(contentsOf: данные)
        return
      }
      if let команда = arguments.first, ["сохранить-вызов", "прочитать-вызов"].contains(команда) {
        guard arguments.count == 3 else { throw CocoaError(.fileReadInvalidFileName) }
        let правило = try ОпределениеОператора.разобрать(Data(contentsOf: URL(fileURLWithPath: arguments[1])))
        let память = try ПамятьВызововFUMA(проверка: правило)
        let файл = URL(fileURLWithPath: arguments[2])
        let ввод = try КонечныйВвод.прочитать(.standardInput, предел: ПределыИсполнения().байтовВхода)
        if команда == "сохранить-вызов" {
          guard let текст = String(data: ввод, encoding: .utf8) else { throw CocoaError(.fileReadInapplicableStringEncoding) }
          let адрес = try await память.добавить(текст)
          try await память.сохранить(адрес, в: файл)
          try вывестиОтчёт(адрес)
        } else {
          let адрес = try JSONDecoder().decode(ПамятьВызововFUMA.Адрес.self, from: ввод)
          try await память.восстановить(адрес, из: файл)
          print(try await память.прочитать(адрес))
        }
        return
      }
      if arguments.first == "материалы-ветви" {
        try материалыВетви(arguments)
        return
      }
      if arguments.first == "метка-пути" {
        try меткаПути(arguments)
        return
      }
      if arguments.first == "восстановить-вызовы" {
        try восстановитьВызовы(arguments)
        return
      }
      if arguments.first == "перевести-вызовы" {
        guard arguments.count == 2 else { throw CocoaError(.fileReadInvalidFileName) }
        let текст = try ПереводГрафаВSwift.переводВызовов(КонечныйВвод.определение(arguments[1]), правило: правилоПроверки)
        try FileHandle.standardOutput.write(contentsOf: Data(текст.utf8))
        return
      }
      if arguments.first == "исполнить-свёртку-по-ссылкам", arguments.count >= 2 {
        let части = arguments.dropFirst(2).prefix { $0 != "--входы" }
        let серия = arguments[части.endIndex...]
        guard серия.count != 1 else { throw CocoaError(.fileReadInvalidFileName) }
        let пакет = try ОпределениеОператора.прочитатьПакет(arguments[1],
          части: Array(части), правило: правилоПроверки)
        func исполнитьВход(_ поток: FileHandle) throws {
          let вход = try КонечныйВвод.прочитать(поток, предел: 262_144)
          guard let текст = String(data: вход, encoding: .utf8) else { throw CocoaError(.fileReadInapplicableStringEncoding) }
          try вывестиНаблюдение(AutomationExecutor.выполнить(пакет, вход: .текст(текст)))
        }
        if серия.isEmpty { try исполнитьВход(.standardInput) }
        for путь in серия.dropFirst() {
          let файл = try FileHandle(forReadingFrom: URL(fileURLWithPath: путь))
          defer { try? файл.close() }
          try исполнитьВход(файл)
        }
        return
      }
      let назначения: [String: ПотокВызовов.Назначение] = [
        "исполнить": .общий, "исполнить-свёртку": .свёртка,
        "исполнить-место-свёртки": .местоСвёртки,
        "исполнить-корень-экстремума": .кореньЭкстремума
      ]
      if let команда = arguments.first, let назначение = назначения[команда] {
        let сПередачами = arguments.count == 7 && arguments[5] == "--места-с-передачами"
        if arguments.count == 7, let режим = ПотокВызовов.Режим(rawValue: сПередачами ? ПотокВызовов.Режим.места.rawValue : arguments[5]) {
          let поток = try ПотокВызовов(режим, наблюдатель: КонечныйВвод.определение(arguments[6]))
          try исполнить(Array(arguments[1...4]), назначение: назначение, поток: поток,
            передачи: сПередачами ? FileHandle(fileDescriptor: 4, closeOnDealloc: false) : nil)
          return
        }
        try исполнить(Array(arguments.dropFirst()), назначение: назначение)
        return
      }
      if arguments.first == "повторить-с-сечением" {
        guard arguments.count == 2 else { throw CocoaError(.fileReadInvalidFileName) }
        let запись = try ВоспроизводимыйГраф.открыть(URL(fileURLWithPath: arguments[1]))
        try вывестиОтчёт(запись.повторитьССечением())
        return
      }
      if arguments.first == "сравнить-графы" {
        guard arguments.count == 3 else { throw CocoaError(.fileReadInvalidFileName) }
        let запись = try ВоспроизводимыйГраф.открыть(URL(fileURLWithPath: arguments[1]))
        let кандидат = try ВоспроизводимыйГраф(КонечныйВвод.определение(arguments[2]))
        try вывестиОтчёт(запись.сравнить(с: кандидат))
        return
      }
      if arguments.first == "сравнить-с-доступным-сечением" {
        guard arguments.count == 3 else { throw CocoaError(.fileReadInvalidFileName) }
        let запись = try ВоспроизводимыйГраф.открыть(URL(fileURLWithPath: arguments[1]))
        let кандидат = try ВоспроизводимыйГраф(КонечныйВвод.определение(arguments[2]))
        try вывестиОтчёт(запись.сравнитьСДоступнымСечением(с: кандидат))
        return
      }
      if arguments.first == "предпросмотр-утраты" {
        var параметры = arguments.dropFirst()
        func снятьФлаг(_ префикс: String) -> String? {
          guard let флаг = параметры.first, флаг.hasPrefix(префикс) else { return nil }
          параметры = параметры.dropFirst()
          return String(флаг.dropFirst(префикс.count))
        }
        let отпечаток = снятьФлаг("--отпечаток=")
        let отпечатокОтчёта = снятьФлаг("--сверить-отчёт=")
        let выпуск = снятьФлаг("--выпустить=")
        guard (2...18).contains(параметры.count) else { throw CocoaError(.fileReadInvalidFileName) }
        if выпуск != nil, отпечаток == nil || отпечатокОтчёта == nil || параметры.count < 3 {
          throw OperatorMemoryError.invalidFixture("Для выпуска нужны оба отпечатка и граф остатка первым кандидатом")
        }
        let начало = параметры.startIndex
        let запись = try ВоспроизводимыйГраф.открыть(
          URL(fileURLWithPath: параметры[начало]), отпечаток: отпечаток)
        let поля = try JSONDecoder().decode([String].self, from: КонечныйВвод.определение(параметры[начало + 1]))
        let кандидаты = try параметры.dropFirst(2).map { try ВоспроизводимыйГраф(КонечныйВвод.определение($0)) }
        let отчёт = try запись.предпросмотрУтраты(поля, кандидаты: кандидаты)
        let байты = try байтыОтчёта(отчёт)
        if let отпечатокОтчёта, sha256Digest(байты) != отпечатокОтчёта {
          let отказ = ["код": "отпечаток-отчёта", "пояснение": "Предпросмотр утраты не совпал с ожидаемым SHA-256"]
          try FileHandle.standardError.write(contentsOf: каноническиеДанные(отказ) + Data([10]))
          exit(EXIT_FAILURE)
        }
        if let выпуск, let графОстатка = кандидаты.first {
          try запись.выпуститьОстаток(исключая: поля, под: графОстатка, в: URL(fileURLWithPath: выпуск))
        }
        try FileHandle.standardOutput.write(contentsOf: байты)
        return
      }
      if arguments.first == "повторить-параллельно" {
        guard arguments.count == 2 else {
          throw OperatorMemoryError.invalidFixture("Нужен один путь к подтверждённой записи")
        }
        let запись = try ВоспроизводимыйГраф.открыть(URL(fileURLWithPath: arguments[1]))
        print(try await запись.граф.исполнитьПараллельно(запись))
        return
      }
      let suite = try ScenarioFixtureLoader.loadBundledSuite()
      switch arguments.first {
      case nil:
        let reports = try StructuringOperatorEngine().runAll(in: suite)
        try printCanonical(reports)
        if reports.contains(where: { !$0.passed }) { exit(EXIT_FAILURE) }
      case "--list":
        for scenario in suite.scenarios {
          print("\(scenario.id)\t\(scenario.description)")
        }
      case "fixture":
        guard arguments.count == 2 else {
          throw OperatorMemoryError.invalidFixture("fixture requires one scenario id")
        }
        let report = try StructuringOperatorEngine().run(
          scenarioID: arguments[1],
          in: suite
        )
        try printCanonical(report)
        if !report.passed { exit(EXIT_FAILURE) }
      case "--help", "-h":
        print(
          """
          Usage:
            FUMStructuringOperatorMemoryProbe
            FUMStructuringOperatorMemoryProbe --list
            FUMStructuringOperatorMemoryProbe fixture <scenario-id>
            FUMStructuringOperatorMemoryProbe --help
            FUMStructuringOperatorMemoryProbe операции-json
            FUMStructuringOperatorMemoryProbe суффикс-nfc <таблицы.json>
            FUMStructuringOperatorMemoryProbe эталоны-гостя <план.fuma> <развернуть-правило.fuma>
            FUMStructuringOperatorMemoryProbe экспорт-ttf <графы> <sha256:снимок> <sha256:графы> <новый.ttf> < снимок.json
            FUMStructuringOperatorMemoryProbe экспорт-редакции-ttf <графы> <sha256:архив> <sha256:графы> <новый.ttf> <sha256:редакция> < архив.json
            FUMStructuringOperatorMemoryProbe происхождение-sfnt < шрифт.ttf
            FUMStructuringOperatorMemoryProbe происхождение-глифа-sfnt <скаляр> [--профиль] < шрифт.ttf
            FUMStructuringOperatorMemoryProbe сохранить-запрос <каталог> < запрос.json
            FUMStructuringOperatorMemoryProbe прочитать-запрос <каталог> <отпечаток>
            FUMStructuringOperatorMemoryProbe сохранить-вызов <правило> <новый файл> < запись.json
            FUMStructuringOperatorMemoryProbe прочитать-вызов <правило> <файл> < адрес.json
            FUMStructuringOperatorMemoryProbe исполнить-со-снимком <первый граф> [промежуточные графы…] <последний граф> [--с-данными файл.json] < вход.json
            FUMStructuringOperatorMemoryProbe исполнить-блоки|исполнить-серию|исполнить-сеанс <определение> <начало> <конец>
            FUMStructuringOperatorMemoryProbe исполнить --определение <JSON> --вход байты|текст|скаляры [--профиль]
            FUMStructuringOperatorMemoryProbe исполнить --определение <JSON> --вход текст --граница-вызовов <граф FUMA> 3>ходы.jsonl
            FUMStructuringOperatorMemoryProbe исполнить --определение <JSON> --вход текст --версия-вызовов <граф FUMA> 3>версии.jsonl
            FUMStructuringOperatorMemoryProbe исполнить --определение <JSON> --вход текст --источники-вызовов <граф FUMA> 3>источники.jsonl
            FUMStructuringOperatorMemoryProbe исполнить --определение <JSON> --вход текст --происхождение|--дерево-источников|--места-вызовов <граф FUMA> 3>происхождение.jsonl
            FUMStructuringOperatorMemoryProbe исполнить --определение <JSON> --вход текст --места-с-входом <граф FUMA> 3>история 4>вход
            FUMStructuringOperatorMemoryProbe исполнить --определение <JSON> --вход текст --места-с-ответом <граф FUMA> 3>история 4>вход 5>ответ
            FUMStructuringOperatorMemoryProbe исполнить-свёртку-по-ссылкам <корень> <часть> ...
            FUMStructuringOperatorMemoryProbe исполнить-свёртку --определение <JSON> --вход текст --места-с-передачами <граф FUMA> 3>история 4>передачи
            FUMStructuringOperatorMemoryProbe (исполнить-место-свёртки|исполнить-корень-экстремума) --определение <JSON> --вход текст
            FUMStructuringOperatorMemoryProbe перевести-вызовы <определение> >main.swift
            FUMStructuringOperatorMemoryProbe материалы-ветви сохранить|сверить <графы> <архив> <владелец> <закрытый каталог>
              При сохранении добавить <начало> <выпуск> <наблюдатель> <эталон> <пример> <диск> <след>
            FUMStructuringOperatorMemoryProbe материалы-ветви связать-ответ <графы> <архив> <владелец> <закрытый каталог> <ответ запуска>
            FUMStructuringOperatorMemoryProbe материалы-ветви по-ответу <графы> <архив> <связанный ответ> <закрытый каталог>
            FUMStructuringOperatorMemoryProbe материалы-ветви по-результату <графы> <архив> <ответ ветви> <закрытый каталог>
            FUMStructuringOperatorMemoryProbe материалы-ветви по-метке <графы> <архив> <квитанция> <закрытый каталог> <стенд>
            FUMStructuringOperatorMemoryProbe метка-пути шаг|повтор <графы> <программа> <пример> <начало> <архив> <владелец> <стенд>
              Для шага требуется ветвь со свидетельством входа
            FUMStructuringOperatorMemoryProbe восстановить-вызовы <граф сверки> <граф чтения> <начало> <эталон> <происхождение.jsonl
            FUMStructuringOperatorMemoryProbe восстановить-вызовы <граф сверки> <граф чтения> <начало с SHA-256 эталона> <эталон.jsonl> --строки-эталона <происхождение.jsonl
              [--граница <граф допуска> <архив> [<доверенный адрес> [--с-байта <смещение хвоста>]]]
              Вместо адреса при создании ветви — --начать-ветвь <граф выбора> <закрытый каталог>
              Для продолжения — --ветвь <граф выбора> <закрытый каталог> [--с-байта <смещение хвоста>]
              Для связи с FMR3 после параметров ветви — --связать-гостя <граф связи>
              При создании связанной ветви добавить --порции-мест <граф мест> <диск> <UUID> <пример> <граф порций>
              Для запуска с адресом входа после параметров гостя — --сверить-вход <граф> <свидетельство>
            FUMStructuringOperatorMemoryProbe повторить-параллельно <файл-записи>
            FUMStructuringOperatorMemoryProbe сравнить-графы <файл-записи> <граф-кандидат.json>
            FUMStructuringOperatorMemoryProbe сравнить-с-доступным-сечением <файл-записи> <граф-кандидат.json>
            FUMStructuringOperatorMemoryProbe предпросмотр-утраты [--отпечаток=sha256:…] [--сверить-отчёт=sha256:…] [--выпустить=путь] <файл-записи> <список-полей.json> [графы-кандидаты.json ...]
            FUMStructuringOperatorMemoryProbe повторить-с-сечением <файл-записи> (выводит весь сохранённый вход)

          The default run is local, deterministic, fixture-only, and performs no external effects.
          Чистое исполнение читает отдельный конечный stdin. Результат JSON — stdout;
          при --профиль длительности стадий JSONL — stderr. Ошибка не выдаёт частичный результат.
          """)
      default:
        throw OperatorMemoryError.invalidFixture("unknown command")
      }
    } catch let отказ as ДиагностикаТаблицSFNT {
      if let данные = try? байтыОтчёта(отказ) { FileHandle.standardError.write(данные) }
      exit(EXIT_FAILURE)
    } catch let отказ as ДиагностикаКаталогаSFNT {
      if let данные = try? байтыОтчёта(отказ) { FileHandle.standardError.write(данные) }
      exit(EXIT_FAILURE)
    } catch let отказ as ОшибкаИсполнения {
      if let данные = try? каноническиеДанные(отказ) {
        FileHandle.standardError.write(данные + Data("\n".utf8))
      }
      exit(EXIT_FAILURE)
    } catch {
      FileHandle.standardError.write(Data("error: \(error)\n".utf8))
      exit(EXIT_FAILURE)
    }
  }

  // Переходы задаёт граф. Адаптер переносит состояние между записями JSONL.
  private struct ПереходБлока: Decodable {
    let состояние: Int
    init(from decoder: Decoder) throws {
      var поля = try decoder.unkeyedContainer()
      состояние = try поля.decode(Int.self)
      guard (try поля.decode([String].self)).count <= 1, поля.isAtEnd else {
        throw CocoaError(.fileReadCorruptFile)
      }
    }
  }

  private static func исполнитьБлоки(_ путь: String, начало: Int, конец: Int, серия: Bool, сеанс: Bool) throws {
    let граф = try ОпределениеОператора.разобрать(КонечныйВвод.определение(путь))
    let программа = try ПодготовленныйГрафJSON(граф)
    let предел = 1_048_576
    if !сеанс {
      let поток = try КонечныйВвод.прочитать(.standardInput, предел: предел)
      try обработать(поток, граф: граф, программа: программа, начало: начало, конец: конец, серия: серия)
      return
    }
    // Отдельная строка true завершает серию. Данные могут прийти частями.
    var буфер = Data()
    let граница = Data("\ntrue\n".utf8)
    while true {
      let часть = FileHandle.standardInput.availableData
      if часть.isEmpty { break }
      for байт in часть {
        буфер.append(байт)
        guard буфер.count <= предел + 5 else { throw CocoaError(.fileReadCorruptFile) }
        if байт == 10 && буфер.suffix(граница.count).elementsEqual(граница) {
          буфер.removeLast(5)
          try обработать(буфер, граф: граф, программа: программа, начало: начало, конец: конец, серия: true)
          буфер.removeAll(keepingCapacity: true)
        }
      }
    }
    guard буфер.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
  }

  private static func обработать(_ поток: Data, граф: ОпределениеОператора, программа: ПодготовленныйГрафJSON?,
      начало: Int, конец: Int, серия: Bool) throws {
    guard поток.isEmpty || поток.last == 10 else { throw CocoaError(.fileReadCorruptFile) }
    var состояние = начало
    var ответ = "[\(начало),[]]"
    let разбор = JSONDecoder()
    var записи = поток.split(separator: UInt8(10), omittingEmptySubsequences: false).dropLast()
    var остаток = 1
    var вывод = Data()
    if серия {
      guard let первая = записи.popFirst(), let число = Int(String(decoding: первая, as: UTF8.self)),
            (1...1024).contains(число) else { throw CocoaError(.fileReadCorruptFile) }
      остаток = число
    }
    for блок in записи {
      guard остаток > 0 else { throw CocoaError(.fileReadCorruptFile) }
      if серия && блок.elementsEqual("null".utf8) {
        вывод.append(contentsOf: (ответ + "\n").utf8)
        остаток -= 1
        состояние = начало
        ответ = "[\(начало),[]]"
        continue
      }
      guard блок.count <= 262_144, let строка = String(data: блок, encoding: .utf8),
            case let пары = try разбор.decode([[String]].self, from: блок),
            пары.count <= 65, пары.allSatisfy({ $0.count == 2 }) else {
        throw CocoaError(.fileReadCorruptFile)
      }
      if состояние == конец { continue }
      let вход = "[\(состояние),\(строка)]"
      let текст = try граф.ответГрафа(программа, вход: вход)
      состояние = try разбор.decode(ПереходБлока.self, from: Data(текст.utf8)).состояние
      ответ = текст
    }
    if серия {
      guard остаток == 0 else { throw CocoaError(.fileReadCorruptFile) }
    } else {
      вывод.append(contentsOf: (ответ + "\n").utf8)
    }
    try FileHandle.standardOutput.write(contentsOf: вывод)
  }

  private static func правилоПроверки(_ имя: String) throws -> Data {
    guard let url = Bundle.module.resourceURL?.appendingPathComponent(имя + ".fuma") else {
      throw CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: имя])
    }
    return try Data(contentsOf: url)
  }

  static func проверенноеОпределение(_ данные: Data) throws -> ОпределениеОператора {
    try ПотокВызовов.проверенноеОпределение(данные, правило: правилоПроверки)
  }

  private static func исполнить(_ аргументы: [String], назначение: ПотокВызовов.Назначение, поток: ПотокВызовов? = nil,
                                передачи: FileHandle? = nil) throws {
    let параметры = try ПараметрыИсполнения.разобрать(аргументы)
    let начало = DispatchTime.now().uptimeNanoseconds
    let данные = try КонечныйВвод.определение(параметры.путьОпределения)
    let входныеДанные = try КонечныйВвод.прочитать(.standardInput, предел: 262_144)
    var замеры = [ЗамерИсполнения]()
    // Отдельный замер загрузки не включает проверку определения и исполнение.
    let длительностьЗагрузки = DispatchTime.now().uptimeNanoseconds - начало
    if параметры.профиль {
      let запись = ЗамерИсполнения(
        стадия: "загрузка", наносекунды: длительностьЗагрузки, исход: "успешно")
      FileHandle.standardError.write(try каноническиеДанные(запись) + Data("\n".utf8))
    }
    if let поток {
      let наблюдение = try поток.выполнить(данные, вход: параметры.значение(входныеДанные),
        канал: FileHandle(fileDescriptor: 3, closeOnDealloc: false), передачи: передачи, назначение: назначение, правило: правилоПроверки)
      try FileHandle.standardOutput.write(contentsOf: каноническиеДанные(наблюдение) + Data([10]))
      return
    }
    let началоРазбора = DispatchTime.now().uptimeNanoseconds
    let определение = try ПотокВызовов.проверенноеОпределение(данные, назначение: назначение, правило: правилоПроверки)
    let вход = try параметры.значение(входныеДанные)
    if параметры.профиль {
      let запись = ЗамерИсполнения(
        стадия: "разбор",
        наносекунды: DispatchTime.now().uptimeNanoseconds - началоРазбора,
        исход: "успешно")
      FileHandle.standardError.write(try каноническиеДанные(запись) + Data("\n".utf8))
    }
    defer {
      if параметры.профиль {
        for замер in замеры {
          if let данные = try? каноническиеДанные(замер) {
            FileHandle.standardError.write(данные + Data("\n".utf8))
          }
        }
      }
    }
    let наблюдение = try AutomationExecutor.выполнить(определение, вход: вход) { замеры.append($0) }
    try вывестиНаблюдение(наблюдение)
  }

  private static func вывестиНаблюдение(_ наблюдение: some Encodable) throws {
    try FileHandle.standardOutput.write(contentsOf: каноническиеДанные(наблюдение) + Data([10]))
  }

  private static func printCanonical<T: Encodable>(_ value: T) throws {
    let data = try canonicalJSONData(value)
    FileHandle.standardOutput.write(data)
    FileHandle.standardOutput.write(Data("\n".utf8))
  }
}

private func вывестиОтчёт(_ отчёт: some Encodable) throws {
  try FileHandle.standardOutput.write(contentsOf: байтыОтчёта(отчёт))
}

private func байтыОтчёта(_ отчёт: some Encodable) throws -> Data {
  let кодировщик = JSONEncoder()
  кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
  return try кодировщик.encode(отчёт) + Data([10])
}
