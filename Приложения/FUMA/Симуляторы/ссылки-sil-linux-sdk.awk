# Собираем ссылки проб и разворачиваем тела доступных межъязыковых thunk.
function emit(probe, type, symbol, visit,    n, i, refs) {
    visit = visit "|" symbol "|"
    if (type == "function_ref" && symbol in bridge) {
        n = split(body[symbol], refs, " ")
        for (i = 1; i <= n; i++) {
            if (refs[i] != "" && index(visit, "|" refs[i] "|") == 0) {
                emit(probe, type, refs[i], visit)
            }
        }
    } else if (symbol !~ /^\$s17FUMASDKReferences/ && symbol !~ /_TR$/) {
        print probe "\t" type "\t" symbol
    }
}
/^\/\/ (closure #[0-9]+ in )?probe[0-9]+\(\)$/ {
    probe = $NF
    sub(/^probe/, "", probe)
    sub(/\(\)$/, "", probe)
    if ($0 ~ /^\/\/ probe/) print probe "\tprobe"
}
/^sil / {
    if ($0 ~ / \[thunk\] / && match($0, / @[^ ]+/)) {
        thunk = substr($0, RSTART + 2, RLENGTH - 2)
        bridge[thunk] = 1
    }
}
/^}/ { probe = ""; thunk = "" }
probe != "" || thunk != "" {
    if (match($0, / = function_ref @[^ ]+/)) {
        ref = substr($0, RSTART + 17, RLENGTH - 17)
        if (probe != "") direct[probe] = direct[probe] " " ref
        if (thunk != "") body[thunk] = body[thunk] " " ref
    } else if (probe != "" && match($0, / = (class_method|witness_method|super_method|dynamic_method) [^#]*#[^ ,]+/)) {
        entry = substr($0, RSTART, RLENGTH)
        split(entry, fields, " ")
        sub(/^.*#/, "#", entry)
        print probe "\t" fields[2] "\t" entry
    }
}
END {
    for (i in direct) {
        n = split(direct[i], refs, " ")
        for (j = 1; j <= n; j++) if (refs[j] != "") emit(i, "function_ref", refs[j], "")
    }
}
