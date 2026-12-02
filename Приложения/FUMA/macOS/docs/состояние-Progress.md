# Изменение состояния Progress

Сохраните новый объект Progress в ячейке. Передайте ссылку на него методу `pause`, затем прочитайте `isPaused`. После `resume` признак паузы должен исчезнуть. Метод `cancel` устанавливает признак `isCancelled`. Порядок запросов одинаков для потока FUMA и скомпилированной программы.

При возвращаемом типе `Void` успешный ответ содержит строку `null`. Сохранение такого результата запрещено. Ошибка формы аргументов или недействительная ссылка останавливает запрос до вызова метода. Сам ответ не подтверждает изменение состояния объекта. Для этого прочитайте свойство отдельным вызовом.

```json
{
  "модуль": "Foundation",
  "сигнатуры": [
    "Foundation.Progress.init(totalUnitCount:Int64)",
    "Foundation.Progress.isCancelled(Progress)",
    "Foundation.Progress.isPaused(Progress)",
    "Foundation.Progress.pause(Progress)",
    "Foundation.Progress.resume(Progress)",
    "Foundation.Progress.cancel(Progress)"
  ]
}
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 09:12:38 MSK -->
<!-- content-sha256: sha256:d126557fb1bf71a8fe584b08f327a0a3e6753740d5df5f05fc1fcbde32a38737 -->
<!-- FUM-MD-RECENCY:END -->
