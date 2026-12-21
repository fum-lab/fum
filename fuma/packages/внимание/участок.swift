import Darwin

// Стенд переведённого графа. Журнал принадлежит одному участку.
typealias Участок = (UnsafePointer<Int64>, Int, inout [String]) throws -> Int64

@_silgen_name("fum_plain")
@inline(never)
public func сумма(_ p: UnsafePointer<Int64>, _ n: Int) -> Int64 {
    var s: Int64 = 0
    for i in 0..<n { s &+= p[i] }
    return s
}

@inline(never)
func наблюдать(_ p: UnsafePointer<Int64>, _ n: Int, _ журнал: inout [String]) throws -> Int64 {
    var s: Int64 = 0
    for i in 0..<n {
        let значение = p[i]
        s &+= значение
        let ответ = try выполнитьГраф("[[17,[1,101,7],1],[\(80 + журнал.count),81],[0,[1,\(100 + i),7],1,\(значение)]]")
        if ответ.hasPrefix("[1,") { журнал.append(ответ) }
    }
    return s
}

@inline(never)
func выбрать(_ внимание: Bool) -> Участок {
    if внимание { return наблюдать }
    return { p, n, _ in сумма(p, n) }
}

let данные = CommandLine.arguments.dropFirst().map { Int64($0)! }
try данные.withUnsafeBufferPointer { буфер in
    let p = буфер.baseAddress!
    var журнал: [String] = []
    let до = try выбрать(false)(p, буфер.count, &журнал)
    precondition(журнал.isEmpty)
    let воВремя = try выбрать(true)(p, буфер.count, &журнал)
    // Полный журнал скрывает ошибку, если после выключения остался наблюдаемый путь.
    var послеВыключения: [String] = []
    let после = try выбрать(false)(p, буфер.count, &послеВыключения)
    guard послеВыключения.isEmpty else {
        print("Запись после выключения внимания")
        exit(1)
    }
    precondition(журнал.count == 1)
    print(до, воВремя, после, журнал[0])

    // Пустой участок отделяет выбор и вызов от обработки событий.
    @inline(never)
    func замер(_ маска: Int) throws -> Int64 {
        let начало = ContinuousClock.now
        var итог: Int64 = 0
        let постоянный = выбрать(false)
        for i in 0..<1_000_000 {
            let путь = маска < 0 ? постоянный : выбрать(i & маска != 0)
            итог &+= try путь(p, 0, &журнал)
        }
        let время = начало.duration(to: .now).components
        precondition(итог == 0 && журнал.count == 1)
        return время.seconds * 1_000_000_000 + время.attoseconds / 1_000_000_000
    }
    var смена: [Int64] = [], обычный: [Int64] = [], готовый: [Int64] = []
    for _ in 0..<7 {
        готовый.append(try замер(-1))
        обычный.append(try замер(0))
        смена.append(try замер(1))
    }
    print("switch_ns=\(смена.sorted()[3]) steady_ns=\(обычный.sorted()[3]) fixed_ns=\(готовый.sorted()[3]) blocks=1000000")
}
