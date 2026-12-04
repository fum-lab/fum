# Sozdaniye tochnogo kommita

Podgotovjte indeks i peredayte fizicheskij absolyutnyij putj k svoemu derevu.
Komanda `plan` vozvraschaet polnyij ref vetki, OID roditelya i OID dereva na tryokh strokakh.

```sh
swift run fum-kommit plan "$REPO" "$FILE"
swift run fum-kommit kommit "$REPO" "$REF" "$PARENT" "$TREE" "$MESSAGE" "$FILE"
```

Peredayte polnyij spisok fajlov iz indeksa otdeljnymi argumentami. Komanda
`kommit` povtorno sveryaet sostav i derevo, sozdayot obyyekt kommita i prodvigayet
vetku `fum-lab/fum/master` ili vetku s prefiksom `codex/`, yesli yeyo vershina
sovpadayet s ozhidayemoj. Dlya `fum-lab/fum/master` instrument beret adres avtora
i dannyye kommittera iz ozhidayemogo roditelya s avtorom `FUM Codex`.
Modelj iz roditelya ne perenositsya. Dlya `codex/` imya i pochtu zadaet
lokaljnaya Git-konfiguraciya. Rezultat — OID kommita.

Dlya zapisi modeli tekuschego khoda v imya avtora na `fum-lab/fum/master`
ispoljzujte variant s absolyutnyim putyom k JSONL i tochnyimi UUID zadachi i khoda.

```sh
swift run fum-kommit kommit-s-modelju "$REPO" "$REF" "$PARENT" "$TREE" "$MESSAGE" \
  "$JSONL" "$THREAD_UUID" "$TURN_UUID" "$FILE"
```

Instrument sam vyizyivayet obschee chteniye [`fum-modelj-khoda`](../fum-modelj-khoda/README.md)
i zapisyiwayet `FUM Codex [<modelj>; effort=<usiliye>]`, yesli oba znacheniya
najdenyi v tochnom khode. Bez podtverzhdyonnogo usiliya ostayotsya `FUM Codex [<modelj>]`.
Pri nedostupnyikh ili protivorechivyikh dannyikh on zapisyiwayet `FUM Codex`.
Pochta avtora i dannyye kommittera sokhranyayutsya. Komanda `kommit` bez
konteksta khoda na glavnoj vetke ispoljzuyet `FUM Codex`.

## Автоматическая отправка

`kommit` и `kommit-s-modelju` печатают OID созданного локального коммита, отправляют его обычным push в одноимённую ветку `origin` и читают эту ветку через `ls-remote` по адресу отправки. Отправка охватывает одну ветку. Команда `plan` работает локально. Проверки содержимого и состава публикации выполняются до коммита.

Код выхода `0` у команд коммита означает, что push выполнен и удалённый OID совпал. Код `2` означает, что локальный коммит уже создан. Его OID остаётся в стандартном выводе, а диагностика указывает причину остановки или результаты отправки и сверки. При расхождении веток сохрани обе истории и сначала выясни их состояние. Повторное создание коммита для доставки не требуется.

Для HTTPS на GitHub инструмент использует установленный GitHub CLI из стандартного каталога Homebrew. Git получает настройки помощника только для текущего вызова. Для локального теста подойдёт пустой bare-репозиторий в качестве `origin`.

## Фоновая сборка редактора

После локального коммита на `fum-lab/fum/master` инструмент запускает проверку установленного редактора в фоне. Доставка и следующая работа идут независимо от компиляции. Если входы пакета совпадают с текущей вершиной, сборка пропускается. Если входы изменились, пакет собирается из проверенного OID, подписывается и проверяется до установки. Открытый экземпляр завершает работу штатно. Обновлённый пакет открывается по тому же пути. Рабочая история редактора остаётся в каталоге поддержки приложения.

Проверку можно запустить явно перед показом новой функции. Из корня FUM выполните

```bash
swift run fum-kommit obnovitj-redaktor "$PWD"
```

Вариант с `--дождаться` выполняет работу до возвращения управления. Фоновый вызов сообщает только о запуске процесса. Ход и исход видны в файле `Приложения/FUMA/macOS/.build/обновление-редактора.log`. Запись выпуска связывает точный OID, длительность сборки и код выхода. При изменении вершины во время сборки пакет этой попытки не устанавливается. Следующая проверка берёт актуальный коммит. Ошибка подготовки или установки не меняет исход Git-коммита. Первоначальная установка редактора выполняется по [отдельной инструкции](../../fuma/packages/текстовый-буфер/README.md).

В проверке на macOS 27.3 фоновый вызов вернул управление за 0,16 секунды. Сборка и подпись пакета `f42f228eb` заняли 31,98 секунды, SwiftPM сообщила 15,87 секунды. Подтверждена установка одного открытого экземпляра. Следующий коммит истории прошёл сверку входов за 0,25 секунды, прежний процесс продолжил работу. Проверка авторства и доставки на локальном Git-приёмнике прошла. Изменённый вне коммита сценарий сборки отклонён до затрагивания пакета.

Инкрементальные тесты используют результат SwiftPM. Запуск теста сам по себе не запускает выпуск пакета.

## Коммит из текущего диалога

Если среда сообщает модель и усилие текущего хода напрямую, после `plan` используйте тот же исполняемый файл для создания и отправки коммита в основной ветке.

```sh
fum-kommit коммит-по-метаданным "$REPO" "$REF" "$PARENT" "$TREE" "$MESSAGE" "$MODEL" "$EFFORT" "$FILE"
```

Передайте все пути плана. Источник значений проверяет вызывающая сторона. Команда отвергает пустые и недопустимые идентификаторы, сохраняет адрес автора и данные коммиттера. Чтение JSONL этому варианту не требуется.

Урок коммита `39711621d` — предварительный план показывал предупреждения, но отдельное создание объекта средствами Git обходило обязательное решение о росте. Теперь сведения об авторе поступают в общий путь проверки, создания и доставки. Регрессия проверяет неизменность вершины при отказе, имя автора и доставку в тестовый репозиторий.

## Предупреждения перед коммитом

`plan` выводит диагностику в stderr. Все команды создания коммита повторяют сравнение до записи коммита. Для каждого изменённого пути Swift сравниваются родитель и подготовленное дерево. Вклад неизменённых файлов сокращается. Удаление и добавление учитываются вместе.

Подключено одно правило — импорт XCTest, включая выборочный импорт. Кандидаты отбираются по тексту и разбираются через `swiftc -frontend -dump-parse`. Комментарии и строки не считаются. При смене компилятора проверьте формат вывода командой `swift test --filter modeljTochnogoKhodaVAvtoreGit`. Ошибка разбора останавливает проверку.

Рост блокирует коммит. Для явного исключения последней строкой сообщения укажите точное увеличение и причину, например `FUM-Warnings: +1 требуется проверка через XCUIAutomation`. Исключение остаётся в истории. Следующий коммит сравнивается уже со своим родителем.

Обычный Git вне этой команды, предупреждения сборки и внешних инструментов пока не охвачены. [План миграции](../../корень/диспетчер/perenesti-proverki-na-swift-testing.json) предусматривает проверку оставшихся импортов.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-04 17:36:22 MSK -->
<!-- content-sha256: sha256:03687d1c953761e09481b790be83a244b9c70cf1c1a20a1926f20ad7db102298 -->
<!-- FUM-MD-RECENCY:END -->
