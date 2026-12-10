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

Сохраните следующий блок в `guest-build.sh` рядом с архивом. Гостю нужны Swift 6, Git и Homebrew на ARM64. Сценарий устанавливает формулы `llvm` и `jq`, а затем записывает фактические версии и отдельные замеры установки и сборки.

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

## Квитанция от 10 декабря 2026 года

Контрольная сборка на хосте заняла 28,14 с. Созданный файл `vz-pages.Image` имел размер 45 056 байт и SHA‑256 `f46e4ebe8406fa4fc25ed4631e8b49341ce7e540537ac4438741f83d3bae3eb5`. Экспорт исходников и выделенный сценарий совпали побайтно с командами подготовки выше.

Гостевой прогон ожидает завершения загрузки образа macOS. До появления гостевой квитанции подтверждена только хостовая сборка.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-10 13:01:51 MSK -->
<!-- content-sha256: sha256:8ec6a3b072bdfadbb6d202c46df0fd1055032701277b8c280a5113394f8058c8 -->
<!-- FUM-MD-RECENCY:END -->
