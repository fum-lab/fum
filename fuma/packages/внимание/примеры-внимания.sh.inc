publication_input() {
    local kind=$1
    ref="[$kind,4120,7]"
    request="[17,$ref,5]"
    event="[0,$ref,1,71]"
    a="[8,17,$ref,1,71]"
    b="[9,17,$ref,4,72]"
}
publication_cases() {
    local a b request
    publication_input "$1"
    empty="[8,10,$request,[]]"
    first="[8,10,$request,[$a]]"
    full="[8,10,$request,[$a,$b]]"
    check "[$empty,8,$event]" "[1,$first]"
    check "[$first,8,$event]" "[4,$first]"
    check "[$first,8,[0,$ref,1,72]]" "[3,$first]"
    check "[$first,7,$event]" "[3,$first]"
    check "[$empty,9,$event]" "[3,$empty]"
    check "[$first,9,[1,$ref,1,71]]" "[0,$first]"
    check "[$first,9,[0,$ref,4,72]]" "[1,$full]"
    check "[$full,10,$event]" "[2,$full]"
    check "[$full,8,$event]" "[4,$full]"
    check "[$full,9,[0,$ref,4,73]]" "[3,$full]"
    check "[[8,8,$request,[]],8,$event]" "[2,[8,8,$request,[]]]"
    check "[[8,7,$request,[]],8,$event]" "[3,[8,7,$request,[]]]"
    check "[[8,8,$request,[$a]],8,$event]" "[3,[8,8,$request,[$a]]]"
    check "[[8,-9223372036854775808,$request,[]],8,$event]" "[3,[8,-9223372036854775808,$request,[]]]"
    check "[[9223372036854775806,9223372036854775807,$request,[]],9223372036854775806,$event]" \
        "[1,[9223372036854775806,9223372036854775807,$request,[[9223372036854775806,17,$ref,1,71]]]]"
}
range_cases() {
    local bit query ref span
    for bit in 1 2 4 8; do
        query="[[17,[1,100,7,104],$bit],[80,82]"
        for span in 98,101 100,104 101,102 103,110 90,120; do
            ref="[1,${span%,*},7,${span#*,}]"
            check "$query,[0,$ref,$bit,71]]" "[1,81,[80,17,$ref,$bit,71]]"
        done
        for ref in '[1,98,7,100]' '[1,104,7,105]' '[1,100,8,104]' '[2,100,7,104]'; do
            check "$query,[0,$ref,$bit,71]]" '[0,80,[]]'
        done
        check "$query,[1,[1,100,7,101],$bit,71]]" '[0,80,[]]'
        check "$query,[0,[1,100,7,101],16,71]]" '[0,80,[]]'
        check "$query,[0,[1,100,7,100],$bit,71]]" '[3,80,[]]'
    done
    # Типы субъекта, меток границ и полезной нагрузки задаёт вход.
    check '[[true,[1,100,7,104],1],[80,82],[0,[1,100,7,104],1,71]]' '[1,81,[80,true,[1,100,7,104],1,71]]'
    check '[[17,[1,100,7,104],1],[80,82],[0,[1,100,7,104],1,[71]]]' '[1,81,[80,17,[1,100,7,104],1,[71]]]'
    check '[[17,[true,100,[7],104],1],[80,82],[0,[true,101,[7],103],1,71]]' '[1,81,[80,17,[true,101,[7],103],1,71]]'
    check '[[17,[true,100,[7],104],1],[80,82],[0,[true,101,7,103],1,71]]' '[0,80,[]]'
}
threshold_cases() {
    local first=$1 choice
    choice="[$((3-2*first))]"
    check "[[2,$first],[2,0]]" "$choice"
    check "[[2,$first],[2,1]]" '[]'
    check "[[2,$first],[1,0]]" '[]'
    check "[[2,$first],[3,1]]" "$choice"
}
invalid_threshold_cases() {
    local bad
    for bad in '[]' '[[1,0],[2,0]]' '[[2,2],[2,0]]' '[[2,-1],[2,0]]' '[[2],[2,0]]' '[[2,1],[]]' '[[2,1],[2,0],[]]'; do
        check "$bad" '[]'
    done
}
append_cases() {
    local ref request event a b window
    publication_input "$1"
    # Писатель передаёт только курсор и содержимое запрошенной ячейки.
    window="[$request,[8,9,10]"
    check "$window,9,[],$event]" "[1,10,[9,17,$ref,1,71]]"
    check "$window,8,$a,$event]" '[4,9,[]]'
    check "$window,8,[],$event]" '[3,9,[]]'
    check "$window,9,$a,$event]" '[3,9,[]]'
    check "$window,10,[],$event]" '[3,9,[]]'
    check "$window,8,$b,$event]" '[3,9,[]]'
    check "$window,9,[],[1,$ref,1,71]]" '[0,9,[]]'
    check "[$request,[8,10,10],10,[],$event]" '[2,10,[]]'
    check "[$request,[8,10,10],8,$a,$event]" '[4,10,[]]'
    check "$window,7,$a,$event]" '[3,9,[]]'
    check "[$request,[8,11,10],8,$a,$event]" '[3,11,[]]'
}
recovery_input() {
    ref='[1,100,7]'
    request="[17,$ref,5]"
    first="[80,17,$ref,1,9223372036854775807]"
    second="[81,17,$ref,4,0]"
}
recovery_cases() {
    local bad ref request first second
    recovery_input
    check "[$request,[80,80,82],[$first]]" '[1,81,81]'
    check "[$request,[80,80,82],[]]" '[1,81,80]'
    check "[$request,[81,80,82],[]]" '[1,82,80]'
    check "[$request,[81,80,82],[$second]]" '[3,81,80]'
    check "[$request,[81,81,82],[$second]]" '[1,82,82]'
    check "[$request,[82,82,82],[]]" '[3,82,82]'
    check "[$request,[80,81,82],[]]" '[3,80,81]'
    check "[$request,[80,80,82],[$second]]" '[3,80,80]'
    check "[$request,[80,80,82],[$first,$second]]" '[3,80,80]'
    for bad in "80,18,$ref,1,71" "80,17,[1,100,8],1,71" "80,17,$ref,2,71" "80,17,$ref,1"; do
        check "[$request,[80,80,82],[[$bad]]]" '[3,80,80]'
    done
}
receipt_cases() {
    local prefix=$1 before="[81,$1]" after="[82,$2]"
    check "[$before,$after,$before]" '[0,81]'
    check "[$before,$after,$after]" '[1,82]'
    check "[$before,$after,[82,$prefix]]" '[3]'
    check "[$before,$before,$before]" '[3]'
    check "[$after,$before,$before]" '[3]'
    check "[[80,$prefix],$after,$after]" '[3]'
}
split_result_cases() {
    local a b masks i candidate other paths plan bad
    # Независимый перебор всех непустых непересекающихся множеств исходов.
    for ((a=1; a<16; a++)); do
        for ((b=1; b<16; b++)); do
            if ((a & b)); then continue; fi
            masks=()
            for ((i=0; i<4; i++)); do
                masks+=("$(( ((a>>i)&1) + 2*((b>>i)&1) ))")
            done
            candidate="[9,1,0,${masks[0]},${masks[1]},${masks[2]},${masks[3]}]"
            other='[8,1,0,3,1,2,0]'
            if ((a%2)); then paths="$candidate,$other"; else paths="$other,$candidate"; fi
            plan="[[7,4,4,4],[2,0],$paths]"
            check "[82,$plan,[]]" '[3,[82,9]]'
            printf '%s\n' "$plan" > "$out/план.json"
            for ((i=0; i<4; i++)); do
                check "[82,$(cat "$out/план.json"),[82,9,$i]]" "[${masks[i]},[82,9]]"
            done
        done
    done
    plan='[[7,4,4,4],[2,0],[8,1,0,2,1,0,0],[9,1,0,1,2,0,0]]'
    check "[82,$plan,[82,8,0]]" '[2,[82,8]]'
    for bad in '[81,8,0]' '[82,9,0]' '[82,8,-1]' '[82,8,4]' '[82,8,9223372036854775807]' '[8,0]' '[82,8,0,1]'; do
        check "[82,$plan,$bad]" '[]'
    done
    check "[-1,$plan,[]]" '[]'
    check '[82,[[7,4,4,4],[1,0],[8,1,0,2,1,0,0],[]],[82,8,0]]' '[]'
    check '[82,[[7,4,4,4],[2,0],[8,1,0,3,1,2,0],[]],[82,8,1]]' '[]'
    check '[82,[[7,4,4,4],[2,0],[8,1,0,1,2,0,0],[]],[]]' '[3,[82,8]]'
    check '[82,[[7,4,4,4],[2,0],[],[]],[]]' '[3,[]]'
    check '[82,[],[]]' '[]'
    check '[]' '[]'
    check "[83,$plan,[82,8,0]]" "[]"
    check "[83,$plan,[83,8,0]]" "[2,[83,8]]"
}
probe_result_cases() {
    local plan pair value mask bad a b changed old_reply current
    # Старый ответ без адреса запроса не должен приниматься.
    check '[[[7,10,10,10],[4,1],[8,2,0,1,2],[9,1,1,11,10]],[9,11]]' '[]'
    plan='[[7,10,10,10],[4,1],[8,2,0,1,2],[9,1,1,11,10]]'
    printf '%s\n' "$plan" > "$out/план.json"
    check "[81,$plan,[]]" '[3,[81,9]]'
    for pair in '11 1' '10 2' '0 0'; do
        read -r value mask <<< "$pair"
        check "[81,$(cat "$out/план.json"),[81,9,$value]]" "[$mask,[81,9]]"
    done
    for bad in '[8,1]' '[9]' '[81,9,11,10]' '[7,10]'; do
        check "[81,$plan,$bad]" '[]'
    done
    for a in -1 0 1; do
        for b in -1 0 1; do
            for value in -1 0 1 2; do
                mask=0
                if [[ $value == "$a" ]]; then mask=1; fi
                if [[ $value == "$b" ]]; then mask=$((mask+2)); fi
                check "[81,[[7,$a,$b,$value],[0,0],[],[]],[]]" "[$mask,[]]"
                if [[ $a != "$b" ]]; then
                    check "[81,[[7,0,0,0],[4,0],[8,2,0,$a,$b],[]],[81,8,$value]]" "[$mask,[81,8]]"
                fi
            done
        done
    done
    check '[81,[[7,1,1,1],[4,1],[8,2,0,1,2],[]],[]]' '[3,[]]'
    check '[81,[[7,1,1,1],[4,1],[8,2,0,1,2],[]],[81,8,1]]' '[]'
    check '[81,[[7,1,2,1],[4,0],[8,1,0,1,2],[]],[81,8,2]]' '[]'
    check '[81,[[7,1,2],[4,0],[],[]],[]]' '[]'
    check '[81,[[-1,1,2,1],[4,0],[],[]],[]]' '[]'
    check '[81,[],[]]' '[]'
    check '[]' '[]'
    changed=$(jq -c '.[1][1]=0' "$out/план.json")
    check "[81,$changed,[81,9,11]]" '[]'
    check "[81,$changed,[81,8,2]]" '[2,[81,8]]'
    check '[81,[[7,0,0,0],[2,0],[],[9,1,0,9007199254740992,9007199254740993]],[81,9,9007199254740993]]' '[2,[81,9]]'
    check '[81,[[7,0,0,0],[2,0],[9,1,0,0,1],[9,1,0,1,0]],[81,9,0]]' '[]'
    # Один и тот же план и узел при двух разных запросах.
    printf '%s\n' '[81,9,11]' > "$out/старый.json"
    old_reply=$(cat "$out/старый.json")
    check "[81,$plan,$old_reply]" '[1,[81,9]]'
    printf '[82,%s]\n' "$plan" > "$out/запрос.json"
    current=$(cat "$out/запрос.json")
    check "${current%]},[]]" '[3,[82,9]]'
    check "${current%]},$old_reply]" '[]'
    check "${current%]},[82,9,11]]" '[1,[82,9]]'
    check "[82,$plan,[83,9,11]]" '[]'
    check "[82,$plan,[9,11]]" '[]'
    check "[82,$plan,[82,8,11]]" '[]'
    check "[-1,$plan,[-1,9,11]]" '[]'
    check "[0,$plan,[0,9,10]]" '[2,[0,9]]'
    check "[9007199254740993,$plan,[9007199254740992,9,11]]" '[]'
}
# Обработчик получает план, номер таблицы и четыре цифры исходов.
split_tables() {
    local i j k l digits path9 paths
    count=0
    for i in 0 1 2; do
      for j in 0 1 2; do
        for k in 0 1 2; do
          for l in 0 1 2; do
            digits="$i$j$k$l"
            [[ $digits == *1* && $digits == *2* ]] || continue
            path9="[9,1,0,$i,$j,$k,$l]"
            if ((count%2)); then paths="[],$path9"; else paths="$path9,[]"; fi
            plan="[[7,4,4,4],[2,0],$paths]"
            "$1" "$plan" "$count" "$digits"
            count=$((count+1))
          done
        done
      done
    done
    ((count==50)) || exit 1
}
invalid_decoder_cases() {
    local code reply
    for code in -1 {50..63} 64 9223372036854775807; do
        check "[[82,9,$code],[82,9,0]]" '[]'
    done
    for reply in '[83,9,0]' '[82,8,1]' '[82,9,4]' '[82,9,-1]' '[82,9]' '[82,9,1,0]'; do
        check "[[82,9,0],$reply]" '[]'
    done
    check '[[82,9,0],[]]' '[3,[82,9]]'
    check '[[-1,9,0],[]]' '[]'
    check '[[82,-1,0],[]]' '[]'
    check '[[82,9],[]]' '[]'
    check '[]' '[]'
}
invalid_encoder_cases() {
    local plan=$1
    check "[-1,$plan]" '[]'
    check '[82,[[7,4,4,4],[1,0],[9,1,0,1,2,0,0],[]]]' '[]'
    check '[82,[[7,4,4,4],[2,0],[9,1,0,1,2,3,0],[]]]' '[]'
    check '[82,[[7,4,4,4],[2,0],[8,1,0,1,2,3,0],[9,1,0,0,0,1,2]]]' '[82,9,0]'
    check '[]' '[]'
}
probe_choice_cases() {
    local plan value record saved bit expected other reply
    plan='[[7,10,10,10],[4,1],[8,2,0,1,2],[9,1,1,11,10]]'
    for value in 11 10; do
        record="[81,$plan,[81,9,$value]]"
        printf '%s\n' "$record" > "$out/проба.json"
        saved=$(cat "$out/проба.json")
        for bit in 0 1; do
            expected=$bit
            if [[ $value == 10 ]]; then expected=$((1-bit)); fi
            check "[$record,$saved,$bit]" "[$expected]"
        done
        for other in 11 10; do
            if [[ $other != "$value" ]]; then check "[$record,[81,$plan,[81,9,$other]],0]" '[]'; fi
        done
        check "[$record,$saved,2]" '[]'
    done
    for reply in '[]' '[81,9,0]' '[82,9,11]' '[81,8,11]'; do
        record="[81,$plan,$reply]"
        check "[$record,$record,0]" '[]'
    done
    check '[]' '[]'
    record='[81,[[7,1,2,1],[0,0],[],[]],[]]'
    check "[$record,$record,0]" '[]'
}
probe_channel_cases() {
    local plan context pair value bit mask record original saved altered bad
    plan='[[7,10,10,10],[4,1],[8,2,0,1,2],[9,1,1,11,10]]'
    context='[[17,[1,100,7],13],[50,4,8]]'
    for pair in '11 0 4' '11 1 8' '10 0 8' '10 1 4'; do
        read -r value bit mask <<< "$pair"
        record="[81,$plan,[81,9,$value]]"
        original="[$record,$context,$bit]"
        printf '%s\n' "$original" > "$out/канал.json"
        saved=$(cat "$out/канал.json")
        check "[$original,$saved]" "[17,[1,100,7],$mask]"
        for altered in "${saved/100/101}" "${saved/50,4,8/50,8,4}" "${saved/17,/18,}" \
            "[$record,$context,$((1-bit))]" "[[81,$plan,[81,9,$((21-value))]],$context,$bit]"; do
            check "[$original,$altered]" '[]'
        done
    done
    for bad in "[$record,[],0]" "[$record,$context,2]" "[[81,$plan,[]],$context,0]" '[]'; do
        check "[$bad,$bad]" '[]'
    done
    check '[]' '[]'
}
split_channel_table() {
    local code=$2 digits=$3 index bit expected original
    for index in 0 1 2 3; do
        for bit in 0 1; do
            expected='[]'
            case ${digits:$index:1} in
                1) expected="[17,[1,100,7],$((4<<bit))]" ;;
                2) expected="[17,[1,100,7],$((8>>bit))]" ;;
            esac
            original="[[[82,9,$code],[82,9,$index]],$context,$bit]"
            printf '%s\n' "$original" > "$out/канал.json"
            check "[$original,$(cat "$out/канал.json")]" "$expected"
        done
    done
}
split_channel_cases() {
    local original altered bad plan count
    split_tables split_channel_table
    original="[[[82,9,0],[82,9,2]],$context,0]"
    for altered in "${original/9,0/9,1}" "${original/9,2/9,3}" "${original/100/101}" \
        "${original/50,4,8/50,8,4}" "[[[82,9,0],[82,9,2]],$context,1]"; do
        check "[$original,$altered]" '[]'
    done
    for bad in "[[[82,9,0],[]],$context,0]" "[[[82,9,0],[81,9,2]],$context,0]" \
        "[[[82,9,0],[82,8,2]],$context,0]" "[[[82,9,0],[82,9,2]],$context,2]" \
        "[[[82,9,50],[82,9,2]],$context,0]" '[[[82,9,0],[82,9,2]],[],0]' '[]'; do
        check "[$bad,$bad]" '[]'
    done
    check '[]' '[]'
}
reservation_input() {
    writer=$((bit+16))
    next=$((cursor+1))
    reservation="[1,$next,[$writer,$cursor,$next]]"
    ref='[1,99,7,101]'
    target='[1,100,7,104]'
    query="[$writer,$target,$bit]"
    event="[0,$ref,$bit,71]"
    cell="[$cursor,$writer,$ref,$bit,71]"
    pin="[5,$query,[$cursor,84,$cursor,1,$writer]]"
}
reservation_rejections() {
    check "[$pin,[6,$query,$reservation]]" "[]"
    check "[$pin,[5,[$writer,$target,15],$reservation]]" "[]"
    check "[$pin,[5,$query,[1,$next,[99,$cursor,$next]]]]" "[]"
    check "[$pin,[]]" "[]"
    check "[[5,$query,[$cursor,84,$cursor,0,$writer]],[5,$query,[3,$cursor,[]]]]" "[]"
    check "[[5,[99,$target,$bit],[$cursor,84,$cursor,1,$writer]],[5,[99,$target,$bit],$reservation]]" "[]"
}
reservation_use() {
    check "[$reservation,[99,$target,$bit],$cursor,$cursor,[],$event]" "[3,$cursor,[]]"
    check "[$reservation,$query,$cursor,$cursor,[],[1,$ref,$bit,71]]" "[0,$cursor,[]]"
    check "[$reservation,$query,$cursor,$cursor,[],$event]" "[1,$next,$cell]"
    check "[$reservation,$query,$next,$next,[],$event]" "[2,$next,[]]"
    check "[$reservation,$query,$next,$cursor,$cell,$event]" "[4,$next,[]]"
    check "[$reservation,$query,$next,$cursor,$cell,[0,$ref,$bit,72]]" "[3,$next,[]]"
}
reservation_bounds() {
    local invalid
    for invalid in "[2,84,[]]" "[3,83,[]]" "[1,84,[24,83,85]]" "[1,84,[24,84,84]]" "[1,84,[24,83]]"; do
        check "[$invalid,$query,83,83,[],$event]" "[3,83,[]]"
    done
    check "[$reservation,$query,82,82,[],$event]" "[3,82,[]]"
    check "[$reservation,$query,85,85,[],$event]" "[3,85,[]]"
}
reservation_cases() {
    local cursor=80 bit writer next reservation ref target query event cell pin
    for bit in 1 2 4 8; do
        reservation_input
        if [[ $1 == verify ]]; then
            reservation_rejections
            check "[$pin,[5,$query,$reservation]]" "$reservation"
        else
            reservation_use
        fi
        cursor=$next
    done
    if [[ $1 == use ]]; then reservation_bounds; fi
}
publish_split_table() {
    local code=$2 digits=$3 index bit trace pin expected
    for index in 0 1 2 3; do
        trace="[[82,9,$code],[82,9,$index]]"
        for bit in 0 1; do
            pin="[[$trace,[[17,$ref,13],[50,4,8]],$bit],[1,82,[17,80,82]],81,[0,$ref,8,90]]"
            expected='[]'
            # Маску 8 выбирает вторая группа при нуле и первая при единице.
            if (( ${digits:$index:1} == 2-bit )); then
                expected="[1,82,[$trace,[81,17,$ref,8,90]]]"
            fi
            check "[$pin,$pin,[]]" "$expected"
        done
    done
}
publish_split_cases() {
    local ref='[1,100,7]' plan count pin trace entry other blocked bad index
    split_tables publish_split_table
    trace='[[82,9,0],[82,9,3]]'
    pin="[[$trace,[[17,$ref,13],[50,4,8]],0],[1,84,[17,80,84]],81,[0,$ref,8,90]]"
    entry="[$trace,[81,17,$ref,8,90]]"
    other="${pin//82,9/83,9}"
    check "[$pin,$pin,[]]" "[1,82,$entry]"
    check "[$pin,$pin,[$entry]]" '[4,82,[]]'
    # Публикация сохраняет тип нагрузки. Повтор совпадает только с точной записью.
    local payload changed expected
    for payload in '"90"' '[7,8]' '[]' 'true'; do
        changed="${pin/90/$payload}"
        expected="[$trace,[81,17,$ref,8,$payload]]"
        check "[$changed,$changed,[]]" "[1,82,$expected]"
        check "[$changed,$changed,[$expected]]" '[4,82,[]]'
        check "[$changed,$changed,[$entry]]" '[]'
        check "[$pin,$pin,[$expected]]" '[]'
    done
    check "[$pin,$pin,[${entry//82,9/83,9}]]" '[]'
    check "[$other,$other,[$entry]]" '[]'
    for index in 2 3; do
        blocked="[[[[82,9,0],[82,9,$index]],[[17,$ref,13],[50,4,8]],0],[1,82,[18,80,82]],81,[0,$ref,8,90]]"
        check "[$blocked,$blocked,[]]" '[]'
    done
    invalid_split_publication "$pin" "$entry"
}
invalid_split_publication() {
    local pin=$1 entry=$2 bad blocked
    for bad in '[]' "${entry/90/91}" "${entry/81,17/82,17}" "${entry/82,9,0/83,9,0}" "${entry/9,3/9,2}"; do
        check "[$pin,$pin,[$bad]]" '[]'
    done
    check "[$pin,$pin,[$entry,$entry]]" '[]'
    check "[$pin,${pin/90/91},[]]" '[]'
    for blocked in "${pin/9,3/9,2}" "${pin/17,80/18,80}" "${pin/9,3/9,0}"; do
        check "[$blocked,$blocked,[]]" '[]'
    done
    check '[]' '[]'
    check '[[],[],[]]' '[]'
}
return_reference() {
    local mode=$1 expected
    case $mode in
        00) expected='[[0,2,0],[0,4,0]]' ;;
        01) expected='[[0,2,0],[0,4,1]]' ;;
        10) expected='[[0,2,1],[0,4,1]]' ;;
        11) expected='[[0,2,1],[0,4,0]]' ;;
    esac
    printf "%s
" "$expected"
}
return_fixtures() {
    local archive=$1 mode
    for mode in 00 01 10 11; do
        return_reference "$mode" | jq -c ".[]" > "$archive/$mode.jsonl"
        jq -c --argjson id "7$mode" '[$id,.]' "$archive/$mode.jsonl" > "$archive/история-$mode.jsonl"
    done
}
return_cases() {
    local archive=$1 pair left right last a b
    for pair in "00 11" "01 10"; do
        left="$archive/${pair% *}.jsonl"
        right="$archive/${pair#* }.jsonl"
        last=$(tail -1 "$left")
        check "[4,$last,$(tail -1 "$right"),$last]" '[3]'
        a=$(head -1 "$left")
        b=$(head -1 "$right")
        check "[2,$a,$b,$a]" '[1]'
        check "[2,$a,$b,$b]" '[2]'
        check "[2,$a,$b,$last]" "[]"
        check "[2,$a,$last,$last]" "[]"
        check "[2,$a,$b,[0,2,2]]" "[]"
        check "[2,$a,$b,[1,2,0]]" "[]"
    done
    check "[2,[0,4,0],[0,2,1],[0,2,1]]" "[]"
    check "[2,[0,2,0],[0,2,0],[0,2,1]]" "[0]"
    check "[-1,[0,-1,0],[0,-1,1],[0,-1,0]]" "[]"
    check "[]" "[]"
}
return_history_cases() {
    local archive=$1 first second owner query own other mode source value tagged expected turn_no bit
    first=$(tail -1 "$archive/история-00.jsonl")
    second=$(tail -1 "$archive/история-11.jsonl")
    [[ $first == '[700,[0,4,0]]' && $second == '[711,[0,4,0]]' ]] || exit 1
    for owner in 700 711; do
        query="[$owner,4,[0,4,0],[0,4,1]"
        own=$first
        other=$second
        if [[ $owner == 711 ]]; then own=$second; other=$first; fi
        check "$query,$own]" '[1]'
        check "$query,$other]" '[]'
        check "$query,[0,4,0]]" '[]'
        check "$query,[$owner,[0,2,0]]]" '[]'
        check "$query,[$owner,[0,4,1]]]" '[2]'
        check "$query,[$owner,[0,4,0],1]]" '[]'
    done
    check '[9007199254740993,4,[0,4,0],[0,4,1],[9007199254740992,[0,4,0]]]' '[]'
    check '[-1,4,[0,4,0],[0,4,1],[-1,[0,4,0]]]' '[]'
    check '[0,4,[0,4,0],[0,4,0],[0,[0,4,0]]]' '[3]'
    check '[0,4,[0,4,1],[0,4,1],[0,[0,4,0]]]' '[0]'
    check '[]' '[]'
    # Все пары историй после первого и второго оборота.
    for mode in 00 01 10 11; do
        for source in 00 01 10 11; do
            for turn_no in 1 2; do
                tagged=$(sed -n "${turn_no}p" "$archive/история-$source.jsonl")
                value=$((2*turn_no))
                expected='[]'
                if [[ $mode == "$source" ]]; then
                    bit=${mode:0:1}
                    if (( turn_no == 2 )); then bit=$((bit ^ ${mode:1:1})); fi
                    expected="[$((1+bit))]"
                fi
                check "[7$mode,$value,[0,$value,0],[0,$value,1],$tagged]" "$expected"
            done
        done
    done
}
revision_cases() {
    local series i
    for series in 010101010 001100110; do
        for i in 0 1 2 3; do
            check "[${series:i:1},${series:i+1:1},${series:i+2:1},${series:i+3:1},${series:i+4:1}]" "[${series:i+5:1}]"
        done
    done
    check '[0,0,0,0,1]' '[1]'
    check '[]' '[]'
    check '[1,1,1,1,2]' '[]'
    check '[2,1,1,1,1]' '[]'
}
check_mask() {
    local i=$1 mask=$2 j
    sufficient=1
    for ((j=0; j<16; j++)); do
        if (( ((i^j)&mask) == 0 )) && [[ ${signatures[i]} != "${signatures[j]}" ]]; then
            sufficient=0
            break
        fi
    done
}
window_actions() {
    potential=(0 -2 9 0 -2 9 12 4 20 -2 0 9 -2 0 9 4 12 20 6 6 15 6 6 15 18 18 27)
    local -a cost
    local sufficient
    local state p digit mask bits best sum candidate s action_code
    for ((state=0; state<81; state++)); do
        mask=0
        bits=0
        best=10000
        action_code=2
        for p in 27 9 3 1; do
            digit=$((state / p % 3))
            mask=$((2*mask + (digit != 2)))
            bits=$((2*bits + (digit == 1)))
            if (( digit == 2 )); then
                sum=$((cost[state-2*p] + cost[state-p]))
                (( sum % 2 == 0 )) || exit 1
                candidate=$((192 + sum/2))
                if (( candidate < best )); then
                    best=$candidate
                    actions[state]=$action_code
                fi
            fi
            action_code=$((action_code+1))
        done
        check_mask "$bits" "$mask"
        if (( sufficient && 16*potential[state%27] <= best )); then
            best=$((16*potential[state%27]))
            actions[state]=${signatures[bits]:1:1}
        fi
        (( best < 10000 )) || exit 1
        cost[state]=$best
    done
    for ((s=0; s<27; s++)); do
        (( cost[3*s+2] == 16*(11+potential[s]) )) || {
            echo "Нарушена граница цены чтения для состояния $s" >&2
            exit 1
        }
    done
}
reference_windows() {
    local -a potential
    local -a signatures=("[0]" "[1]" "[1]" "[1]" "[1]" "[0]" "[1]" "[1]" "[0]" "[0]" "[1]" "[0]" "[0]" "[0]" "[0]" "[1]")
    local -a actions
    window_actions
    "${1:-window_cases}"
}
meeting_cases() {
    local i
    for ((i=0; i<16; i++)); do
        check "[$((i/8)),$((i/4%2)),$((i/2%2)),$((i%2))]" "${signatures[i]}"
    done
}
choose_reading_cases() {
    local state
    for ((state=0; state<81; state++)); do
        check "[$((state/27)),$((state/9%3)),$((state/3%3)),$((state%3))]" "[${actions[state]}]"
    done
}
window_cases() {
    local state input
    check '[[0,0,0,2],5,1]' '[0,0,0,1]'
    check '[[0,0,1,2],1,-1]' '[0,1,2,2]'
    for input in '[]' '[[0,0,0,2],4,1]' '[[0,0,0,2],5,2]' '[[0,0,1,2],0,-1]' '[[0,0,1,2],1,0]' '[[0,0,3,2],1,-1]'; do
        check "$input" '[]'
    done
    local -a digits expected_window
    local code bit
    for ((state=0; state<81; state++)); do
        digits=($((state/27)) $((state/9%3)) $((state/3%3)) $((state%3)))
        input="[${digits[0]},${digits[1]},${digits[2]},${digits[3]}]"
        code=${actions[state]}
        if (( code < 2 )); then
            check "[$input,$code,-1]" "[${digits[1]},${digits[2]},${digits[3]},2]"
        else
            for bit in 0 1; do
                expected_window=("${digits[@]}")
                expected_window[code-2]=$bit
                check "[$input,$code,$bit]" "[${expected_window[0]},${expected_window[1]},${expected_window[2]},${expected_window[3]}]"
            done
        fi
    done
}
observation_cases() {
    local input
    check '[0,[0,0,0,2],5,[0,3,1]]' '[0,0,0,1]'
    check '[1,[0,0,0,2],5,[1,4,0]]' '[0,0,0,0]'
    check '[1,[0,0,1,2],1,[]]' '[0,1,2,2]'
    check '[9223372036854775804,[0,0,0,2],5,[9223372036854775804,9223372036854775807,1]]' '[0,0,0,1]'
    for input in '[1,[0,0,0,2],5,[0,3,1]]' '[1,[0,0,0,2],5,[1,3,1]]' \
        '[1,[0,0,0,2],5,[0,4,1]]' '[1,[0,0,0,2],4,[1,3,1]]' \
        '[1,[0,0,0,2],5,[]]' '[1,[0,0,1,2],1,[1,1,0]]' \
        '[-1,[0,0,0,2],5,[-1,2,1]]' '[9223372036854775805,[0,0,1,2],1,[]]' \
        '[1,[0,0,0,2],5,[1,4,2]]' '[1,[0,0,0,2],5,[1,4,1,0]]' '[]'; do
        check "$input" '[]'
    done
}
source_cases() {
    local ref other expected
    for ref in '[1,4120,7]' '[2,4120,7]' '[1,4121,7]' '[1,4120,8]'; do
        for other in '[1,4120,7]' '[2,4120,7]' '[1,4121,7]' '[1,4120,8]'; do
            expected='[]'
            if [[ $ref == "$other" ]]; then expected='[0,0,0,1]'; fi
            check "[$ref,[1,[0,0,0,2],5],[$other,1,4,1]]" "$expected"
        done
    done
    for ref in '[]' '[1,2]' '[1,2,3,4]' '[0,2,3]' '[1,-1,7]' '[1,2,-1]'; do
        check "[$ref,[1,[0,0,0,2],5],[$ref,1,4,1]]" '[]'
    done
    check '[[1,0,0],[0,[0,0,1,2],1],[]]' '[0,1,2,2]'
    check '[[1,0,0],[0,[0,0,0,2],5],[0,3,1]]' '[]'
    check '[[1,0,0],[0,[0,0,0,2],5],[[1,0,0],0,4,1]]' '[]'
}
forecast_range_cases() {
    local change damaged
    check "[7,$request,$middle,$first,0]" '[0,1,0,1]'
    check "[7,$request,$full,$last,1]" '[1,0,1,0]'
    check "[7,$request,$full,$first,0]" '[]'
    check "[7,$request,$early,$first,0]" '[]'
    check "[8,$request,$full,$last,1]" '[]'
    check "[7,[17,[$kind,4120,8],1],$full,$last,1]" '[]'
    check "[7,$request,${full/8,15/8,13},$last,1]" '[]'
    for change in ".[3][1][0]=42" ".[3][4][1]=18" ".[3][3][2][2]=8" ".[3][5][3]=4" ".[3][2][4]=2"; do
        damaged=$(printf "%s" "$full" | jq -ce "$change")
        check "[7,$request,$damaged,$last,1]" "[]"
    done
    # Старый согласованный снимок и изменение за пределами окна.
    prefix=$(printf '%s' "$full" | jq -ce '.[3][0][4]=1')
    check "[7,$request,$prefix,$last,1]" '[1,0,1,0]'
}
forecast_confirmation_cases() {
    verify_forecast "$current" "$full" "$last" '[1,0,1,0]'
    verify_forecast "$old" "$middle" "$first" '[0,1,1,1]'
    verify_forecast "$current" "$middle" "$first" '[]'
    verify_forecast "$old" "$full" "$last" '[]'
    verify_forecast "$current" "$prefix" "$last" '[]'
    verify_forecast "${current/14,/13,}" "$full" "$last" '[]'
    verify_forecast '[14,[]]' "$full" "$last" '[]'
    check '[]' '[]'
}
forecast_commit_cases() {
    check "[$operation,[$committed]]" '[4,[1,0,1,0]]'
    check "[$operation,[$base]]" '[3]'
    check "[$operation,[[]]]" '[3]'
    check "[$operation,[$committed,$committed]]" '[3]'
    check "[$base,$pending,$base,[7,$request,$middle,$first,1],[$committed]]" '[3]'
    check "[$base,$pending,$observed,[7,$request,$restored,$first,1],[$committed]]" '[3]'
}
forecast_advance_cases() {
    local denied
    check "[${last/7,13/8,13},1,$replay]" "[]"
    check "[$operation,[]]" "$expected"
    check "[$operation,[$base]]" "[]"
    check "[$base,$pending,$observed,[7,$request,$restored,${last/7,13/8,13},1],[$committed]]" "[]"
    check "[$base,$pending,$observed,[7,$request,$restored,${last/7,13/7,12},1],[$committed]]" "[]"
    check "[$last,1,[1,[1,0,1,0]]]" "[]"
    for denied in '[0]' '[3]' '[4,[0,0,0,0]]' '[1,[]]'; do
        check "[$last,1,$denied]" '[]'
    done
    check "[${last/7,13/7,9223372036854775806},1,$replay]" '[]'
}
forecast_joint_cases() {
    check "[$base,$pending,$observed,[7,$request,$restored,$last,0],[$committed]]" "[$zero_snapshot,$zero_range]"
    check "[$operation,[$committed],$event]" "[]"
    check "[$operation,[$base]]" "[]"
    check "[$operation,[]]" "$joint"
}
# Эталонные записи без файлового писателя. Три разных отпечатка по 64 байта.
forecast_snapshot_cases() {
    local stage=$1 kind ref request records address bit early middle full prefix first last
    local old current base pending observed committed restored operation replay expected
    local event zero_snapshot zero_range joint prior_hash full_hash changed_hash
    prior_hash=$(jq -cn '[range(64)|48]')
    full_hash=$(jq -cn '[range(64)|49]')
    changed_hash=$(jq -cn '[range(64)|50]')
    for kind in 1 2; do
        ref="[$kind,4120,7]"
        request="[17,$ref,1]"
        records=
        for address in 8 9 10 11 12 13; do
            bit=$((address == 12))
            records="${records:+$records,}[$address,17,$ref,1,$bit]"
            case $address in
                11) early="[8,15,$request,[$records]]" ;;
                12) middle="[8,15,$request,[$records]]" ;;
                13) full="[8,15,$request,[$records]]" ;;
            esac
        done
        first='[[7,12,[[0,0,0,0],1]],[0,0,1,1]]'
        last='[[7,13,[[0,0,1,1],0]],[0,1,0,1]]'
        old="[13,$prior_hash]"
        current="[14,$full_hash]"
        base=$old; pending=$current; observed=$current; committed=$current; restored=$full
        operation="$base,$pending,$observed,[7,$request,$restored,$last,1]"
        replay='[4,[1,0,1,0]]'
        expected='[[7,14,[[0,1,0,1],1]],[1,0,1,0]]'
        case $stage in
            прогноз-из-диапазона) forecast_range_cases ;;
            подтвердить-прогноз)
                prefix=$(jq -c '.[3][0][4]=1' <<< "$full")
                forecast_confirmation_cases ;;
            согласовать-прогноз)
                check "[$base,$pending,$base,[7,$request,$middle,$first,1]]" '[0]'
                check "[$operation,[]]" '[1,[1,0,1,0]]'
                forecast_commit_cases ;;
            следующий-снимок-прогноза)
                check "[$operation,[$committed]]" "$expected"
                forecast_advance_cases ;;
            опубликовать-прогноз)
                event="[0,$ref,1,1]"
                zero_snapshot='[[7,14,[[0,1,0,1],0]],[1,0,0,1]]'
                zero_range="[8,15,$request,[$records,[14,17,$ref,1,0]]]"
                joint="[$expected,[8,15,$request,[$records,[14,17,$ref,1,1]]]]"
                check "[$operation,[$committed]]" "$joint"
                forecast_joint_cases ;;
            *) return 1 ;;
        esac
    done
}
direction_checks() {
    local shifted
    check "[$reservation,$query,81,[0,$ref,1,77],$saved,[50,4,8]]" '[]'
    check "[$reservation,$query,82,$event,$saved,[50,4,8]]" '[]'
    check "[$reservation,$query,81,$event,[],[50,4,8]]" '[]'
    check "[$reservation,$query,81,$event,[1,81,[80,17,$ref,1,77]],[50,4,8]]" "[]"
    check "[$reservation,$query,81,$event,$saved,[50,4]]" "[]"
    check "[$reservation,$query,81,$event,$saved,[50,-1,-1]]" "[]"
    check "[$reservation,$query,81,$event,$saved,[50,2,2]]" '[]'
    check "[$reservation,$query,81,$event,$saved,[50,0,0]]" "[17,$ref,0]"
    shifted=4
    if [[ $value == 51 ]]; then shifted=8; fi
    check "[$reservation,$query,81,$event,$saved,[51,4,8]]" "[17,$ref,$shifted]"
}
direction_cases() {
    local reservation ref query value event saved
    reservation='[1,82,[17,80,82]]'
    for ref in '[1,100,7]' '[1,100,7,104]'; do
        query="[17,$ref,13]"
        for value in 49 50 51; do
            event="[0,$ref,1,$value]"
            saved="[1,81,[80,17,$ref,1,$value]]"
            check "[$reservation,$query,81,$event,$saved,[50,4,8]]" "[17,$ref,$((value<50 ? 4 : 8))]"
            direction_checks
        done
    done
}
distinction_cases() {
    local word z y change lost record bad
    for word in 000 011 101 110; do
        for z in 0 1; do
            y=${word:1:1}
            change=$((y ^ z))
            for lost in 0 1 2 3; do
                record=("${word:0:1}" "$y" "${word:2:1}")
                if (( lost < 3 )); then record[lost]=2; fi
                check "[[${record[0]},${record[1]},${record[2]}],$z]" "[${word:2:1},$change,[$y,$z,$change]]"
            done
        done
    done
    for bad in '[]' '[[0,0,1],0]' '[[2,2,1],1]' '[[0,1,1],2]' '[[0,0,0],-1]' '[[0,0,0],0,0]'; do
        check "$bad" '[]'
    done
}
reading_plans() {
    local pool best first choices second good a b branch expected
    counts=(0 0 0)
    # Перебираем вопросы по ответам четырёх состояний, без таблицы разбиений.
    for ((pool=0; pool<128; pool++)); do
        best=0
        for ((first=1; first<=7; first++)); do
            ((pool & (1<<(first-1)))) || continue
            choices=(0 0)
            for ((second=1; second<=7; second++)); do
                ((pool & (1<<(second-1)))) || continue
                good=(1 1)
                for ((a=0; a<4; a++)); do
                    for ((b=0; b<a; b++)); do
                        branch=$(((first>>a)&1))
                        if ((branch==((first>>b)&1) && ((second>>a)&1)==((second>>b)&1))); then
                            good[branch]=0
                        fi
                    done
                done
                for branch in 0 1; do
                    if ((good[branch] && !choices[branch])); then choices[branch]=$second; fi
                done
                if ((good[0] && good[1])); then choices=("$second" "$second"); break; fi
            done
            if ((choices[0] && choices[1])); then
                best=$((1+(choices[0]==choices[1])))
                expected="[$first,${choices[0]},${choices[1]}]"
                if ((best==2)); then break; fi
            fi
        done
        if ((best==0)); then expected='[0]'; fi
        counts[best]=$((counts[best]+1))
        plans[pool]=$expected
    done
    [[ ${counts[*]} == "37 27 64" ]] || exit 1
}
reading_cases() {
    local pool plan first bit second states state bad
    for ((pool=0; pool<128; pool++)); do
        if [[ ${plans[pool]} == '[0]' ]]; then
            check "[$pool,3,0]" '[]'
            continue
        fi
        plan=${plans[pool]}
        first=${plan:1:1}
        for bit in 0 1; do
            second=${plan:$((3+2*bit)):1}
            states=(-1 -1)
            for state in 0 1 2 3; do
                if (((first>>state & 1)==bit)); then
                    states[(second>>state)&1]=$state
                fi
            done
            ((states[0]>=0 && states[1]>=0)) || exit 1
            check "[$pool,$first,$bit]" "[$second,${states[0]},${states[1]}]"
        done
    done
    for bad in '[]' '[13,3]' '[13,3,0,1]' '[13,3,2]' '[13,3,-1]' '[13,1,1]' '[127,5,0]' '[128,3,0]' '[-1,3,0]'; do
        check "$bad" '[]'
    done
}
allocation_cases() {
    check '[8,12,8,2,17]' '[1,10,[17,8,10]]'
    check '[10,12,8,2,18]' '[3,10,[]]'
    check '[10,12,10,2,18]' '[1,12,[18,10,12]]'
    check '[12,12,12,1,18]' '[2,12,[]]'
    check '[8,12,8,5,17]' '[2,8,[]]'
    check '[8,12,9,1,17]' '[3,8,[]]'
    check '[8,12,8,0,17]' '[3,8,[]]'
    check '[8,12,8,-1,17]' '[3,8,[]]'
    check '[8,12,8,1,0]' '[3,8,[]]'
    check '[-1,12,-1,1,17]' '[3,-1,[]]'
    check '[8,-9223372036854775808,8,1,17]' '[3,8,[]]'
    check '[9223372036854775806,9223372036854775807,9223372036854775806,2,17]' '[2,9223372036854775806,[]]'
    check '[9223372036854775806,9223372036854775807,9223372036854775806,1,17]' \
        '[1,9223372036854775807,[17,9223372036854775806,9223372036854775807]]'
}
orientation_cases() {
    # Проверка ориентации
    check '[0,0]' '[0,0]'
    check '[5,0]' '[5,25]'
    check '[4,3]' '[4,25]'
    check '[0,5]' '[0,25]'
    check '[-4,3]' '[-4,25]'
    check '[-5,0]' '[-5,25]'
    check '[0,-5]' '[0,25]'
    # Конец ориентации
}
signature_cases() {
    # Проверка сигнатуры
    check '[2,5,0]' '[0,25,25]'
    check '[3,5,0]' '[1,25,25]'
    check '[5,5,0]' '[3,25,25]'
    check '[4,5,0]' '[2,25,25]'
    check '[4,4,3]' '[2,7,25]'
    check '[4,3,3]' '[2,0,18]'
    check '[4,3,4]' '[2,-7,25]'
    check '[4,0,5]' '[2,-25,25]'
    check '[4,-4,3]' '[2,7,25]'
    check '[4,-5,0]' '[2,25,25]'
    # Конец сигнатуры
}
separate_sources_cases() {
    local bad k bounds
    check '[3,8,8,8,8,8,8]' '[3]'
    check '[1,2,4,2,2,4,2]' '[]'
    check '[19,50,50,39,50,39,39]' '[3]'
    check '[4611686018427387904,9223372036854775807,9223372036854775807,9223372036854775807,9223372036854775807,9223372036854775807,9223372036854775807]' '[]'
    for bad in '[]' '[3,8,8,8,8,8]' '[3,8,8,8,8,8,8,8]' '[-1,8,8,8,8,8,8]' '[0,8,8,8,8,8,8]'; do
        check "$bad" '[]'
    done
    for ((k=0; k<6; k++)); do
        bounds=(8 8 8 8 8 8)
        bounds[k]=6
        check "[3,$(IFS=,; echo "${bounds[*]}")]" '[]'
    done
}
capacity_cases() {
    local bad
    check '[6,12,1]' '[3,3]'
    check '[6,14,1]' '[3,3]'
    check '[6,15,1]' '[3,0]'
    check '[6,14,0]' '[3,0]'
    check '[6,15,0]' '[3,0]'
    check '[4611686018427387903,9223372036854775807,1]' '[3,3]'
    for bad in '[]' '[6,12]' '[6,12,2]' '[6,11,1]' '[6,16,1]' '[0,0,1]' '[-1,4,1]' '[6,-1,1]' '[4611686018427387904,9223372036854775807,1]'; do
        check "$bad" '[]'
    done
}
recover_pair_cases() {
    local a b c expected matches word bad
    for a in 0 1 2; do
        for b in 0 1 2; do
            for c in 0 1 2; do
                expected='[]'
                matches=0
                for word in 000 011 101 110; do
                    [[ $a == 2 || $a == "${word:0:1}" ]] || continue
                    [[ $b == 2 || $b == "${word:1:1}" ]] || continue
                    [[ $c == 2 || $c == "${word:2:1}" ]] || continue
                    matches=$((matches+1))
                    expected="[${word:0:1},${word:1:1}]"
                done
                if (( matches != 1 )); then expected='[]'; fi
                check "[$a,$b,$c]" "$expected"
            done
        done
    done
    for bad in '[]' '[0,1]' '[0,0,0,0]' '[3,1,1]' '[0,-1,1]' '[0,0,3]'; do
        check "$bad" '[]'
    done
}
dimension_cases() {
    local s e expected bad
    for ((s=1; s<=12; s++)); do
        for ((e=0; e<=s; e++)); do
            if (( 9*e < s )); then expected='[1]'
            elif (( 2*e < s )); then expected='[2]'
            elif (( 3*e < 2*s )); then expected='[3]'
            else expected='[0]'
            fi
            check "[$s,$e]" "$expected"
        done
    done
    check '[9223372036854775807,6148914691236517204]' '[3]'
    check '[9223372036854775807,6148914691236517205]' '[0]'
    for bad in '[]' '[0,0]' '[-1,0]' '[1,-1]' '[1,0,0]'; do
        check "$bad" '[]'
    done
}
joint_read_cases() {
    local p q expected lo hi both bad
    for ((p=0; p<=10; p++)); do
        for ((q=0; q<=10; q++)); do
            expected='[]'
            if (( (p-5)*(p-5)+(q-5)*(q-5) <= 25 )); then
                lo=11
                hi=-1
                for ((both=0; both<=10; both++)); do
                    (( p>=both && q>=both && 10-p-q+both>=0 )) || continue
                    if (( both < lo )); then lo=$both; fi
                    hi=$both
                done
                expected="[$lo,$hi]"
            fi
            check "[$p,$q]" "$expected"
        done
    done
    for bad in '[]' '[5]' '[5,5,5]' '[-1,5]' '[5,11]'; do check "$bad" '[]'; done
}
switch_channels_cases() {
    local bad
    check '[1,1]' '[8,9]'
    check '[-1,1]' '[2,1]'
    check '[1,-1]' '[8,1]'
    check '[-1,-1]' '[2,9]'
    for bad in '[]' '[0,1]' '[1,0]' '[2,1]' '[1,1,1]'; do check "$bad" '[]'; done
}
read_bounds_cases() {
    local square disk a b bad
    # Строки таблиц задают максимальный второй коэффициент при первом 0…5.
    square=(5 4 3 2 1 0)
    disk=(5 4 4 4 3 0)
    for ((a=0; a<=5; a++)); do
        for ((b=0; b<=5; b++)); do
            check "[$a,$b]" "[$((b<=square[a])),$((b<=disk[a])),1]"
        done
    done
    for bad in '[]' '[1]' '[1,2,3]' '[-1,0]' '[0,6]' '[9223372036854775807,0]' '[0,-9223372036854775808]'; do
        check "$bad" '[]'
    done
}
two_read_plan_cases() {
    local pool bad
    for ((pool=0; pool<128; pool++)); do check "[$pool]" "${plans[pool]}"; done
    for bad in '[]' '[0,1]' '[-1]' '[128]' '[9223372036854775807]'; do check "$bad" '[]'; done
}

selection_cases() {
    local kind ref request
    for kind in 1 2; do
        ref="[$kind,4120,7]"
        request="[17,$ref,5]"
        check "[$request,[8,10],[0,$ref,1,71]]" "[1,9,[8,17,$ref,1,71]]"
        check "[$request,[9,10],[0,$ref,4,72]]" "[1,10,[9,17,$ref,4,72]]"
        check "[$request,[10,10],[0,$ref,4,73]]" '[2,10,[]]'
        check "[$request,[8,10],[0,$ref,2,71]]" '[0,8,[]]'
        check "[$request,[8,10],[0,$ref,2]]" '[0,8,[]]'
        check "[$request,[8,10],[0,$ref,0,71]]" '[0,8,[]]'
        check "[$request,[8,10],[0,$ref,-9223372036854775808,71]]" '[0,8,[]]'
        check "[[17,$ref,-1],[8,10],[0,$ref,1,71]]" '[3,8,[]]'
        check "[$request,[-1,10],[0,$ref,1,71]]" '[3,-1,[]]'
        check "[[18,$ref,1],[9,10],[0,$ref,1,71]]" "[1,10,[9,18,$ref,1,71]]"
        check "[$request,[8,10],[0,[],1,71]]" '[0,8,[]]'
        check "[$request,[8,10],[0,$ref,3,71]]" '[0,8,[]]'
        check "[$request,[8,10],[1,$ref,1,71]]" '[0,8,[]]'
        check "[$request,[8,10],[0,[$kind,4120,8],1,71]]" '[0,8,[]]'
        check "[$request,[8,10],[0,[$kind,4121,7],1,71]]" '[0,8,[]]'
        check "[$request,[8,10],[0,[$((3-kind)),4120,7],1,71]]" '[0,8,[]]'
        check "[[17,$ref,0],[8,10],[0,$ref,1,71]]" '[0,8,[]]'
        check "[$request,[8,7],[0,$ref,1,71]]" '[3,8,[]]'
        check "[$request,[9223372036854775807,9223372036854775807],[0,$ref,1,71]]" '[2,9223372036854775807,[]]'
    done
}

limit_cases() {
    local open distance wait_cost limit expected invalid
    for open in 0 1; do
        for distance in 0 1 2 3 4 5; do
            for wait_cost in 0 1 2; do
                limit=$((4-open))
                expected=0
                if ((distance <= limit)); then expected=1; fi
                if ((2*distance+wait_cost <= limit)); then expected=2; fi
                check "[4,$distance,$wait_cost,$open]" "[$expected]"
            done
        done
    done
    check '[9223372036854775807,9223372036854775807,0,0]' '[1]'
    check '[9223372036854775807,4611686018427387903,1,0]' '[2]'
    check '[0,0,0,0]' '[2]'
    for invalid in '[]' '[4,1,0]' '[4,1,0,0,1]' '[-1,0,0,0]' '[1,-1,0,0]' '[1,0,-1,0]' '[1,0,0,2]'; do
        check "$invalid" '[]'
    done
}

compare_forecasts_cases() {
    check "[81,90,90,90]" "[3]"
    check "[81,[90,0],[90,1],[90,0]]" "[1]"
    check "[81,[90,0],[90,1],[90,1]]" "[2]"
    check "[81,[90,0],[90,1],[90,2]]" "[0]"
}

two_observations_cases() {
    local a b budget timing i
    for a in 0 1 2 3; do
        for b in 0 1 2 3; do
            for budget in 0 1 2 3 4 5 6; do
                timing=0
                if (( a <= budget && b <= budget )); then timing=2; fi
                if (( a + b <= budget )); then timing=3; fi
                check "[$budget,$a,$b,7,7,7]" "[$timing,1]"
            done
        done
    done
    check '[4,2,2,7,7,8]' '[3,0]'
    check '[2,2,2,7,8,7]' '[2,0]'
    check '[1,2,2,7,8,8]' '[0,0]'
    check '[4,2,2,7,8,8]' '[3,0]'
    check '[9223372036854775807,9223372036854775807,1,7,7,7]' '[2,1]'
    check '[9223372036854775807,1,9223372036854775806,7,7,7]' '[3,1]'
    check '[4,2,2,9007199254740993,9007199254740992,9007199254740993]' '[3,0]'
    check '[]' '[]'
    check '[4,2,2,7,7]' '[]'
    check '[4,2,2,7,7,7,7]' '[]'
    for i in 0 1 2 3 4 5; do
        check "$(jq -cn --argjson i "$i" '[4,2,2,7,7,7] | .[$i] = -1')" '[]'
    done
}

weaken_boundary_cases() {
    local a b expected bad
    for ((a=0; a<=5; a++)); do
        for ((b=0; b<=5; b++)); do
            expected='[]'
            if (( a*a+b*b <= 25 )); then expected='[25,25,25,25]'; fi
            check "[$a,$b,0,0]" "$expected"
        done
    done
    for bad in '[]' '[3,4,0]' '[-1,0,0,0]' '[0,6,0,0]' '[0,0,9223372036854775807,0]'; do check "$bad" '[]'; done
}
weaken_cases() {
    local u v expected
    weaken_boundary_cases
    for ((u=-5; u<=5; u++)); do
        for ((v=-5; v<=5; v++)); do
            expected='[]'
            if (( u*u+v*v <= 25 )); then
                expected="[$((25+3*u+4*v)),$((25+3*u-4*v)),$((25-3*u+4*v)),$((25-3*u-4*v))]"
            fi
            check "[3,4,$u,$v]" "$expected"
        done
    done
}
three_channel_cases() {
    local u v w expected
    for ((u=-3; u<=3; u++)); do
        for ((v=-3; v<=3; v++)); do
            for ((w=-3; w<=3; w++)); do
                expected='[]'
                if (( u*u+v*v+w*w <= 9 )); then
                    expected="[$((9+u+2*v+2*w)),$((9+u-2*v-2*w)),$((9-u+2*v-2*w)),$((9-u-2*v+2*w))]"
                fi
                check "[$u,$v,$w]" "$expected"
            done
        done
    done
}
rotation_cases() {
    local u v
    for ((u=-5; u<=5; u++)); do
        for ((v=-5; v<=5; v++)); do
            check "[$u,$v]" "[$((u+v)),$((u-v)),$((2*u)),$((2*v))]"
        done
    done
    rotation_invalid_cases
}
rotation_invalid_cases() {
    local bad
    for bad in '[]' '[0]' '[0,0,0]' '[6,0]' '[0,-6]' '[-9223372036854775808,0]' '[0,9223372036854775807]'; do
        check "$bad" '[]'
    done
}
divide_cases() {
    local left right masks i expected bad
    # Независимо перебираем два множества ответов, включая пустые.
    for ((left=0; left<16; left++)); do
        for ((right=0; right<16; right++)); do
            masks=()
            for ((i=0; i<4; i++)); do
                masks+=("$(( ((left>>i)&1) + 2*((right>>i)&1) ))")
            done
            if ((left==0 || right==0)); then
                expected='[]'
            elif ((left & right)); then
                expected='[0]'
            else
                expected='[1]'
            fi
            check "[${masks[0]},${masks[1]},${masks[2]},${masks[3]}]" "$expected"
        done
    done
    for bad in '[]' '[1,2,0]' '[1,2,0,0,0]' '[1,2,-1,0]' '[4,1,2,3]' '[1,2,0,9223372036854775807]'; do
        check "$bad" '[]'
    done
}

attention_bit_cases() {
    local damaged point_context range_context ref valid
    for damaged in "[[17,[],13],[50,4,8]]" "[[17,[1,100],13],[50,4,8]]" \
        "[[17,[1,100,7]],[50,4,8]]" "[[17,[1,100,7],13],[50,4]]" "[]" "[[17,[1,100,7],13]]"; do
        check "[1,$damaged,[$damaged,[1]]]" "[]"
        check "[0,$damaged,[17,[1,100,7],8]]" "[]"
    done
    point_context='[[17,[1,100,7],13],[50,4,8]]'
    range_context='[[17,[1,100,7,104],13],[50,4,8]]'
    check "[1,$range_context,[$point_context,[1]]]" '[]'
    check "[1,$point_context,[$range_context,[1]]]" '[]'
    check "[1,$point_context,[$point_context,[1]]]" '[17,[1,100,7],8]'
    for ref in '[1,100,7,100]' '[1,100,7,99]' '[1,-1,7,1]'; do
        damaged="[[17,$ref,13],[50,4,8]]"
        check "[1,$damaged,[$damaged,[1]]]" '[]'
        check "[0,$damaged,[17,$ref,8]]" '[]'
    done
    for ref in '[1,0,7,1]' '[1,9223372036854775806,7,9223372036854775807]'; do
        valid="[[17,$ref,13],[50,4,8]]"
        check "[1,$valid,[$valid,[0]]]" "[17,$ref,4]"
        check "[0,$valid,[17,$ref,4]]" '[0]'
    done
}
# Вычисляем choices для следующей проверки по различимости строк.
channel_sign_cases() {
    local n seed row expected col x parity mask size bits sum j next expanded i value pair count bad
    local -a rows full seen distinct freq
    masks=0
    complete=0
    choices=()
    for n in 3 7; do
        rows=()
        for ((seed=0; seed<=n; seed++)); do
            row=0
            expected='['
            for ((col=1; col<=n; col++)); do
                x=$((seed & col))
                parity=0
                while ((x)); do parity=$((1-parity)); x=$((x & (x-1))); done
                row=$((2*row+parity))
                expected="$expected$((1-2*parity)),"
            done
            check "[$n,$seed]" "${expected%,}]"
            rows+=("$row")
        done
        # Считаем число различимых строк для каждой маски чтения.
        full=(0 0 0 0 0 0 0 0)
        for ((mask=0; mask<(1<<n); mask++)); do
            seen=()
            for row in "${rows[@]}"; do seen[row & mask]=1; done
            size=0
            bits=$mask
            while ((bits)); do size=$((size+1)); bits=$((bits & (bits-1))); done
            # В строке старший бит соответствует первому каналу.
            if ((n==7 && size==3)); then
                sum=0
                for ((j=1; j<=n; j++)); do
                    if ((mask & (1<<(n-j)))); then sum=$((sum ^ j)); fi
                done
                (( ${#seen[@]} == (sum==0 ? 4 : 8) )) || exit 1
            fi
            # Первый канал, увеличивающий число различимых строк.
            next=0
            for ((j=1; j<=n; j++)); do
                expanded=$((mask | (1<<(n-j))))
                distinct=()
                for row in "${rows[@]}"; do distinct[row & expanded]=1; done
                if (( ${#distinct[@]} > ${#seen[@]} )); then
                    (( ${#distinct[@]} == 2*${#seen[@]} )) || exit 1
                    next=$j
                    break
                fi
            done
            if ((next==0)); then (( ${#seen[@]} == n+1 )) || exit 1; fi
            choices+=("$n,$mask,$next")
            masks=$((masks+1))
            if (( ${#seen[@]} == n+1 )); then
                full[size]=$((full[size]+1))
                complete=$((complete+1))
            fi
        done
        if ((n==3)); then
            [[ ${full[*]} == "0 0 3 1 0 0 0 0" ]] || exit 1
        else
            [[ ${full[*]} == "0 0 0 28 35 21 7 1" ]] || exit 1
        fi
        for ((i=0; i<n; i++)); do
            seen=()
            for row in "${rows[@]}"; do
                value=$(( (row & ((1<<i)-1)) | ((row>>(i+1))<<i) ))
                seen[value]=1
            done
            (( ${#seen[@]} == n+1 )) || exit 1
            if ((n==3)); then (( ${#seen[@]} == 1<<(n-1) )) || exit 1; else (( ${#seen[@]} < 1<<(n-1) )) || exit 1; fi
            for ((j=0; j<i; j++)); do
                freq=(0 0 0 0)
                for row in "${rows[@]}"; do
                    pair=$((2*((row>>i)&1)+((row>>j)&1)))
                    freq[pair]=$((freq[pair]+1))
                done
                for count in "${freq[@]}"; do ((4*count==n+1)) || exit 1; done
            done
        done
    done
    for bad in '[]' '[3]' '[3,-1]' '[3,4]' '[7,8]' '[5,0]' '[7,0,1]' '[7,9223372036854775807]'; do check "$bad" '[]'; done
}
next_sign_cases() {
    local choice bad
    for choice in "${choices[@]}"; do
        check "[${choice%,*}]" "[${choice##*,}]"
    done
    for bad in '[]' '[7]' '[3,8]' '[7,-1]' '[7,128]' '[4,0]' '[3,0,1]' '[3,9223372036854775807]'; do
        check "$bad" '[]'
    done
}
