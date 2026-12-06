// @generated FUMA · три-исполнителя/переводчик.json
@inline(never) func вычислить(_ a: Int64, _ b: Int64, _ c: Int64) -> Int64? {
  let область: ClosedRange<Int64> = -1000000...1000000
  guard область.contains(a), область.contains(b), область.contains(c) else { return nil }
  guard b != 0, a % b == 0 else { return nil }
  let t = a / b
  return a == c ? t : b
}
