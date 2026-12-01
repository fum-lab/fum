"""Регрессии чтения закрытого отчёта из неизменяемых объектов Git."""
from __future__ import annotations

import copy
import importlib.util
import json
import os
import subprocess
import sys
import unittest
from pathlib import Path
from unittest import mock

from test_отчёты_о_запусках_проверок import ФикстураОтчётов, путь_запроса


def путь_проверяемой_реализации(путь: Path) -> Path:
    выбранный = os.environ.get("FUM_CHECKED_CODE_ROOT")
    if выбранный is None:
        return путь
    if not выбранный or not Path(выбранный).is_absolute():
        raise ValueError("корень проверяемой реализации должен быть явным абсолютным путём")
    return Path(выбранный) / путь.relative_to(Path(__file__).resolve().parents[3])


сценарии = путь_проверяемой_реализации(Path(__file__).resolve().parents[1] / "scripts")


class ТестыЧтенияЗакрытогоОтчёта(unittest.TestCase):
    def setUp(сам):
        изоляция = mock.patch.dict(os.environ, {"GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": os.devnull})
        изоляция.start()
        сам.addCleanup(изоляция.stop)
        сам.фикстура = ФикстураОтчётов()
        сам.addCleanup(сам.фикстура.очистить)
        сам.корень = сам.фикстура.корень
        путь = сам.корень / "Инструменты/fum-kompleksnaya-proverka-repozitoriya/scripts/run-smoke-check.py"
        путь.parent.mkdir(parents=True)
        путь.write_text('''import json, os
from pathlib import Path
план = [{"ключ_проверки": "Инструменты/пример/tests", "название": "Проверка фикстуры"}]
значение = {"схема": "fum.smoke-test-observations.v1", "идентификатор_запуска": os.environ["FUM_CHECK_RUN_ID"], "текущая_проверка": None, "план": план, "наблюдения": [{**план[0], "статус": "успешно", "длительность_наносекунды": 1}]}
Path(os.environ["FUM_CHECK_RUN_OBSERVATIONS_PATH"]).write_text(json.dumps(значение, ensure_ascii=False, sort_keys=True, indent=2) + "\\n")
''')
        (сам.корень / "результат.bin").write_bytes(bytes(range(256)))
        сам.гит("add", ".")
        сам.идентификатор = "00000000-0000-4000-8000-000000000111"
        итог = сам.фикстура.запустить(сам.идентификатор, sys.executable, str(путь))
        сам.assertEqual(итог.returncode, 0, итог.stderr)
        итог = сам.фикстура.выполнить("закрыть")
        сам.assertEqual(итог.returncode, 0, итог.stderr)
        сам.гит("add", ".")
        сам.гит("commit", "-qm", "Принятый этап фикстуры")
        сам.коммит = сам.гит("rev-parse", "HEAD").decode().strip()
        сам.файлы = {путь.name: путь.read_bytes() for путь in сам.фикстура.каталог_записей.iterdir()}
        сам.отчёт = сам.фикстура.отчёт.read_bytes()
        сам.имя = next(имя for имя in сам.файлы if имя != "снимок.json")
        sys.path.insert(0, str(сценарии))
        сам.addCleanup(sys.path.remove, str(сценарии))
        описание = importlib.util.spec_from_file_location("чтение_отчёта", сценарии / "закрытый_отчёт_из_гита.py")
        сам.модуль = importlib.util.module_from_spec(описание)
        описание.loader.exec_module(сам.модуль)

    def гит(сам, *аргументы):
        return subprocess.run(["git", "-C", str(сам.корень), *аргументы], check=True, capture_output=True).stdout

    def байты(сам, файлы=None, отчёт=None, запрос=путь_запроса):
        return сам.модуль.проверить_байты_закрытого_отчёта(запрос, сам.отчёт if отчёт is None else отчёт, сам.файлы if файлы is None else файлы)

    def test_действительный_отчёт_реальной_обёртки(сам):
        итог = сам.байты()
        сам.assertEqual(итог["финальный_запуск"], сам.идентификатор)
        сам.assertEqual(итог["запусков"], 1)
        сам.assertEqual(итог["состояние"], "проверен")

    def закрытые_раунды(сам, *, содержимое=None, содержимое_записи=None, гит=None):
        отчёты = importlib.import_module("отчёты_о_запусках_проверок")
        значение = json.loads(сам.файлы[сам.имя])
        значение["схема"] = отчёты.СХЕМА_ЗАПУСКА_С_РАУНДАМИ
        значение["отпечаток_содержимого"] = содержимое_записи or "sha256:" + "b" * 64
        значение["переход_схемы"] = None
        гит = гит or json.loads(сам.файлы["снимок.json"])["отпечаток_закрытия"]
        значение["профиль_проверки"]["отпечаток_снимка"] = гит
        запись = (Path(сам.имя), значение, отчёты.канонические_машинные_байты(значение))
        содержимое = содержимое or значение["отпечаток_содержимого"]
        снимок = отчёты.канонические_машинные_байты(
            отчёты.ожидаемый_снимок_раундов([запись], путь_запроса, гит, содержимое)
        )
        блок = отчёты.сформировать_блок_истории(
            [запись], отчёты.сформировать_закрытый_маркер(снимок), гит, содержимое
        )
        файлы = {сам.имя: запись[2], "снимок.json": снимок}
        return файлы, отчёты.заменить_управляемый_блок_в_байтах(сам.отчёт, блок)

    def test_закрытые_раунды_проверяют_оба_отпечатка_и_готовность(сам):
        файлы, отчёт = сам.закрытые_раунды()
        итог = сам.байты(файлы, отчёт)
        сам.assertEqual(итог["финальный_запуск"], сам.идентификатор)
        сам.assertEqual(итог["отпечаток_содержимого_закрытия"], "sha256:" + "b" * 64)
        несовпадающие, блок = сам.закрытые_раунды(содержимое="sha256:" + "c" * 64)
        with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
            сам.байты(несовпадающие, блок)
        with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
            сам.байты({**файлы, "снимок.json": файлы["снимок.json"] + b" "}, отчёт)
        with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
            сам.байты(файлы, отчёт.replace(b"sha256:", b"sha256:0", 1))

    def test_раунды_из_коммита_не_подтверждаются_без_связи_содержимого(сам):
        from unittest.mock import patch

        файлы, отчёт = сам.закрытые_раунды()
        связь = {"состояние": "подтверждён", "коммит": сам.коммит}
        with patch.object(сам.модуль, "прочитать_свидетельства_коммита", return_value=(отчёт, файлы)):
            with patch.object(сам.модуль, "связать_отпечаток_с_коммитом", return_value=связь):
                итог = сам.модуль.проверить_отчёт_в_коммите(сам.корень, сам.коммит, путь_запроса)
        сам.assertEqual(итог["связь"]["состояние"], "подтверждён")
        сам.assertEqual(итог["состояние"], "не подтверждён")
        сам.assertNotEqual(итог["связь_содержимого"]["состояние"], "подтверждён")

    def сохранить_раунды_в_коммите(сам, *, права=None, неотслеживаемый=False):
        отчёты = importlib.import_module("отчёты_о_запусках_проверок")
        if права is not None:
            (сам.корень / "результат.bin").chmod(права)
        if неотслеживаемый:
            (сам.корень / "дополнительный-вход.bin").write_bytes(b"untracked input")
        сам.гит("add", "-u")
        гит = отчёты.вычислить_отпечаток_снимка(сам.корень, Path(путь_запроса).parent)
        содержимое = отчёты.вычислить_отпечаток_содержимого(сам.корень, Path(путь_запроса).parent)
        файлы, отчёт = сам.закрытые_раунды(содержимое=содержимое, содержимое_записи=содержимое, гит=гит)
        for имя, данные in файлы.items():
            (сам.фикстура.каталог_записей / имя).write_bytes(данные)
        сам.фикстура.отчёт.write_bytes(отчёт)
        сам.гит("add", "-u")
        сам.гит("commit", "-qm", "Закрыть раунды v4")
        сам.коммит = сам.гит("rev-parse", "HEAD").decode().strip()
        return содержимое

    def test_канонические_права_и_байты_v4_связаны_с_историческим_коммитом(сам):
        исполняемый = сам.корень / "исполняемый.sh"
        исполняемый.write_bytes(b"#!/bin/sh\nexit 0\n")
        исполняемый.chmod(0o755)
        сам.гит("add", "--", "исполняемый.sh")
        сам.сохранить_раунды_в_коммите()
        (сам.корень / "результат.bin").write_bytes(b"dirty later")
        (сам.корень / "новый-вход.bin").write_bytes(b"later untracked")
        итог = сам.модуль.проверить_отчёт_в_коммите(сам.корень, сам.коммит, путь_запроса)
        сам.assertEqual(итог["состояние"], "подтверждён", итог)
        сам.assertEqual(итог["связь_содержимого"]["состояние"], "подтверждён")

    def test_сбой_запуска_и_тайм_аут_потока_гита_отклоняются(сам):
        with mock.patch.object(сам.модуль.subprocess, "Popen", side_effect=OSError("нет процесса")):
            with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
                with сам.модуль.поток_объектов(сам.корень):
                    сам.fail("поток не должен запускаться")

        чтение, запись = os.pipe()
        сам.addCleanup(os.close, чтение)
        сам.addCleanup(os.close, запись)
        процесс = mock.Mock()
        процесс.stdout.fileno.return_value = чтение
        поток = сам.модуль.ОграниченныйВыводGit(процесс)
        with mock.patch.object(сам.модуль.select, "select", return_value=([], [], [])):
            with сам.assertRaisesRegex(сам.модуль.ОшибкаОтчёта, "тайм-аут"):
                поток.прочитать(1)

    def test_сырой_режим_600_нельзя_восстановить_из_Git(сам):
        сам.сохранить_раунды_в_коммите(права=0o600)
        итог = сам.модуль.проверить_отчёт_в_коммите(сам.корень, сам.коммит, путь_запроса)
        сам.assertEqual(итог["состояние"], "не подтверждён")
        сам.assertNotEqual(итог["связь_содержимого"]["состояние"], "подтверждён")

    def test_неотслеживаемый_вход_нельзя_восстановить_из_коммита(сам):
        сам.сохранить_раунды_в_коммите(неотслеживаемый=True)
        итог = сам.модуль.проверить_отчёт_в_коммите(сам.корень, сам.коммит, путь_запроса)
        сам.assertEqual(итог["состояние"], "не подтверждён")
        сам.assertNotEqual(итог["связь_содержимого"]["состояние"], "подтверждён")

    def test_исключённый_объект_не_читается_а_недоступный_вход_отклоняется(сам):
        проекция = сам.корень / "Proyekcii/исключённый.bin"
        проекция.parent.mkdir()
        проекция.write_bytes(b"excluded projection")
        сам.гит("add", "--", "Proyekcii/исключённый.bin")
        сам.сохранить_раунды_в_коммите()
        исключённый = сам.гит("rev-parse", "HEAD:Proyekcii/исключённый.bin").decode().strip()
        объект = сам.корень / ".git/objects" / исключённый[:2] / исключённый[2:]
        сам.assertTrue(объект.is_file())
        объект.unlink()
        итог = сам.модуль.проверить_отчёт_в_коммите(сам.корень, сам.коммит, путь_запроса)
        сам.assertEqual(итог["состояние"], "подтверждён", итог)

        вход = сам.гит("rev-parse", "HEAD:результат.bin").decode().strip()
        объект = сам.корень / ".git/objects" / вход[:2] / вход[2:]
        сам.assertTrue(объект.is_file())
        объект.unlink()
        итог = сам.модуль.проверить_отчёт_в_коммите(сам.корень, сам.коммит, путь_запроса)
        сам.assertEqual(итог["состояние"], "не подтверждён")
        сам.assertEqual(итог["связь_содержимого"]["состояние"], "не восстановлен")

    def test_неизвестные_лишние_и_исчезнувшие_записи(сам):
        for имя in ("неизвестно.json", "возобновление.json", "вложенный/запись.json"):
            with сам.subTest(имя=имя), сам.assertRaises(сам.модуль.ОшибкаОтчёта):
                сам.байты({**сам.файлы, имя: b"{}\n"})
        for имя in сам.файлы:
            with сам.subTest(убрано=имя), сам.assertRaises(сам.модуль.ОшибкаОтчёта):
                сам.байты({ключ: значение for ключ, значение in сам.файлы.items() if ключ != имя})

    def test_повторные_ключи_и_нечисловые_константы(сам):
        for имя in сам.файлы:
            исходные = сам.файлы[имя]
            значение = json.loads(исходные)
            ключ = next(iter(значение))
            дубль = json.dumps(ключ, ensure_ascii=False).encode() + b":" + json.dumps(значение[ключ], ensure_ascii=False).encode() + b","
            for байты in (исходные.replace(b"{", b"{" + дубль, 1), '{"нечисло":NaN}'.encode()):
                with сам.subTest(имя=имя), сам.assertRaises(сам.модуль.ОшибкаОтчёта):
                    сам.байты({**сам.файлы, имя: байты})

    def test_подмена_маркера_блока_и_чужой_запрос(сам):
        for отчёт in (сам.отчёт.replace(b"sha256:", b"sha256:0", 1), сам.отчёт.replace("успешно".encode(), "неуспешно".encode(), 1)):
            with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
                сам.байты(отчёт=отчёт)
        with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
            сам.байты(запрос="Журнал/другая-сессия/запрос.md")

    def test_изменение_снимка_записи_и_неканонические_байты(сам):
        for имя in сам.файлы:
            with сам.subTest(имя=имя), сам.assertRaises(сам.модуль.ОшибкаОтчёта):
                сам.байты({**сам.файлы, имя: сам.файлы[имя] + b" "})
            значение = json.loads(сам.файлы[имя])
            значение["лишнее"] = True
            with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
                сам.байты({**сам.файлы, имя: json.dumps(значение).encode()})

    def test_чтение_исторического_коммита_без_изменения_рабочих_файлов(сам):
        сам.фикстура.отчёт.write_bytes(b"broken live report")
        (сам.фикстура.каталог_записей / "снимок.json").unlink()
        (сам.фикстура.каталог_записей / сам.имя).write_bytes(b"broken live record")
        (сам.корень / "результат.bin").write_bytes(b"local dirty")
        (сам.корень / "неотслеживаемый").write_text("Сохранить")
        сам.гит("update-index", "--assume-unchanged", "результат.bin")
        до = {путь.relative_to(сам.корень).as_posix(): (путь.read_bytes(), путь.stat().st_mode) for путь in сам.корень.rglob("*") if путь.is_file()}
        итог = сам.модуль.проверить_отчёт_в_коммите(сам.корень, сам.коммит, путь_запроса)
        после = {путь.relative_to(сам.корень).as_posix(): (путь.read_bytes(), путь.stat().st_mode) for путь in сам.корень.rglob("*") if путь.is_file()}
        сам.assertEqual(до, после)
        сам.assertEqual(итог["связь"]["состояние"], "подтверждён")
        сам.assertFalse(итог["завершение_обязательства_доказано"])

    def пересобрать(сам, значения, отпечаток=None):
        отчёты = importlib.import_module("отчёты_о_запусках_проверок")
        записи = []
        файлы = {}
        for значение in sorted(значения, key=lambda запись: запись["порядок"]):
            имя = str(значение["порядок"]) + "_" + значение["идентификатор"] + ".json"
            байты = отчёты.канонические_машинные_байты(значение)
            файлы[имя] = байты
            записи.append((Path(имя), значение, байты))
        отпечаток = отпечаток or json.loads(сам.файлы["снимок.json"])["отпечаток_закрытия"]
        снимок = отчёты.канонические_машинные_байты(отчёты.ожидаемый_снимок(записи, путь_запроса, отпечаток))
        файлы["снимок.json"] = снимок
        блок = отчёты.сформировать_блок(записи, отчёты.сформировать_закрытый_маркер(снимок), отпечаток)
        return файлы, отчёты.заменить_управляемый_блок_в_байтах(сам.отчёт, блок)

    def test_согласованный_снимок_без_приёмки_не_принимается(сам):
        основа = json.loads(сам.файлы[сам.имя])
        адресная = copy.deepcopy(основа)
        адресная.update({"план": None, "наблюдения": []})
        адресная["профиль_проверки"].update({"класс": "адресная", "полные_наборы": []})
        отказ = copy.deepcopy(основа)
        отказ.update({"статус": "неуспешно", "код_завершения": 1})
        отказ["наблюдения"][0]["статус"] = "неуспешно"
        хвост = copy.deepcopy(адресная)
        хвост.update({"порядок": 2, "идентификатор": "00000000-0000-4000-8000-000000000112"})
        лишнее = copy.deepcopy(основа)
        лишнее["недопустимое_поле"] = 1
        случаи = (([адресная], None), ([отказ], None), ([основа, хвост], None), ([основа], "sha256:" + "b" * 64), ([лишнее], None))
        for значения, отпечаток in случаи:
            файлы, отчёт = сам.пересобрать(значения, отпечаток)
            with сам.subTest(значения=значения, отпечаток=отпечаток), сам.assertRaises(сам.модуль.ОшибкаОтчёта):
                сам.байты(файлы, отчёт)

    def test_непроверенное_изменение_коммита_не_получает_приёмку(сам):
        (сам.корень / "результат.bin").write_bytes(b"unverified revision")
        сам.гит("add", ".")
        сам.гит("commit", "-qm", "Дополнительное изменение")
        коммит = сам.гит("rev-parse", "HEAD").decode().strip()
        итог = сам.модуль.проверить_отчёт_в_коммите(сам.корень, коммит, путь_запроса)
        сам.assertEqual(итог["связь"]["состояние"], "не восстановлен")
        сам.assertEqual(итог["состояние"], "не подтверждён")

    def test_исправленное_рабочее_дерево_не_исправляет_плохой_архив(сам):
        сам.фикстура.отчёт.write_bytes(b"broken archive")
        сам.гит("add", ".")
        сам.гит("commit", "-qm", "Плохой архив")
        коммит = сам.гит("rev-parse", "HEAD").decode().strip()
        сам.фикстура.отчёт.write_bytes(сам.отчёт)
        with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
            сам.модуль.проверить_отчёт_в_коммите(сам.корень, коммит, путь_запроса)

    def test_пустой_вложенный_каталог_гита_не_исчезает_из_инвентаря(сам):
        def записать_дерево(байты):
            return subprocess.run(["git", "-C", str(сам.корень), "mktree", "-z"], input=байты, check=True, capture_output=True).stdout.strip().decode()

        пустое = записать_дерево(b"")
        части = сам.фикстура.каталог_записей.relative_to(сам.корень).parts + ("пустой",)

        def добавить(дерево, остаток):
            if not остаток:
                return пустое
            записи = [строка for строка in сам.гит("ls-tree", "-z", дерево).split(b"\0") if строка]
            имя = остаток[0].encode()
            for номер, строка in enumerate(записи):
                метаданные, путь = строка.split(b"\t", 1)
                if путь == имя:
                    объект = добавить(метаданные.split()[2].decode(), остаток[1:])
                    записи[номер] = b"040000 tree " + объект.encode() + b"\t" + имя
                    break
            else:
                сам.assertEqual(len(остаток), 1)
                записи.append(b"040000 tree " + пустое.encode() + b"\t" + имя)
            return записать_дерево(b"\0".join(записи) + b"\0")

        дерево = добавить(сам.гит("rev-parse", сам.коммит + "^{tree}").strip().decode(), части)
        родитель = сам.гит("rev-parse", сам.коммит + "^").strip().decode()
        коммит = сам.гит("commit-tree", дерево, "-p", родитель, "-m", "Скрытый пустой каталог").strip().decode()
        with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
            сам.модуль.проверить_отчёт_в_коммите(сам.корень, коммит, путь_запроса)

    def test_тег_на_верный_блоб_не_подменяет_тип_объекта(сам):
        относительный = сам.фикстура.отчёт.relative_to(сам.корень).as_posix()
        объект = сам.гит("rev-parse", f"{сам.коммит}:{относительный}").decode().strip()
        данные_тега = f"object {объект}\ntype blob\ntag wrapped-report\ntagger FUM Tests <fum-tests@example.invalid> 1 +0000\n\nWrapped report\n".encode()
        тег = subprocess.run(["git", "-C", str(сам.корень), "hash-object", "-t", "tag", "-w", "--stdin"], input=данные_тега, capture_output=True, check=True).stdout.strip().decode()

        def подменить(дерево, части):
            записи = [строка for строка in сам.гит("ls-tree", "-z", дерево).split(b"\0") if строка]
            сырые = []
            for строка in записи:
                метаданные, имя = строка.split(b"\t", 1)
                режим, тип, объект = метаданные.split()
                if имя.decode() == части[0]:
                    объект = (тег if len(части) == 1 else подменить(объект.decode(), части[1:])).encode()
                сырые.append(режим.lstrip(b"0") + b" " + имя + b"\0" + bytes.fromhex(объект.decode()))
            return subprocess.run(["git", "-C", str(сам.корень), "hash-object", "--literally", "-t", "tree", "-w", "--stdin"], input=b"".join(сырые), capture_output=True, check=True).stdout.strip().decode()

        дерево = подменить(сам.гит("rev-parse", сам.коммит + "^{tree}").strip().decode(), Path(относительный).parts)
        родитель = сам.гит("rev-parse", сам.коммит + "^").strip().decode()
        коммит = сам.гит("commit-tree", дерево, "-p", родитель, "-m", "Тег вместо blob").strip().decode()
        with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
            сам.модуль.проверить_отчёт_в_коммите(сам.корень, коммит, путь_запроса)

    def test_пакет_сохраняет_двоичные_байты_и_отклоняет_нарушения_протокола(сам):
        первый, второй = "a" * 40, "b" * 40
        полезные = b"\x00\n\xff"
        пакет = первый.encode() + b" blob 0\n\n" + второй.encode() + b" blob 3\n" + полезные + b"\n"
        итог = сам.модуль.разобрать_пакет_объектов([первый, второй], пакет)
        сам.assertEqual(итог, {первый: b"", второй: полезные})
        нарушения = (
            пакет[:-1], пакет + b"extra", пакет.replace(b" blob 0", b" tag 0", 1),
            пакет.replace(первый.encode(), b"c" * 40, 1),
            пакет.replace(b" blob 3", b" blob -3"), пакет.replace(b" blob 3", b" blob x"),
            пакет.replace(b" blob 3", b" blob 4"), пакет.replace(b" blob 3", b" blob 2"),
            первый.encode() + b" missing\n", пакет.split(b"\n", 1)[0],
            пакет.replace(первый.encode(), первый[:8].encode(), 1),
            пакет.replace(b" blob 0\n\n", b" blob 0\n!", 1),
            второй.encode() + b" blob 0\n\n" + первый.encode() + b" blob 0\n\n",
        )
        for номер, байты in enumerate(нарушения):
            with сам.subTest(случай=номер), сам.assertRaises(сам.модуль.ОшибкаОтчёта):
                сам.модуль.разобрать_пакет_объектов([первый, второй], байты)
        with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
            сам.модуль.разобрать_пакет_объектов([первый, первый], пакет)

    def test_полный_идентификатор_и_обычные_файлы_обязательны(сам):
        for коммит in ("HEAD", сам.коммит[:12], "0" * 40):
            with сам.subTest(коммит=коммит), сам.assertRaises(сам.модуль.ОшибкаОтчёта):
                сам.модуль.проверить_отчёт_в_коммите(сам.корень, коммит, путь_запроса)
        относительный = сам.фикстура.отчёт.relative_to(сам.корень).as_posix()
        объект = сам.гит("rev-parse", f"{сам.коммит}:{относительный}").decode().strip()
        сам.гит("update-index", "--cacheinfo", f"120000,{объект},{относительный}")
        сам.гит("commit", "-qm", "Подменить тип отчёта")
        коммит = сам.гит("rev-parse", "HEAD").decode().strip()
        with сам.assertRaises(сам.модуль.ОшибкаОтчёта):
            сам.модуль.проверить_отчёт_в_коммите(сам.корень, коммит, путь_запроса)



class ТестПакетногоСбораGit(unittest.TestCase):
    @staticmethod
    def подготовить(ошибка_wait=None, *, код=0, лишние=b''):
        import ast
        import contextlib
        import threading
        путь = Path(__file__).resolve().parents[1] / 'scripts' / 'закрытый_отчёт_из_гита.py'
        дерево = ast.parse(путь.read_bytes())
        функция = next(x for x in дерево.body if isinstance(x, ast.FunctionDef) and x.name == 'поток_объектов')
        class Ошибка(RuntimeError): pass
        class Неизвестный(Ошибка): pass
        события = []
        class Файл:
            def __init__(self, имя): self.имя = имя
            def close(self): события.append(('close', self.имя))
        class Процесс:
            def __init__(self): self.stdin, self.stdout = Файл('stdin'), Файл('stdout')
            def wait(self, *, timeout):
                события.append(('wait', timeout))
                if ошибка_wait: raise ошибка_wait
                return код
            def poll(self): raise AssertionError('повторный poll')
            def kill(self): raise AssertionError('сигнал неизвестному процессу')
        процесс = Процесс()
        class API:
            PIPE = object(); DEVNULL = object(); TimeoutExpired = subprocess.TimeoutExpired
            @staticmethod
            def Popen(*args, **kwargs):
                события.append(('spawn', kwargs['env']))
                return процесс
        class Вывод:
            def __init__(self, p): self.процесс = p
            def прочитать(self, n, *, допустить_конец): return лишние
        безопасная_среда = {'PATH': '/bin:/usr/bin', 'GIT_OPTIONAL_LOCKS': '0',
                           'GIT_NO_REPLACE_OBJECTS': '1', 'GIT_NO_LAZY_FETCH': '1'}
        среда = {'contextmanager': contextlib.contextmanager, 'Path': Path, 'subprocess': API,
                 'ОшибкаОтчёта': Ошибка, '_НеизвестныйПотокGit': Неизвестный, '_замок_потока_git': threading.RLock(),
                 '_неизвестные_потоки_git': [], 'ОграниченныйВыводGit': Вывод,
                 'ограниченная_среда_чтения_гит': lambda: безопасная_среда}
        exec(compile(ast.Module(body=[функция], type_ignores=[]), '<batch>', 'exec'), среда)
        return среда, события, процесс, Ошибка

    def test_успех_собирает_ровно_раз(self):
        среда, события, процесс, _ = self.подготовить()
        with среда['поток_объектов'](Path('/fixture')): pass
        self.assertEqual(события[1:], [('close', 'stdin'), ('wait', 30), ('close', 'stdout')])
        self.assertEqual(среда['_неизвестные_потоки_git'], [])

    def test_неизвестный_wait_не_повторяет_сбор_или_закрытие(self):
        среда, события, процесс, Ошибка = self.подготовить(subprocess.TimeoutExpired('git', 30))
        with self.assertRaises(Ошибка):
            with среда['поток_объектов'](Path('/fixture')): pass
        self.assertEqual(события[1:], [('close', 'stdin'), ('wait', 30)])
        self.assertEqual(среда['_неизвестные_потоки_git'], [процесс])
        with self.assertRaises(Ошибка):
            with среда['поток_объектов'](Path('/fixture')): pass
        self.assertEqual(sum(1 for событие in события if событие[0] == 'spawn'), 1)

    def test_ненулевой_код_известен_и_не_блокирует_следующий_запуск(self):
        среда, события, процесс, Ошибка = self.подготовить(код=7)
        with self.assertRaises(Ошибка):
            with среда['поток_объектов'](Path('/fixture')): pass
        self.assertEqual(события[1:], [('close', 'stdin'), ('wait', 30), ('close', 'stdout')])
        self.assertEqual(среда['_неизвестные_потоки_git'], [])
        with self.assertRaises(Ошибка):
            with среда['поток_объектов'](Path('/fixture')): pass
        self.assertEqual(sum(1 for событие in события if событие[0] == 'spawn'), 2)

    def test_ошибка_тела_сохраняется_после_однократной_очистки(self):
        среда, события, процесс, Ошибка = self.подготовить()
        первичная = ValueError('bad blob')
        with self.assertRaises(ValueError) as поймана:
            with среда['поток_объектов'](Path('/fixture')): raise первичная
        self.assertIs(поймана.exception, первичная)
        self.assertEqual(события[1:], [('close', 'stdin'), ('close', 'stdout'), ('wait', 30)])
        self.assertEqual(среда['_неизвестные_потоки_git'], [])

    def test_лишние_байты_дают_известный_отказ_после_сбора(self):
        среда, события, процесс, Ошибка = self.подготовить(лишние=b'x')
        with self.assertRaises(Ошибка):
            with среда['поток_объектов'](Path('/fixture')): pass
        self.assertEqual(события[1:], [('close', 'stdin'), ('close', 'stdout'), ('wait', 30)])
        self.assertEqual(среда['_неизвестные_потоки_git'], [])

    def test_ошибка_тела_при_неизвестном_wait_сохраняет_первичную(self):
        среда, события, процесс, Ошибка = self.подготовить(subprocess.TimeoutExpired('git', 30))
        первичная = ValueError('bad blob')
        with self.assertRaises(ValueError) as поймана:
            with среда['поток_объектов'](Path('/fixture')): raise первичная
        self.assertIs(поймана.exception, первичная)
        self.assertEqual(события[1:], [('close', 'stdin'), ('close', 'stdout'), ('wait', 30)])
        self.assertEqual(среда['_неизвестные_потоки_git'], [процесс])

    def test_асинхронный_сбой_тела_оставляет_каналы_без_повторного_IO(self):
        среда, события, процесс, Ошибка = self.подготовить()
        with self.assertRaises(KeyboardInterrupt):
            with среда['поток_объектов'](Path('/fixture')): raise KeyboardInterrupt()
        self.assertEqual(len(события), 1)
        self.assertEqual(среда['_неизвестные_потоки_git'], [процесс])

    def test_предметный_ошибка_отчёта_очищает_и_сохраняет_первичную(self):
        среда, события, процесс, Ошибка = self.подготовить()
        первичная = Ошибка('неверный OID, тип или размер потокового blob Git')
        with self.assertRaises(Ошибка) as поймана:
            with среда['поток_объектов'](Path('/fixture')): raise первичная
        self.assertIs(поймана.exception, первичная)
        self.assertEqual(события[1:], [('close', 'stdin'), ('close', 'stdout'), ('wait', 30)])
        self.assertEqual(среда['_неизвестные_потоки_git'], [])

    def test_таймаут_потокового_чтения_сохраняет_unknown(self):
        среда, события, процесс, Ошибка = self.подготовить()
        with self.assertRaises(Ошибка):
            with среда['поток_объектов'](Path('/fixture')):
                raise среда['_НеизвестныйПотокGit']('тайм-аут потокового чтения Git')
        self.assertEqual(len(события), 1)
        self.assertEqual(среда['_неизвестные_потоки_git'], [процесс])

    def test_вложенные_потоки_собираются_по_одному_разу(self):
        среда, события, первый, Ошибка = self.подготовить()
        второй = type(первый)()
        процессы = [первый, второй]
        операции = []
        for номер, процесс in enumerate(процессы):
            процесс.stdin.close = lambda n=номер: операции.append((n, 'stdin'))
            процесс.stdout.close = lambda n=номер: операции.append((n, 'stdout'))
            процесс.wait = lambda *, timeout, n=номер: операции.append((n, 'wait', timeout)) or 0
        def создать(*args, **kwargs):
            события.append(('spawn', kwargs['env']))
            return процессы.pop(0)
        среда['subprocess'].Popen = создать
        with среда['поток_объектов'](Path('/outer')):
            with среда['поток_объектов'](Path('/inner')): pass
        self.assertEqual(операции, [(1, 'stdin'), (1, 'wait', 30), (1, 'stdout'),
                                    (0, 'stdin'), (0, 'wait', 30), (0, 'stdout')])
        self.assertEqual(среда['_неизвестные_потоки_git'], [])

    def test_другой_поток_закрыто_отказывает_без_spawn(self):
        import threading
        среда, события, процесс, Ошибка = self.подготовить()
        готов, отпустить = threading.Event(), threading.Event()
        def держать():
            with среда['_замок_потока_git']:
                готов.set(); отпустить.wait(3)
        t = threading.Thread(target=держать); t.start()
        try:
            self.assertTrue(готов.wait(3))
            with self.assertRaises(Ошибка):
                with среда['поток_объектов'](Path('/fixture')): pass
            self.assertEqual(события, [])
        finally:
            отпустить.set(); t.join(3)
            self.assertFalse(t.is_alive())

    def test_реальный_парсер_bad_blob_вызывает_безопасную_очистку(self):
        import ast
        import hashlib
        import re
        среда, события, процесс, Ошибка = self.подготовить()
        процесс.stdin.write = lambda data: len(data)
        class НеверныйПоток:
            def __init__(self, p): self.процесс = p
            def строка(self, предел): return b'invalid header\n'
        среда['ОграниченныйВыводGit'] = НеверныйПоток
        путь = Path(__file__).resolve().parents[1] / 'scripts' / 'закрытый_отчёт_из_гита.py'
        дерево = ast.parse(путь.read_bytes())
        парсер = next(x for x in дерево.body if isinstance(x, ast.FunctionDef)
                      and x.name == 'добавить_блоб_в_отпечаток')
        среда['re'] = re
        exec(compile(ast.Module(body=[парсер], type_ignores=[]), '<parser>', 'exec'), среда)
        with self.assertRaisesRegex(Ошибка, 'неверный OID'):
            with среда['поток_объектов'](Path('/fixture')) as поток:
                среда['добавить_блоб_в_отпечаток'](hashlib.sha256(), 'fixture', '0' * 40, поток)
        self.assertEqual(события[1:], [('close', 'stdin'), ('close', 'stdout'), ('wait', 30)])
        self.assertEqual(среда['_неизвестные_потоки_git'], [])


if __name__ == "__main__":
    unittest.main()
