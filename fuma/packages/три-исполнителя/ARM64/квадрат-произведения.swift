// @generated FUMA · три-исполнителя/переводчик.json
@inline(never) func вычислить(_ a: Int64, _ b: Int64, _ c: Int64) -> Int64? {
  let область: ClosedRange<Int64> = -1000000...1000000
  guard область.contains(a), область.contains(b), область.contains(c) else { return nil }
  let t = c * a
  guard (-3037000499...3037000499).contains(t) else { return nil }
  return t * t
}
