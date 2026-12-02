# Словарь целых чисел со строковыми ключами

Для просмотра кандидатов запустите `фум-привязки --специализация Swift.symbols.json Dictionary String Int`. Индексы параметров берутся из объявления типа в графе. Имена, аргументы и возвращаемые типы подставляются в точные сигнатуры. Компилятор Swift проверяет ограничения специализации.

Передайте словарь литералом JSON, например `{"ёлка":3}`. Чтение по отсутствующему ключу возвращает `null`.

```json
{
  "модуль": "Swift",
  "специализация": {
    "тип": "Dictionary",
    "аргументы": [
      "String",
      "Int"
    ]
  },
  "сигнатуры": [
    "Swift.Dictionary<String,Int>.count(Dictionary<String,Int>)",
    "Swift.Dictionary<String,Int>.init()",
    "Swift.Dictionary<String,Int>.isEmpty(Dictionary<String,Int>)",
    "Swift.Dictionary<String,Int>.subscript(Dictionary<String,Int>,String)"
  ]
}
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 09:18:44 MSK -->
<!-- content-sha256: sha256:6f6e2f5ad05004a911ba7ee2b1170e0f613deb4b9648a21e9a60677a23b452c1 -->
<!-- FUM-MD-RECENCY:END -->
