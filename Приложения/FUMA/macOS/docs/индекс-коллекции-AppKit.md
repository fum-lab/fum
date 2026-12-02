# Индекс элемента коллекции

Расширение AppKit добавляет к типу Foundation.IndexPath конструктор и доступ к номеру секции и элемента. Источник сигнатур — граф `AppKit@Foundation.symbols.json`. Создайте индекс двумя числами в порядке «элемент, секция» и сохраните его в ячейке. Передавайте ссылку на ячейку при изменении секции или элемента. Для чтения и записи FUMA требует ровно два компонента.

```json
{
  "модуль": "AppKit",
  "сигнатуры": [
    "AppKit.IndexPath.init(item:Int,section:Int)",
    "AppKit.IndexPath.item(Foundation.IndexPath)",
    "AppKit.IndexPath.item(Foundation.IndexPath,Int) set",
    "AppKit.IndexPath.section(Foundation.IndexPath)",
    "AppKit.IndexPath.section(Foundation.IndexPath,Int) set"
  ]
}
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 10:19:36 MSK -->
<!-- content-sha256: sha256:d5ecc4053fc1d91a28cae617707767e5e6920efaa44f32c728a8eba8d2f72312 -->
<!-- FUM-MD-RECENCY:END -->
