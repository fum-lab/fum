: > photos.inc
offset=0
for i in 0 1 2; do
    read -r sw sh < <(sed -n '2p;2q' "$i.ppm")
    [[ "$sw" =~ ^[0-9]+$ && "$sh" =~ ^[0-9]+$ ]]
    (( sw>0 && sw<=2048 && sh>0 && sh<=2048 ))
    bytes=$((sw*sh*3))
    tail -c "$bytes" "$i.ppm" > "$i.rgb"
    test "$(wc -c < "$i.rgb")" -eq "$bytes"
    printf '.incbin "%s.rgb"\n' "$i" >> "$assembly"
    printf '{%d,%d,%d},\n' "$offset" "$sw" "$sh" >> photos.inc
    offset=$((offset+bytes))
done
