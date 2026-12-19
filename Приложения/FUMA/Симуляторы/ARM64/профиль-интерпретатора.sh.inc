# Общие команды сборки исполнителя и линковки берём из того же профиля VZ.
readonly vz_profile="$source_dir/проверить.sh"
sed -n '/^    --vz-интерпретатор|/,/^        if .*--vz-интерпретатор-эталоны.*then/p' "$vz_profile" |
    sed '1,2d; /build_vz$/d; /build_probe$/d; $d' |
    # Абсолютный путь выхода меняет .swift_modhash при каждом mktemp.
    sed 's|^        "$swiftc" |        (cd "$output" \&\& "$swiftc" |; s|-o "$output/vz-evaluator-core.o"$|-o "./vz-evaluator-core.o")|' > "$output/core.sh"
grep -Fq -- '-o "./vz-evaluator-core.o")' "$output/core.sh"
source "$output/core.sh"
sed -n '/^        elf=.*vz-evaluator.elf/,/^        truncate -s .*image_size/p' "$vz_profile" > "$output/link.sh"
grep -q 'truncate -s' "$output/link.sh"
release=$(sw_vers -productVersion)
diagnostic=()
if (( ${release%%.*} >= 27 )); then diagnostic=(-DFUMA_CYCLE_DIAGNOSTICS); fi
xcrun swiftc ${diagnostic[@]+"${diagnostic[@]}"} -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    "$source_dir/../VZ/Машина.swift" -o "$output/vz"
codesign --sign - --entitlements "$source_dir/../vz.plist" "$output/vz"
