# Ошибки синхронных вызовов Swift

В ключе после списка аргументов стоит ` throws`. При ошибке Swift поток выдаёт `ошибка-api` и объект `сбой` с доменом и кодом NSError. Локализованное описание и содержимое userInfo в ответ не включаются. Ячейка результата создаётся только при успехе. Побочные действия самой операции автоматически не отменяются.

```json
{
  "модуль": "Foundation",
  "сигнатуры": [
    "Foundation.NSRegularExpression.Options.init()",
    "Foundation.NSRegularExpression.init(pattern:String,options:NSRegularExpression.Options) throws",
    "Foundation.NSRegularExpression.numberOfCaptureGroups(NSRegularExpression)",
    "Foundation.NSRegularExpression.pattern(NSRegularExpression)"
  ]
}
```

Тот же поток можно подать рантайму и переведённой программе. Первый шаблон некорректен. Чтение ссылки после ошибки даёт `неизвестная-ссылка`. Повторное использование имени с новым шаблоном проходит, число групп равно двум.

```jsonl
{"id":"1","операция":"Foundation.NSRegularExpression.Options.init()","аргументы":{"сохранить":"режим"}}
{"id":"2","операция":"Foundation.NSRegularExpression.init(pattern:String,options:NSRegularExpression.Options) throws","аргументы":{"1":"\"[\"","2":"@режим","сохранить":"выражение"}}
{"id":"3","операция":"Foundation.NSRegularExpression.numberOfCaptureGroups(NSRegularExpression)","аргументы":{"1":"@выражение"}}
{"id":"4","операция":"Foundation.NSRegularExpression.init(pattern:String,options:NSRegularExpression.Options) throws","аргументы":{"1":"\"(а)(б)\"","2":"@режим","сохранить":"выражение"}}
{"id":"5","операция":"Foundation.NSRegularExpression.numberOfCaptureGroups(NSRegularExpression)","аргументы":{"1":"@выражение"}}
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 09:36:16 MSK -->
<!-- content-sha256: sha256:847a0107b66bf20f72515a01dc5faee45e70b82e75c3964193a220a07427df7a -->
<!-- FUM-MD-RECENCY:END -->
