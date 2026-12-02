# Значения Foundation

Генератор находит в графе модуля структуры, классы, перечисления и простые псевдонимы, например TimeInterval для Double. Для типов Codable доступны стандартные JSONEncoder и JSONDecoder. Значения без Sendable хранятся в памяти главного актора. Глобальная константа `Foundation.NSNotFound() get` возвращает признак отсутствия результата поиска.

Создайте `InputStream` из данных в памяти. Имя потока заменяет объект в следующем запросе. Операция чтения свойства сообщает, доступны ли байты. Освобождение удаляет ссылку. Поток в этом примере не открывается. Для сравнения с прямым вызовом Foundation используется такой же поток в исходном состоянии.

```jsonl
{"id":"1","операция":"Foundation.InputStream.init(data:Data)","аргументы":{"1":"\"AQID\"","сохранить":"поток"}}
{"id":"2","операция":"Foundation.InputStream.hasBytesAvailable(InputStream)","аргументы":{"1":"@поток"}}
{"id":"3","операция":"освободить-значение","аргументы":{"имя":"поток"}}
```

| Тип | Значение в JSON |
|---|---|
| Date | Число секунд с 1 января 2001 года, 00:00 UTC |
| TimeInterval | Число секунд |
| Data | Строка Base64 |
| UUID | Строка идентификатора |
| URL | Строка адреса |
| Decimal | Десятичное число |
| NSRect | `[[x, y], [ширина, высота]]` |
| NSPoint, NSSize | Пара чисел |

Для `Foundation.Date.init(timeIntervalSince1970:TimeInterval)` вход `978307200` должен дать `0`. Для `Foundation.URL.init(string:String,relativeTo:URL?)` второй аргумент может содержать `null`. Вызов `Foundation.Data.count(Data)` со строкой Base64 `"AQID"` должен дать `3`.

```json
{
  "модуль": "Foundation",
  "главныйАктор": [
    "Foundation.InputStream.init(data:Data)",
    "Foundation.InputStream.hasBytesAvailable(InputStream)"
  ],
  "сигнатуры": [
    "Foundation.NSNotFound() get",
    "Foundation.InputStream.init(data:Data)",
    "Foundation.InputStream.hasBytesAvailable(InputStream)",
    "Foundation.NSHeight(NSRect)",
    "Foundation.NSInsetRect(NSRect,Double,Double)",
    "Foundation.NSMakePoint(Double,Double)",
    "Foundation.NSMakeRect(Double,Double,Double,Double)",
    "Foundation.NSMakeSize(Double,Double)",
    "Foundation.NSMaxX(NSRect)",
    "Foundation.NSMaxY(NSRect)",
    "Foundation.NSMidX(NSRect)",
    "Foundation.NSMidY(NSRect)",
    "Foundation.NSMinX(NSRect)",
    "Foundation.NSMinY(NSRect)",
    "Foundation.NSOffsetRect(NSRect,Double,Double)",
    "Foundation.NSWidth(NSRect)",
    "Foundation.Data.count(Data)",
    "Foundation.Data.description(Data)",
    "Foundation.Data.init()",
    "Foundation.Data.init(Data)",
    "Foundation.Data.isEmpty(Data)",
    "Foundation.Data.underestimatedCount(Data)",
    "Foundation.Date.addingTimeInterval(Date,TimeInterval)",
    "Foundation.Date.advanced(Date,TimeInterval)",
    "Foundation.Date.compare(Date,Date)",
    "Foundation.Date.distance(Date,Date)",
    "Foundation.Date.distantFuture()",
    "Foundation.Date.distantPast()",
    "Foundation.Date.init(timeInterval:TimeInterval,since:Date)",
    "Foundation.Date.init(timeIntervalSince1970:TimeInterval)",
    "Foundation.Date.init(timeIntervalSinceReferenceDate:TimeInterval)",
    "Foundation.Date.timeIntervalBetween1970AndReferenceDate()",
    "Foundation.Date.timeIntervalSince(Date,Date)",
    "Foundation.Date.timeIntervalSince1970(Date)",
    "Foundation.Date.timeIntervalSinceReferenceDate(Date)",
    "Foundation.Decimal.description(Decimal)",
    "Foundation.Decimal.init()",
    "Foundation.Decimal.init(Int)",
    "Foundation.Decimal.init(Int16)",
    "Foundation.Decimal.init(Int32)",
    "Foundation.Decimal.init(Int64)",
    "Foundation.Decimal.init(Int8)",
    "Foundation.Decimal.init(UInt)",
    "Foundation.Decimal.init(UInt16)",
    "Foundation.Decimal.init(UInt32)",
    "Foundation.Decimal.init(UInt64)",
    "Foundation.Decimal.init(UInt8)",
    "Foundation.Decimal.isEqual(Decimal,Decimal)",
    "Foundation.Decimal.isFinite(Decimal)",
    "Foundation.Decimal.isLess(Decimal,Decimal)",
    "Foundation.Decimal.isZero(Decimal)",
    "Foundation.Decimal.magnitude(Decimal)",
    "Foundation.Decimal.zero()",
    "Foundation.URL.absoluteString(URL)",
    "Foundation.URL.absoluteURL(URL)",
    "Foundation.URL.appendingPathExtension(URL,String)",
    "Foundation.URL.baseURL(URL)",
    "Foundation.URL.dataRepresentation(URL)",
    "Foundation.URL.deletingLastPathComponent(URL)",
    "Foundation.URL.deletingPathExtension(URL)",
    "Foundation.URL.fragment(URL,Bool)",
    "Foundation.URL.hasDirectoryPath(URL)",
    "Foundation.URL.host(URL,Bool)",
    "Foundation.URL.init(dataRepresentation:Data,relativeTo:URL?,isAbsolute:Bool)",
    "Foundation.URL.init(string:String)",
    "Foundation.URL.init(string:String,encodingInvalidCharacters:Bool)",
    "Foundation.URL.init(string:String,relativeTo:URL?)",
    "Foundation.URL.isFileURL(URL)",
    "Foundation.URL.lastPathComponent(URL)",
    "Foundation.URL.path(URL,Bool)",
    "Foundation.URL.pathExtension(URL)",
    "Foundation.URL.port(URL)",
    "Foundation.URL.query(URL,Bool)",
    "Foundation.URL.relativePath(URL)",
    "Foundation.URL.relativeString(URL)",
    "Foundation.URL.scheme(URL)",
    "Foundation.URL.standardized(URL)",
    "Foundation.UUID.debugDescription(UUID)",
    "Foundation.UUID.description(UUID)",
    "Foundation.UUID.init(uuidString:String)",
    "Foundation.UUID.uuidString(UUID)"
  ]
}
```

[Команды генерации и проверки](привязки-API.md)

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 10:31:58 MSK -->
<!-- content-sha256: sha256:90bc3bcb18cdb445c4362b7ff2684dd41188e1702c243262cc66e70cfa637452 -->
<!-- FUM-MD-RECENCY:END -->
