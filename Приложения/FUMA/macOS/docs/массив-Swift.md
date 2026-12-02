# Массив целых чисел

Для просмотра кандидатов запустите `фум-привязки --специализация Swift.symbols.json Array Int`. Индексы параметров берутся из объявления типа в графе. Имена, аргументы и возвращаемые типы подставляются в точные сигнатуры. Компилятор Swift проверяет ограничения специализации.

Передайте массив литералом JSON, например `[3,1,3]`. Чтение первого или последнего элемента пустого массива возвращает `null`.

```json
{
  "модуль": "Swift",
  "специализация": {
    "тип": "Array",
    "аргументы": [
      "Int"
    ]
  },
  "сигнатуры": [
    "Swift.Array<Int>.contains(Array<Int>,Int)",
    "Swift.Array<Int>.count(Array<Int>)",
    "Swift.Array<Int>.first(Array<Int>)",
    "Swift.Array<Int>.init()",
    "Swift.Array<Int>.isEmpty(Array<Int>)",
    "Swift.Array<Int>.last(Array<Int>)",
    "Swift.Array<Int>.max(Array<Int>)",
    "Swift.Array<Int>.min(Array<Int>)",
    "Swift.Array<Int>.sorted(Array<Int>)"
  ]
}
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 09:18:44 MSK -->
<!-- content-sha256: sha256:189ee6763a0c8ebb35180bae7fb49beda722a5fd0cdcdf8f873cef53eadfd2a2 -->
<!-- FUM-MD-RECENCY:END -->
