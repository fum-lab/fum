# CoreGraphics. Геометрия

Граф расширений `CoreGraphics@CoreFoundation.symbols.json` задаёт методы, свойства и конструкторы. Для членов экземпляра получатель передаётся первым. Вызов `CoreGraphics.CGRect.init(x:Int,y:Int,width:Int,height:Int)` с аргументами `1`, `2`, `3`, `4` создаёт прямоугольник `[[1,2],[3,4]]`. Формат точки и размера — массив из двух чисел, прямоугольника — `[[x,y],[ширина,высота]]`, преобразования — `[a,b,c,d,tx,ty]`. Например, смещение `[[1,2],[3,4]]` на `(8,−1)` даёт `[[9,1],[3,4]]`.

```json
{
  "модуль": "CoreGraphics",
  "сигнатуры": [
    "CoreGraphics.CGAffineTransform.identity()",
    "CoreGraphics.CGAffineTransform.init(CGFloat,CGFloat,CGFloat,CGFloat,CGFloat,CGFloat)",
    "CoreGraphics.CGAffineTransform.init(rotationAngle:CGFloat)",
    "CoreGraphics.CGAffineTransform.init(scaleX:CGFloat,y:CGFloat)",
    "CoreGraphics.CGAffineTransform.init(translationX:CGFloat,y:CGFloat)",
    "CoreGraphics.CGPoint.init(x:Double,y:Double)",
    "CoreGraphics.CGPoint.init(x:Int,y:Int)",
    "CoreGraphics.CGPoint.zero()",
    "CoreGraphics.CGRect.init(x:CGFloat,y:CGFloat,width:CGFloat,height:CGFloat)",
    "CoreGraphics.CGRect.init(x:Double,y:Double,width:Double,height:Double)",
    "CoreGraphics.CGRect.init(x:Int,y:Int,width:Int,height:Int)",
    "CoreGraphics.CGRect.zero()",
    "CoreGraphics.CGSize.init(width:Double,height:Double)",
    "CoreGraphics.CGSize.init(width:Int,height:Int)",
    "CoreGraphics.CGSize.zero()",
    "CoreGraphics.CGVector.init(dx:Double,dy:Double)",
    "CoreGraphics.CGVector.init(dx:Int,dy:Int)",
    "CoreGraphics.CGVector.zero()"
  ],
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
<!-- last-content-edit: 2026-12-02 07:40:58 MSK -->
<!-- content-sha256: sha256:0704c5cd5fc6ddb4f4b4fac91a5b981ffcc35eeff78eff6f8850586c1bd8d29a -->
<!-- FUM-MD-RECENCY:END -->
