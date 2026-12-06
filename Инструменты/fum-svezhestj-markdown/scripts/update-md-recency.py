#!/usr/bin/env python3
"""Update per-file Markdown recency metadata and the repository Markdown index."""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import stat
import sys
import tempfile
from dataclasses import dataclass
from datetime import datetime
from pathlib import Path
from zoneinfo import ZoneInfo

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ограды_цитат
import маска_архива

PROJECT_FILES_SCRIPTS = (
    Path(__file__).resolve().parents[2]
    / "fum-proyektnyiye-fajlyi"
    / "scripts"
)
if str(PROJECT_FILES_SCRIPTS) not in sys.path:
    sys.path.insert(0, str(PROJECT_FILES_SCRIPTS))

from project_files import (
    ProjectFilesError,
    _run_git as _гит_инвентаря,
    normalized_project_relative_path,
    project_markdown_paths,
    safe_project_output_path,
    корневые_области,
    путь_вне_чтения,
)


MSK = ZoneInfo("Europe/Moscow")
INDEX_PATH = Path("Индексы/markdown-файлы-по-времени-редактирования.md")
RECENCY_BEGIN = "<!-- FUM-MD-RECENCY:BEGIN -->"
RECENCY_END = "<!-- FUM-MD-RECENCY:END -->"
RECENCY_BLOCK_RE = re.compile(
    r"(?:\A|\n)<!-- FUM-MD-RECENCY:BEGIN -->\n"
    r"<!-- last-content-edit: (?P<timestamp>[^>]+) -->\n"
    r"<!-- content-sha256: sha256:(?P<digest>[0-9a-f]{64}) -->\n"
    r"<!-- FUM-MD-RECENCY:END -->\n?\Z",
    re.MULTILINE,
)
DISPLAY_TIME_RE = re.compile(
    r"^(?P<date>\d{4}-\d{2}-\d{2}) "
    r"(?P<hour>\d{2}):(?P<minute>\d{2}):(?P<second>\d{2}) MSK$"
)
УПРАВЛЯЕМЫЙ_БЛОК_ЗАПУСКОВ = re.compile(
    r"^<!-- FUM-CHECK-RUNS:BEGIN "
    r"(?:состояние=открыт; каталог=материалы/запуски-проверок|"
    r"состояние=закрыт; снимок=материалы/запуски-проверок/снимок\.json; "
    r"sha256=sha256:[0-9a-f]{64}) -->\n"
    r".*?\n"
    r"<!-- FUM-CHECK-RUNS:END -->$",
    re.MULTILINE | re.DOTALL,
)
ЗАМЕСТИТЕЛЬ_УПРАВЛЯЕМОГО_БЛОКА_ЗАПУСКОВ = (
    "<!-- FUM-CHECK-RUNS:MANAGED -->"
)


@dataclass(frozen=True)
class RecencyMetadata:
    timestamp: str
    digest: str


@dataclass(frozen=True)
class MarkdownRecord:
    path: Path
    rel_path: str
    timestamp: str
    digest: str


@dataclass(frozen=True)
class RecencyResult:
    errors: list[str]
    changed_paths: list[Path]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--repo-root",
        type=Path,
        default=Path.cwd(),
        help="Repository root. Defaults to the current working directory.",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Only validate metadata and index freshness without writing files.",
    )
    parser.add_argument(
        "--now",
        help="Override current time as an ISO-8601 timestamp. Mainly for tests.",
    )
    parser.add_argument(
        "--no-git",
        action="store_true",
        help="Do not use Git status or history while choosing initial timestamps.",
    )
    режим = parser.add_mutually_exclusive_group()
    режим.add_argument(
        "--без-чтения-области",
        dest="области",
        action="append",
        metavar="КАТАЛОГ",
        help="Обработать весь Markdown вне указанного корневого каталога. Можно повторить.",
    )
    режим.add_argument(
        "--путь",
        dest="пути",
        action="append",
        metavar="ФАЙЛ",
        help="Пересчитать указанный Markdown-файл и его строку индекса без обхода и Git. Можно повторить.",
    )
    parser.add_argument("--без-индекса", action="store_true",
                        help="Обновить метки выбранных файлов, сохранив общий индекс без изменений.")
    args = parser.parse_args()
    if args.без_индекса and args.пути is None:
        parser.error("--без-индекса требует --путь")
    return args


def parse_now(value: str | None = None) -> datetime:
    if value is None:
        return datetime.now(MSK)
    parsed = datetime.fromisoformat(value)
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=MSK)
    return parsed.astimezone(MSK)


def format_msk(value: datetime) -> str:
    return value.astimezone(MSK).strftime("%Y-%m-%d %H:%M:%S MSK")


def parse_display_time(value: str) -> datetime:
    match = DISPLAY_TIME_RE.fullmatch(value)
    if not match:
        return datetime.min.replace(tzinfo=MSK)
    return datetime(
        int(match.group("date")[:4]),
        int(match.group("date")[5:7]),
        int(match.group("date")[8:10]),
        int(match.group("hour")),
        int(match.group("minute")),
        int(match.group("second")),
        tzinfo=MSK,
    )


def repo_relative(path: Path, repo_root: Path) -> str:
    return path.resolve().relative_to(repo_root.resolve()).as_posix()


def relative_link(target: Path, source: Path, repo_root: Path) -> str:
    return Path(os.path.relpath(target, source.parent)).as_posix()


def canonical_content(text: str) -> str:
    return text if text.endswith("\n") else f"{text}\n"


def content_digest(content: str) -> str:
    return hashlib.sha256(content.encode("utf-8")).hexdigest()


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def split_recency_block(text: str, *, путь=None, корень=None) -> tuple[str, RecencyMetadata | None, bool]:
    маска, незакрытая_ограда = ограды_цитат.маскировать(маска_архива.маскировать(text, путь, корень))
    if незакрытая_ограда:
        return text, None, True
    начало = маска.rfind(RECENCY_BEGIN)
    if начало > 0 and маска[начало - 1] == '\n':
        начало -= 1
    match = RECENCY_BLOCK_RE.fullmatch(маска, начало) if начало >= 0 else None
    if not match:
        has_partial_block = RECENCY_BEGIN in маска or RECENCY_END in маска
        return text, None, has_partial_block

    content = text[: match.start()] + text[match.end() :]
    metadata = RecencyMetadata(
        timestamp=match.group("timestamp"),
        digest=match.group("digest"),
    )
    return content, metadata, False


def стабильное_содержание_отчёта(
    путь: Path,
    корень_репозитория: Path,
    содержание: str,
) -> tuple[str, bool]:
    части = Path(repo_relative(путь, корень_репозитория)).parts
    if not (
        части and части[0] == "Журнал"
        and части[2:] in (("отчёт.md",), ("материалы", "проверки-v2", "отчёт-проверок.md"))
    ):
        return содержание, False
    число_начал = содержание.count("<!-- FUM-CHECK-RUNS:BEGIN ")
    число_концов = содержание.count("<!-- FUM-CHECK-RUNS:END -->")
    if число_начал == 0 and число_концов == 0:
        return содержание, False
    совпадение = УПРАВЛЯЕМЫЙ_БЛОК_ЗАПУСКОВ.search(содержание)
    if (
        число_начал != 1
        or число_концов != 1
        or совпадение is None
    ):
        return содержание, True
    стабильное = (
        содержание[: совпадение.start()]
        + ЗАМЕСТИТЕЛЬ_УПРАВЛЯЕМОГО_БЛОКА_ЗАПУСКОВ
        + содержание[совпадение.end() :]
    )
    return canonical_content(стабильное), False


def render_recency_block(timestamp: str, digest: str) -> str:
    return "\n".join(
        [
            RECENCY_BEGIN,
            f"<!-- last-content-edit: {timestamp} -->",
            f"<!-- content-sha256: sha256:{digest} -->",
            RECENCY_END,
            "",
        ]
    )


def attach_recency_block(content: str, timestamp: str, digest: str) -> str:
    return f"{canonical_content(content)}\n{render_recency_block(timestamp, digest)}"


def find_markdown_paths(
    repo_root: Path, *, читать_гит=None, без_чтения_областей: tuple[str, ...] = (),
) -> list[Path]:
    paths = set(project_markdown_paths(
        repo_root, читать_гит=читать_гит, без_чтения_областей=без_чтения_областей,
    ))
    paths.add(safe_project_output_path(repo_root / INDEX_PATH, repo_root))
    return sorted(paths)


def git_dirty_paths(repo_root: Path, use_git: bool, *, читать_гит=None) -> set[str]:
    if читать_гит is None and (not use_git or not (repo_root / ".git").exists()):
        return set()
    читать = читать_гит or (lambda *аргументы: _гит_инвентаря(repo_root, list(аргументы)))
    сырые = читать('status', '--porcelain=v1', '-z', '--untracked-files=all',
                   '--ignore-submodules=none')
    if сырые and not сырые.endswith(b'\0'):
        raise ValueError('Неполный Git-статус свежести Markdown')
    записи = iter(сырые.split(b'\0')[:-1])
    пути = set()
    for запись in записи:
        if len(запись) < 4 or запись[2:3] != b' ':
            raise ValueError('Неверная запись Git-статуса свежести Markdown')
        пути.add(os.fsdecode(запись[3:]))
        if (b'R' in запись[:2] or b'C' in запись[:2]) and not next(записи, b''):
            raise ValueError('Git-статус не содержит исходный путь переноса')
    return пути


def git_last_commit_time(path: Path, repo_root: Path, use_git: bool, *, читать_гит=None) -> str | None:
    if читать_гит is None and (not use_git or not (repo_root / ".git").exists()):
        return None
    читать = читать_гит or (lambda *аргументы: _гит_инвентаря(repo_root, list(аргументы)))
    try:
        value = читать('--literal-pathspecs', 'log', '-1', '--format=%cI',
                       '--', repo_relative(path, repo_root)).decode().strip()
    except ProjectFilesError:
        if читать_гит is not None:
            raise
        return None
    if not value:
        return None
    try:
        return format_msk(datetime.fromisoformat(value))
    except ValueError:
        if читать_гит is not None:
            raise ValueError('Git вернул неверное время коммита Markdown') from None
        return None


def choose_initial_timestamp(
    path: Path,
    repo_root: Path,
    dirty_paths: set[str],
    now_label: str,
    use_git: bool,
    *,
    читать_гит=None,
) -> str:
    rel_path = repo_relative(path, repo_root)
    if rel_path in dirty_paths:
        return now_label
    return git_last_commit_time(path, repo_root, use_git, читать_гит=читать_гит) or now_label


def process_markdown_file(
    path: Path,
    repo_root: Path,
    dirty_paths: set[str],
    now_label: str,
    check: bool,
    use_git: bool,
    *,
    читать_гит=None,
    записи=None,
) -> tuple[MarkdownRecord | None, list[str], bool]:
    errors: list[str] = []
    if not path.exists():
        return None, errors, False

    original_text = read_text(path)
    content, metadata, malformed = split_recency_block(original_text, путь=path, корень=repo_root)
    content = canonical_content(content)
    полный_хэш = content_digest(content)
    стабильное_содержание, повреждённый_блок_запусков = (
        стабильное_содержание_отчёта(path, repo_root, content)
    )
    стабильный_хэш = content_digest(стабильное_содержание)
    rel_path = repo_relative(path, repo_root)

    if malformed:
        errors.append(f"malformed recency metadata: {rel_path}")
    if повреждённый_блок_запусков:
        errors.append(f"malformed managed test-run block: {rel_path}")

    if metadata is None:
        if check:
            errors.append(f"missing recency metadata: {rel_path}")
        timestamp = choose_initial_timestamp(
            path,
            repo_root,
            dirty_paths,
            now_label,
            use_git,
            читать_гит=читать_гит,
        )
    elif metadata.digest not in {полный_хэш, стабильный_хэш}:
        if check:
            errors.append(f"stale recency metadata: {rel_path}")
        timestamp = now_label
    else:
        timestamp = metadata.timestamp

    digest = (
        полный_хэш
        if metadata is not None and metadata.digest == полный_хэш
        else стабильный_хэш
    )

    record = MarkdownRecord(path=path, rel_path=rel_path, timestamp=timestamp, digest=digest)
    if not check and errors:
        return record, errors, False
    expected_text = attach_recency_block(content, timestamp, digest)
    changed = expected_text != original_text
    if changed and not check:
        if записи is None:
            path.write_text(expected_text, encoding="utf-8")
        else:
            записи[path] = expected_text
    return record, errors, changed


def record_sort_key(record: MarkdownRecord) -> tuple[datetime, str]:
    return parse_display_time(record.timestamp), record.rel_path


def render_aligned_markdown_table(headers: list[str], rows: list[list[str]]) -> list[str]:
    widths = [
        max(3, len(header), *(len(row[index]) for row in rows))
        for index, header in enumerate(headers)
    ]

    def render_row(cells: list[str]) -> str:
        padded = [
            f"{cell:<{width}}"
            for cell, width in zip(cells, widths, strict=True)
        ]
        return f"| {' | '.join(padded)} |"

    separator = [("-" * width) for width in widths]
    return [render_row(headers), render_row(separator), *(render_row(row) for row in rows)]


def render_index_body(records: list[MarkdownRecord], index_path: Path, repo_root: Path) -> str:
    rows = []
    for record in sorted(records, key=record_sort_key, reverse=True):
        link = relative_link(record.path, index_path, repo_root)
        rows.append([f"[{record.rel_path}]({link})", record.timestamp])

    lines = [
        "# Markdown-файлы по времени редактирования",
        "",
        "Этот индекс строится локальной автоматизацией `fum-svezhestj-markdown`. Он перечисляет все Markdown-файлы [памяти FUM](../Глоссарий/память-FUM.md) от свежих к более старым по метке последнего содержательного редактирования.",
        "",
        "Служебная метка `FUM-MD-RECENCY` хранится в конце каждого `.md`-файла и не учитывается при расчёте хэша содержательного текста.",
        "В каноническом `Журнал/<сессия>/отчёт.md` единственный управляемый блок `FUM-CHECK-RUNS` тоже не изменяет метку свежести.",
        "",
        *render_aligned_markdown_table(
            ["Файл", "Последнее содержательное редактирование"],
            rows,
        ),
    ]
    return "\n".join(lines) + "\n"


def записи_существующего_индекса(
    содержание: str,
    метка: RecencyMetadata | None,
    путь_индекса: Path,
    корень: Path,
) -> dict[str, MarkdownRecord]:
    if метка is None or метка.digest != content_digest(содержание):
        raise ProjectFilesError("Адресному пересчёту нужен сохранённый индекс с целой меткой свежести")

    строка_индекса = re.compile(
        r"\| \[(?P<каталог>" + re.escape(INDEX_PATH.parent.as_posix() + "/") + r")?"
        r"(?P<имя>.+)\]\((?(каталог)|\.\./)(?P=имя)\) +\| (?P<время>[^|]+) \|"
    )
    записи_индекса: dict[str, MarkdownRecord] = {}
    for строка in содержание.splitlines():
        совпадение = строка_индекса.fullmatch(строка)
        if совпадение is None:
            continue
        имя = (совпадение["каталог"] or "") + совпадение["имя"]
        путь = Path(имя)
        время = совпадение["время"].rstrip()
        if (
            путь.is_absolute() or ".." in путь.parts or путь.as_posix() != имя
            or путь.suffix != ".md" or имя in записи_индекса
            or DISPLAY_TIME_RE.fullmatch(время) is None
        ):
            raise ProjectFilesError("Некорректная строка сохранённого индекса свежести")
        записи_индекса[имя] = MarkdownRecord(корень / путь, имя, время, "")

    своя_строка = записи_индекса.get(INDEX_PATH.as_posix())
    if (
        своя_строка is None or своя_строка.timestamp != метка.timestamp
        or render_index_body(list(записи_индекса.values()), путь_индекса, корень) != содержание
    ):
        raise ProjectFilesError("Сохранённый индекс свежести не совпадает с канонической таблицей")
    return записи_индекса


def process_index_file(
    records_without_index: list[MarkdownRecord],
    repo_root: Path,
    now_label: str,
    check: bool,
    *,
    записи=None,
    адресный_пересчёт: bool = False,
    без_чтения_областей: tuple[str, ...] = (),
) -> tuple[MarkdownRecord, list[str], bool]:
    index_path = safe_project_output_path(repo_root / INDEX_PATH, repo_root)
    rel_path = INDEX_PATH.as_posix()
    errors: list[str] = []
    ограниченный = адресный_пересчёт or bool(без_чтения_областей)
    if ограниченный and index_path.exists() and index_path.stat().st_nlink != 1:
        raise ProjectFilesError("Пересчёт с ограничением чтения отклоняет индекс с жёсткой ссылкой")
    original_text = read_text(index_path) if index_path.exists() else ""
    existing_content, metadata, malformed = split_recency_block(original_text)
    existing_content = canonical_content(existing_content) if original_text else ""

    if malformed:
        errors.append(f"malformed recency metadata: {rel_path}")

    if ограниченный:
        прежние = записи_существующего_индекса(existing_content, metadata, index_path, repo_root)
        прежние.pop(rel_path)
        if без_чтения_областей:
            прежние = {имя: строка for имя, строка in прежние.items()
                       if путь_вне_чтения(Path(имя), без_чтения_областей)}
        прежние.update((запись.rel_path, запись) for запись in records_without_index)
        records_without_index = list(прежние.values())

    placeholder_timestamp = metadata.timestamp if metadata else now_label
    placeholder = MarkdownRecord(
        path=index_path,
        rel_path=rel_path,
        timestamp=placeholder_timestamp,
        digest="",
    )
    body = render_index_body([*records_without_index, placeholder], index_path, repo_root)
    digest = content_digest(body)

    index_is_current = (
        metadata is not None
        and metadata.digest == digest
        and existing_content == body
    )
    if not index_is_current:
        if check:
            errors.append(f"stale recency index: {rel_path}")
        placeholder = MarkdownRecord(
            path=index_path,
            rel_path=rel_path,
            timestamp=now_label,
            digest="",
        )
        body = render_index_body([*records_without_index, placeholder], index_path, repo_root)
        digest = content_digest(body)

    record = MarkdownRecord(
        path=index_path,
        rel_path=rel_path,
        timestamp=placeholder.timestamp,
        digest=digest,
    )
    expected_text = attach_recency_block(body, record.timestamp, digest)
    changed = expected_text != original_text
    if changed and not check:
        if записи is None:
            index_path.parent.mkdir(parents=True, exist_ok=True)
            index_path.write_text(expected_text, encoding="utf-8")
        else:
            записи[index_path] = expected_text
    return record, errors, changed


def записать_адресно(путь: Path, содержание: str) -> None:
    режим = stat.S_IMODE(путь.stat().st_mode)
    дескриптор, имя_временного = tempfile.mkstemp(prefix=".свежесть-", dir=путь.parent)
    try:
        with os.fdopen(дескриптор, "w", encoding="utf-8") as поток:
            поток.write(содержание)
            поток.flush()
            os.fchmod(поток.fileno(), режим)
            os.fsync(поток.fileno())
        os.replace(имя_временного, путь)
    finally:
        Path(имя_временного).unlink(missing_ok=True)


def update_repository(
    repo_root: str | Path,
    now: datetime | None = None,
    check: bool = False,
    use_git: bool = True,
    *,
    читать_гит=None,
    выбранные_пути: list[str] | None = None,
    без_чтения_областей: tuple[str, ...] = (),
    без_индекса: bool = False,
) -> RecencyResult:
    адресный_пересчёт = выбранные_пути is not None
    if без_индекса and not адресный_пересчёт:
        raise ValueError("Режим без индекса требует адресного пересчёта")
    if адресный_пересчёт and (use_git or читать_гит is not None):
        raise ValueError("Адресный пересчёт выполняется без Git")
    if читать_гит is not None and not use_git:
        raise ValueError('Явный Git-читатель несовместим с пересчётом без Git')
    root = Path(repo_root).resolve()
    now_label = format_msk(now or parse_now())
    errors: list[str] = []
    changed_paths: list[Path] = []
    records: list[MarkdownRecord] = []
    try:
        области = корневые_области(без_чтения_областей)
        if области and (адресный_пересчёт or INDEX_PATH.parts[0] in области):
            raise ProjectFilesError("Граница областей несовместима с выбором файлов или исключает общий индекс")
        index_path = safe_project_output_path(root / INDEX_PATH, root)
        if выбранные_пути is None:
            markdown_paths = find_markdown_paths(
                root, читать_гит=читать_гит, без_чтения_областей=области,
            )
        else:
            if not выбранные_пути:
                raise ProjectFilesError("Не указаны пути для адресного пересчёта")
            markdown_paths = []
            for имя in dict.fromkeys(выбранные_пути):
                путь = root / normalized_project_relative_path(имя, root, must_exist=True)
                if путь.suffix != ".md" or путь == index_path or путь.stat().st_nlink != 1:
                    raise ProjectFilesError("Адресный пересчёт требует обычный Markdown-файл без жёстких ссылок")
                markdown_paths.append(путь)
    except ProjectFilesError as exc:
        return RecencyResult(
            errors=[f"project Markdown inventory failed: {exc}"],
            changed_paths=[],
        )

    ограниченный = адресный_пересчёт or bool(области)
    try:
        dirty_paths = set() if ограниченный else git_dirty_paths(root, use_git, читать_гит=читать_гит)
    except (ProjectFilesError, ValueError) as exc:
        return RecencyResult(errors=[f"Git status check failed: {exc}"], changed_paths=[])
    записи = {} if (ограниченный or читать_гит is not None) and not check else None
    for path in markdown_paths:
        if path == index_path:
            continue
        record, file_errors, changed = process_markdown_file(
            path,
            root,
            dirty_paths,
            now_label,
            check,
            use_git and not ограниченный,
            читать_гит=None if ограниченный else читать_гит,
            записи=записи,
        )
        errors.extend(file_errors)
        if record is not None:
            records.append(record)
        if changed:
            changed_paths.append(path)

    if not без_индекса:
        try:
            index_record, index_errors, index_changed = process_index_file(
                records,
                root,
                now_label,
                check,
                записи=записи,
                адресный_пересчёт=адресный_пересчёт,
                без_чтения_областей=области,
            )
        except (ProjectFilesError, ValueError) as exc:
            return RecencyResult(
                errors=[*errors, f"project output path check failed: {exc}"],
                changed_paths=[] if записи is not None else sorted(changed_paths),
            )
        errors.extend(index_errors)
        if index_changed:
            changed_paths.append(index_record.path)

    if записи is not None:
        if errors:
            return RecencyResult(errors=errors, changed_paths=[])
        for путь, содержание in записи.items():
            if путь == index_path:
                путь.parent.mkdir(parents=True, exist_ok=True)
            if ограниченный:
                записать_адресно(путь, содержание)
            else:
                путь.write_text(содержание, encoding="utf-8")
    return RecencyResult(errors=errors, changed_paths=sorted(changed_paths))


def main() -> int:
    args = parse_args()
    result = update_repository(
        args.repo_root,
        now=parse_now(args.now),
        check=args.check,
        use_git=not args.no_git and args.пути is None,
        выбранные_пути=args.пути,
        без_индекса=args.без_индекса,
        без_чтения_областей=tuple(args.области or ()),
    )
    if result.errors:
        for error in result.errors:
            print(error, file=sys.stderr)
        return 1
    if args.пути is not None:
        print(f"Адресный пересчёт свежести: путей {len(set(args.пути))}, изменений {len(result.changed_paths)}")
    elif args.области:
        print(f"Свежесть без чтения областей: исключённых областей {len(set(args.области))}, "
              f"изменений {len(result.changed_paths)}")
    elif args.check:
        print("md recency check passed")
    else:
        print(f"md recency updated: {len(result.changed_paths)} file(s) changed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
