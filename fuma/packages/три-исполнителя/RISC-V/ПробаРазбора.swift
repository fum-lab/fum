@_cdecl("fuma_swift_parser_probe")
public func пробаРазбора(_ вход: UnsafePointer<UInt8>, _ размер: Int) -> Int {
  do {
    var разбор = try РазборОпределения(UnsafeBufferPointer(start: вход, count: размер))
    var удержание = УдержаниеКонтейнеровJSON()
    defer { удержание.освободить() }
    let объект = try разбор.разобрать(удержание: &удержание).объект(["значение", "текст"])
    guard let текст = объект["текст"], try текст.строка() == "🌨",
          let число = объект["значение"] else { return -2 }
    return try число.целое()
  } catch {
    return error.код == "схема" ? -1 : -2
  }
}

@_cdecl("fuma_swift_graph_probe")
public func пробаГрафа(_ вход: UnsafePointer<UInt8>, _ размер: Int) -> Int {
  do {
    var разбор = try РазборОпределения(UnsafeBufferPointer(start: вход, count: размер))
    let владелец = try ВладелецВложенияJSON(чтение: &разбор)
    _ = try ГрафJSON(владелец.корень, владелец: владелец)
    return 0
  } catch {
    return error.код == "граф" ? -1 : -2
  }
}

@_cdecl("fuma_swift_json_roundtrip")
public func повторJSON(
  _ вход: UnsafePointer<UInt8>, _ размер: Int, _ выход: UnsafeMutablePointer<UInt8>, _ ёмкость: Int
) -> Int {
  do {
    var разбор = try РазборОпределения(UnsafeBufferPointer(start: вход, count: размер))
    var удержание = УдержаниеКонтейнеровJSON()
    defer { удержание.освободить() }
    let байты = байтыЗакрытогоJSON(try разбор.разобрать(удержание: &удержание))
    guard байты.count <= ёмкость else { return -3 }
    for (индекс, байт) in байты.enumerated() { выход[индекс] = байт }
    return байты.count
  } catch {
    return error.код == "схема" ? -1 : -2
  }
}
