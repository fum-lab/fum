build_editor_ucd() {
    local scratch=$1
    local flags=(--target=aarch64-none-elf -DFUMA_A64_EDITOR_GRAPHEMES -mgeneral-regs-only -mstrict-align -ffreestanding
        -fno-builtin -fno-stack-protector -fpie -O2 -Wall -Wextra -Werror
        -fno-jump-tables -ffunction-sections -fdata-sections)
    if [[ ${FUMA_SHEET_LATN:-0} == 1 ]]; then flags+=(-DFUMA_SHEET_LATN); fi
    node "$source_dir/выпустить-граф-json-a64.mjs" "$repo/fuma/packages/правила-unicode/свойства.json" \
        --свойства-ucd-гостя > "$scratch/графемы.c"
    "$llvm_bin/clang" "${flags[@]}" -c -I "$source_dir" "$scratch/графемы.c" -o "$scratch/графемы.o"
    "$llvm_bin/clang" "${flags[@]}" -c "$repo/fuma/packages/три-исполнителя/среда-гостя.c" -o "$scratch/байты.o"
}
