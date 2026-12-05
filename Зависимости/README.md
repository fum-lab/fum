# Зависимости FUM

## AquilaOS

Публичный [форк fum-lab/aquila](https://github.com/fum-lab/aquila) закреплён в `Зависимости/AquilaOS` на коммите `51e238c7fa45eaed19391e5c85e6dde89313eea3` из [thethumbler/aquila](https://github.com/thethumbler/aquila). Собственный код AquilaOS опубликован под [CC0 1.0 Universal](AquilaOS/LICENSE). Сторонние компоненты сохраняют лицензии, перечисленные в [исходном README](AquilaOS/README.md#license).

Исходники подключены для изучения загрузки и устройств ARM64. Сборка FUMA их пока не использует. Для восстановления закреплённой ревизии из корня FUM выполните:

```sh
python3 -B Инструменты/fum-proverka-git-zavisimostej/scripts/proveritj-git-zavisimostj.py init --repo-root . --path Зависимости/AquilaOS
```

## libtorrent


Выбран тег v2.0.14 [fum-lab/libtorrent](https://github.com/fum-lab/libtorrent), лицензия [BSD](libtorrent/LICENSE). [Граф исходников](граф-libtorrent.json) фиксирует родительское дерево, все три вложенные ссылки и единственный нужный для профиля OpenSSL лист [fum-lab/try_signal](https://github.com/fum-lab/try_signal). Сценарий дополняет граф свежими ответами GitHub при проверке. GnuTLS и симулятор отключены. Оригинальная .gitmodules библиотеки сохранена. Из корня чистого клона выполните в bash

```sh
set -e
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
p="$PWD/Зависимости/libtorrent"
git -C "$PWD" submodule update --init -- Зависимости/libtorrent
git -C "$p" remote add upstream https://github.com/arvidn/libtorrent.git
git -C "$p" fetch upstream
git -C "$p" clone --no-checkout https://github.com/fum-lab/try_signal.git deps/try_signal
leaf="$p/deps/try_signal"
git -C "$leaf" remote add upstream https://github.com/arvidn/try_signal.git
git -C "$leaf" fetch upstream
git -C "$leaf" checkout --detach 105cce59972f925a33aa6b1c3109e4cd3caf583d
git -C "$p" submodule absorbgitdirs -- deps/try_signal
bash Зависимости/сверить-libtorrent.sh
```

Для проверки нужны GitHub CLI и Python 3 Homebrew. Ответы публичного API остаются в .fum-sdk. Не выполняйте рекурсивную инициализацию остальных узлов.

## TDLib

[Форк fum-lab/TDLib](https://github.com/fum-lab/TDLib) содержит TDLib 1.8.67 на коммите `d1085f9cebc5a62379991ae1652673954f229c1f` из [tdlib/td](https://github.com/tdlib/td). Этот же коммит выбирала ветка Telegram. Условия поставки заданы в [Boost Software License 1.0](TDLib/LICENSE_1_0.txt).

Из корня чистого клона выполните `GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 git -C . submodule update --init -- Зависимости/TDLib`. Адрес исходного проекта задан полем fumUpstream в .gitmodules.

## libgit2

Публичный [форк fum-lab/libgit2](https://github.com/fum-lab/libgit2) и [исходный проект](https://github.com/libgit2/libgit2) закреплены в .gitmodules. Выбран тег v1.9.7, коммит `49e408b3208bc3093757a1c2db938d3590f3f412`. Зависимость остаётся отдельным подмодулем под GPLv2 с исключением для связывания. Точный текст находится в [COPYING](libgit2/COPYING). Собственные файлы FUM сохраняют свою лицензию.

Из корня чистого клона выполните `GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 git -C . submodule update --init -- Зависимости/libgit2`. Для последующей синхронизации настройте upstream по .gitmodules. Сборочные продукты остаются вне Git.

## Порядок подключения

Внешние Git-зависимости FUM хранятся как Git submodule из постоянного форка рядом с актуальным GitHub-репозиторием FUM. `.gitmodules` фиксирует публикационно допустимый URL форка и воспроизводимый URL оригинального `upstream`, а основной Git-репозиторий фиксирует точный gitlink.

## LinguisticKit

LinguisticKit подключён для канонической транслитерации русских смысловых названий [автоматизаций FUM](../Глоссарий/автоматизация-FUM.md) и целевой [братиславской версии памяти FUM](../Документация/50-братиславская-версия-памяти-FUM.md):

- форк и `origin`: `https://github.com/fum-lab/LinguisticKit.git`;
- оригинал и `upstream`: `https://github.com/Roman-Kerimov/LinguisticKit.git`;
- выбранная ревизия: `837e2ce107b97ee7b9d3344c9fe99142281fe393`;
- лицензия выбранной ревизии: CC0 1.0 Universal;
- локальный путь: `Зависимости/LinguisticKit`.

Форк синхронизирован с актуальной веткой `master`, но gitlink намеренно сохраняет ранее проверенную совместимую ревизию. Обновление форка не меняет контракт транслитерации автоматически: переход на другую ревизию оформляется отдельной миграцией имён и эталонов.

Автономный контракт submodule проверяет [автоматизация Git-зависимостей](../Инструменты/fum-proverka-git-zavisimostej/SKILL.md). Живое поведение пакета проверяет [реестр названий автоматизаций](../Инструменты/реестр-названий-автоматизаций.json) через Swift-обёртку.

Закреплённая upstream-ревизия вычисляет каталог пакета в `LinguisticKitBuildTool` через компиляционный литерал `#filePath`. Этот вспомогательный исполняемый продукт не является runtime-зависимостью FUM, а его локальные сборочные результаты остаются в исключённом из Git каталоге `.build` и не публикуются. Историю submodule нельзя исправлять локальной правкой в обход форка: устранение ограничения требует отдельного коммита в форке или оригинальном upstream, проверки новой ревизии и явной миграции gitlink основного репозитория.

## После свежего клонирования FUM

Обычная инициализация submodule восстанавливает `origin` из `.gitmodules`, но не создаёт локальный remote `upstream`. После `git clone` с `--recurse-submodules` или без него до полного smoke-check нужно выполнить:

```bash
python3 Инструменты/fum-proverka-git-zavisimostej/scripts/proveritj-git-zavisimostj.py init \
  --repo-root . \
  --path Зависимости/LinguisticKit
```

Команда выводит URL форка и оригинала из единственных отслеживаемых `url` и `fumUpstream` в `.gitmodules`, а ревизию — из gitlink текущего Git-индекса. Она до материализации проверяет обычный UTF-8-файл метаданных, компоненты рабочего пути и канонический Git-каталог submodule, при необходимости материализует выбранный путь, проверяет или восстанавливает точный `upstream`, получает оба remote с prune, безопасно выбирает gitlink в detached HEAD и завершает автономной проверкой всей локальной топологии. Повторный точный запуск допустим.

Режим применим только к одному явно указанному уже зарегистрированному верхнеуровневому submodule. Он может обращаться к сети, но не создаёт новую зависимость, не меняет `.gitmodules` или gitlink, не выбирает новую ревизию по вершинам remote и не синхронизирует форк. Расходящаяся с индексом или неоднозначная `.gitmodules`, отсутствующие `fumUpstream` или gitlink, локальная подмена URL, небезопасный путь или Git-каталог, грязная зависимость, shallow-клон, лишние remote, нестандартный fetch refspec и неверный существующий `upstream` останавливают инициализацию без переписывания расходящегося состояния. Родство, синхронизация и публикация форка, лицензия и публикационная допустимость проверяются отдельно.

## Источники

- [исходный запрос 2026-08-05 18:12:35 MSK — Создать братиславскую версию памяти](../Журнал/2026-08-05_18-12-35_MSK_создать-братиславскую-версию-памяти/запрос.md)
- [исходный запрос 2026-07-22 13:39:29 MSK — Устранить машинно-локальные пути](../Журнал/2026-07-22_13-39-29_MSK_устранить-машинно-локальные-пути/запрос.md)
- [исходный запрос 2026-07-22 04:10:40 MSK](../Журнал/2026-07-22_04-10-40_MSK_добавить-инициализацию-зарегистрированных-Git-submodule/запрос.md)
- [исходный запрос 2026-07-21 13:40:42 MSK](../Журнал/2026-07-21_13-40-42_MSK_актуализировать-форк-и-подключить-LinguisticKit/запрос.md)
- [архивированный оригинальный репозиторий](../Источники/URL/https/github.com/Roman-Kerimov/LinguisticKit/source-index.md)
- [архивированная выбранная ревизия](../Источники/URL/https/github.com/Roman-Kerimov/LinguisticKit/commit/837e2ce107b97ee7b9d3344c9fe99142281fe393/source-index.md)

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-05 22:56:20 MSK -->
<!-- content-sha256: sha256:19407f6397282ee9c41e7996a415478972280f34fcd692f651b6802765a1d462 -->
<!-- FUM-MD-RECENCY:END -->
