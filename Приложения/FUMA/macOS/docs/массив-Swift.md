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
    "Swift.Array<Int>.append(Array<Int>,Int) mutating",
    "Swift.Array<Int>.sort(Array<Int>) mutating",
    "Swift.Array<Int>.reverse(Array<Int>) mutating",
    "Swift.Array<Int>.popLast(Array<Int>) mutating",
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

Методы с суффиксом `mutating` изменяют массив в ячейке. Для начала вызовите `init()` с параметром `сохранить`, затем укажите `@имя` в первом аргументе. `popLast` удаляет и возвращает последний элемент, для пустого массива возвращает `null`. Ошибка входных данных не меняет ячейку. Если метод изменил значение и затем бросил ошибку, изменение сохраняется.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 09:57:12 MSK -->
<!-- content-sha256: sha256:d436afe5e7c93435e2c3eee0d0316021f5c156256548f4a0cca673293d079a16 -->
<!-- FUM-MD-RECENCY:END -->
