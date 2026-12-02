# Два уровня Optional

У значения `Optional<Int?>` различаются `.none`, `.some(nil)` и `.some(7)`. Первые два значения при обычном кодировании в JSON имеют одно представление `null`. Сохраните результат в типизированной ячейке, если следующее действие должно различать эти состояния. Проверка сравнивает `debugDescription` каждого сохранённого значения с прямым вызовом Swift.

```json
{
  "модуль": "Swift",
  "специализация": {
    "тип": "Optional",
    "аргументы": [
      "Int?"
    ]
  },
  "сигнатуры": [
    "Swift.Optional<Int?>.none()",
    "Swift.Optional<Int?>.some(Int?)",
    "Swift.Optional<Int?>.debugDescription(Optional<Int?>)"
  ]
}
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 09:45:42 MSK -->
<!-- content-sha256: sha256:5cd740bd67bef6412c1567aa89d159b1a2165413eef7240839e93c30b7f26f74 -->
<!-- FUM-MD-RECENCY:END -->
