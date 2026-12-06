@_extern(c, "fuma_guest_workspace")
private func настроитьПамять(_ начало: UnsafeMutableRawPointer, _ размер: Int)

@_cdecl("fuma_guest_initialize")
public func подготовитьГостя(_ память: UnsafeMutableRawPointer, _ размер: Int) -> Int {
  настроитьПамять(память, размер)
  return ГрафJSON.арности.count
}

// В a0 возвращаются статус в старшем слове и длина вывода в младшем.
@_cdecl("fuma_guest_evaluate")
public func вычислитьВГосте(
  _ граф: UnsafePointer<UInt8>, _ размерГрафа: Int,
  _ вход: UnsafePointer<UInt8>, _ размерВхода: Int,
  _ память: UnsafeMutableRawPointer, _ размерПамяти: Int,
  _ выход: UnsafeMutablePointer<UInt8>, _ ёмкость: Int
) -> UInt64 {
  guard размерГрафа >= 0, размерВхода >= 0, размерПамяти > 0, ёмкость >= 0 else {
    return 2 << 32
  }
  настроитьПамять(память, размерПамяти)
  let буфер = UnsafeMutableBufferPointer(start: выход, count: ёмкость)
  do throws(ОшибкаИсполнения) {
    var разбор = try РазборОпределения(UnsafeBufferPointer(start: граф, count: размерГрафа))
    let программа = try ГрафJSON(разбор.разобрать())
    let пределы = ПределыИсполнения()
    guard размерВхода <= пределы.байтовВхода else {
      throw ОшибкаИсполнения("предел-входа", "Превышен размер отдельного входа")
    }
    let байтыВхода = UnsafeBufferPointer(start: вход, count: размерВхода)
    let текст = String(decoding: байтыВхода, as: UTF8.self)
    guard текст.utf8.elementsEqual(байтыВхода) else {
      throw ОшибкаИсполнения("схема", "Вход должен быть строгим UTF-8")
    }
    var счётчик = СчётчикОпераций(предел: пределы.операций)
    try счётчик.операция()
    let ответ = try программа.вычислить(
      текст, пределБайтов: пределы.байтовРезультата,
      операция: { () throws(ОшибкаИсполнения) in try счётчик.операция() })
    return записатьОтвет(ответ, статус: 0, в: буфер)
  } catch {
    return записатьОтвет(error.код, статус: 1, в: буфер)
  }
}

private func записатьОтвет(_ текст: String, статус: UInt64, в выход: UnsafeMutableBufferPointer<UInt8>) -> UInt64 {
  let байты = текст.utf8
  guard байты.count <= выход.count, let длина = UInt32(exactly: байты.count) else { return 2 << 32 }
  for (индекс, байт) in байты.enumerated() { выход[индекс] = байт }
  return статус << 32 | UInt64(длина)
}
