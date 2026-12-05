import Foundation
import FUMStructuringOperatorMemory
import UIKit
import WebKit

@main final class App: UIResponder, UIApplicationDelegate {}

@MainActor final class Scene: UIResponder, UIWindowSceneDelegate, WKNavigationDelegate {
  var window: UIWindow?
  private let начало = DispatchTime.now().uptimeNanoseconds
  private var начато = false

  func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
             options connectionOptions: UIScene.ConnectionOptions) {
    guard let сцена = scene as? UIWindowScene else { return }
    let окно = UIWindow(windowScene: сцена)
    let вид = WKWebView()
    вид.navigationDelegate = self
    let экран = UIViewController()
    экран.view = вид
    окно.rootViewController = экран
    window = окно
    окно.makeKeyAndVisible()
    вид.loadHTMLString("<!doctype html><title>FUMA</title>", baseURL: nil)
    Task {
      do { try await Task.sleep(for: .seconds(90)) } catch { return }
      завершить(["ошибка": "Истекло время проверки"], 1)
    }
  }

  func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
    guard !начато else { return }
    начато = true
    let загрузка = прошло(начало)
    Task {
      do { завершить(try await сверить(webView, загрузка), 0) }
      catch { завершить(["ошибка": String(describing: error)], 1) }
    }
  }

  private func завершить(_ ответ: [String: Any], _ код: Int32) -> Never {
    guard let данные = try? JSONSerialization.data(withJSONObject: ответ, options: [.sortedKeys]) else {
      exit(2)
    }
    FileHandle.standardOutput.write(Data("FUMA_RESULT ".utf8) + данные + Data([10]))
    exit(код)
  }

  private func прошло(_ старт: UInt64) -> UInt64 { DispatchTime.now().uptimeNanoseconds - старт }
  private func файл(_ имя: String) throws -> Data {
    try Data(contentsOf: Bundle.main.bundleURL.appendingPathComponent(имя))
  }
  private struct Пример: Decodable { let вход: [Int64]; let ответ: Int64? }
  private struct Код: Decodable { let swift: String; let wasm: [UInt8]; let arm64: String }
  private struct Серия: Decodable { let сумма: String; let мс: Double }
  private enum Сбой: Error { case расхождение(String) }

  private func исполнить(_ граф: ОпределениеОператора, _ вход: String) throws -> String {
    let ответ = try AutomationExecutor.выполнить(граф, вход: .текст(вход))
    guard case .текст(let текст) = ответ.результат else { throw Сбой.расхождение("Тип") }
    return текст
  }

  private func сверить(_ вид: WKWebView, _ загрузка: UInt64) async throws -> [String: Any] {
    let json = JSONDecoder()
    let данные = try файл("программа.json")
    let случаи = try json.decode([Пример].self, from: файл("входы.json"))
    guard случаи.count == 9, случаи.allSatisfy({ $0.вход.count == 3 }) else {
      throw Сбой.расхождение("Набор входов")
    }
    let мост = String(decoding: try файл("мост.js"), as: UTF8.self)
    func вызвать(_ параметры: [String: Any]) async throws -> String {
      let ответ = try await вид.callAsyncJavaScript(мост, arguments: параметры, in: nil, contentWorld: .page)
      guard let текст = ответ as? String else { throw Сбой.расхождение("Мост") }
      return текст
    }
    var время: [String: UInt64] = ["сценаДоЗагрузкиHTML": загрузка]
    var старт = DispatchTime.now().uptimeNanoseconds
    let программа = try ОпределениеОператора.разобрать(данные)
    время["разборПрограммы"] = прошло(старт)
    старт = DispatchTime.now().uptimeNanoseconds
    let переводчик = try ОпределениеОператора.разобрать(файл("переводчик.json"))
    let выпуск = try исполнить(переводчик, String(decoding: данные, as: UTF8.self))
    let код = try json.decode(Код.self, from: Data(выпуск.utf8))
    время["загрузкаИПереводFUMA"] = прошло(старт)
    guard try Data(код.swift.utf8) == файл("исходник.txt"),
          try код.wasm == json.decode([UInt8].self, from: файл("модуль.json")),
          try Data(код.arm64.utf8) == файл("ассемблер.txt") else {
      throw Сбой.расхождение("Выпуск")
    }
    старт = DispatchTime.now().uptimeNanoseconds
    let подготовка = try await вызвать(["режим": "загрузить", "байты": код.wasm.map(Int.init)])
    время["созданиеМодуляСМостом"] = прошло(старт)
    guard let внутри = Double(подготовка) else { throw Сбой.расхождение("Время WebKit") }
    var строки = [[String: Any]]()
    for случай in случаи {
      let вход = случай.вход
      let текст = String(describing: вход)
      let ожидание = случай.ответ.map(String.init) ?? "отказ"
      старт = DispatchTime.now().uptimeNanoseconds
      let граф: String
      do { граф = try исполнить(программа, текст) }
      catch let ошибка as ОшибкаИсполнения where ошибка.код == "диапазон-JSON" { граф = "отказ" }
      if строки.isEmpty { время["первыйГраф"] = прошло(старт) }
      старт = DispatchTime.now().uptimeNanoseconds
      let swift = вычислить(вход[0], вход[1], вход[2]).map(String.init) ?? "отказ"
      if строки.isEmpty { время["первыйSwift"] = прошло(старт) }
      старт = DispatchTime.now().uptimeNanoseconds
      let wasm = try await вызвать(["режим": "один", "вход": вход.map(String.init)])
      if строки.isEmpty { время["первыйWasmСМостом"] = прошло(старт) }
      let нативный = fum_arithmetic(вход[0], вход[1], вход[2])
      guard нативный.valid == 1 || (нативный.valid == 0 && нативный.value == 0) else {
        throw Сбой.расхождение("Статус ARM64")
      }
      let arm64 = нативный.valid == 1 ? String(нативный.value) : "отказ"
      guard [граф, swift, wasm, arm64].allSatisfy({ $0 == ожидание }) else {
        throw Сбой.расхождение("Вход \(текст), получено \([граф, swift, wasm, arm64])")
      }
      строки.append(["вход": вход, "ожидание": ожидание, "граф": граф, "swift": swift, "wasm": wasm, "arm64": arm64])
    }

    let набор = случаи.filter { $0.ответ != nil }
    guard набор.count == 6 else { throw Сбой.расхождение("Состав серии") }
    let тексты = набор.map { String(describing: $0.вход) }
    let аргументы = набор.map { $0.вход.map(String.init) }
    func проверить(_ сумма: Int64, _ n: Int) throws -> String {
      let ожидается = (0..<n).reduce(Int64(0)) { $0 + набор[$1 % набор.count].ответ! }
      guard сумма == ожидается else { throw Сбой.расхождение("Сумма серии") }
      return String(сумма)
    }
    var серии = [[String: Any]]()
    for n in [120, 120_000] {
      var серия: [String: Any] = ["вызовы": n]
      var сумма: Int64 = 0
      if n == 120 {
        старт = DispatchTime.now().uptimeNanoseconds
        for i in 0..<n {
          guard let x = Int64(try исполнить(программа, тексты[i % набор.count])) else {
            throw Сбой.расхождение("Число графа")
          }
          сумма += x
        }
        серия["графНс"] = прошло(старт)
        _ = try проверить(сумма, n)
        сумма = 0
        старт = DispatchTime.now().uptimeNanoseconds
        for i in 0..<n {
          let ответ = try await вызвать(["режим": "один", "вход": аргументы[i % набор.count]])
          guard let x = Int64(ответ) else { throw Сбой.расхождение("Число моста") }
          сумма += x
        }
        серия["wasmОтдельныеВызовыНс"] = прошло(старт)
        _ = try проверить(сумма, n)
      }
      сумма = 0
      старт = DispatchTime.now().uptimeNanoseconds
      for i in 0..<n {
        let a = набор[i % набор.count].вход
        guard let x = вычислить(a[0], a[1], a[2]) else { throw Сбой.расхождение("Число Swift") }
        сумма += x
      }
      серия["swiftНс"] = прошло(старт)
      let контроль = try проверить(сумма, n)
      старт = DispatchTime.now().uptimeNanoseconds
      let ответ = try await вызвать(["режим": "серия", "вход": аргументы, "повторы": n])
      серия["wasmОдинПакетНс"] = прошло(старт)
      let пакет = try json.decode(Серия.self, from: Data(ответ.utf8))
      guard пакет.сумма == контроль else { throw Сбой.расхождение("Сумма WebKit") }
      серия["wasmВнутриПакетаМс"] = пакет.мс
      серия["провереннаяСумма"] = контроль
      серии.append(серия)
    }
    return ["схема": "fuma.сверка-трёх-исполнителей.1", "система": UIDevice.current.systemVersion,
            "симулятор": симулятор,
            "джит": "не измерялся", "байтыWasm": код.wasm.count, "подготовкаИПервыйВызовНс": время,
            "созданиеМодуляВнутриWebKitМс": внутри, "проверки": строки, "серии": серии]
  }

  private var симулятор: Bool {
    #if targetEnvironment(simulator)
    true
    #else
    false
    #endif
  }
}
