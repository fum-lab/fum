#!/bin/bash
set -euo pipefail

[[ $# == 2 ]] || exit 2
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
if [[ -z ${FUMA_PORTABLE_IMAGE:-} ]]; then
    exec perl "$here/ARM64/собрать-начальный-журнал.pl" "$1" "$2"
fi
resolver="$here/../../../fuma/packages/три-исполнителя/найти-ресурс-образа.sh"
journal=$(bash "$resolver" "$FUMA_PORTABLE_IMAGE" журнал-ucd)
queries=$(bash "$resolver" "$FUMA_PORTABLE_IMAGE" запросы-ucd)
cp -- "$journal" "$1"
cp -- "$queries" "$2"
