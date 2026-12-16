// Адаптер дискового окна на четыре страницы и журнала снимков.
@_cdecl("fuma_guest_load_program")
public func загрузитьПрограммуГостя(
  _ правило: UnsafePointer<UInt8>, _ размер: Int, _ диск: UnsafePointer<UInt8>,
  _ память: UnsafeMutableRawPointer, _ доступно: Int, _ выход: UnsafeMutablePointer<UInt8>,
  _ предыдущий: UnsafePointer<UInt8>
) -> UInt64 {
  let отказ: UInt64 = 2 << 32
  let страница = 4096
  guard доступно >= 6 * страница, диск[0] == 91, диск[1] == 52, диск[2] == 44 else { return отказ }
  var конец = 3
  var длина = 0
  while конец < 9 && диск[конец] >= 48 && диск[конец] <= 57 {
    длина = длина * 10 + Int(диск[конец] - 48)
    конец += 1
  }
  guard диск[конец] == 93, длина > 0, длина <= 4 * страница else { return отказ }
  let база = (Int(bitPattern: память) + доступно - 4 * страница) & ~(страница - 1)
  let рабочая = база - Int(bitPattern: память)
  guard вычислитьВГосте(правило, размер, диск, конец + 1, память, рабочая, выход, 1) == 1,
        (48...51).contains(выход[0]) else { return отказ }
  var число = 1
  if выход[0] != 48 {
    let начало = рабочая + Int(выход[0] - 48) * страница
    guard длина < рабочая + 4 * страница - начало else { return отказ }
    let адрес = память.advanced(by: начало).assumingMemoryBound(to: UInt8.self)
    for i in 0..<длина {
      guard адрес[i] == 0 else { return отказ }
    }
    адрес.initialize(from: диск + страница, count: длина)
    выход[1] = 58
    let ответ = вычислитьВГосте(адрес, длина, диск + 1, 1, память, рабочая, выход + 2, 502)
    guard ответ > 0, ответ <= 502 else { return отказ }
    число = 2 + Int(ответ)
  }
  if предыдущий != диск + 512 {
    guard UnsafeRawPointer(предыдущий).loadUnaligned(as: UInt64.self) == UInt64(число) else { return отказ }
    for i in 0..<число where предыдущий[i + 8] != выход[i] { return отказ }
  }
  return UInt64(число)
}
