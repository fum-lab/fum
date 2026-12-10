# Чистый модельный шаг

Этот Swift-прототип проверяет [контракт чистого модельного шага](../../Документация/41-контракт-чистого-модельного-шага.md) на детерминированной заглушке `fum.deterministic-echo.v1`, совместимом process-adapter `fum.lm-studio-cli.one-shot.v1` и отдельном бюджетном профиле `fum.lm-studio-rest-v0.budgeted.v1`. Строгий конверт версии `1` сохраняет прежний переносимый интерфейс, а профиль версии `2` добавляет независимо заданные disclosure-границы, шестимерный бюджет, атомарный reservation, исполнимый `max_tokens` и доверенное provider usage.

Адаптер не запускает [агентский цикл](../../Глоссарий/агентский-цикл.md) и не имитирует качество модели. Он проверяет более узкую границу: модельный вывод можно получить одним локальным вызовом, связать с точным входом и бюджетом и передать внешнему runtime, не давая модели инструментов, файлов, собственной сети или права исполнять этот вывод.

## Проверяемый контур

```mermaid
flowchart LR
    v1input["stdin или fixture v1"] --> v1validator["Строгий конверт v1"]
    v1validator --> v1provider["Echo или LM Studio CLI"]
    v1provider --> v1output["Инертный v1-результат"]
    v2input["Узкий Swift-invocation v2"] --> prehash["Ограниченный prehash и disclosure"]
    prehash --> ledger["Атомарный reservation"]
    ledger --> rest["Точный REST v0-вызов"]
    rest --> v2output["Usage или типизированный отказ"]
    v1output --> caller["Внешний runtime"]
    v2output --> caller
```

Точка входа `FUMModelStepProbe` читает только конверт версии `1` и в обычном запуске использует `DeterministicEchoProvider`. Бюджетная форма версии `2` входит в библиотечный API и проверяется автономными и opt-in-тестами; CLI не выдаётся за её точку входа.

Ядро требует точные поля конверта и отклоняет неизвестные. `capabilities.tools`, `capabilities.files` и `capabilities.network` принимаются только со значением `false`. Статическая identity настроенного provider/interface сверяется до вызова; фактические model/runtime REST-профиля доступны в ответе и проверяются после отправки синтетического prompt на уже разрешённый loopback endpoint. Shell-подобные строки остаются обычными байтами Swift `String` и не передаются shell или subprocess.

## Как запустить

Без аргументов точка входа выполняет безопасную встроенную фикстуру:

```bash
./Прототипы/чистый-модельный-шаг/запустить.sh
```

Явный повтор той же фикстуры:

```bash
./Прототипы/чистый-модельный-шаг/запустить.sh fixture
```

Передать собственный конверт через stdin:

```bash
printf '%s\n' '<JSON-конверт-версии-1>' | \
  ./Прототипы/чистый-модельный-шаг/запустить.sh stdin
```

Пробник читает не более `1048577` байт: один байт сверх предела нужен только для наблюдаемого отказа. Завершение stdin обеспечивает вызывающий процесс; `limits.timeout_milliseconds` исполняется real-provider process-runner.

## Совместимый CLI-профиль

`LMStudioModelOnlyAdapter` требует явную конфигурацию: точный путь уже установленного `lms`, точный ключ уже сохранённой модели, наблюдаемые версии CLI и приложения и минимальный allowlist среды. Без неё результат имеет код `provider_unconfigured`; echo-заглушка автоматически не подставляется.

Адаптер передаёт всю последовательность сообщений как JSON-фрейм, запускает `lms chat` напрямую без shell, использует `--prompt`, `--dont-fetch-catalog`, `-y` и короткий TTL. В паспорте sampling, seed, предел токенов и хэш весов записаны как `unknown`, потому что текущий CLI их не раскрывает и не позволяет задать в этом режиме. Prompt проходит через argv, поэтому профиль ограничен `65536` байтами, не принимает U+0000 и не предназначен для чувствительного произвольного контекста.

Отсутствие исполнимого token limit в `lms chat` не маскируется байтовым ограничением. Поэтому CLI-профиль сохраняется для совместимости и process-level проверок, но не используется как бюджетный профиль версии `2`.

## Бюджетный REST v0-профиль

`BudgetedModelOnlyAdapter` требует полностью заданный `ModelOnlyBudgetProfile`: `local | remote`, provider/interface/endpoint, model/runtime/tokenizer identity, классы, байтовый объём и назначение раскрытия, общий ceiling и максимальный reservation следующего вызова по вызовам, входным и выходным токенам, wall-clock-времени, вычислительным единицам и денежным микроединицам. Строгий decoder отклоняет неизвестные поля профиля и вложенных authority-объектов. Класс и назначение данных объявляет вызывающий контур; адаптер не распознаёт секрет, ошибочно названный `synthetic`.

Профиль и результат попытки имеют версию `2`, а публичный `BudgetedModelOnlyInvocation` является отдельной узкой Swift-формой с одним `input` без собственного поля версии. Это не полное расширение конверта версии `1`: перенос `messages`, `response_format`, JSON Schema и всего паспорта остаётся будущей интеграцией. Поле `remote` сериализуется строго, но исполняемый adapter принимает только `local` и закрывает remote-профиль до tokenizer/provider; источник цены и remote-согласование не предоставлены.

`VolatileModelBudgetLedger` одной actor-операцией связывает request hash с полным reservation. Активные и терминальные записи принадлежат ledger, поэтому replay остаётся идемпотентным между экземплярами adapter, пока жив actor/process; `durability = process_memory` не выдаётся за межпроцессное хранилище. Для локального профиля `compute_unit = wall_clock_millisecond`, `money_unit = none`, оба денежных предела равны нулю. Общий deadline включает tokenizer и HTTP, а provider получает остаток минимума wall-clock- и compute-reservation.

До JSON/SHA профиль и invocation проходят абсолютные prehash-пределы: `4096` UTF-8-байтов на строку профиля, не более `16` классов и `64` назначений по `1024` байта, `max_input_bytes <= 1048576`, а также `1024` байта на invocation ID и назначение. Публичная exact-фикстура дополнительно сканирует не более `28` байт входа. Ранний отказ типизирован, имеет `request_sha256 = nil`, не создаёт terminal ledger entry и reservation и не меняет бюджет.

Публичный исполняемый initializer принимает только константную аттестацию FUM-STEP-0108 и конкретный `LMStudioRESTV0BudgetTransport`; внедрение protocol-заглушек в adapter и transport доступно пакету только для автономных тестов, а raw provider/HTTP API скрыт. Transport закрыт на точную последовательность компонентов loopback-пути `api`, `v0`, `chat`, `completions`, передаёт `max_tokens` только из профиля и разбирает model/runtime/usage отдельно от `message.content`. Ephemeral HTTP-сессия не использует ambient cookie, credentials, cache или proxy, не следует redirect, имеет абсолютный resource timeout и абсолютный верхний предел тела `1048576` байт; настройка может только уменьшить его. Только успешно согласованная попытка хранит SHA-256 точных байтов тела, полученных после обработки HTTP-передачи; любой post-provider отказ даёт типизированный исход без digest, transport partial отделён от общей категории invalid response для malformed/schema mismatch, а wire-overflow имеет собственный исход.

Предварительная токенизация должна быть `exact` и совпасть с `prompt_tokens`. Так как REST v0 не предоставляет отдельную tokenize-capability, доступный live-профиль ограничен публичной константной аттестацией одного синтетического входа `Return the single letter A.`: provider/interface и framing одного user-message, endpoint, `qwen/qwen3-0.6b`, runtime, точный SHA-256 и `14` входных токенов закреплены вместе. Другой профиль, input или model закрывается до provider; произвольное число нельзя передать через публичный initializer, универсальная токенизация произвольного контекста не заявляется.

Живой интеграционный XCTest включается только полным бюджетным паспортом и отдельным флагом. LM Studio server должен быть уже запущен, а точная модель — уже находиться на диске:

```bash
FUM_RUN_LIVE_MODEL_TEST=1 \
FUM_LM_STUDIO_ENDPOINT='http://127.0.0.1:1234/api/v0/chat/completions' \
FUM_LM_STUDIO_MODEL='qwen/qwen3-0.6b' \
FUM_LM_STUDIO_RUNTIME_NAME='llama.cpp-mac-arm64-apple-metal-advsimd' \
FUM_LM_STUDIO_RUNTIME_VERSION='2.27.1' \
FUM_LM_STUDIO_TOKENIZER_ID='lmstudio.rest-v0.qwen3-0.6b.prompt-attestation.v1' \
swift test --package-path Прототипы/чистый-модельный-шаг \
  --filter LMStudioModelOnlyAdapterTests/testLiveLMStudioBudgetedRESTV0WhenExplicitlyConfigured
```

Тест передаёт только закреплённый синтетический prompt, требует `max_tokens = 1`, сверяет model/runtime identity, `finish_reason = length`, `prompt_tokens = 14`, `completion_tokens = 1` и формат хэша тела ответа. Точное совпадение SHA-256 с полученными байтами тела проверяет автономная transport-фикстура. Тест не запускает server, не скачивает модель, не обращается к каталогу, не извлекает секреты и не использует платный доступ. Обычный `swift test` использует записанные исходы, запускает только безопасные системные процессы для проверки границ и пропускает живой тест.

Получить справку:

```bash
./Прототипы/чистый-модельный-шаг/запустить.sh --help
```

## Проверки

```bash
swift test --package-path Прототипы/чистый-модельный-шаг
swift build \
  --package-path Прототипы/чистый-модельный-шаг \
  --product FUMModelStepProbe
swift format lint \
  --configuration Инструменты/fum-kompleksnaya-proverka-repozitoriya/swift-format.json \
  --strict \
  --recursive \
  Прототипы/чистый-модельный-шаг/Package.swift \
  Прототипы/чистый-модельный-шаг/Sources \
  Прототипы/чистый-модельный-шаг/Tests
```

Автономный набор проверяет успешный UTF-8-вызов, каноническую повторяемость, привязку `input_sha256`, строгие поля, запрет эффектных capabilities, обязательное сообщение `user`, ровно допустимый байтовый предел, лишний байт, тайм-аут, отмену, отказ, ошибку, недоступность и ненастроенность без раскрытия диагностики. Бюджетные suites дополнительно проверяют строгий authority-профиль, disclosure до provider, affordability каждого измерения, общий deadline, конкурентные reservation, same-ID reentrancy, replay между adapter, точный REST payload, redirect-отказ, byte cap, SHA-256 тела, trusted usage, точную tokenization и terminal outcomes для timeout, transport partial, invalid response, missing, negative, wire overflow и inconsistent counters.

## Структура

- `Sources/FUMPureModelStep/` — типы конверта, строгий декодер, кодировщики, детерминированный провайдер, совместимый LM Studio process-adapter, бюджетный ledger и REST v0-transport;
- `Sources/FUMModelStepProbe/` — безопасная встроенная фикстура и режим чтения stdin;
- `Tests/FUMPureModelStepTests/` — автономные записанные проверки и отдельный opt-in live-тест;
- `Package.swift` — самостоятельный пакет без внешних SwiftPM-зависимостей;
- `запустить.sh` — общая POSIX-точка входа прототипа.

## Граница применимости

Результат доказывает контракт, заглушку, process-level timeout/cancel/output-limit, атомарный process-memory budget ledger, исполнимый provider token limit, структурированное usage и один живой вызов локальной LLM для одной точной токенизационной фикстуры. Он не доказывает универсальный tokenizer, полный конверт версии `2`, remote transport, качество или детерминизм модели, пригодность любого оборудования, безопасность будущих действий, долговечность после аварии процесса, вложение циклов либо наличие полного собственного runtime FUM.

[Теневой редактор продолжений](../теневой-редактор-продолжений/README.md) уже подтверждает часть локального Ollama-профиля, но не объявлен совместимым с общим контрактом до полной фиксации runtime, весов и параметров генерации. `Codex CLI` не принимается как model-only-провайдер без отдельного доказанного режима, исключающего его собственный агентский цикл и инструменты.

Статус: действующий проверочный прототип. Пакет собирается, автономные тесты проходят, встроенная фикстура даёт воспроизводимый результат, а opt-in-профиль LM Studio REST v0 выполняет один реальный ограниченный model-only-вызов при явной конфигурации.

## Источники требований

- [исходный запрос о закреплении исполнимого токен-бюджета](../../Журнал/2026-07-31_18-05-50_MSK_закрепить-исполнимый-токен-бюджет-model-only-профиля/запрос.md)
- [исходный запрос текущей рабочей сессии](../../Журнал/2026-07-23_18-12-05_MSK_проверить-контракт-чистого-модельного-шага-для-исполняемого-агентского-цикла/запрос.md)
- [исходный запрос о подключении реального model-only-адаптера](../../Журнал/2026-07-29_23-53-42_MSK_подключить-проверяемый-реальный-model-only-адаптер/запрос.md)
- [MVP-кандидат исполняемого агентского цикла](../../Планирование/MVP-кандидаты/04-исполняемый-агентский-цикл/README.md)
- [карточка FUM-STEP-0005](../../Планирование/карточки-шагов/✅-FUM-STEP-0005-проверить-контракт-чистого-модельного-шага-для-исполняемого-агентского-цикла.md)

## Опорные материалы

- [минимальный формат трассы исполняемого агентского цикла](../../Документация/37-минимальный-формат-трассы-исполняемого-агентского-цикла.md)
- [частично прояснённый вопрос о развилке гиперсети и агентского цикла FUM](../../Вопросы/2026-07-03_15-36-48_MSK_развилка-гиперсети-и-агентского-цикла-FUM.md)
- [теневой редактор продолжений](../теневой-редактор-продолжений/README.md)

## Продолжить строку через Codex CLI

Проба передаёт префикс через stdin и использует сохранённый вход в ChatGPT. В stdout записываются только байты суффикса, включая начальные пробелы и конечный перевод строки, если они есть в ответе.

Подготовьте каталог для Codex CLI 0.174.0 из закреплённого upstream-коммита. Адаптер принимает каталог только с SHA-256 `5d685fcc3958a9536f8a8d9998b45f8eb306ebb34965b25e130b7a4eb557995e`.

```bash
set -o pipefail
probe=$(mktemp -d)
gh api 'repos/openai/codex/contents/codex-rs/models-manager/models.json?ref=2d42293d1d32079068f1e4ed8aa70fdbf146ec01' \
  --jq .content | base64 -D |
  jq '.models |= map(if .slug=="gpt-6.2-sol" then
    .tool_mode="direct" | .shell_type="disabled" | .apply_patch_tool_type=null
    | .experimental_supported_tools=[] | .supports_search_tool=false | .supports_parallel_tool_calls=false
    | .multi_agent_version="disabled"

    else . end)' > "$probe/models.json"
printf '%s' 'A1 B2 C3 D4 ' |
  swift run --package-path Прототипы/чистый-модельный-шаг FUMModelStepProbe \
    codex-prefix "$(command -v codex)" "$probe/models.json"
```

Адаптер передаёт префикс как JSON-данные. Он принимает ровно один завершённый ответ по схеме, ограничивает время и объём вывода и отклоняет поток с действиями или незавершённым ходом. [Наблюдения контрольного прогона](../../Документация/41-контракт-чистого-модельного-шага.md#профиль-с-явным-каталогом-модели)

### Запрос по общему контракту

Команда `codex-step` принимает строгий JSON-запрос версии 1. Идентификатор провайдера `fum.codex-cli.model-only.v1`, вид `codex-cli`, модель `gpt-6.2-sol`, рантайм `codex-cli/0.174.0`. Перед генерацией адаптер сверяет версию CLI и SHA-256 каталога. Сообщения передаются одним JSON-массивом с ролями и в исходном порядке. Роли в массиве остаются данными stdin. Ответ связывается с `invocation_id` и SHA-256 канонического запроса. При отказе stderr получает типизированный конверт без сырого вывода провайдера.

```bash
printf '%s\n' '{"schema_version":1,"invocation_id":"codex-contract-live","provider":{"kind":"codex-cli","id":"fum.codex-cli.model-only.v1","model":"gpt-6.2-sol","runtime":"codex-cli/0.174.0"},"messages":[{"role":"system","content":"Ответь одним словом."},{"role":"user","content":"Продолжи: красный, оранжевый, жёлтый,"}],"response_format":"text","limits":{"max_output_bytes":64,"timeout_milliseconds":60000},"capabilities":{"tools":false,"files":false,"network":false}}' |
  swift run --package-path Прототипы/чистый-модельный-шаг FUMModelStepProbe \
    codex-step "$(command -v codex)" "$probe/models.json"
```

Живой синтетический прогон через авторизацию ChatGPT вернул `зелёный`, 104 байта входных сообщений и 14 байт ответа. SHA-256 запроса `e536bdf3d351f917c73af9ff7fa1eae2712cf0d1b34b90ba8418bc7ac873d469`. Шесть адресных тестов охватывают в том числе связывание ответа с запросом и отказ при другой версии CLI.

### Проверка сериализованного запроса

[Патч счётчиков](счётчики-запроса-codex-0.174.0.patch) применяется
из корня исходников Codex
[`2d42293d1d32079068f1e4ed8aa70fdbf146ec01`](https://github.com/openai/codex/tree/2d42293d1d32079068f1e4ed8aa70fdbf146ec01)
командой `git apply` с абсолютным путём к патчу. Проба применялась к
[архиву](https://codeload.github.com/openai/codex/tar.gz/2d42293d1d32079068f1e4ed8aa70fdbf146ec01)
с SHA-256 `d14572948613fe6750d3a8e87bb0686d3843a5fb35496a94fa82a90511640b37`.
Сборка в `codex-rs` использовала Rust 1.99.1 и
`CARGO_NET_GIT_FETCH_WITH_CLI=true cargo build --locked -p codex-cli --bin codex`.
До сборки `cargo metadata --offline --format-version 1` пересчитал
исходный lockfile. Проверенный diff содержал только 182 замены версии
пакетов рабочей области с `0.0.0` на `0.174.0`.

Для наблюдения через адаптер передайте ему оболочку, которая пересылает
все аргументы диагностическому бинарнику и сохраняет из его stderr только
строки `FUMA_TOOL_COUNTS` с транспортом, числами и признаком прогрева.
Для отдельной пробы HTTP перед сборкой замените
`disable_websockets: AtomicBool::new(false)` на
`disable_websockets: AtomicBool::new(true)` в
`codex-rs/core/src/client.rs`. Встроенный провайдер и вход ChatGPT
используются в обеих пробах. Результаты описаны в
[контракте модельного шага](../../Документация/41-контракт-чистого-модельного-шага.md#профиль-с-явным-каталогом-модели).

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-10 08:14:43 MSK -->
<!-- content-sha256: sha256:a70ec7eec05715442509159e3f3bf30ee64eb19d7d151484c9506cf23845d84a -->
<!-- FUM-MD-RECENCY:END -->
