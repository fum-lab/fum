# Сборка `vz-pages.Image` в macOS VM

[Карточка проверки](../../../../корень/диспетчер/proveritj-sborku-obraza-fumos-v-macos-vm.json) сопоставляет размер и SHA‑256 образа с принятым образцом. Исходная ревизия FUM — `af4ece2dd9cdb68e91ad429921c048b1646bd9af`. Сборка заканчивается извлечением секции `.text` через `llvm-objcopy`. Запуск FUMOS находится за пределами проверки.

## Подготовка входов

Выполните из корня репозитория в Bash. Архив включает только четыре дерева исходников, нужных сборке. Сценарий берёт функции `assemble` и `build_probe` и команды сборки из ветки `--vz-перенос-страниц` исторического `проверить.sh` до создания диска для прогона.

```bash
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
repo=$(pwd -P)
oid=af4ece2dd9cdb68e91ad429921c048b1646bd9af
work=$(mktemp -d "${TMPDIR:-/tmp}/fumos-build.XXXXXXXX")
git -C "$repo" archive --format=tar --prefix=FUM/ "$oid" -- \
  fuma/packages/три-исполнителя \
  Приложения/FUMA/Packages/МодельГлифа \
  Приложения/FUMA/Симуляторы/ARM64 \
  Прототипы/память-структурирующих-операторов > "$work/source.tar"
git -C "$repo" show "$oid:Приложения/FUMA/Симуляторы/ARM64/проверить.sh" |
  sed -n -e '1,28p' -e '52,63p' -e '772,778s/^        //p' > "$work/собрать-образ.sh"
cd "$work"
shasum -a 256 source.tar собрать-образ.sh
```

| Вход | SHA‑256 |
| --- | --- |
| `source.tar` | `46dc54e8b7a3fcdcf8ca916be2559a245583ea249b399df77aca9775cc8fdfb0` |
| `собрать-образ.sh` | `8adb125683518e1f591492eaf1cbcfc41d6f04d4f138e1e0260ad9402fbd3cfa` |

## Проверка в госте

Сохраните следующий блок в `guest-build.sh` рядом с архивом. Гостю нужны Swift 6, Git и Homebrew на ARM64. Сценарий устанавливает формулы `llvm` и `jq`, а затем записывает фактические версии и отдельные замеры установки и сборки. Для исторического пакета Swift в госте используется `-parse-as-library`, чтобы SwiftPM собрал точку входа `@main` из `main.swift`. Исторический сценарий принимает этот исполняемый файл через `FUMA_A64_GRAPH_PROBE`. [Описание поведения компилятора Swift](https://github.com/swiftlang/swift/issues/60277)

```bash
#!/bin/bash
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"
expected_source=46dc54e8b7a3fcdcf8ca916be2559a245583ea249b399df77aca9775cc8fdfb0
expected_recipe=8adb125683518e1f591492eaf1cbcfc41d6f04d4f138e1e0260ad9402fbd3cfa
expected_image=f46e4ebe8406fa4fc25ed4631e8b49341ce7e540537ac4438741f83d3bae3eb5
oid=af4ece2dd9cdb68e91ad429921c048b1646bd9af
[[ "$(shasum -a 256 < source.tar | cut -d' ' -f1)" == "$expected_source" ]]
[[ "$(shasum -a 256 < собрать-образ.sh | cut -d' ' -f1)" == "$expected_recipe" ]]
sw_vers
uname -m
sysctl kern.hv_vmm_present
[[ "$(uname -m)" == arm64 && "$(sysctl -n kern.hv_vmm_present)" == 1 ]]
xcrun --find swift
swift --version
git --version
brew --version
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1
printf 'DEPENDENCY_INSTALL\n'
/usr/bin/time -p brew install llvm jq
brew list --versions llvm jq
export FUMA_LLVM_BIN="$(brew --prefix llvm)/bin"
"$FUMA_LLVM_BIN/clang" --version
"$FUMA_LLVM_BIN/llvm-objcopy" --version
jq --version
[[ "$(git get-tar-commit-id < source.tar)" == "$oid" ]]
printf 'SOURCE_OID=%s\n' "$oid"
tar -xf source.tar
cp собрать-образ.sh FUM/Приложения/FUMA/Симуляторы/ARM64/собрать-образ.sh
printf 'SWIFT_PROBE_BUILD\n'
/usr/bin/time -p swift build \
    --package-path FUM/Прототипы/память-структурирующих-операторов \
    --scratch-path "$PWD/probe-build" --jobs 3 \
    --product FUMStructuringOperatorMemoryProbe -Xswiftc -parse-as-library
export FUMA_A64_GRAPH_PROBE="$PWD/probe-build/debug/FUMStructuringOperatorMemoryProbe"
export FUMA_A64_OUTPUT="$PWD/result"
printf 'IMAGE_BUILD\n'
/usr/bin/time -p /bin/bash FUM/Приложения/FUMA/Симуляторы/ARM64/собрать-образ.sh
size=$(stat -f %z result/vz-pages.Image)
observed=$(shasum -a 256 < result/vz-pages.Image | cut -d' ' -f1)
printf 'VM_IMAGE_BYTES=%s\nVM_IMAGE_SHA256=%s\n' "$size" "$observed"
[[ "$size" == 45056 && "$observed" == "$expected_image" ]]
printf 'SHA256_MATCH\n'
```

На хосте Apple Silicon из того же каталога создайте отдельного гостя через Tart 2.43.0. Для загрузки зафиксирован манифест Tahoe Base, который вернул реестр при исходном обращении к тегу `latest`. Установка формул Homebrew использует доступные на момент прогона версии. [Документация Tart](https://tart.run/quick-start/)

```bash
set -euo pipefail
tart=${TART_BIN:-$(command -v tart)}
export TART_HOME="$PWD/tart-home"
vm=fumos-build-check
base=ghcr.io/cirruslabs/macos-tahoe-base@sha256:f747a1980f560701c3f91ea5559371df4d12d2ff78a4b0bf34ba2d48135bb51a
/usr/bin/time -p "$tart" clone "$base" "$vm" > clone.log 2>&1
"$tart" get "$vm" --format json > vm-config.json
"$tart" run "$vm" --no-graphics > vm-run.log 2>&1 &
runner=$!
trap '"$tart" stop "$vm" >/dev/null 2>&1 || true' EXIT
ready=false
for attempt in $(seq 1 36); do
    kill -0 "$runner" 2>/dev/null || exit 1
    if "$tart" exec "$vm" /usr/bin/true > vm-agent.log 2>&1; then
        ready=true
        break
    fi
    sleep 5
done
"$ready"
tar -cf - source.tar собрать-образ.sh guest-build.sh |
    "$tart" exec -i "$vm" /bin/bash -c 'set -e; dir=$(mktemp -d /private/tmp/fumos-recipe.XXXXXXXX); cd "$dir"; tar -xf -; /bin/bash guest-build.sh' \
    > guest-build.log 2>&1
```

Успешная квитанция содержит `VM_IMAGE_BYTES=45056`, ожидаемый `VM_IMAGE_SHA256` и `SHA256_MATCH`. Оба сценария проверяют выходы команд по коду завершения.

## Гость без доступа к репозиторию Homebrew

Образ Tahoe Base с закреплённым выше манифестом содержит Homebrew, `jq` 1.8.2, `zstd` 1.6.0 и метаданные формул для Tahoe. Чтобы установить из кэша `llvm` 23.1.7 и его зависимость `z3` 5.4.2, подготовьте в `$work` файлы для `arm64_tahoe`. Имя кэшированного файла начинается с SHA‑256 его URL. Для каждой формулы нужны пакет и манифест платформы. [Справка по пакетам Homebrew](https://docs.brew.sh/Bottles.html)

```bash
set -euo pipefail
cd "$work"
mkdir -p bottles
while read -r name version manifest_digest bottle_digest; do
    registry="https://ghcr.io/v2/homebrew/core/$name"
    token=$(curl -fsS "https://ghcr.io/token?service=ghcr.io&scope=repository:homebrew/core/$name:pull" | jq -er .token)
    manifest_url="$registry/manifests/sha256:$manifest_digest"
    bottle_url="$registry/blobs/sha256:$bottle_digest"
    manifest_key=$(printf '%s' "$manifest_url" | shasum -a 256 | cut -d' ' -f1)
    bottle_key=$(printf '%s' "$bottle_url" | shasum -a 256 | cut -d' ' -f1)
    manifest_file="$manifest_key--$name-$version.bottle_manifest.json"
    bottle_file="$bottle_key--$name--$version.arm64_tahoe.bottle.tar.gz"
    curl -fsS --retry 3 -H "Authorization: Bearer $token" \
        -H 'Accept: application/vnd.oci.image.manifest.v1+json' "$manifest_url" -o "bottles/$manifest_file"
    curl -fsSL --retry 3 -H "Authorization: Bearer $token" "$bottle_url" -o "bottles/$bottle_file"
    printf '%s  %s\n%s  %s\n' "$manifest_digest" "$manifest_file" "$bottle_digest" "$bottle_file"
done > bottles/SHA256SUMS <<'BOTTLES'
llvm 23.1.7 d6f4340b4d4e917e8b116253a7b1e2ca7ad6ecbaec01d3e337912e818ae8ae65 18db9b8efac1f1b49a88753718257f9652c0423c8c89025c1beb545359555a40
z3 5.4.2 c1341e91fd6876f8dcda617db0823bc5324de1dbf33974fd40928a3618ba462c 4539d1f215fbe20c08d4c72c1e55d45d20bafbda49d767b043c41b865698b1c0
BOTTLES
(cd bottles && shasum -a 256 -c SHA256SUMS)
```

При запуске созданной VM добавьте к `tart run` параметр `--dir="inputs:$work:ro"`. Дождитесь, пока `tart exec "$vm" /bin/test -f '/Volumes/My Shared Files/inputs/source.tar'` вернёт код 0. Затем выполните следующий вызов вместо передачи архива через stdin. В госте исходники распаковываются и собираются в собственном каталоге. [Общие каталоги Tart](https://tart.run/quick-start/#mounting-directories)

```bash
"$tart" exec "$vm" /bin/bash -c '
    set -euo pipefail
    export PATH="/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"
    export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_API_AUTO_UPDATE_SECS=2147483647 HOMEBREW_NO_ANALYTICS=1
    shared="/Volumes/My Shared Files/inputs"
    work=$(mktemp -d /private/tmp/fumos-recipe.XXXXXXXX)
    cache=$(brew --cache)
    mkdir -p "$cache/downloads"
    cd "$shared/bottles"
    shasum -a 256 -c SHA256SUMS
    for input in ./*.bottle.tar.gz ./*.bottle_manifest.json; do
        target="$cache/downloads/${input#./}"
        if [[ -e "$target" ]]; then cmp "$input" "$target"; else cp "$input" "$target"; fi
    done
    cp "$shared/source.tar" "$shared/собрать-образ.sh" "$shared/guest-build.sh" "$work/"
    cd "$work"
    /bin/bash guest-build.sh
' > guest-build.log 2>&1
```

## Квитанция от 10 декабря 2026 года

В 15:18 по Саратову новый клон Tahoe Base завершил проверку с кодом 0. В госте были macOS 26.6.2 (`25G83`, ARM64), `kern.hv_vmm_present=1`, Apple Swift 6.3.3 (`swiftlang-6.3.3.1.3`), Git 2.50.1 (`Apple Git-155`) и Homebrew 7.0.19. В чистом клоне Homebrew установил LLVM 23.1.7 и Z3 5.4.2 из проверенных пакетов Tahoe. `jq` 1.8.2 уже входил в базовый образ.

```text
SOURCE_OID=af4ece2dd9cdb68e91ad429921c048b1646bd9af
VM_IMAGE_BYTES=45056
VM_IMAGE_SHA256=f46e4ebe8406fa4fc25ed4631e8b49341ce7e540537ac4438741f83d3bae3eb5
SHA256_MATCH
```

| Операция | Время |
| --- | ---: |
| Подготовка локальной копии OCI, 71 уникальный объект, 27 042 319 483 байта | 2 298,5 с |
| Первичная подготовка базового диска Tart из локальной копии | 35,28 с |
| Клонирование готового базового диска для контрольного прогона | 0,10 с |
| Запуск чистого гостя до доступности каталога входов | 41 с |
| Загрузка и проверка пакетов LLVM и Z3 на хосте | 86,08 с |
| Установка зависимостей Homebrew в чистом госте | 32,48 с |
| Сборка Swift‑исполнителя в чистом госте | 80,18 с |
| Генерация графа и сборка `vz-pages.Image` в чистом госте | 0,26 с |

Прямое получение образа через Tart повторяло запросы после сетевых ошибок. Слои загрузили с `aria2c` 1.37.0, проверили по SHA‑256 из OCI‑манифеста и передали Tart через локальный HTTP. Tart подтвердил тот же манифест по digest. Из гостя запрос к GHCR завершался по тайм‑ауту. Пакеты передали через каталог VirtioFS только для чтения и повторно сверили их SHA‑256 внутри VM.

Первая гостевая попытка дошла до `main.swift` и за 79,47 с завершилась ошибкой `@main`. Сборка Swift‑исполнителя с `-Xswiftc -parse-as-library` устранила отказ на том же экспорте. SHA‑256 итогового `guest-build.sh` из этого документа — `62d1f496bfafba3ac6bd8c10e88cc2ed92c5a707dcf943af86258b439e09fb2f`. Исходники и выделенный сборочный сценарий совпали побайтно с командами подготовки. Контрольная сборка на хосте за 28,14 с дала тот же размер и SHA‑256. Обе гостевые сборки с исправленной командой завершились сверкой образа, после чего Tart остановил гостей. FUMOS внутри VM не запускался.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-10 14:19:44 MSK -->
<!-- content-sha256: sha256:89d5ca868c8d479ebef3fced8963720c9e97253000567f56499cdd7d155343d4 -->
<!-- FUM-MD-RECENCY:END -->
