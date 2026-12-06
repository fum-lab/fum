public struct ОшибкаИсполнения: Error, Equatable, Sendable {
  public let код: String
  public let пояснение: String
  public let позицияБайта: Int?
  public let началоПоследовательности: Int?

  init(
    _ код: String, _ пояснение: String, позицияБайта: Int? = nil,
    началоПоследовательности: Int? = nil
  ) {
    self.код = код
    self.пояснение = пояснение
    self.позицияБайта = позицияБайта
    self.началоПоследовательности = началоПоследовательности
  }
}

#if !hasFeature(Embedded)
extension ОшибкаИсполнения: Encodable {}
#endif

public struct ПределыИсполнения: Equatable, Sendable {
  public let байтовВхода: Int
  public let байтовРезультата: Int
  public let операций: Int
  public let записейТрассы: Int

  public init(
    байтовВхода: Int = 262_144, байтовРезультата: Int = 1_048_576,
    операций: Int = 16_777_216, записейТрассы: Int = 256
  ) {
    self.байтовВхода = байтовВхода
    self.байтовРезультата = байтовРезультата
    self.операций = операций
    self.записейТрассы = записейТрассы
  }

  func проверить() throws(ОшибкаИсполнения) {
    guard (0...262_144).contains(байтовВхода), (0...1_048_576).contains(байтовРезультата),
      (1...16_777_216).contains(операций), (0...256).contains(записейТрассы)
    else { throw ОшибкаИсполнения("пределы", "Пределы можно только уменьшать") }
  }
}

struct СчётчикОпераций {
  let предел: Int
  private(set) var выполнено = 0

  var осталось: Int { предел - выполнено }

  mutating func операция() throws(ОшибкаИсполнения) {
    try учесть(1)
  }

  mutating func учесть(_ число: Int) throws(ОшибкаИсполнения) {
    guard число <= осталось else {
      throw ОшибкаИсполнения("предел-операций", "Исчерпан бюджет общих операций")
    }
    выполнено += число
  }
}
