#!/bin/bash
set -euo pipefail
umask 077
source_dir=$(cd "${1:?Каталог первого выпуска}" && pwd -P)
work=$(mktemp -d "${2:?Каталог опыта}/history.XXXXXXXX")
cd "$work"
echo "$work"
digest() { shasum -a 256 "$1" | cut -c1-64; }
cp "$source_dir/расходы.Image" guest
cp "$source_dir/meter-start.raw" start
cp "$source_dir/vz" vz
for file in guest start vz; do
    digest "$file" >> record
done
for file in meter-six.raw next-reference.raw next-reference.raw; do
    digest "$source_dir/$file" >> record
done
key=$(digest record)
replay() {
    [[ $(digest record) == "$key" ]] || return 42
    local i=0 file
    for file in guest start vz; do
        ((i+=1))
        [[ -f $file && ! -L $file && $(digest "$file") == "$(sed -n "${i}p" record)" ]] || return 42
    done
    cp start disk || return 44
    for i in 4 5 6; do
        ./vz --проверить-arm64 "$PWD/guest" "$PWD/disk" --запись > "report-$i" || return 44
        [[ $(digest disk) == "$(sed -n "${i}p" record)" ]] || return 43
    done
}
mv guest original
cp "$source_dir/правила-диска.Image" guest
status=0
replay || status=$?
[[ $status == 42 && ! -e disk ]]
mv original guest
replay
cmp disk "$source_dir/next-reference.raw"
echo "$key"
