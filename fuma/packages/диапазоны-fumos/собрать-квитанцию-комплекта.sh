#!/bin/bash
set -euo pipefail
umask 077

if [[ $# != 3 || $1 != /* || $3 != /* || -e $3 || -L $3 || ! $2 =~ ^[0-9a-f]{64}$ ]]; then
    printf 'Нужны абсолютный путь к архиву, его ожидаемый SHA-256 и новый абсолютный каталог отчёта.\n' >&2
    exit 2
fi
artifact=$1
expected=$2
output=$3

clock_ms() {
    perl -MTime::HiRes=clock_gettime,CLOCK_MONOTONIC -e 'printf "%d\n", clock_gettime(CLOCK_MONOTONIC) * 1000'
}

start=$(clock_ms)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
copy="$scratch/комплект.tar.gz"
install -m 600 "$artifact" "$copy"
digest=$(shasum -a 256 < "$copy")
if [[ ${digest%% *} != "$expected" ]]; then
    printf 'SHA-256 архива комплекта не совпал.\n' >&2
    exit 65
fi

tar -xzf "$copy" -C "$scratch"
kits=("$scratch"/fum-history-*/)
if [[ ${#kits[@]} != 1 || ! -f ${kits[0]}проверить-комплект.sh ]]; then
    printf 'В архиве должен быть один каталог комплекта FUMA.\n' >&2
    exit 65
fi

mkdir "$output"
check_start=$(clock_ms)
bash "${kits[0]}проверить-комплект.sh" > "$output/воспроизведение.json" 2> "$output/проверка.log"
end=$(clock_ms)
os=$(uname -smr)
case $(uname -s) in
    Darwin) os="$os / macOS $(sw_vers -productVersion)" ;;
    Linux)
        if [[ -r /etc/os-release ]]; then
            distro=$(sed -n 's/^PRETTY_NAME="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' /etc/os-release)
            if [[ -n $distro ]]; then os="$os / $distro"; fi
        fi
        ;;
esac
jq -se 'length == 1 and (.[0]["совпалоПовторов"] == 2 and .[0]["новыйВызов"] == "принят")' \
   "$output/воспроизведение.json" >/dev/null
jq -n --arg archive "$expected" --arg os "$os" --argjson total "$((end - start))" \
   --argjson check "$((end - check_start))" --slurpfile replay "$output/воспроизведение.json" \
   '{"sha256Архива":$archive,"ос":$os,"полноеВремяМс":$total,"времяПроверкиМс":$check,"результат":$replay[0]}' \
   > "$output/квитанция.json"
cat "$output/квитанция.json"
