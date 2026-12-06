@_cdecl("fuma_swift_parser_probe")
public func пробаРазбора(_ вход: UnsafePointer<UInt8>, _ размер: Int) -> Int {
  do {
    var разбор = try РазборОпределения(UnsafeBufferPointer(start: вход, count: размер))
    let объект = try разбор.разобрать().объект(["значение", "текст"])
    guard let текст = объект["текст"], try текст.строка() == "🌨",
          let число = объект["значение"] else { return -2 }
    return try число.целое()
  } catch {
    return error.код == "схема" ? -1 : -2
  }
}
