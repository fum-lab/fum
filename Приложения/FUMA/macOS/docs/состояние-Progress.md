# Изменение состояния Progress

Сохраните новый объект Progress в ячейке. Передайте ссылку на него методу `pause`, затем прочитайте `isPaused`. После `resume` признак паузы должен исчезнуть. Метод `cancel` устанавливает признак `isCancelled`. Порядок запросов одинаков для потока FUMA и скомпилированной программы.

При возвращаемом типе `Void` успешный ответ содержит строку `null`. Сохранение такого результата запрещено. Ошибка формы аргументов или недействительная ссылка останавливает запрос до вызова метода. Сам ответ не подтверждает изменение состояния объекта. Для этого прочитайте свойство отдельным вызовом.

```json
{
  "модуль": "Foundation",
  "сигнатуры": [
    "Foundation.Progress.completedUnitCount(Progress)",
    "Foundation.Progress.completedUnitCount(Progress,Int64) set",
    "Foundation.Progress.init(totalUnitCount:Int64)",
    "Foundation.Progress.isCancelled(Progress)",
    "Foundation.Progress.isPaused(Progress)",
    "Foundation.Progress.pause(Progress)",
    "Foundation.Progress.resume(Progress)",
    "Foundation.Progress.cancel(Progress)"
  ]
}
```

Чтобы сообщить о выполненной части работы, передайте в `Foundation.Progress.completedUnitCount(Progress,Int64) set` ссылку `@процесс` и количество завершённых единиц работы. Чтение по ключу `Foundation.Progress.completedUnitCount(Progress)` вернёт новое значение.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 10:01:26 MSK -->
<!-- content-sha256: sha256:1bd6a44cb1a7aa7648b7bda15d223ef0b92a7c8453f6f146a0302a0956514059 -->
<!-- FUM-MD-RECENCY:END -->
