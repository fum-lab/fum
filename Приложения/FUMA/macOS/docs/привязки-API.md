# Генерация нативных привязок FUMA

## Задание

Открой агенту чистые вычислительные функции macOS по их типизированным сигнатурам. Возьми имена из списка ниже, а параметры и результаты — из Swift Symbol Graph установленного SDK. Сгенерируй Swift-код прямых вызовов и включи его в приложение. Сохрани общий поток запросов, обработку ошибок и операцию `тип-содержимого`.

## Каталог и вызов

Операция `каталог-функций` принимает необязательные строковые аргументы `префикс` и `начало` (индекс с нуля). Результат — строка JSON с числом подходящих сигнатур `всего`, списком `функции` и индексом `далее`, если есть следующая страница. Каждая запись содержит полное имя операции с типами параметров и тип результата.

Вызови операцию по точному имени из каталога. Ключи аргументов — номера с единицы в порядке сигнатуры. Значение каждого аргумента — строка с числом или массивом чисел в формате JSON. Ответ содержит строку с JSON-значением результата либо код ошибки. При ошибке процесс продолжает приём строк.

Например, скалярное произведение векторов `[1,2,3]` и `[4,5,6]` равно `32`. Вектор из двух чисел вместо трёх должен дать `неверные-аргументы`.

## Разрешённые имена

Список задаёт область генерации при сборке. Данные запросов выбирают только уже собранные функции.

```json
{
  "модуль": "simd",
  "функции": [
    "abs", "acos", "acosh", "asin", "asinh",
    "atan", "atan2", "atanh", "cbrt", "ceil",
    "clamp", "cos", "cosh", "cospi", "cross",
    "distance", "distance_squared", "dot", "erf", "erfc",
    "exp", "exp10", "exp2", "expm1", "floor",
    "fma", "fmax", "fmin", "fmod", "fract",
    "hypot", "isfinite", "isinf", "isnan", "isnormal",
    "length", "length_squared", "lgamma", "log", "log10",
    "log1p", "log2", "max", "min", "mix",
    "nextafter", "norm_inf", "norm_one", "normalize", "pow",
    "project", "recip", "reduce_add", "reduce_max", "reduce_min",
    "reflect", "refract", "remainder", "rint", "round",
    "rsqrt", "sign", "simd_abs", "simd_all", "simd_any",
    "simd_bitselect", "simd_clamp", "simd_equal", "simd_fast_recip", "simd_fast_rsqrt",
    "simd_fract", "simd_make_char16", "simd_make_char2", "simd_make_char3", "simd_make_char32",
    "simd_make_char4", "simd_make_char64", "simd_make_char8", "simd_make_double2", "simd_make_double3",
    "simd_make_double4", "simd_make_double8", "simd_make_float16", "simd_make_float2", "simd_make_float3",
    "simd_make_float4", "simd_make_float8", "simd_make_half16", "simd_make_half2", "simd_make_half3",
    "simd_make_half32", "simd_make_half4", "simd_make_half8", "simd_make_int16", "simd_make_int2",
    "simd_make_int3", "simd_make_int4", "simd_make_int8", "simd_make_long2", "simd_make_long3",
    "simd_make_long4", "simd_make_long8", "simd_make_short16", "simd_make_short2", "simd_make_short3",
    "simd_make_short32", "simd_make_short4", "simd_make_short8", "simd_make_uchar16", "simd_make_uchar2",
    "simd_make_uchar3", "simd_make_uchar32", "simd_make_uchar4", "simd_make_uchar64", "simd_make_uchar8",
    "simd_make_uint16", "simd_make_uint2", "simd_make_uint3", "simd_make_uint4", "simd_make_uint8",
    "simd_make_ulong2", "simd_make_ulong3", "simd_make_ulong4", "simd_make_ulong8", "simd_make_ushort16",
    "simd_make_ushort2", "simd_make_ushort3", "simd_make_ushort32", "simd_make_ushort4", "simd_make_ushort8",
    "simd_max", "simd_min", "simd_mix", "simd_muladd", "simd_precise_recip",
    "simd_precise_rsqrt", "simd_recip", "simd_reduce_add", "simd_reduce_max", "simd_reduce_min",
    "simd_rsqrt", "simd_select", "simd_sign", "simd_smoothstep", "simd_step",
    "sin", "sinh", "sinpi", "smoothstep", "sqrt",
    "step", "tan", "tanh", "tanpi", "tgamma",
    "trunc"
  ]
}
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 06:32:32 MSK -->
<!-- content-sha256: sha256:84d3fd098c16cbe5f2615f346baba93696accd860af9102c433811c1022eb0a1 -->
<!-- FUM-MD-RECENCY:END -->
