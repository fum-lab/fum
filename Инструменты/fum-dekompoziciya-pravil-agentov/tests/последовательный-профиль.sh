#!/bin/bash
set -euo pipefail
v=Инструменты/fum-dekompoziciya-pravil-agentov/scripts/проверить-декомпозицию-правил.py
iv=Правила/агентов/инвентарь-правил.json
check() { python3 -B "$v" --корень-репозитория . "$@"; }
check маршрут --триггер диалог | jq -e '.["пути"]==[]'
grep -Fxq 'Перед выбором карточки и каждым шагом сверяй доступное: диалог с человеком → устранение неполадок → теория → архитектура → интеграция → код → тесты → действие.' AGENTS.md
test "$(wc -c < AGENTS.md)" -le 6144
grep -Fq 'Связывай указание с целью и областью действия' AGENTS.md
grep -Fq 'Один PR на принимаемый результат' AGENTS.md
grep -Fq 'При ожидании проверь другие доступные карточки' AGENTS.md
check маршрут --триггер код --триггер изменение --триггер git --триггер публикация |
    jq -e '.["пути"]==["Правила/агентов/последовательная-работа.md"]'
check маршрут --триггер источники | jq -e '.["пути"]|index("Правила/агентов/источники-описания-и-материалы.md")!=null'
check проверить
if check маршрут --триггер несуществующий; then exit 1; fi
if check --инвентарь Правила/агентов/инвентарь-правил.v1.json маршрут --триггер диалог; then exit 1; fi
# Отрицательные случаи подменяют ввод в памяти процесса, без файлов на диске.
python3 -I -S -B - "$v" "$iv" <<'PY'
import json, runpy, stat, sys
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
validator, inventory = map(Path, sys.argv[1:])
sys.path.insert(0, str(validator.parent))
main = runpy.run_path(str(validator))["главная"]
original = inventory.read_text(encoding="utf-8")
inputs = ['{"схема":1,"схема":2}']
for keys, value in [(["маршруты","код"], []), (["маршруты","диалог"], ["../x"]),
                    (["архив","commit"], "bad"), (["правила"], []), (["схема"], "неизвестно")]:
    manifest = json.loads(original)
    node = manifest
    for key in keys[:-1]:
        node = node[key]
    node[keys[-1]] = value
    inputs.append(json.dumps(manifest, ensure_ascii=False))
args = ["--корень-репозитория", ".", "проверить"]
read = Path.read_text
for data in inputs:
    with patch.object(Path, "read_text", lambda p, *a, **kw: data if p == inventory.absolute() else read(p,*a,**kw)):
        if main(args) == 0: raise SystemExit("Принят изменённый инвентарь")
lstat = Path.lstat
with patch.object(Path, "lstat", lambda p: SimpleNamespace(st_mode=stat.S_IFLNK) if p == inventory.absolute() else lstat(p)):
    if main(args) == 0: raise SystemExit("Принята символическая ссылка")
PY
grep -Fq 'Временная память FUM запрещена' AGENTS.md
grep -Fq 'времени и лимита LLM' Правила/агентов/последовательная-работа.md
grep -Fq 'Избегай дублирования кода' Правила/агентов/последовательная-работа.md
echo 'Проверен последовательный профиль'
