# Передача URL между Foundation и PDFKit

Создайте объект PDFActionURL со ссылкой и прочитайте свойство `url`. Операции работают на главном акторе. Адрес остаётся в памяти. Переход по ссылке и чтение документа в проверку не входят.

```json
{
  "модуль": "PDFKit",
  "сигнатуры": [
    "PDFKit.PDFActionURL.init(url:Foundation.URL)",
    "PDFKit.PDFActionURL.url(PDFActionURL)"
  ],
  "главныйАктор": [
    "PDFKit.PDFActionURL.init(url:Foundation.URL)",
    "PDFKit.PDFActionURL.url(PDFActionURL)"
  ]
}
```

В обоих объявлениях граф PDFKit ссылается на `s:10Foundation3URLV`. Генератор сверяет модуль, имя, длины и вид типа. В сигнатуре используется `Foundation.URL`, при чтении — `Foundation.URL?`.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 09:41:40 MSK -->
<!-- content-sha256: sha256:a5292c09b0690ae8f5ca6d1f8dae153980af956274044e5afb9dd173d56af1e4 -->
<!-- FUM-MD-RECENCY:END -->
