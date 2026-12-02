# CoreGraphics. Геометрия

Граф расширений `CoreGraphics@CoreFoundation.symbols.json` задаёт методы и свойства. Получатель передаётся первым. Формат точки и размера — массив из двух чисел, прямоугольника — `[[x,y],[ширина,высота]]`, преобразования — `[a,b,c,d,tx,ty]`. Например, смещение `[[1,2],[3,4]]` на `(8,−1)` даёт `[[9,1],[3,4]]`.

```json
{
  "модуль": "CoreGraphics",
  "функции": [
    "CGAffineTransform.concatenating",
    "CGAffineTransform.inverted",
    "CGAffineTransform.isIdentity",
    "CGAffineTransform.rotated",
    "CGAffineTransform.scaledBy",
    "CGAffineTransform.translatedBy",
    "CGPoint.applying",
    "CGPoint.equalTo",
    "CGRect.applying",
    "CGRect.contains",
    "CGRect.equalTo",
    "CGRect.height",
    "CGRect.insetBy",
    "CGRect.integral",
    "CGRect.intersection",
    "CGRect.intersects",
    "CGRect.isEmpty",
    "CGRect.isInfinite",
    "CGRect.isNull",
    "CGRect.maxX",
    "CGRect.maxY",
    "CGRect.midX",
    "CGRect.midY",
    "CGRect.minX",
    "CGRect.minY",
    "CGRect.offsetBy",
    "CGRect.standardized",
    "CGRect.union",
    "CGRect.width",
    "CGSize.applying",
    "CGSize.equalTo"
  ]
}
```

[Воспроизведение](привязки-API.md)

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 07:35:47 MSK -->
<!-- content-sha256: sha256:21749b0370c83aac6b660f40192ee0973a91b323193e9b8ba34b9ee144b6cc21 -->
<!-- FUM-MD-RECENCY:END -->
