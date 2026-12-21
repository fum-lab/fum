#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/bin"
# Не начинать сборку для противоречивого набора файлов.
printf '#!/bin/bash\nexit 77\n' > "$work/bin/swift"
chmod +x "$work/bin/swift"
export PATH="$work/bin:$PATH"
dir="$work/цикл с пробелами"
mkdir "$dir"
refuse() {
    local rc=0
    bash "$here/../../repair-journal.sh" "$@" > "$work/out" 2> "$work/err" || rc=$?
    [[ $rc == 2 && ! -s "$work/out" ]] || { echo "Ожидался отказ до сборки, $1 вернул $rc" >&2; exit 1; }
}
for mode in --next --resume-cycle; do
    if [[ $mode == --next ]]; then
        pair=(итог приёмка)
        other=(отклонено отказ)
        args=("$mode" "$dir")
    else
        pair=(отклонено отказ)
        other=(приёмка итог)
        args=("$mode" "$dir" 1)
    fi
    for name in "${pair[@]}"; do echo '{}' > "$dir/$name.json"; done
    rc=0
    bash "$here/../../repair-journal.sh" "${args[@]}" > "$work/out" 2> "$work/err" || rc=$?
    [[ $rc == 77 ]] || exit 1
    for name in "${other[@]}"; do
        touch "$dir/$name.json"
        refuse "${args[@]}"
        rm "$dir/$name.json"
        ln -s missing "$dir/$name.json"
        refuse "${args[@]}"
        unlink "$dir/$name.json"
    done
    for name in "${pair[@]}"; do
        : > "$dir/$name.json"
        refuse "${args[@]}"
        rm "$dir/$name.json"
        refuse "${args[@]}"
        mkdir "$dir/$name.json"
        refuse "${args[@]}"
        rmdir "$dir/$name.json"
        ln -s "$work/bin/swift" "$dir/$name.json"
        refuse "${args[@]}"
        unlink "$dir/$name.json"
        echo '{}' > "$dir/$name.json"
    done
    for name in "${pair[@]}"; do rm "$dir/$name.json"; done
done
echo 'FUMA: неоднозначные и неполные результаты цикла отклонены до сборки'
