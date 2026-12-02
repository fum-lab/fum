# Целые числа длиной 128 бит

Для каждого типа проверьте разрядность, сохраните границы диапазона в памяти и получите их десятичные записи через `description`. Передача числа по ссылке сохраняет все разряды. Чтение десятичной строки доступно и клиентам JSON без поддержки 128-битных чисел.

Карточка содержит по 21 операции для знакового и беззнакового типов. Например, `Swift.Int128.init(bitPattern:UInt128)` для значения `340282366920938463463374607431768211455` возвращает `-1`. В обратном направлении сохраняются все 128 единичных битов. Числовой литерал вне диапазона даёт ошибку `неверные-аргументы`. Конструктор из строки при переполнении возвращает `null`. Передавайте десятичный литерал в значении аргумента без промежуточного преобразования в Double.

Для arm64 число 1 после перестановки байтов равно 2 в степени 120. Проверка сравнивает оба порядка байтов, разрядность, число ведущих и замыкающих нулей, число установленных битов, знак, кратность, нулевое значение и крайние значения диапазона.

```json
{
  "модуль": "Swift",
  "начинаяСMacOS": "15.0",
  "сигнатуры": [
    "Swift.Int128.init()",
    "Swift.Int128.zero()",
    "Swift.Int128.isSigned()",
    "Swift.Int128.init(String)",
    "Swift.Int128.init(integerLiteral:Int128)",
    "Swift.Int128.init(bitPattern:UInt128)",
    "Swift.Int128.init(bigEndian:Int128)",
    "Swift.Int128.init(littleEndian:Int128)",
    "Swift.Int128.isMultiple(Int128,Int128)",
    "Swift.Int128.bitWidth(Int128)",
    "Swift.Int128.byteSwapped(Int128)",
    "Swift.Int128.bigEndian(Int128)",
    "Swift.Int128.littleEndian(Int128)",
    "Swift.Int128.leadingZeroBitCount(Int128)",
    "Swift.Int128.nonzeroBitCount(Int128)",
    "Swift.Int128.signum(Int128)",
    "Swift.Int128.trailingZeroBitCount(Int128)",
    "Swift.UInt128.init()",
    "Swift.UInt128.zero()",
    "Swift.UInt128.isSigned()",
    "Swift.UInt128.init(String)",
    "Swift.UInt128.init(integerLiteral:UInt128)",
    "Swift.UInt128.init(bitPattern:Int128)",
    "Swift.UInt128.init(bigEndian:UInt128)",
    "Swift.UInt128.init(littleEndian:UInt128)",
    "Swift.UInt128.isMultiple(UInt128,UInt128)",
    "Swift.UInt128.bitWidth(UInt128)",
    "Swift.UInt128.byteSwapped(UInt128)",
    "Swift.UInt128.bigEndian(UInt128)",
    "Swift.UInt128.littleEndian(UInt128)",
    "Swift.UInt128.leadingZeroBitCount(UInt128)",
    "Swift.UInt128.nonzeroBitCount(UInt128)",
    "Swift.UInt128.signum(UInt128)",
    "Swift.UInt128.trailingZeroBitCount(UInt128)",
    "Swift.Int128.bitWidth()",
    "Swift.Int128.min()",
    "Swift.Int128.max()",
    "Swift.Int128.description(Int128)",
    "Swift.UInt128.bitWidth()",
    "Swift.UInt128.min()",
    "Swift.UInt128.max()",
    "Swift.UInt128.description(UInt128)"
  ]
}
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 08:47:02 MSK -->
<!-- content-sha256: sha256:1a2418424cf0b9b41655ed9cd58e19506cadee6741399ebf58942eedd4204ca4 -->
<!-- FUM-MD-RECENCY:END -->
