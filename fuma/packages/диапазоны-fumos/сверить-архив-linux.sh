#!/bin/bash
set -euo pipefail

[[ $# == 3 && $1 == /* && -x $1 && -n $2 && $3 == /* ]]
fum=$1
instance=$2
swift=$3
package=$(cd "$(dirname "$0")" && pwd -P)
root=$(git -C "$package" rev-parse --show-toplevel)
revision=$(git -C "$root" rev-parse HEAD)
fuma=Приложения/FUMA
history="$fuma/Packages/ИсторияВерсий"
definition=fuma/packages/диапазоны-fumos/определение.json
scratch=$(cd "$(mktemp -d)" && pwd -P)
printf 'Хостовый стенд: %s\n' "$scratch"
mkdir -m 700 "$scratch/архив"
printf '%s\n' '{"начало":[1,0],"aarch64":[0,3],"rv64":[0,5],"данные":[0,2],"верхняя-граница":[1,9]}' > "$scratch/вход.json"

"$fum" --история-вызовов начать "$scratch/архив" "$root/fuma/packages/история-версий/переход.json" >/dev/null
roles=(old new)
commits=(e9f05b297f3df199cf60263abfed5f2cbd128f49 4a0b79a5c4f8ab7295b0887d3d24dcb9bac65205)
for index in "${!roles[@]}"; do
    role=${roles[$index]}
    git -C "$root" show "${commits[$index]}:$definition" > "$scratch/$role.json"
    "$fum" --история-вызовов сохранить "$scratch/архив" "$scratch/$role.json" >/dev/null
    "$fum" --история-вызовов вызвать "$scratch/архив" "$scratch/вход.json" > "$scratch/$role-ссылка.json"
    "$fum" --история-вызовов повторить "$scratch/архив" "$scratch/$role-ссылка.json" > "$scratch/$role-ответ.json"
done
jq -cs . "$scratch/old-ссылка.json" "$scratch/new-ссылка.json" > "$scratch/ссылки.json"
jq -csS . "$scratch/old-ответ.json" "$scratch/new-ответ.json" > "$scratch/ответы.json"
jq -e 'map(."результат"."значение"|fromjson|."статус") == ["принят","отказ"]' "$scratch/ответы.json" >/dev/null
digest=$(shasum -a 256 "$scratch/архив/сегмент.fumobs" | cut -d ' ' -f1)

git -C "$root" archive "$revision" "$history" "$fuma/Packages/КонтейнерНаблюдений" \
    "$fuma/Packages/МодельГлифа" Прототипы/память-структурирующих-операторов > "$scratch/исходники.tar"
COPYFILE_DISABLE=1 tar -C "$scratch" -cf - исходники.tar архив/сегмент.fumobs ссылки.json ответы.json |
    limactl shell "$instance" -- bash -c '
        set -euo pipefail
        umask 077
        [[ $(uname -sm) == "Linux aarch64" ]]
        swift=$1
        history=$2
        digest=$3
        [[ -x $swift ]]
        directory=$(mktemp -d "$HOME/fum-архив.XXXXXX")
        cd "$directory"
        printf "Гостевой стенд: %s\n" "$directory"
        tar -xf -
        chmod 700 архив
        printf "%s  %s\n" "$digest" архив/сегмент.fumobs | sha256sum --check
        mkdir source
        tar -xf исходники.tar -C source
        "$swift" --version
        time "$swift" build --jobs 2 -c release --package-path "source/$history" --product fum-history
        bin=$("$swift" build -c release --package-path "source/$history" --show-bin-path)
        install -d "$directory/prefix/bin"
        install -m 755 "$bin/fum-history" "$directory/prefix/bin/fum-history"
        cli="$directory/prefix/bin/fum-history"
        file "$cli"
        time (
            for index in 0 1; do
                jq -ce ".[$index]" ссылки.json > "ссылка-$index.json"
                "$cli" --история-вызовов повторить "$directory/архив" "$directory/ссылка-$index.json" > "ответ-$index.json"
            done
            jq -csS . ответ-0.json ответ-1.json | cmp ответы.json -
        )
        printf "%s  %s\n" "$digest" архив/сегмент.fumobs | sha256sum --check
        printf "%s\n" "Два наблюдения совпали, сегмент сохранил прежние байты"
    ' -- "$swift" "$history" "$digest"
