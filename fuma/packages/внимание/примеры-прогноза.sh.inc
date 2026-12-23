forecast_probe() {
    local open a b paths expected id state prior
    first='[7,10,10,10]'
    for open in 0 1; do
        for a in 0 1 2 3 4; do
            for b in 0 1 2 3 4; do
                paths=()
                expected='[]'
                id=8
                for state in "$a" "$b"; do
                    case $state in
                        0) paths+=("[$id,5,0,10,11]") ;;
                        1) paths+=("[$id,2,1,10,11]") ;;
                        2) paths+=("[$id,1,0,11,11]") ;;
                        3) paths+=("[$id,2,0,10,11]") ;;
                        4) paths+=("[$id,1,1,11,10]") ;;
                    esac
                    if [[ $expected == '[]' ]] && ((state == 4 || (state == 3 && open == 0))); then
                        expected="[$id]"
                    fi
                    id=$((id+1))
                done
                check "[$first,[4,$open],${paths[0]},${paths[1]}]" "$expected"
            done
        done
    done
    good='[9,1,1,10,11]'
    for prior in '[7,10,11,10]' '[7,10,11,11]' '[7,10,10,12]' '[7,10,10]' '[]'; do
        check "[$prior,[4,0],[8,1,0,1,2],$good]" '[]'
    done
    check "[$first,[4,0],[7,1,0,1,2],$good]" '[9]'
    check "[$first,[4,0],[9,1,0,1,2],$good]" '[]'
    check "[$first,[4,2],[8,1,0,1,2],$good]" '[]'
    check "[$first,[4,0],[],$good]" '[9]'
    check "[$first,[4],[8,1,0,1,2],$good]" '[]'
    check "[$first,[4,0],[8,-1,0,1,2],$good]" '[9]'
    check "[$first,[4,0],[8,1,-1,1,2],$good]" '[9]'
    check "[$first,[4,0],[8,1,0,1,2],$good,[]]" '[]'
}

forecast_split() {
    local first left right masks i expected good
    first='[2,1,1,1]'
    for ((left=0; left<16; left++)); do
        for ((right=0; right<16; right++)); do
            masks=()
            for ((i=0; i<4; i++)); do
                masks+=("$(( ((left>>i)&1) + 2*((right>>i)&1) ))")
            done
            expected='[3]'
            if ((left && right && !(left & right))); then expected='[1]'; fi
            check "[$first,[2,0],[1,1,0,${masks[0]},${masks[1]},${masks[2]},${masks[3]}],[3,1,0,1,2,0,0]]" "$expected"
        done
    done
    good='[3,1,0,1,2,0,0]'
    check "[$first,[2,0],[1,2,0,1,2,0,0],$good]" '[3]'
    check "[$first,[2,0],[3,1,0,3,3,0,0],$good]" '[]'
    check "[$first,[2,0],[2,1,0,1,2,0,0],$good]" '[3]'
    check "[$first,[2,0],[1,1,0,3,1,2,0],[]]" '[]'
    check "[$first,[2,0],[],$good,[]]" '[]'
    check "[[2,0,1,1],[2,0],[],$good]" '[]'
    check '[]' '[]'
}

forecast_transition() {
    local table i b c lastBit state bit j bad
    table=0111101100100001
    for ((i=0; i<16; i++)); do
        b=$((i/4%2)); c=$((i/2%2)); lastBit=$((i%2))
        state="[$b,$c,$lastBit,${table:i:1}]"
        for bit in 0 1; do
            j=$((2*i%16+bit))
            check "[$state,$bit]" "[$c,$lastBit,$bit,${table:j:1}]"
        done
    done
    for bad in '[0,0,0,1]' '[0,1,0,0]' '[1,0,1,1]' '[1,1,1,0]' '[1,0,1,2]' '[0,0,2,0]' '[]'; do
        check "[$bad,0]" '[]'
    done
    check '[[0,0,0,0],2]' '[]'
    check '[]' '[]'
}

forecast_recovery() {
    local table i previous trusted b c lastBit saved bit j
    table=0111101100100001
    for ((i=0; i<16; i++)); do
        previous="[$((i/8)), $((i/4%2)), $((i/2%2)), ${table:i/2:1}]"
        trusted="[$previous,$((i%2))]"
        b=$((i/4%2)); c=$((i/2%2)); lastBit=$((i%2))
        printf '[%s,%s,%s,%s]\n' "$b" "$c" "$lastBit" "${table:i:1}" > "$out/копия.json"
        saved=$(cat "$out/копия.json")
        for bit in 0 1; do
            j=$((2*i%16+bit))
            check "[$trusted,$saved,$bit]" "[$c,$lastBit,$bit,${table:j:1}]"
        done
        # При разных крайних битах оба старых прогноза допустимы.
        if [[ $b != "$lastBit" ]]; then
            check "[$trusted,[$b,$c,$lastBit,$((1-${table:i:1}))],0]" '[]'
        fi
    done
    check '[[[0,0,0,0],0],[1,1,1,1],1]' '[]'
    check '[[[0,0,0,1],0],[0,0,0,0],1]' '[]'
    check '[[[0,0,0,0],0],[0,0,0,0],2]' '[]'
    check '[[],[],0]' '[]'
    check '[]' '[]'
}

forecast_history() {
    local transition anchor state snapshot foreign alternate pair invalid
    transition='[[0,0,0,0],1]'
    anchor="[7,42,$transition]"
    state='[0,0,1,1]'
    printf '[%s,%s]\n' "$anchor" "$state" > "$out/снимок.json"
    snapshot=$(cat "$out/снимок.json")
    check "[$anchor,$snapshot,0]" '[0,1,0,1]'
    check "[$anchor,$snapshot,1]" '[0,1,1,1]'
    for foreign in "[8,42,$transition]" "[7,41,$transition]" "[7,43,$transition]"; do
        check "[$foreign,[$foreign,$state],0]" "[0,1,0,1]"
        check "[$anchor,[$foreign,$state],0]" "[]"
    done
    alternate="[7,42,[[0,0,0,0],0]]"
    pair="[$alternate,[0,0,0,0]]"
    check "[$alternate,$pair,0]" "[0,0,0,0]"
    check "[$anchor,$pair,0]" "[]"
    check "[$anchor,[$anchor,[0,0,1,0]],0]" '[]'
    for invalid in "[-1,42,$transition]" "[7,-1,$transition]" '[7,42]' '[]'; do
        check "[$invalid,[$invalid,$state],0]" '[]'
    done
    check "[$anchor,$snapshot,2]" '[]'
    check '[]' '[]'
}
