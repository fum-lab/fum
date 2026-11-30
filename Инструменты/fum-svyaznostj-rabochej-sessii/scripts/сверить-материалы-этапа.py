#!/usr/bin/env python3
"""Ранняя сверка покрытия: только чтение, без глобального обхода Markdown."""
from __future__ import annotations

import argparse
import hashlib
import importlib.util
import json
import math
import os
from pathlib import Path, PurePosixPath
import re
import selectors
import signal
import stat
import subprocess
import sys
import time
from urllib.parse import unquote


def загрузить_связность():
    путь = Path(__file__).with_name('check-session-coherence.py')
    описание = importlib.util.spec_from_file_location('связность_раннего_охвата', путь)
    модуль = importlib.util.module_from_spec(описание)
    sys.modules[описание.name] = модуль
    описание.loader.exec_module(модуль)
    return модуль


СВЯЗНОСТЬ = загрузить_связность()


def хэш(байты):
    return hashlib.sha256(байты).hexdigest()


def выполнить_git(корень, *аргументы):
    допустимые = {
        ('rev-parse', '--show-toplevel'),
        ('rev-parse', '--show-toplevel', 'HEAD'),
        ('rev-parse', 'HEAD'),
        ('symbolic-ref', 'HEAD'),
        ('ls-files', '--stage', '-z'),
    }
    if аргументы not in допустимые:
        raise ValueError('Git-команда не допущена к ранней сверке')
    return _прочитать_гит(корень, *аргументы)


def прочитать_пару_из_дерева(корень, коммит, запрос, *, чтение=None):
    аргументы = _аргументы_чтения_пары(коммит, запрос)
    return _прочитать_гит(корень, *аргументы) if чтение is None else чтение(*аргументы)


def прочитать_байты_пары_состояния(корень, коммит, запрос):
    """Прочитать два обычных blob из C, пока та же пара закреплена в HEAD."""
    _, _, _, _, _, запрос, отчёт = _аргументы_чтения_пары(коммит, запрос)
    if not корень.is_absolute() or корень.resolve(strict=True) != корень:
        raise ValueError('Для пары состояния нужен физический корень')
    срок = time.monotonic() + 30
    среда = {**_ограниченная_среда_git('/usr/bin:/bin'), 'GIT_ALLOW_PROTOCOL': ''}
    команда = ['/usr/bin/git', '-C', str(корень), '--no-pager', '-c', 'core.fsmonitor=false',
               '-c', f'core.hooksPath={os.devnull}', '-c', 'protocol.allow=never']

    def читать(*аргументы, предел_вывода=16 * 1024, вход=None):
        return _снять_потоки_статуса([*команда, *аргументы], среда, срок=срок,
                                     предел_вывода=предел_вывода, входные_байты=вход)

    if читать('rev-parse', '--show-toplevel') != os.fsencode(корень) + b'\n':
        raise ValueError('Для пары состояния нужен корень Git-репозитория')
    вершина = читать('rev-parse', '--verify', 'HEAD')
    if re.fullmatch(rb'[0-9a-f]{%d}\n' % len(коммит), вершина) is None:
        raise ValueError('Не подтверждён HEAD пары состояния')
    список = ('--literal-pathspecs', 'ls-tree', '-l', '-z')
    исходные = читать(*список, коммит + '^{commit}', '--', запрос, отчёт)
    if вершина[:-1].decode('ascii') != коммит:
        if читать(*список, вершина[:-1].decode('ascii'), '--', запрос, отчёт) != исходные:
            raise ValueError('HEAD-пара отличается от launch C')
    файлы = {}
    объекты = {}
    строки = исходные.split(b'\0')
    if строки[-1] or len(строки) != 3:
        raise ValueError('Git должен вернуть полную пару состояния')
    for строка in строки[:-1]:
        метка, табуляция, путь = строка.partition(b'\t')
        имя = путь.decode('utf-8')
        поля = метка.split()
        if (not табуляция or имя not in (запрос, отчёт) or имя in файлы or len(поля) != 4
                or поля[:2] not in ([b'100644', b'blob'], [b'100755', b'blob'])
                or re.fullmatch(rb'[0-9a-f]{%d}' % len(коммит), поля[2]) is None):
            raise ValueError('Файл пары состояния должен быть обычным blob')
        режим, _, oid, длина = поля
        if not длина.isdigit() or int(длина) > 4 * 1024 * 1024:
            raise ValueError('Файл пары состояния превышает границу размера')
        размер = int(длина)
        if объекты.setdefault(oid, размер) != размер:
            raise ValueError('Не совпал размер одного Git-объекта пары')
        файлы[имя] = (int(режим[-3:], 8), oid)

    предел = sum(размер + len(oid) + len(str(размер)) + 8 for oid, размер in объекты.items())
    поток = читать('cat-file', '--batch', предел_вывода=предел, вход=b'\n'.join(объекты) + b'\n')
    данные = _разобрать_объекты_архива_запусков(поток, объекты)
    if читать('rev-parse', '--verify', 'HEAD') != вершина:
        raise ValueError('HEAD изменился при чтении пары состояния')
    return {имя: (режим, данные[oid]) for имя, (режим, oid) in файлы.items()}


def _аргументы_чтения_пары(коммит, запрос):
    if not isinstance(коммит, str) or not isinstance(запрос, str):
        raise ValueError('Нужны полный OID и точный запрос пары Журнала')
    части = запрос.split('/')
    if (len(коммит) not in (40, 64) or any(знак not in '0123456789abcdef' for знак in коммит)
            or len(части) != 3 or части[0] != 'Журнал' or части[2] != 'запрос.md'
            or части[1] in ('', '.', '..', '.git') or '\0' in запрос):
        raise ValueError('Нужны полный OID и точный запрос пары Журнала')
    отчёт = PurePosixPath(запрос).with_name('отчёт.md').as_posix()
    return ('--literal-pathspecs', 'ls-tree', '-z', коммит, '--', запрос, отчёт)


def _ограниченная_среда_git(путь_поиска):
    return {
        'PATH': путь_поиска, 'LC_ALL': 'C',
        'GIT_OPTIONAL_LOCKS': '0', 'GIT_NO_LAZY_FETCH': '1',
        'GIT_NO_REPLACE_OBJECTS': '1', 'GIT_CONFIG_NOSYSTEM': '1',
        'GIT_CONFIG_GLOBAL': os.devnull, 'GIT_ATTR_NOSYSTEM': '1',
        'GIT_TERMINAL_PROMPT': '0',
    }


def _прочитать_гит(корень, *аргументы):
    return subprocess.check_output(
        ['git', '-C', str(корень), '-c', 'core.fsmonitor=false', *аргументы],
        env=_ограниченная_среда_git(os.defpath), stdin=subprocess.DEVNULL, timeout=30,
    )


def точный_путь(корень, имя, кэш=None):
    if not isinstance(имя, str) or not имя or Path(имя).is_absolute() or any(часть in ('', '.', '..', '.git') for часть in имя.split('/')):
        raise ValueError(f'Требуется точная относительная цель: {имя!r}')
    путь = корень
    if кэш is None: кэш = {}
    for часть in имя.split('/'):
        путь = путь / часть
        if путь.is_symlink():
            raise ValueError(f'Символическая ссылка в цели: {имя}')
        фактический = СВЯЗНОСТЬ.actual_case_path(путь, корень, кэш)
        if фактический is not None and фактический != путь:
            raise ValueError(f'Неверный регистр цели: {имя}')
        if путь.exists() and фактический is None:
            raise ValueError(f'Не удалось подтвердить точную цель: {имя}')
    return путь


def прочитать_статус(корень):
    байты = выполнить_git(корень, 'status', '--porcelain=v1', '-z', '--untracked-files=all',
                          '--ignore-submodules=none')
    return разобрать_статус(байты)


def прочитать_статус_фикстуры(корень: Path, область: Path, исполнитель: Path, отпечаток: str):
    """Снять статус только в собственной физической временной области."""
    временные = Path('/private/tmp')
    if (not область.is_relative_to(временные) or область == временные
            or not корень.is_relative_to(область) or область.resolve(strict=True) != область
            or stat.S_IMODE(область.stat().st_mode) != 0o700):
        raise ValueError('Нужна собственная физическая временная область 0700')
    читать = _подготовить_изолированное_чтение_git(корень, (область,), исполнитель, отпечаток)
    return _статус_от_читателя(читать)


def прочитать_статус_с_явной_базой(корень: Path, база: Path, исполнитель: Path, отпечаток: str):
    """Адресный опытный вход для физического дерева с отдельно выбранной Git-базой."""
    читать = _подготовить_чтение_с_явной_базой(корень, база, исполнитель, отпечаток)
    return _статус_от_читателя(читать)


def _подготовить_чтение_с_явной_базой(корень, база, исполнитель, отпечаток, *, запрос=None,
                                    для_свежести=False, цели_фасада=None, пути_снимка=None,
                                    для_индекса=False, для_идентичности=False, архив_запусков=None, коммит_квитанции=None,
                                    цели_публикации=(), крайний_срок=None, проверить_отмену=None,
                                    без_чтения_областей=()):
    """Связать явную базу с общим каталогом Git рабочего дерева."""
    if база.name != '.git' or база.is_relative_to(корень) or корень.is_relative_to(база):
        raise ValueError('Нужна отдельная явно выбранная база .git')
    return _подготовить_изолированное_чтение_git(корень, (корень, база), исполнитель, отпечаток,
                                                запрос=запрос, для_свежести=для_свежести,
                                                без_чтения_областей=без_чтения_областей,
                                                цели_фасада=цели_фасада, пути_снимка=пути_снимка,
                                                для_индекса=для_индекса, для_идентичности=для_идентичности,
                                                явная_база=база, архив_запусков=архив_запусков,
                                                коммит_квитанции=коммит_квитанции,
                                                цели_публикации=цели_публикации,
                                                крайний_срок=крайний_срок, проверить_отмену=проверить_отмену)


ПРЕДЕЛ_АРХИВА_ЗАПУСКОВ = 16 * 1024 * 1024
_ПРЕДЕЛ_АРГУМЕНТОВ_АРХИВА = 64 * 1024
_АРХИВ_ТЕКУЩЕЙ_ВЕРШИНЫ = object()


def прочитать_архив_запусков(корень, база, исполнитель, отпечаток, коммит, сессии):
    """Читать точный коммит либо закрытые снимки текущего HEAD при коммит=None."""
    if коммит is not None and re.fullmatch(r'[0-9a-f]{40}|[0-9a-f]{64}', коммит) is None:
        raise ValueError('Для архива запусков нужен полный OID коммита')
    сессии = tuple(сессии)
    if not сессии or len(set(сессии)) != len(сессии) or any(
        re.fullmatch(r'Журнал/[^/\\\x00-\x1f]+/запрос\.md', имя) is None
        or PurePosixPath(имя).as_posix() != имя or PurePosixPath(имя).parts[1] == '..'
        for имя in сессии
    ):
        raise ValueError('Для архива нужен точный неповторяющийся состав сессий')
    читать = _подготовить_чтение_с_явной_базой(
        корень, база, исполнитель, отпечаток,
        архив_запусков=_АРХИВ_ТЕКУЩЕЙ_ВЕРШИНЫ if коммит is None else коммит)
    return читать(сессии)


def _пакеты_путей_архива(сессии):
    пакет = []
    длина = 0
    for запрос in сессии:
        папка = PurePosixPath(запрос).parent
        пути = (запрос, str(папка / 'отчёт.md'), str(папка / 'материалы/запуски-проверок'))
        добавка = sum(len(os.fsencode(путь)) + 1 for путь in пути)
        if пакет and длина + добавка > _ПРЕДЕЛ_АРГУМЕНТОВ_АРХИВА:
            yield пакет
            пакет = []
            длина = 0
        пакет.extend(пути)
        длина += добавка
    if пакет:
        yield пакет


def _состав_архива_запусков(вывод, сессии, длина_oid, *, только_со_снимком=False):
    if вывод and not вывод.endswith(b'\0'):
        raise ValueError('Неполный перечень Git-архива запусков')
    состав = {имя: {} for имя in сессии}
    объекты = {}
    for строка in вывод.split(b'\0')[:-1]:
        поля, разделитель, путь = строка.partition(b'\t')
        if not разделитель:
            raise ValueError('Неверная строка перечня Git-архива')
        текст = путь.decode('utf-8')
        части = текст.split('/')
        if len(части) < 3:
            continue
        сессия = '/'.join((*части[:2], 'запрос.md'))
        if сессия not in состав:
            continue
        имя = '/'.join(части[2:])
        if имя not in {'запрос.md', 'отчёт.md'} and not имя.startswith('материалы/запуски-проверок/'):
            continue
        метка = поля.split()
        if (len(метка) != 4 or метка[:2] not in ([b'100644', b'blob'], [b'100755', b'blob'])
            or re.fullmatch(rb'[0-9a-f]{%d}' % длина_oid, метка[2]) is None
            or not метка[3].isdigit() or имя in состав[сессия]):
            raise ValueError(f'Необычный или повторный файл Git-архива: {текст}')
        состав[сессия][имя] = метка[2], int(метка[3])
    имя_снимка = 'материалы/запуски-проверок/снимок.json'
    if только_со_снимком:
        состав = {сессия: файлы for сессия, файлы in состав.items() if имя_снимка in файлы}
    for сессия, файлы in состав.items():
        if not {'запрос.md', 'отчёт.md', имя_снимка} <= файлы.keys():
            raise ValueError(f'Неполная сессия в Git-архиве: {сессия}')
        for имя, (oid, размер) in файлы.items():
            if имя != 'запрос.md' and объекты.setdefault(oid, размер) != размер:
                raise ValueError('Противоречивый размер одного Git-объекта архива')
    return состав, объекты


def _разобрать_объекты_архива_запусков(вывод, объекты):
    результат = {}
    начало = 0
    for oid, размер in объекты.items():
        байты_размера = str(размер).encode('ascii')
        заголовок = oid + b' blob ' + байты_размера + b'\n'
        if not вывод.startswith(заголовок, начало):
            raise ValueError('Не совпал заголовок Git-объекта архива')
        начало += len(заголовок)
        конец = начало + размер
        данные = вывод[начало:конец]
        расчёт = hashlib.sha1() if len(oid) == 40 else hashlib.sha256()
        расчёт.update(b'blob ' + байты_размера + b'\0')
        расчёт.update(данные)
        if вывод[конец:конец + 1] != b'\n' or расчёт.hexdigest().encode('ascii') != oid:
            raise ValueError('Не совпали граница или хэш Git-объекта архива')
        результат[oid] = данные
        начало = конец + 1
    if начало != len(вывод):
        raise ValueError('После Git-объектов архива остались лишние байты')
    return результат


def _аргументы_статуса(области=()):
    команда = ('status', '--porcelain=v1', '-z', '--untracked-files=all', '--ignore-submodules=none')
    if области:
        return (*команда, '--no-renames', *СВЯЗНОСТЬ.исключения_корневых_областей_гита(области))
    return команда


def _статус_от_читателя(читать, *, без_чтения_областей=()):
    области = СВЯЗНОСТЬ.корневые_области(без_чтения_областей)
    результат = разобрать_статус(читать(*_аргументы_статуса(области)))
    if области and any(Path(имя).parts[0] in области for имя in результат[2]):
        raise ValueError('Git status вернул путь исключённой области')
    return результат


_КОРНИ_ИЗОЛЯЦИИ_GIT = ('/Users', '/Volumes', '/private/tmp', '/private/var/folders', '/private/var/tmp')


def _начало_изолированного_git(области, исполнитель, *, исключённые_пути=(), точные_входы=()):
    ограничиваемые = _КОРНИ_ИЗОЛЯЦИИ_GIT
    исключения = ''.join(' (require-not (subpath ' + json.dumps(str(путь), ensure_ascii=False) + '))'
                        for путь in области)
    исключения += ''.join(' (require-not (literal ' + json.dumps(str(путь), ensure_ascii=False) + '))'
                         for путь in точные_входы)
    чтение = ''.join('(deny file-read-data (require-all (subpath ' + json.dumps(str(путь)) + ')'
                    + исключения + '))\n' for путь in ограничиваемые)
    чтение += ''.join('(deny file-read-data (require-all (subpath '
                      + json.dumps(str(путь), ensure_ascii=False) + ') (require-not (vnode-type DIRECTORY))))\n'
                      for путь in исключённые_пути)
    путь_git = json.dumps(str(исполнитель), ensure_ascii=False)
    профиль = ('(version 1)\n(allow default)\n'
               '(deny file-write*)\n(allow file-write-data (literal "/dev/null"))\n'
               '(deny network*)\n' + чтение
               + '(deny process-exec)\n(allow process-exec (literal ' + путь_git + '))\n')
    return ['/usr/bin/sandbox-exec', '-p', профиль, str(исполнитель)]


def ограничить_процесс_связности(корень, база, исполнитель, отпечаток, области, точные_входы):
    """Применить единый профиль к отдельному процессу связности и его Git."""
    import ctypes
    import project_files
    области = СВЯЗНОСТЬ.корневые_области(области)
    if (sys.platform != 'darwin' or not области or project_files._профиль_связности is not None
            or база.name != '.git' or база.is_relative_to(корень) or корень.is_relative_to(база)
            or исполнитель.name != 'git' or re.fullmatch('[0-9a-f]{64}', отпечаток) is None):
        raise ValueError('Неверная граница единого профиля связности')
    for путь in (корень, база, исполнитель, *точные_входы):
        if not путь.is_absolute() or путь.resolve(strict=True) != путь:
            raise ValueError('Единый профиль требует точные физические входы')
    if hashlib.sha256(исполнитель.read_bytes()).hexdigest() != отпечаток:
        raise ValueError('Изменился исполнитель Git единого профиля')
    инструменты = Path(__file__).resolve(strict=True).parents[2]
    if инструменты.name != 'Инструменты':
        raise ValueError('Не найден физический каталог кода связности')
    корень_правил = инструменты.parent
    if корень_правил != корень:
        правила = корень_правил / 'Правила'
        темы = правила / 'агентов'
        индексы = корень_правил / 'Индексы'
        точные_входы = (*точные_входы, корень_правил, правила, темы,
            корень_правил / 'AGENTS.md', темы / 'инвентарь-правил.json',
            темы / 'журнал-и-происхождение.md', темы / 'проверки-коммит-и-публикация.md',
            индексы, индексы / 'состав-журнала.json', индексы / 'навигация-журнала.md')
        if any(путь != путь.resolve(strict=True) for путь in точные_входы):
            raise ValueError('Нормы единого профиля требуют точные физические пути')
    команда = _начало_изолированного_git((корень, база, инструменты), исполнитель,
        исключённые_пути=tuple(корень / имя for имя in области), точные_входы=точные_входы)
    до = корень.lstat()
    библиотека = ctypes.CDLL('/usr/lib/libsandbox.1.dylib')
    библиотека.sandbox_init.argtypes = (ctypes.c_char_p, ctypes.c_uint64, ctypes.POINTER(ctypes.c_char_p))
    библиотека.sandbox_init.restype = ctypes.c_int
    библиотека.sandbox_free_error.argtypes = (ctypes.c_char_p,)
    библиотека.sandbox_free_error.restype = None
    ошибка = ctypes.c_char_p()
    try:
        if библиотека.sandbox_init(команда[2].encode('utf-8'), 0, ctypes.byref(ошибка)) != 0:
            raise OSError('macOS отклонила единый профиль связности')
    finally:
        if ошибка:
            библиотека.sandbox_free_error(ошибка)
    после = корень.lstat()
    if not os.path.samestat(до, после) or not stat.S_ISDIR(после.st_mode):
        raise ValueError('Корень изменился при установке единого профиля')
    project_files._профиль_связности = (корень, база, исполнитель, отпечаток, области,
        (после.st_dev, после.st_ino))


def _проверить_конечный_срок(срок):
    try:
        конечный = type(срок) in (int, float) and math.isfinite(срок)
    except OverflowError:
        конечный = False
    if not конечный:
        raise ValueError('Для Git-чтения нужен конечный срок')


def _подготовить_изолированное_чтение_git(корень, области, исполнитель, отпечаток, *, запрос=None,
                                          для_свежести=False, цели_фасада=None, пути_снимка=None,
                                          для_индекса=False, для_идентичности=False, явная_база=None,
                                          архив_запусков=None, коммит_квитанции=None, цели_публикации=(), крайний_срок=None,
                                          проверить_отмену=None, без_чтения_областей=()):
    области_свежести = СВЯЗНОСТЬ.корневые_области(без_чтения_областей)
    if области_свежести:
        if not для_свежести:
            raise ValueError("Исключения областей требуют режима чтения свежести")
        if (пути_снимка is not None and not пути_снимка) or архив_запусков is not None:
            raise ValueError("Неограниченный снимок или архив несовместим с исключением областей")
        корни_исключений = {имя.casefold() for имя in области_свежести}
        for имя in (*(() if запрос is None else (запрос,)),
                    *(цели_фасада or ()), *цели_публикации):
            if (имя.split('/')[0].casefold() in корни_исключений
                    or СВЯЗНОСТЬ.путь_вне_чтения(PurePosixPath(имя), области_свежести)):
                raise ValueError("Явная цель Git находится вне области чтения свежести")
            точный_путь(корень, имя)
    if проверить_отмену is not None:
        проверить_отмену()
    if крайний_срок is not None:
        _проверить_конечный_срок(крайний_срок)
        if крайний_срок <= time.monotonic():
            raise ValueError('Истёк срок чтения Git status')
    срок = time.monotonic() + 30
    if крайний_срок is not None:
        срок = min(срок, крайний_срок)
    if коммит_квитанции is not None and (type(коммит_квитанции) is not str
            or re.fullmatch(r'(?:[0-9a-f]{40}|[0-9a-f]{64})', коммит_квитанции) is None):
        raise ValueError('Для чтения квитанции нужен полный OID коммита')
    ограничиваемые = tuple(map(Path, _КОРНИ_ИЗОЛЯЦИИ_GIT))
    if (sys.platform != 'darwin' or not исполнитель.is_absolute()
            or any(путь.resolve(strict=True) != путь for путь in (корень, *области, исполнитель))
            or any(not any(путь != предок and путь.is_relative_to(предок) for предок in ограничиваемые)
                   for путь in области)):
        raise ValueError('Нужны физические пути дерева, его метаданных и Git на macOS')
    for область in области:
        метка = область.stat()
        if not stat.S_ISDIR(метка.st_mode) or метка.st_uid != os.geteuid() or метка.st_mode & 0o022:
            raise ValueError('Нужна собственная область Git без записи другими пользователями')
    признак_гит = (корень / '.git').lstat().st_mode
    if (not корень.is_dir() or not (stat.S_ISREG(признак_гит) or stat.S_ISDIR(признак_гит))
            or исполнитель.name != 'git' or not исполнитель.is_file()):
        raise ValueError('Нужны дерево с .git и явный файл Git')

    def сверить_исполнителя():
        def проверить_срок():
            if проверить_отмену is not None:
                проверить_отмену()
            остаток = срок - time.monotonic()
            if not math.isfinite(остаток) or остаток <= 0:
                raise ValueError('Истёк срок сверки исполнителя Git')

        def метка(сведения):
            return (сведения.st_dev, сведения.st_ino, сведения.st_mode, сведения.st_size,
                    сведения.st_mtime_ns, сведения.st_ctime_ns)

        ошибка = 'Изменился выбранный исполняемый файл Git'
        проверить_срок()
        до = исполнитель.lstat()
        if not stat.S_ISREG(до.st_mode) or до.st_size <= 0:
            raise ValueError(ошибка)
        fd = os.open(исполнитель, os.O_RDONLY | os.O_NONBLOCK | os.O_NOFOLLOW | os.O_CLOEXEC)
        try:
            if метка(os.fstat(fd)) != метка(до):
                raise ValueError(ошибка)
            digest = hashlib.sha256()
            осталось = до.st_size
            while осталось:
                проверить_срок()
                блок = os.read(fd, min(65536, осталось))
                if not блок:
                    raise ValueError(ошибка)
                digest.update(блок)
                осталось -= len(блок)
            проверить_срок()
            if (os.read(fd, 1) or метка(os.fstat(fd)) != метка(до)
                    or метка(исполнитель.lstat()) != метка(до)
                    or исполнитель.resolve(strict=True) != исполнитель or digest.hexdigest() != отпечаток):
                raise ValueError(ошибка)
            проверить_срок()
        finally:
            os.close(fd)

    if цели_фасада is not None:
        if type(цели_фасада) is not tuple or not цели_фасада:
            raise ValueError('Для Git-чтения фасада нужен точный непустой состав целей')
        кэш = {}
        for имя in цели_фасада:
            if type(имя) is not str or '\0' in имя or any(часть.casefold() == '.git' for часть in имя.split('/')):
                raise ValueError('Неверная цель Git-чтения фасада')
            точный_путь(корень, имя, кэш)
        if len(цели_фасада) != len(set(цели_фасада)):
            raise ValueError('Повтор цели Git-чтения фасада')
    if цели_публикации:
        if (type(цели_публикации) is not tuple or not для_индекса
                or len(цели_публикации) != len(set(цели_публикации))):
            raise ValueError('Публикационное Git-чтение требует точный состав индекса')
        for имя in цели_публикации:
            точный_путь(корень, имя)
    команды_публикации = {('cat-file', 'blob', ':0:' + имя) for имя in цели_публикации}
    сверить_исполнителя()
    import project_files
    профиль_связности = project_files._профиль_связности
    if профиль_связности is None:
        начало = _начало_изолированного_git(области, исполнитель,
            исключённые_пути=tuple(корень / имя for имя in области_свежести))
    else:
        if профиль_связности[:5] != (корень, явная_база, исполнитель, отпечаток, области_свежести):
            raise ValueError('Чтение Git не совпало с применённым профилем связности')
        начало = [str(исполнитель)]
    среда = _ограниченная_среда_git(str(исполнитель.parent))
    среда['GIT_ALLOW_PROTOCOL'] = ''

    def команда(путь, *аргументы):
        return [*начало, '-C', str(путь), '--no-pager', '-c', 'core.fsmonitor=false',
                '-c', f'core.hooksPath={os.devnull}', *аргументы]

    исключения = СВЯЗНОСТЬ.исключения_корневых_областей_гита(области_свежести)
    if области_свежести and пути_снимка is not None:
        маска = исключения[1:]
        дополнительные = пути_снимка[1:-len(маска)]
        if (пути_снимка[:1] != ('.',) or пути_снимка[-len(маска):] != маска
                or any(not имя.startswith((':(top,exclude,literal)', ':(top,exclude,glob)'))
                       for имя in дополнительные)):
            raise ValueError('Снимок Git должен исключать все закреплённые области')
    перечни_свежести = {
        ('-c', 'core.quotepath=false', 'ls-files', '--cached', '-z', *исключения),
        ('-c', 'core.quotepath=false', 'ls-files', '--others', '--exclude-standard', '-z', *исключения),
    } if для_свежести else set()

    команды_индекса_областей = {
        ('--literal-pathspecs', 'ls-tree', '-r', '-z', '--full-tree', 'HEAD', '--', *области_свежести),
        ('-c', 'core.quotepath=false', 'ls-files', '--others', '--exclude-standard', '-z', *исключения),
    } if для_индекса and области_свежести else set()

    def запустить(путь, *аргументы, добавки=None):
        перечни = {
            ('ls-files', '--stage', '-z'),
            ('-c', 'core.quotepath=false', 'ls-files', '--cached', '-z'),
            ('-c', 'core.quotepath=false', 'ls-files', '--others', '--exclude-standard', '-z'),
        }
        большая_выдача = аргументы in (перечни | перечни_свежести | команды_индекса_областей) or (для_индекса and аргументы in команды_индекса) or (
            путь == корень and аргументы in команды_публикации) or (
            пути_снимка is not None and аргументы[:1] in (('diff',), ('ls-files',), ('ls-tree',)))
        предел = (16 if большая_выдача else 1) * 1024 * 1024
        среда_команды = среда if добавки is None else {**среда, **добавки}
        return _снять_потоки_статуса(команда(путь, *аргументы), среда_команды, срок=срок,
                                    предел_вывода=предел, проверить_отмену=проверить_отмену)

    def ключи_конфига(байты):
        ответ = _снять_потоки_статуса(
            команда(корень, 'config', '--file', '-', '--no-includes', '--name-only', '--null', '--list'),
            среда, срок=срок, входные_байты=байты, вернуть_процесс=True, проверить_отмену=проверить_отмену,
        )
        if ответ.returncode != 0:
            raise ValueError(f'Не удалось проверить ключи Git-конфигурации (код {ответ.returncode})')
        if ответ.stderr or (ответ.stdout and not ответ.stdout.endswith(b'\0')):
            raise ValueError('Не удалось проверить ключи Git-конфигурации')
        return ответ.stdout.lower().split(b'\0')[:-1]

    команды_индекса = {
        ('ls-files', '--stage', '-v', '-z'), ('ls-files', '--others', '--exclude-standard', '-z'),
        ('rev-parse', '--show-object-format'),
    }
    деревья = set()
    сверить_снимок = _закрепить_конфигурацию_статуса(
        корень, области, запустить, ключи_конфига, закреплённые_деревья=деревья,
        явная_база=явная_база)
    допустимые = {
        ('rev-parse', '--show-toplevel'),
        ('rev-parse', '--show-toplevel', 'HEAD'),
        ('rev-parse', '--path-format=absolute', '--git-path', 'index'),
        ('rev-parse', 'HEAD'),
        ('symbolic-ref', 'HEAD'),
        ('ls-files', '--stage', '-z'),
        _аргументы_статуса(области_свежести),
    }

    if цели_фасада is not None:
        допустимые.update({
            ('rev-parse', '--verify', 'HEAD'),
            ('rev-parse', '--absolute-git-dir'),
            ('worktree', 'list', '--porcelain'),
            ('ls-files', '--unmerged', '-z'),
            ('status', '--porcelain=v2', '--branch', '-z', '--untracked-files=all'),
            ('--literal-pathspecs', 'ls-files', '-z', '--', *цели_фасада),
        })
    допустимые.update(перечни_свежести | команды_индекса_областей)
    команды_одного_файла = {
        ('--literal-pathspecs', 'log', '-1', '--format=%cI', '--'),
        ('--literal-pathspecs', '-c', 'core.quotepath=false', 'status', '--short', '--untracked-files=all', '--'),
    }

    команда_игнорирования = ('--literal-pathspecs', 'ls-files', '--others', '--ignored',
                            '--exclude-standard', '-z', '--')
    вершины = {}
    команды_отпечатка = {
        ('rev-parse', '--verify', 'HEAD'),
        ('ls-files', '--others', '--exclude-standard', '-z'),
        ('ls-files', '--others', '--exclude-standard', '-z', '--', '.'),
        ('status', '--porcelain=v2', '-z', '--untracked-files=all', '--ignore-submodules=dirty', '--', '.'),
    }
    начало_разницы = ('diff', '--binary', '--no-ext-diff', '--no-textconv', '--ignore-submodules=dirty',
                      *(('--no-renames',) if области_свежести else ()))
    if области_свежести:
        команды_отпечатка.discard(('ls-files', '--others', '--exclude-standard', '-z', '--', '.'))
        команды_отпечатка.add(('ls-files', '--others', '--exclude-standard', '-z', '--', '.', *исключения[1:]))

    def читать_архив(сессии):
        коммит = архив_запусков
        текущая_вершина = коммит is _АРХИВ_ТЕКУЩЕЙ_ВЕРШИНЫ
        команда_вершины = ('rev-parse', '--verify', 'HEAD')
        сверить_снимок()
        сверить_исполнителя()
        if текущая_вершина:
            вершина = запустить(корень, *команда_вершины)
            if re.fullmatch(rb'(?:[0-9a-f]{40}|[0-9a-f]{64})\n', вершина) is None:
                raise ValueError('Не подтверждена вершина Git-архива')
            коммит = вершина[:-1].decode('ascii')
        if запустить(корень, 'cat-file', '-t', коммит) != b'commit\n':
            raise ValueError('OID Git-архива не является коммитом')
        перечень = bytearray()
        for пути in _пакеты_путей_архива(сессии):
            перечень.extend(_снять_потоки_статуса(
                команда(корень, '--literal-pathspecs', 'ls-tree', '-r', '-t', '-l', '-z', коммит, '--', *пути),
                среда, срок=срок, предел_вывода=ПРЕДЕЛ_АРХИВА_ЗАПУСКОВ - len(перечень)))
        состав, объекты = _состав_архива_запусков(bytes(перечень), сессии, len(коммит),
                                                только_со_снимком=текущая_вершина)
        предел = sum(размер + len(oid) + len(str(размер)) + 8 for oid, размер in объекты.items())
        if предел > ПРЕДЕЛ_АРХИВА_ЗАПУСКОВ:
            raise ValueError('Превышен предел байтов Git-архива запусков')
        байты = {}
        if объекты:
            вывод = _снять_потоки_статуса(
                команда(корень, 'cat-file', '--batch'), среда, срок=срок,
                предел_вывода=предел, входные_байты=b'\n'.join(объекты) + b'\n')
            байты = _разобрать_объекты_архива_запусков(вывод, объекты)
        if текущая_вершина and запустить(корень, *команда_вершины) != вершина:
            raise ValueError('Вершина Git-архива изменилась при чтении')
        сверить_снимок()
        сверить_исполнителя()
        префикс = 'материалы/запуски-проверок/'
        return {
            сессия: (
                байты[файлы['отчёт.md'][0]],
                {имя.removeprefix(префикс): байты[oid] for имя, (oid, _) in файлы.items() if имя.startswith(префикс)},
            )
            for сессия, файлы in состав.items()
        }

    def читать(дерево, *аргументы, добавки=None):
        if дерево not in деревья:
            raise ValueError('Рабочее дерево отсутствует в закреплённом Git-снимке')
        чтение_имени = (для_идентичности and дерево == корень
            and аргументы[:-1] == ('-c', 'user.useConfigOnly=true', 'var')
            and аргументы[-1] in ('GIT_AUTHOR_IDENT', 'GIT_COMMITTER_IDENT'))
        if добавки is not None and (not чтение_имени or type(добавки) is not dict
                or not добавки.keys() <= {'GIT_AUTHOR_NAME', 'GIT_AUTHOR_DATE', 'GIT_COMMITTER_DATE'}
                or any(type(значение) is not str or not значение or any(знак in значение for знак in '\0\r\n')
                       for значение in добавки.values())):
            raise ValueError('Недопустимые добавки среды чтения идентичности')
        if области_свежести and дерево == корень and (аргументы[:1] == ('status',)
                or аргументы[:-1] in команды_одного_файла and 'status' in аргументы
                ) and аргументы != _аргументы_статуса(области_свежести):
            raise ValueError('Для Git status нужен закреплённый список исключений')
        if чтение_имени:
            pass
        elif коммит_квитанции is not None and дерево == корень and аргументы in (
                ('cat-file', 'commit', коммит_квитанции), ('rev-parse', '--show-object-format')):
            pass
        elif пути_снимка is not None and (
            аргументы in команды_отпечатка
            or дерево == корень and (
                аргументы == (*начало_разницы, '--', *пути_снимка)
                or дерево in вершины and
                   аргументы == (*начало_разницы, '--cached', вершины[дерево], '--', *пути_снимка))
            or дерево != корень and дерево in вершины and
               аргументы == ('ls-tree', '-r', '-z', вершины[дерево])
        ):
            pass
        elif дерево == корень and (для_индекса and аргументы in команды_индекса
                                  or аргументы in команды_публикации):
            pass
        elif для_свежести and дерево == корень and аргументы[:-1] in команды_одного_файла:
            имя = аргументы[-1]
            if not имя.endswith('.md') or '\0' in имя or any(часть.casefold() == '.git' for часть in имя.split('/')):
                raise ValueError('Для Git-чтения свежести нужен путь Markdown')
            if СВЯЗНОСТЬ.путь_вне_чтения(PurePosixPath(имя), области_свежести):
                raise ValueError('Путь Markdown находится вне области чтения свежести')
            точный_путь(корень, имя)
        elif для_свежести and дерево == корень and аргументы[:-1] == команда_игнорирования:
            имя = аргументы[-1]
            if СВЯЗНОСТЬ.путь_вне_чтения(PurePosixPath(имя), области_свежести):
                raise ValueError('Путь проверки игнорирования находится вне области чтения свежести')
            точный_путь(корень, имя)
        elif аргументы not in допустимые and (
                запрос is None or len(аргументы) != 7
                or аргументы != _аргументы_чтения_пары(аргументы[3], запрос)):
            raise ValueError('Git-команда не допущена в изолированное чтение')
        сверить_снимок()
        сверить_исполнителя()
        результат = запустить(дерево, *аргументы, добавки=добавки)
        сверить_снимок()
        сверить_исполнителя()
        if пути_снимка is not None and аргументы == ('rev-parse', '--verify', 'HEAD'):
            вершина = результат.removesuffix(b'\n').decode('ascii')
            if (результат != вершина.encode() + b'\n' or len(вершина) not in (40, 64)
                or any(символ not in '0123456789abcdef' for символ in вершина)
                or вершины.setdefault(дерево, вершина) != вершина):
                raise ValueError('Вершина закреплённого дерева изменилась или неверна')
        return результат

    if архив_запусков is not None:
        return читать_архив
    if пути_снимка is not None or для_индекса or для_идентичности or коммит_квитанции is not None:
        return читать
    return lambda *аргументы: читать(корень, *аргументы)


def _закрепить_конфигурацию_статуса(корень, области, запустить, ключи_конфига, *,
                                    закреплённые_деревья=None, явная_база=None):
    снимки = {}
    индексы = {}

    def физический(путь):
        if not any(путь.is_relative_to(область) for область in области) or путь.resolve() != путь:
            raise ValueError('Источник Git-конфигурации вне физической области')
        return путь

    def метка(сведения):
        return (сведения.st_dev, сведения.st_ino, сведения.st_mode, сведения.st_size,
                сведения.st_mtime_ns, сведения.st_ctime_ns)

    def метка_индекса(путь):
        физический(путь)
        try:
            сведения = путь.lstat()
        except FileNotFoundError:
            return None
        if not stat.S_ISREG(сведения.st_mode):
            raise ValueError('Git index не является обычным файлом')
        return метка(сведения)

    def снять(путь):
        физический(путь)
        try:
            дескриптор = os.open(путь, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC)
        except FileNotFoundError:
            return None
        with os.fdopen(дескриптор, 'rb') as поток:
            до = os.fstat(поток.fileno())
            if not stat.S_ISREG(до.st_mode) or до.st_size > 65536:
                raise ValueError('Нужен ограниченный обычный файл метаданных Git')
            байты = поток.read(65537)
            после = os.fstat(поток.fileno())
        if len(байты) != до.st_size or метка(до) != метка(после) or метка(после) != метка(путь.lstat()):
            raise ValueError('Изменились метаданные Git при чтении')
        return метка(до), байты

    def закрепить(путь):
        if путь not in снимки:
            снимки[путь] = снять(путь)
        запись = снимки[путь]
        return None if запись is None else запись[1]

    def указатель(родитель, байты, префикс=b''):
        if not байты.startswith(префикс) or байты.count(b'\n') != 1 or not байты.endswith(b'\n'):
            raise ValueError('Неоднозначный указатель Git')
        имя = байты[len(префикс):-1]
        if not имя or b'\0' in имя or b'\r' in имя:
            raise ValueError('Недопустимый указатель Git')
        return физический(Path(os.path.abspath(родитель / os.fsdecode(имя))))

    очередь = [корень]
    for дерево in очередь:
        привязка = физический(дерево / '.git')
        if привязка.is_dir():
            служебный = привязка
        else:
            байты = закрепить(привязка)
            if байты is None:
                if дерево == корень and явная_база is not None:
                    raise ValueError('Явная база Git не подтверждена указателем рабочего дерева')
                continue
            служебный = указатель(дерево, байты, b'gitdir: ')

        общий_указатель = закрепить(служебный / 'commondir')
        общий = служебный if общий_указатель is None else указатель(служебный, общий_указатель)
        if дерево == корень and явная_база is not None and общий != явная_база:
            raise ValueError('Явная база Git не совпала с общим каталогом рабочего дерева')
        for путь in (общий / 'config', служебный / 'config.worktree'):
            байты = закрепить(путь)
            if байты is not None and any(
                ключ.startswith((b'include.', b'includeif.', b'filter.'))
                or ключ in (b'core.attributesfile', b'core.excludesfile')
                for ключ in ключи_конфига(байты)
            ):
                raise ValueError('Git-конфигурация содержит подключение или фильтр либо внешний файл атрибутов или исключений')
        for имя in ('alternates', 'http-alternates'):
            if закрепить(общий / 'objects/info' / имя):
                raise ValueError('Альтернативное хранилище объектов Git требует отдельной проверки')
        закрепить(дерево / '.gitmodules')
        путь_индекса = служебный / 'index'
        индексы[путь_индекса] = метка_индекса(путь_индекса)
        if запустить(дерево, 'rev-parse', '--show-toplevel') != os.fsencode(дерево) + b'\n':
            raise ValueError('Корень Git не совпал с закреплённым каталогом')
        if закреплённые_деревья is not None:
            закреплённые_деревья.add(дерево)
        индекс = запустить(дерево, 'ls-files', '--stage', '-z')
        if индекс and not индекс.endswith(b'\0'):
            raise ValueError('Неполный список файлов Git')
        for запись in индекс.split(b'\0')[:-1]:
            поля, разделитель, имя = запись.partition(b'\t')
            if поля.startswith(b'160000 '):
                путь = os.fsdecode(имя)
                if not разделитель or any(часть.casefold() in ('', '.', '..', '.git') for часть in путь.split('/')):
                    raise ValueError('Небезопасный путь подмодуля')
                вложенный = физический(дерево / путь)
                if вложенный not in очередь:
                    очередь.append(вложенный)
                    if len(очередь) > 32:
                        raise ValueError('Превышен предел числа каталогов Git')

    def сверить():
        for путь, исходное in индексы.items():
            if метка_индекса(путь) != исходное:
                raise ValueError('Изменился закреплённый Git index')
        for путь, исходное in снимки.items():
            if снять(путь) != исходное:
                raise ValueError('Изменились закреплённые метаданные Git')

    return сверить


def _снять_потоки_статуса(команда, среда, *, срок=None, предел_вывода=1024 * 1024, вернуть_процесс=False,
                         вход=subprocess.DEVNULL, проверить_отмену=None, входные_байты=None):
    срок = time.monotonic() + 30 if срок is None else срок
    _проверить_конечный_срок(срок)
    if вход == subprocess.DEVNULL and входные_байты is None:
        входные_байты = b''
    if входные_байты is not None:
        if вход != subprocess.DEVNULL or type(входные_байты) is not bytes:
            raise ValueError('Неоднозначный вход Git')
        вход = subprocess.PIPE

    def остаток_срока():
        if проверить_отмену is not None:
            проверить_отмену()
        остаток = срок - time.monotonic()
        if остаток <= 0:
            raise ValueError('Истёк срок чтения Git status')
        return остаток

    остаток_срока()
    пределы = (предел_вывода, 64 * 1024)
    вывод, ошибки = bytearray(), bytearray()
    передано = 0
    процесс = subprocess.Popen(команда, env=среда, stdin=вход,
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                               start_new_session=True)
    try:
        with selectors.DefaultSelector() as выбор:
            for поток, буфер, предел in zip((процесс.stdout, процесс.stderr), (вывод, ошибки), пределы):
                выбор.register(поток, selectors.EVENT_READ, (буфер, предел))
            if входные_байты:
                os.set_blocking(процесс.stdin.fileno(), False)
                выбор.register(процесс.stdin, selectors.EVENT_WRITE)
            elif входные_байты is not None:
                процесс.stdin.close()
            while выбор.get_map():
                остаток = остаток_срока()
                if проверить_отмену is not None:
                    остаток = min(остаток, 0.05)
                for ключ, событие in выбор.select(остаток):
                    if событие == selectors.EVENT_WRITE:
                        try:
                            передано += os.write(ключ.fd, входные_байты[передано:передано + 65536])
                        except BlockingIOError:
                            continue
                        except BrokenPipeError:
                            pass
                        else:
                            if передано < len(входные_байты):
                                continue
                        выбор.unregister(ключ.fileobj)
                        ключ.fileobj.close()
                        continue
                    буфер, предел = ключ.data
                    порция = os.read(ключ.fd, min(65536, предел - len(буфер) + 1))
                    if not порция:
                        выбор.unregister(ключ.fileobj)
                    elif len(буфер) + len(порция) > предел:
                        raise ValueError('Превышен предел вывода Git status')
                    else:
                        буфер.extend(порция)
        if проверить_отмену is None:
            код = процесс.wait(timeout=max(0, срок - time.monotonic()))
        else:
            while True:
                try:
                    код = процесс.wait(timeout=min(остаток_срока(), 0.05))
                    break
                except subprocess.TimeoutExpired:
                    continue
    except BaseException:
        try:
            os.killpg(процесс.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        процесс.wait(timeout=2)
        raise
    finally:
        if входные_байты is not None:
            процесс.stdin.close()
        процесс.stdout.close()
        процесс.stderr.close()
    # После wait группа уже могла исчезнуть, поэтому поздний отказ не ведёт к сигналу.
    остаток_срока()
    if код == 0 and входные_байты is not None and передано != len(входные_байты):
        raise ValueError('Git завершился до полной передачи входа')
    if вернуть_процесс:
        return subprocess.CompletedProcess(команда, код, bytes(вывод), bytes(ошибки))
    if код != 0 or ошибки:
        raise ValueError(f'Git status не подтверждён (код {код}, stderr {len(ошибки)} байт)')
    return bytes(вывод)


def разобрать_статус(байты: bytes):
    if байты and not байты.endswith(b'\0'):
        raise ValueError('Неполное обрамление Git status')
    части = iter(байты.split(b'\0')[:-1])
    строки = []
    пути = set()
    for часть in части:
        код = часть[:2]
        if (len(часть) < 4 or часть[2:3] != b' '
                or код == b'  ' or (код not in (b'??', b'!!')
                and any(символ not in b' MTADRCU' for символ in код))):
            raise ValueError('Неверная запись Git status')
        статус = код.decode('ascii')
        имя = часть[3:].decode('utf-8')
        пары = [(статус, имя)]
        if 'R' in статус or 'C' in статус:
            исходное = next(части, b'')
            if not исходное:
                raise ValueError('Git status не содержит исходный путь переноса')
            пары.append((' D' if 'R' in статус else ' M', исходное.decode('utf-8')))
        for код, путь in пары:
            if any(знак in путь for знак in ('\n', '\r')):
                raise ValueError(f'Имя не поддержано построчным контрактом связности: {путь!r}')
            # Git C-quoting: старый decoder ожидает UTF-8 через octal-байты,
            # а не JSON surrogate-пары или неоднозначный Latin-1-текст.
            кавычки = '"' + ''.join(
                chr(байт) if 32 <= байт < 127 and байт not in (34, 92)
                else '\\' + format(байт, '03o')
                for байт in путь.encode('utf-8')
            ) + '"'
            строки.append(код + ' ' + кавычки)
            пути.add(путь)
    return байты, '\n'.join(строки), sorted(пути)


def состояние_пути(путь):
    try: метаданные = путь.lstat()
    except FileNotFoundError: return {'тип': 'отсутствует'}
    if stat.S_ISDIR(метаданные.st_mode):
        return {'тип': 'каталог', 'имена_sha256': хэш(json.dumps(sorted(э.name for э in путь.iterdir()), ensure_ascii=True).encode())}
    if not stat.S_ISREG(метаданные.st_mode): raise ValueError('Цель не является обычным файлом или каталогом')
    return {'тип': 'файл', 'режим': stat.S_IMODE(метаданные.st_mode), 'sha256': хэш(путь.read_bytes())}


def _метка_входа(путь):
    try:
        сведения = путь.lstat()
    except FileNotFoundError:
        return None
    return (сведения.st_dev, сведения.st_ino, сведения.st_mode, сведения.st_uid, сведения.st_gid,
            сведения.st_nlink, сведения.st_size, сведения.st_mtime_ns, сведения.st_ctime_ns)


def прочитать_охват(корень, запрос, строки, проверенный_путь):
    путь_запроса = проверенный_путь(запрос)
    путь_отчёта = путь_запроса.with_name('отчёт.md')
    исходные_байты = путь_запроса.read_bytes()
    текст = исходные_байты.decode('utf-8')
    структурный = СВЯЗНОСТЬ.markdown_structural_text(текст)
    if структурный.splitlines().count('## Повлиял на файлы') != 1:
        raise ValueError('Требуется единственный раздел «Повлиял на файлы»')
    for совпадение in СВЯЗНОСТЬ.MARKDOWN_LINK_RE.finditer(СВЯЗНОСТЬ.section_body(текст, 'Повлиял на файлы') or ''):
        ссылка_материала = СВЯЗНОСТЬ.MarkdownLink(путь_запроса, 1, совпадение.group(2))
        if СВЯЗНОСТЬ.is_external_link(ссылка_материала.target): continue
        цель = unquote(СВЯЗНОСТЬ.strip_link_title(ссылка_материала.target).strip()).split('#', 1)[0].split('?', 1)[0]
        if not цель: continue
        if СВЯЗНОСТЬ.is_absolute_local_markdown_link(цель):
            raise ValueError('Абсолютная локальная Markdown-цель запрещена')
        лексический = путь_запроса.parent
        for часть in Path(цель).parts:
            if часть == '..':
                лексический = лексический.parent
                if not лексический.is_relative_to(корень): raise ValueError('Markdown-цель выходит за корень')
            elif часть != '.':
                лексический = лексический / часть
                проверенный_путь(лексический.relative_to(корень).as_posix())
    состав, ошибки = СВЯЗНОСТЬ.affected_files_from_request(текст, путь_запроса, корень)
    for путь, роль in ((путь_запроса, 'запрос'), (путь_отчёта, 'отчёт')):
        if путь not in состав: ошибки.append(f'Нет прямой ссылки на текущий {роль}: {путь.relative_to(корень)}')
        if not путь.is_file(): ошибки.append(f'Нет текущего файла: {путь.relative_to(корень)}')
    цели = set(состав) | состав.existing_directories | состав.deleted_subtrees | состав.deleted_direct_files_directories
    for путь in цели:
        if путь == корень: raise ValueError('Охват корня репозитория запрещён')
        проверенный_путь(путь.relative_to(корень).as_posix())
    # Проверяются активные ссылки только текущего запроса, не весь репозиторий.
    ошибки.extend(СВЯЗНОСТЬ.validate_markdown_links({путь_запроса}, корень))
    ошибки.extend(СВЯЗНОСТЬ.validate_git_status(корень, состав, строки))
    return путь_запроса, путь_отчёта, исходные_байты, цели, ошибки


def отпечаток_контекста_гита(контекст_гита):
    база, исполнитель, отпечаток = контекст_гита
    return {'база_sha256': хэш(os.fsencode(база)),
            'путь_исполнителя_sha256': хэш(os.fsencode(исполнитель)),
            'исполнитель_sha256': отпечаток}


def сверить(корень, запрос, разрешённые, *, контекст_гита=None, без_чтения_областей=()):
    if контекст_гита is None:
        raise ValueError('ранняя сверка временно недоступна без явного контекста Git')
    база, исполнитель, отпечаток = контекст_гита
    корень = Path(корень)
    if not isinstance(разрешённые, list) or any(not isinstance(э, str) for э in разрешённые) or len(set(разрешённые)) != len(разрешённые):
        raise ValueError('Разрешённые цели должны быть массивом уникальных точных путей')
    области = СВЯЗНОСТЬ.корневые_области(без_чтения_областей)
    if any(СВЯЗНОСТЬ.путь_вне_чтения(Path(имя), области) for имя in [запрос, *разрешённые]):
        raise ValueError("Путь ранней сверки вне области чтения")
    читать = _подготовить_чтение_с_явной_базой(корень, база, исполнитель, отпечаток,
        для_свежести=bool(области), без_чтения_областей=области)
    кэш_каталогов = {}
    def проверенный_путь(имя):
        if СВЯЗНОСТЬ.путь_вне_чтения(Path(имя), области):
            raise ValueError("Зависимость ранней сверки вне области чтения")
        return точный_путь(корень, имя, кэш_каталогов)
    ссылка = читать('symbolic-ref', 'HEAD').decode().strip()
    вершина = читать('rev-parse', 'HEAD').decode().strip()
    статус, строки, пути = _статус_от_читателя(читать, без_чтения_областей=области)
    лишние = sorted(set(пути) - set(разрешённые))
    if лишние:
        return {'схема': 'fum.ранний-охват.2', 'запрос': запрос, 'пути': пути, 'готов': False,
                'ошибки': [f'Путь вне разрешённого состава: {имя}' for имя in лишние]}
    индекс = хэш(читать('ls-files', '--stage', '-z'))
    for имя in разрешённые:
        if проверенный_путь(имя).is_dir(): raise ValueError(f'Разрешение каталога вместо конечного состава: {имя}')
    путь_запроса, путь_отчёта, исходные_байты, цели, ошибки = прочитать_охват(корень, запрос, строки, проверенный_путь)
    входы = sorted(set(пути) | set(разрешённые) | {запрос, путь_отчёта.relative_to(корень).as_posix()}
        | {путь.relative_to(корень).as_posix() for путь in цели})

    def снять_метки():
        return tuple(_метка_входа(проверенный_путь(имя)) for имя in входы)

    метки_входов = снять_метки()
    снимок = {
        'корень_sha256': хэш(os.fsencode(корень)), 'ref': ссылка, 'HEAD': вершина,
        'статус_sha256': хэш(статус), 'индекс_sha256': индекс,
        'контекст_гита': отпечаток_контекста_гита(контекст_гита),
        'разрешённые_цели': sorted(разрешённые),
        'входы': {имя: состояние_пути(проверенный_путь(имя)) for имя in входы},
        'проверяющий_sha256': хэш(Path(__file__).read_bytes()),
        'связность_sha256': хэш(Path(СВЯЗНОСТЬ.__file__).read_bytes()),
    }
    корень_исполнителя = Path(__file__).resolve().parents[3]
    снимок['модули'] = {
        Path(модуль.__file__).resolve().relative_to(корень_исполнителя).as_posix(): хэш(Path(модуль.__file__).read_bytes())
        for модуль in list(sys.modules.values())
        if getattr(модуль, '__file__', None)
        and Path(модуль.__file__).resolve().is_relative_to(корень_исполнителя)
        and Path(модуль.__file__).is_file()
    }
    повторные_входы = {имя: состояние_пути(проверенный_путь(имя)) for имя in входы}
    if (путь_запроса.read_bytes() != исходные_байты
            or повторные_входы != снимок['входы']
            or хэш(читать('ls-files', '--stage', '-z')) != снимок['индекс_sha256']
            or читать('symbolic-ref', 'HEAD').decode().strip() != ссылка
            or _статус_от_читателя(читать, без_чтения_областей=области)[0] != статус
            or читать('rev-parse', 'HEAD').decode().strip() != вершина
            or снять_метки() != метки_входов):
        ошибки.append('Вход изменился во время сверки')
    return {'схема': 'fum.ранний-охват.2', 'запрос': запрос, 'пути': пути, 'снимок': снимок, 'ошибки': ошибки, 'готов': not ошибки}


def выполнить():
    парсер = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    парсер.add_argument('--корень-репозитория', type=Path, required=True)
    парсер.add_argument('--запрос', required=True)
    парсер.add_argument('--разрешённые-цели', type=Path, required=True)
    парсер.add_argument('--снимок', type=Path)
    парсер.add_argument('--контекст-гита', nargs=3, action='append', default=[],
                        metavar=('БАЗА', 'ИСПОЛНИТЕЛЬ', 'ОТПЕЧАТОК'))
    парсер.add_argument('--профиль', action='store_true')
    аргументы = парсер.parse_args()
    начало = time.monotonic_ns()
    схема = 'fum.ранний-охват.1'
    try:
        if len(аргументы.контекст_гита) != 1:
            raise ValueError('ранняя сверка временно недоступна без единственного явного контекста Git')
        схема = 'fum.ранний-охват.2'
        база, исполнитель, отпечаток = аргументы.контекст_гита[0]
        байты_разрешения = аргументы.разрешённые_цели.read_bytes()
        разрешённые = json.loads(байты_разрешения)
        результат = сверить(аргументы.корень_репозитория, аргументы.запрос, разрешённые,
                            контекст_гита=(Path(база), Path(исполнитель), отпечаток))
        if 'снимок' in результат:
            результат['снимок']['разрешение_sha256'] = хэш(байты_разрешения)
        if аргументы.разрешённые_цели.read_bytes() != байты_разрешения:
            raise ValueError('Разрешённый состав изменился во время сверки')
        if аргументы.снимок and результат['готов']:
            прежний = json.loads(аргументы.снимок.read_bytes())
            if прежний != результат or прежний.get('готов') is not True:
                результат['ошибки'].append('Дрейф или неуспешный прежний снимок: нужна новая сверка')
                результат['готов'] = False
        код = 0 if результат['готов'] else 1
    except (OSError, ValueError, subprocess.SubprocessError, StopIteration) as ошибка:
        результат = {'схема': схема, 'готов': False, 'ошибки': [str(ошибка)]}
        код = 1
    print(json.dumps(результат, ensure_ascii=False, sort_keys=True, indent=2))
    if аргументы.профиль:
        print(json.dumps({'стадия': 'ранняя сверка', 'наносекунды': time.monotonic_ns()-начало, 'код': код}, ensure_ascii=False), file=sys.stderr)
    return код


if __name__ == '__main__':
    raise SystemExit(выполнить())
