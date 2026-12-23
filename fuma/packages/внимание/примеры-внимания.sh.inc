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
