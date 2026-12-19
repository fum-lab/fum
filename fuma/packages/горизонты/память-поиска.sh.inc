# Отдельная сборка для наблюдения за одноразовой рабочей памятью ARM64.
"$llvm_bin/clang" "${flags[@]}" -DFUMA_MEASURE_ARENA -c "$shared/среда-гостя.c" -o "$output/vz-evaluator-common.o"
plutil -extract шаги.0.аргументы.граф json -o "$output/search.graph" "$planner"
cases="$output/arena.S"
measure_search() {
  local label=$1 query=$2 expected=$3 address log used rejected padding
  log="$output/$label.log"
  printf '%s' "$query" > "$output/query"
  {
    printf '    .quad .Lsearch\n    .word %d, %d, 0, %d\n' "$(wc -c < "$output/search.graph")" "$(wc -c < "$output/query")" "${#expected}"
    printf '    .incbin "%s/query"\n    .ascii "%s"\n    .balign 8\n.Lsearch:\n    .incbin "%s/search.graph"\n' "$output" "$expected" "$output"
  } > "$cases"
  "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
    "${guest_args[@]}" -DFUMA_VZ_EVALUATOR_SUITE -DFUMA_GUEST_COUNT=1 \
    "-DFUMA_GUEST_CASES=\"$cases\"" -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
  source "$output/link.sh"
  address=$("$llvm_bin/llvm-nm" "$elf" | awk '$3=="fuma_arena_report" {print $1}')
  [[ $address =~ ^[0-9a-f]+$ ]]
  address=$(printf '%x' "$((0x40200000+16#$address))")
  { sleep 1; printf 'stop\ninfo roms\ninfo registers\nxp /3gx 0x%s\nquit\n' "$address"; } |
    qemu-system-aarch64 -machine virt -cpu max -m 256M -accel tcg -nodefaults -display none \
      -serial none -monitor stdio -no-shutdown -kernel "$image" > "$log" 2>&1
  grep -E '^addr=0*40200000 ' "$log" | grep -F "$image" >/dev/null
  read -r used rejected padding <<< "$(awk -v a="$address:" '$1==a {print $2,$3; getline; print $2}' "$log" | tr '\r\n' '  ')"
  [[ $used =~ ^0x[0-9a-f]+$ && $rejected =~ ^0x[0-9a-f]+$ && $padding =~ ^0x[0-9a-f]+$ ]]
  ((used>0 && used<=1048576))
  if ((rejected)); then
    [[ $label == full ]]
    ((used+rejected+padding>1048576))
  else
    grep -Eq '^ PC=.* X00=0*84000008 ' "$log"
  fi
  printf '%s: занято %d, осталось %d, отказ %d, выравнивание %d\n' "$label" "$used" "$((1048576-used))" "$rejected" "$padding"
}
for ((part=0;part<9;part++)); do
  query=$(printf '{"порция":%d,"примеры":%s}' "$part" "$search_input")
  measure_search "part-$part" "$query" "[${selected:1+part*6:5}]"
done
measure_search full "$search_input" "$selected"
for ((part=0;part<3;part++)); do
  query=$(printf '{"порция":%d,"ширина":9,"примеры":%s}' "$part" "$search_input")
  measure_search "wide-$part" "$query" "[${selected:1+part*18:17}]"
done
