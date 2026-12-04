# Начальные привязки Glibc для ARM64 GNU/Linux

Выборка для генерации регистраций рантайма и трансляции в Swift из графа `unistd.h`. Поле `расширитьДоInt` сохраняет тип результата шести опубликованных операций.

```json
{
  "модуль": "Glibc",
  "сигнатуры": [
    "Glibc.getegid()",
    "Glibc.geteuid()",
    "Glibc.getgid()",
    "Glibc.getpagesize()",
    "Glibc.getpid()",
    "Glibc.getppid()",
    "Glibc.getuid()"
  ],
  "расширитьДоInt": [
    "Glibc.getegid()",
    "Glibc.geteuid()",
    "Glibc.getgid()",
    "Glibc.getpid()",
    "Glibc.getppid()",
    "Glibc.getuid()"
  ]
}
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-05 00:44:59 MSK -->
<!-- content-sha256: sha256:6ce3087fb053806cd05f6d2155aca238aab41fb155e690c64a54443556a760e3 -->
<!-- FUM-MD-RECENCY:END -->
