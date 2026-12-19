# Изолированный образ. Ответ стенда возвращается через сектор 2 временного диска.
plutil -extract шаги.0.аргументы.граф json -o "$output/search.graph" "$planner"
for width in 3 9; do
  printf '{"примеры":%s,"ширина":%d,"порция":0}' "$search_input" "$width" > "$output/query$width"
done
printf '%s' "$selected" > "$output/expected"
(cd "$output"; for data in search.graph query3 query9 expected; do xxd -i "$data"; done) > "$output/inputs.h"
"$llvm_bin/clang" "${flags[@]}" -include "$output/inputs.h" -include "$source_dir/ВремяПоиска.c" \
  -c "$source_dir/среда-интерпретатора-vz.c" -o "$output/vz-evaluator-platform.o"
"$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
  "${guest_args[@]}" -Dfuma_guest_evaluate=fuma_search_time \
  -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
source "$output/link.sh"
disk="$output/time.raw"
printf '\001\000\000\000\000\000\000\000T' > "$disk"
truncate -s 4096 "$disk"
"$output/vz" --проверить-arm64 "$image" "$disk" --запись | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
od -An -v -tu8 -j1024 -N176 "$disk" | awk '
{for(i=1;i<=NF;i++) a[++n]=$i}
END {
  if(n!=22 || a[1]!=168 || a[2]<=0) exit 1
  for(k=0;k<2;k++) {
    for(j=0;j<10;j++) {
      t=a[3+j*2+k]
      if(t<=0) exit 1
      if(j==0) continue
      i=j
      while(i>1 && b[i-1]>t) { b[i]=b[i-1]; i-- }
      b[i]=t
    }
    printf "Apple VM: ширина %d, частота %.0f Гц, медиана %.0f тактов, %.3f мс, диапазон %.3f…%.3f мс\n", 3+6*k,a[2],b[5],1000*b[5]/a[2],1000*b[1]/a[2],1000*b[9]/a[2]
  }
}'
