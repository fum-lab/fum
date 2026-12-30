// Транспорт отдельной проверки. Первые 64000 байт — результат, хвост — позиции и два буфера JSON.
// 0xfe, длины графа и запроса UInt16 LE, граф размещения, запрос, затем только маски.
// Запись 0xff, затем повторяются начало глифа UInt16 LE и 40 × 40 байт покрытия.
@_cdecl("fuma_guest_mask_test")
public func проверитьМаску(
  _ graph: UnsafePointer<UInt8>, _ size: Int, _ input: UnsafePointer<UInt8>, _ length: Int,
  _ workspace: UnsafeMutableRawPointer, _ capacity: Int, _ output: UnsafeMutablePointer<UInt8>, _ limit: Int
) -> UInt64 {
  guard length > 0, input[0] == 255 || input[0] == 254 else {
    return вычислитьВГосте(graph, size, input, length, workspace, capacity, output, limit)
  }
  let failure: UInt64 = 2 << 32
  guard limit >= 65536, length > 1 else { return failure }
  let positions = output + 64000
  let layout = input[0] == 254
  var offset = 1
  if layout {
    guard length >= 5 else { return failure }
    let program = Int(input[1]) + 256 * Int(input[2])
    let query = Int(input[3]) + 256 * Int(input[4])
    offset = 5 + program + query
    guard program > 0, query > 0, offset < length, (length - offset) % 1600 == 0 else { return failure }
    let count = (length - offset) / 1600
    guard count <= 128 else { return failure }
    let result = вычислитьВГосте(input + 5, program, input + 5 + program, query,
      workspace, capacity, output, 64000)
    guard result > 0, result <= 64000 else { return failure }
    // До сброса арены следующей операцией переносим только координаты.
    do {
      var parser = try РазборОпределения(UnsafeBufferPointer(start: output, count: Int(result)), входJSON: true)
      var удержание = УдержаниеКонтейнеровJSON()
      defer { удержание.освободить() }
      guard case .объект(let fields) = try parser.разобрать(удержание: &удержание),
            case .массив(let xs)? = fields["позиции"], xs.count == count + 1 else { return failure }
      for i in 0..<count {
        guard case .целое(let x) = xs[i], x >= 4, x <= 1564 else { return failure }
        positions[2*i] = UInt8(x & 255)
        positions[2*i+1] = UInt8(x >> 8)
      }
    } catch { return failure }
  } else if (length - 1) % 1602 != 0 { return failure }
  output.update(repeating: 0, count: 64000)
  let request = output + 64256, response = output + 65024
  var index = 0
  while offset < length {
    let point = layout ? UnsafePointer(positions + 2 * index) : input + offset
    let origin = Int(point[0]) + 256 * Int(point[1])
    if !layout { offset += 2 }
    guard origin >= 4, origin <= 1564 else { return failure }
    for y in 0..<40 {
      let start = y * 1600 + origin - 4
      // До 40 пар по десять байт и заголовок. Внутри вызова графа арена сбрасывается.
      var n = 0
      func byte(_ value: UInt8) { request[n] = value; n += 1 }
      func number(_ value: Int) {
        if value >= 1000 { byte(UInt8(48 + value / 1000)) }
        if value >= 100 { byte(UInt8(48 + value / 100 % 10)) }
        if value >= 10 { byte(UInt8(48 + value / 10 % 10)) }
        byte(UInt8(48 + value % 10))
      }
      byte(91); number(origin); byte(44); number(y); byte(44); byte(91)
      for x in 0..<40 {
        if x != 0 { byte(44) }
        byte(91); number(Int(output[start + x])); byte(44)
        number(Int(input[offset + y * 40 + x])); byte(93)
      }
      byte(93); byte(93)
      let result = вычислитьВГосте(graph, size, request, n, workspace, capacity, response, 512)
      guard result > 0, result <= 512 else { return failure }
      var cursor = 0
      func take(_ value: UInt8) -> Bool {
        guard cursor < Int(result), response[cursor] == value else { return false }
        cursor += 1
        return true
      }
      func readNumber() -> Int {
        let first = cursor
        var value = 0
        while cursor < Int(result), response[cursor] >= 48, response[cursor] <= 57 {
          value = 10 * value + Int(response[cursor] - 48)
          if value > 64000 { return -1 }
          cursor += 1
        }
        return cursor == first ? -1 : value
      }
      guard take(91), readNumber() == start, take(44), take(91) else { return failure }
      for x in 0..<40 {
        if x != 0 && !take(44) { return failure }
        guard let value = UInt8(exactly: readNumber()) else { return failure }
        output[start + x] = value
      }
      guard take(93), take(93), cursor == Int(result) else { return failure }
    }
    offset += 1600
    index += 1
  }
  return 64000
}
