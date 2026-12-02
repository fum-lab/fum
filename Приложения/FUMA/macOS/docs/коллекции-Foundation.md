# Коллекции Foundation

`NSString.path(withComponents:)` соединяет массив строк в путь без обращения к файлам. Конструктор `NSOrthography` принимает соответствие письменностей спискам языков. Сохраните объект в ячейке и передайте ссылку методу `languages(forScript:)`. Для отсутствующей письменности результатом будет `null`.

```json
{
  "модуль": "Foundation",
  "сигнатуры": [
    "Foundation.NSOrthography.init(dominantScript:String,languageMap:[String : [String]])",
    "Foundation.NSOrthography.languages(NSOrthography,String)",
    "Foundation.NSString.path(withComponents:[String])",
    "Foundation.URLQueryItem.init(name:String,value:String?)",
    "Foundation.URL.appending(URL,[URLQueryItem])"
  ],
  "главныйАктор": [
    "Foundation.NSOrthography.init(dominantScript:String,languageMap:[String : [String]])",
    "Foundation.NSOrthography.languages(NSOrthography,String)"
  ]
}
```

Генератор распознаёт вложенные массивы, словари, множества и опциональные типы до глубины 16. Тип каждого элемента должен быть известен. Передача литерала требует Decodable, выдача результата в JSON требует Encodable. Порядок элементов Set не гарантирован. Точная типизированная ссылка сохраняет значение без сериализации.

## Ссылки на элементы

В значении аргумента `@имя` обозначает целую ячейку точного типа. Формы ниже создают временное значение на главном акторе. Ячейки сохраняются до явного освобождения. Внутри массива и словаря записывайте имена без знака `@`.

| Значение аргумента | Тип параметра | Результат |
|---|---|---|
| `@["б","а","б"]` | `[T]` | Три значения T в заданном порядке, включая повтор |
| `@{"лево":"а","право":"б"}` | `[String:T]` | Значения из двух ячеек по строковым ключам |
| `@?а` | `T?` | `.some` со значением T из ячейки |
| `null` | `T?` | `.none`, в том числе для T без Decodable |

Обычный массив JSON остаётся литералом. Ссылки на неизвестные ячейки и ячейки другого типа дают разные ошибки до вызова API. Для вложенного значения ссылка должна указывать на ячейку нужного вложенного типа.

Пример для потока нативных вызовов. Создаётся адрес, сетевых обращений нет.

```jsonl
{"id":"1","операция":"Foundation.URLQueryItem.init(name:String,value:String?)","аргументы":{"1":"\"q\"","2":"\"a b\"","сохранить":"поиск"}}
{"id":"2","операция":"Foundation.URL.appending(URL,[URLQueryItem])","аргументы":{"1":"\"https://example.invalid/\"","2":"@[\"поиск\"]"}}
```

Во втором ответе ожидается URL `https://example.invalid/?q=a%20b`. Параметр с отсутствующим значением создаётся передачей `null` конструктору URLQueryItem.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 09:01:40 MSK -->
<!-- content-sha256: sha256:a4f77eb97c8716580290ac4fde92777eb43ae0423c747d860a88dadda04f0f13 -->
<!-- FUM-MD-RECENCY:END -->
