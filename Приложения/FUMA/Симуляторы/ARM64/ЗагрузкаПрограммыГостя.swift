@_extern(c, "fuma_program_digest")
private func отпечаток(_ данные: UnsafePointer<UInt8>, _ размер: UInt32, _ результат: UnsafeMutablePointer<UInt8>) -> Int32

@_extern(c, "fuma_run_sum")
private func вызватьСумму(_ адрес: UnsafeMutablePointer<UInt8>, _ вход: UInt32) -> UInt32

// Адаптер дискового окна на четыре страницы и журнала снимков.
@_cdecl("fuma_guest_load_program")
public func загрузитьПрограммуГостя(
  _ правило: UnsafePointer<UInt8>, _ размер: Int, _ диск: UnsafePointer<UInt8>,
  _ память: UnsafeMutableRawPointer, _ доступно: Int, _ выход: UnsafeMutablePointer<UInt8>,
  _ предыдущий: UnsafePointer<UInt8>
) -> UInt64 {
  let отказ: UInt64 = 2 << 32
  let страница = 4096
  guard доступно >= 6 * страница, диск[0] == 91, (48...52).contains(диск[1]), диск[2] == 44 else { return отказ }
  let бюджет = Int(диск[1] - 48)
  var конец = 3
  var длина = 0
  while конец < 9 && диск[конец] >= 48 && диск[конец] <= 57 {
    длина = длина * 10 + Int(диск[конец] - 48)
    конец += 1
  }
  guard диск[конец] == 93, длина > 0, длина <= 4 * страница else { return отказ }
  let база = (Int(bitPattern: память) + доступно - 4 * страница) & ~(страница - 1)
  let рабочая = база - Int(bitPattern: память)
  var число = 1
  var назначение: UnsafeMutablePointer<UInt8>?
  let исполнение = диск[32] == 67
  let публикация = диск[32] == 66 || исполнение
  guard диск[32] == 0 || публикация else { return отказ }
  // Пакет ARM64 содержит длину первого графа, подготовку заявки и выдачу.
  guard размер > 4 else { return отказ }
  let первый = Int(UnsafeRawPointer(правило).loadUnaligned(as: UInt32.self))
  guard первый > 0, первый < размер - 4 else { return отказ }
  // Передаём ширину пары ADD/RET. Буферы вне сбрасываемой арены.
  for i in 0..<конец { выход[i] = диск[i] }
  выход[конец] = 44
  let ширинаПары = 2 * MemoryLayout<UInt32>.size
  выход[конец + 1] = 48 + UInt8(исполнение ? ширинаПары : 0)
  выход[конец + 2] = 93
  let заявка = вычислитьВГосте(правило + 4, первый, выход, конец + 3,
    память, рабочая, выход + 32, 32)
  guard заявка > 0, заявка <= 32,
        вычислитьВГосте(правило + 4 + первый, размер - 4 - первый,
          выход + 32, Int(заявка), память, рабочая, выход, 1) == 1,
        (48...51).contains(выход[0]) else { return отказ }
  if выход[0] != 48 {
    let начало = рабочая + Int(выход[0] - 48) * страница
    guard длина < рабочая + бюджет * страница - начало else { return отказ }
    let адрес = память.advanced(by: начало).assumingMemoryBound(to: UInt8.self)
    for i in 0..<длина {
      guard адрес[i] == 0 else { return отказ }
    }
    // Формат записи при успехе — страница, двоеточие, SHA-256, ответ.
    guard отпечаток(диск + страница, UInt32(длина), выход + 2) == 0 else { return отказ }
    выход[1] = 58
    if предыдущий != диск + 512 {
      for запись in [диск + 1024, предыдущий] {
        let размер = UnsafeRawPointer(запись).loadUnaligned(as: UInt64.self)
        if размер == 1 && запись[8] == 48 { return 3 << 32 }
        guard (35...504).contains(размер) else { return отказ }
        for i in 0..<34 where запись[8 + i] != выход[i] { return 3 << 32 }
      }
    }
    адрес.initialize(from: диск + страница, count: длина)
    // Вход строится вне рабочей памяти, которую сбрасывает интерпретатор.
    let предел = бюджет * страница
    let хвост = (начало - рабочая + длина + 8) & ~7
    var значение = публикация ? хвост : 4
    var позиция = 504
    repeat {
      позиция -= 1
      выход[позиция] = UInt8(значение % 10) + 48
      значение /= 10
    } while значение > 0
    let ответ = вычислитьВГосте(адрес, длина, выход + позиция, 504 - позиция,
      память, рабочая, выход + 34, позиция - 34)
    // Статус 1 вычислителя — ошибка графа. В ABI загрузчика ей
    // соответствует остановка без публикации (3). Сбой буфера (2)
    // остаётся внутренней ошибкой.
    if ответ >> 32 == 1 { return 3 << 32 }
    guard ответ > 0, ответ <= UInt64(позиция - 34) else { return отказ }
    число = 34 + Int(ответ)
    if публикация {
      do throws(ОшибкаИсполнения) {
        var разбор = try РазборОпределения(UnsafeBufferPointer(start: выход + 34, count: Int(ответ)))
        var удержание = УдержаниеКонтейнеровJSON()
        defer { удержание.освободить() }
        let пара = try разбор.разобрать(удержание: &удержание).массив()
        guard пара.count == 2 else { return отказ }
        let место = try пара[0].целое()
        let данные = try пара[1].массив()
        guard место >= хвост, место <= предел - 8, место % 8 == 0,
              данные.count == 8 else { return 3 << 32 }
        let цель = память.advanced(by: рабочая + место).assumingMemoryBound(to: UInt8.self)
        for i in 0..<8 {
          guard цель[i] == 0, let байт = UInt8(exactly: try данные[i].целое()) else { return отказ }
          выход[34 + i] = UInt8(truncatingIfNeeded: место >> (56 - 8 * i))
          выход[42 + i] = байт
        }
        if исполнение {
          // Единственная разрешённая форма ADD W0, W0, #imm12 и RET.
          let слова = UnsafeRawPointer(выход + 42).loadUnaligned(as: UInt64.self)
          guard место == хвост, слова & 0xffff_ffff_ffc0_03ff == 0xd65f_03c0_1100_0000 else { return 3 << 32 }
          let ожидается = UInt32((слова >> 10) & 4095) + 4
          UnsafeMutableRawPointer(выход + 50).storeBytes(of: ожидается.bigEndian, as: UInt32.self)
        }
        назначение = цель
        число = исполнение ? 54 : 50
      } catch { return отказ }
    }
  }
  if предыдущий != диск + 512 {
    guard UnsafeRawPointer(предыдущий).loadUnaligned(as: UInt64.self) == UInt64(число) else { return 3 << 32 }
    for i in 0..<число where предыдущий[i + 8] != выход[i] { return 3 << 32 }
  }
  if let назначение {
    назначение.initialize(from: выход + 42, count: 8)
    for i in 0..<8 { выход[42 + i] = назначение[i] }
    if исполнение {
      let результат = вызватьСумму(назначение, 4)
      guard результат.bigEndian == UnsafeRawPointer(выход + 50).loadUnaligned(as: UInt32.self) else { return отказ }
    }
  }
  return UInt64(число)
}
