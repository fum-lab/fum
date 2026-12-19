// Транспорт опыта. Три длины UInt16 LE, генератор, примеры поиска, таблица ответов, запрос.
// Соседние области выхода не пересекаются. Рабочая память переиспользуется между вызовами.
@_cdecl("fuma_guest_synthesis_test")
public func проверитьСинтез(
  _ graph: UnsafePointer<UInt8>, _ size: Int, _ input: UnsafePointer<UInt8>, _ length: Int,
  _ workspace: UnsafeMutableRawPointer, _ capacity: Int, _ output: UnsafeMutablePointer<UInt8>, _ limit: Int
) -> UInt64 {
  let failure: UInt64 = 2 << 32
  guard length > 6, limit >= 65536 else { return failure }
  let builder = Int(input[0]) + 256 * Int(input[1])
  let samples = Int(input[2]) + 256 * Int(input[3])
  let table = Int(input[4]) + 256 * Int(input[5])
  let start = 6 + builder
  let values = start + samples
  let query = values + table
  let half = 32768
  guard builder > 0, samples > 0, table > 0, query < length, table < half - 3 else { return failure }
  guard samples >= 3, samples <= half - 64, table <= half - 58 else { return failure }
  // Последняя цифра перед закрывающей скобкой — номер порции.
  let request = output + 64
  for i in 0..<samples { request[i] = input[start + i] }
  guard request[samples - 2] == 48, request[samples - 1] == 125 else { return failure }
  var n = 1
  output[1] = 91
  for batch in 0..<3 {
    request[samples - 2] = 48 + UInt8(batch)
    let count = вычислитьВГосте(graph, size, request, samples,
      workspace, capacity, output + half, half)
    guard count == 19, output[half] == 91, output[half + 18] == 93 else { return failure }
    for j in 0..<9 {
      let i = 1 + j * 2
      let bit = output[half + i]
      guard bit == 48 || bit == 49 else { return failure }
      if n > 1 { n += 1; output[n] = 44 }
      n += 1
      output[n] = bit
    }
  }
  n += 1
  output[n] = 93
  output[0] = 91
  output[n + 1] = 44
  for i in 0..<table { output[n + 2 + i] = input[values + i] }
  output[n + 2 + table] = 93
  let program = вычислитьВГосте(input + 6, builder, output, n + table + 3,
    workspace, capacity, output + half, half)
  guard program > 0, program <= UInt64(half) else { return failure }
  return вычислитьВГосте(output + half, Int(program), input + query, length - query,
    workspace, capacity, output, half)
}
