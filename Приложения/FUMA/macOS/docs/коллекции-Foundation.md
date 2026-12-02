# Коллекции Foundation

`NSString.path(withComponents:)` соединяет массив строк в путь без обращения к файлам. Конструктор `NSOrthography` принимает соответствие письменностей спискам языков. Сохраните объект в ячейке и передайте ссылку методу `languages(forScript:)`. Для отсутствующей письменности результатом будет `null`.

```json
{
  "модуль": "Foundation",
  "сигнатуры": [
    "Foundation.NSOrthography.init(dominantScript:String,languageMap:[String : [String]])",
    "Foundation.NSOrthography.languages(NSOrthography,String)",
    "Foundation.NSString.path(withComponents:[String])"
  ],
  "главныйАктор": [
    "Foundation.NSOrthography.init(dominantScript:String,languageMap:[String : [String]])",
    "Foundation.NSOrthography.languages(NSOrthography,String)"
  ]
}
```

Генератор распознаёт вложенные массивы, словари, множества и опциональные типы до глубины 16. Тип каждого элемента должен быть известен. Передача литерала требует Decodable, выдача результата в JSON требует Encodable. Порядок элементов Set не гарантирован. Точная типизированная ссылка сохраняет значение без сериализации.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 08:58:57 MSK -->
<!-- content-sha256: sha256:be201fd93ad8bbefe358e714ce5b6509c6d4bbdd498e2e4f954be3111462d602 -->
<!-- FUM-MD-RECENCY:END -->
