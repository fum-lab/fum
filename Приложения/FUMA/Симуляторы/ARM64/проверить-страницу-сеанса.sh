#!/bin/bash
set -euo pipefail
umask 077
[[ ( $# == 3 || $# == 4 ) && -f $1 && -d $2 && $3 == /* ]] || exit 2
mkdir "$3"
# Сеанс занимает одну страницу. Сектор 8 оставляем пустым для ответа гостя.
disk="$3/диск.raw"
make_disk() {
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        read(STDIN, my $page, 4096) == 4096 && eof(STDIN) or die;
        my $next = "\0" x 4096;
        if (length($ARGV[1])) {
            open(my $f,"<:raw",$ARGV[1]) or die $!;
            read($f,$next,4096)==4096 && eof($f) or die;
        }
        my $va = hex($ARGV[0]);
        my $address = $va || 0x123456789000;
        my $crc = crc32($page);
        my $catalog = pack("V6 Q<",1,24,$crc,0,crc32($next),0,$va) . "\0" x 476;
        print pack("V4 Q< V5",0,1,1,0,$va ? 0 : $address,2,2,0,0,length($ARGV[1]) ? 1 : 0), "\0" x 468,
              $catalog, pack("V",crc32($catalog)), "\0" x (22*512), $next, "\0" x 4096,
              $page, "FUMPGC01", pack("Q< V2",$address,2,$crc), "\0" x 488;
    ' "${3:-0}" "${4:-}" < "$1" > "$2"
}
check_crc_rejection() {
    local bad=$1
    if [[ $# == 4 ]]; then
        local expected="$scratch/crc.expected"
    else
        local expected="$scratch/до.raw"
        cp "$bad" "$expected" || return 1
    fi
    local offset=4
    if [[ $# == 4 ]]; then offset=0; fi
    # Единственная допустимая запись при отказе — квитанция в секторе 4.
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        local $/; my $disk=<STDIN>; length($disk) >= 49*512 or die;
        my $expected = unpack("V", substr($disk, $ARGV[0], 4));
        my $actual = crc32(substr($disk, $ARGV[1]*512, 4096));
        $expected != $actual or die;
        print "FUMCRC01", pack("V2", $expected, $actual), "\0" x 496;
    ' "$2" "$3" < "$bad" | dd of="$expected" bs=512 seek="$offset" conv=notrunc 2>/dev/null || return 1
    "$images/vz" --проверить-arm64 "${4:-$images/vz-paging-fumos-session.Image}" "$bad" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') - || return 1
    if [[ $# == 4 ]]; then
        cmp "$expected" <(dd if="$bad" bs=512 skip=4 count=1 2>/dev/null) || return 1
    else
        cmp "$bad" "$expected"
    fi
}
scratch=$3
images=$2
publish_decision() (
    local page=$1 disk=$2
    local actual
    actual=$(shasum -a 256 < "$4") || exit 1
    [[ ${actual%% *} == "$5" ]] || exit 1
    make_disk "$3" "$disk.base" "$decision_va" || exit 1
    # Вход в секторе 8. Второй каталог и банк изначально пусты.
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        read(STDIN,my $d,49*512)==49*512 or die;
        open my $f,"<:raw",$ARGV[0] or die;
        read($f,my $p,4096)==4096 && eof($f) or die;
        my $crc=crc32($p);
        substr($d,4,8)=pack("V2",3,0);
        substr($d,32,8)=pack("V2",3,$crc);
        substr($d,4096,4096)=$p;
        print $d,"\0"x(9*512);
        my $c=substr($d,512,508);
        substr($c,0,12)=pack("V3",2,32,$crc);
        substr($d,1024,512)=$c.pack("V",crc32($c));
        open my $out,">:raw",$ARGV[1] or die;
        print $out $d,$p,"FUMPGC01",pack("Q< V2",hex($ARGV[2]),2,$crc),"\0"x488;
        close $out or die;
    ' "$page" "$disk.expected" "$decision_va" < "$disk.base" > "$disk" || exit 1
    local phase trial
    # Секторы 0–57 принадлежат сеансу. Архив начинается с восьмой страницы (нумерация с нуля).
    local target start=8 boot_pages=0 prior_pages=0 bytes
    if [[ -n ${boot_profile:-} ]]; then
        bytes=$(stat -f %z "$dir/bootstrap/${selector_pin#*:}.Image") || exit 1
        (( bytes > 0 && bytes % 4096 == 0 && bytes/4096 < 100000000 )) || exit 1
        boot_pages=$((bytes/4096))
        local boot_start=$((13+$(stat -f %z "$dir/placement.journal")/4096))
        start=$((boot_start+boot_pages))
    fi
    if [[ $5 != "$7" ]]; then
        bytes=$(stat -f %z "$6") || exit 1
        (( bytes > 0 && bytes % 4096 == 0 && bytes/4096 < 100000000 )) || exit 1
        prior_pages=$((bytes/4096))
    fi
    for target in "$disk" "$disk.expected"; do
        [[ $(wc -c < "$target") -eq 29696 ]] || exit 1
        dd if="$selector_block" of="$target" bs=512 seek=59 conv=notrunc 2>/dev/null || exit 1
        if (( boot_pages )); then
            dd if="$dir/placement.catalog" of="$target" bs=512 seek=63 conv=notrunc 2>/dev/null || exit 1
            dd if="$dir/placement.header" of="$target" bs=4096 seek=9 conv=notrunc 2>/dev/null || exit 1
            dd if="$dir/placement.journal" of="$target" bs=4096 seek=12 conv=notrunc 2>/dev/null || exit 1
            dd if="$dir/header.page" of="$target" bs=4096 seek=$((boot_start-1)) conv=notrunc 2>/dev/null || exit 1
            printf "FUMIMG08%08d%08d" "$prior_pages" "$boot_pages" | dd of="$target" bs=512 seek=58 conv=notrunc 2>/dev/null || exit 1
            dd if="$dir/placement.page" of="$target" bs=4096 seek=8 conv=notrunc 2>/dev/null || exit 1
            dd if="$dir/bootstrap/${selector_pin#*:}.Image" of="$target" bs=4096 seek="$boot_start" conv=notrunc 2>/dev/null || exit 1
        elif (( prior_pages )); then
            printf "FUMIMG02%08d" "$prior_pages" | dd of="$target" bs=512 seek=58 conv=notrunc 2>/dev/null || exit 1
        fi
        if (( prior_pages )); then
            dd if="$6" of="$target" bs=4096 seek="$start" conv=notrunc 2>/dev/null || exit 1
        fi
        dd if="$4" of="$target" bs=4096 seek=$((start+prior_pages)) conv=notrunc 2>/dev/null || exit 1
    done
    boot_decision() {
        "$images/vz" --проверить-arm64 "$images/vz-paging-fumos-session.Image" "$1" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    }
    for phase in 1 2; do
        trial="$disk.$phase"
        cp "$disk" "$trial" || exit 1
        printf "\\00$phase" | dd of="$trial" bs=1 seek=32 conv=notrunc 2>/dev/null || exit 1
        cp "$trial" "$trial.expected" || exit 1
        dd if="$disk.expected" of="$trial.expected" bs=512 skip=49 seek=49 count=$((7+phase)) conv=notrunc 2>/dev/null || exit 1
        boot_decision "$trial" || exit 1
        compare_session_copy "$trial" "$trial.expected" || exit 1
        # До публикации второго каталога холодное чтение возвращает прежнее решение.
        cp "$trial" "$trial.cold" || exit 1
        dd if=/dev/zero of="$trial.cold" bs=1 seek=32 count=8 conv=notrunc 2>/dev/null || exit 1
        dd if=/dev/zero of="$trial.cold" bs=512 seek=8 count=8 conv=notrunc 2>/dev/null || exit 1
        cp "$trial.cold" "$trial.previous" || exit 1
        dd if="$3" of="$trial.previous" bs=512 seek=8 conv=notrunc 2>/dev/null || exit 1
        boot_decision "$trial.cold" || exit 1
        compare_session_copy "$trial.cold" "$trial.previous" || exit 1
        dd if="$trial.cold" of="$trial.restored" bs=512 skip=8 count=8 2>/dev/null || exit 1
        replay_session_disk --selector-pin "$selector_pin" "$trial.cold" "$7" "$5" || exit 1
        if [[ $phase == 1 && $5 != "$7" ]]; then
            cp "$trial.cold" "$trial.damaged" || exit 1
            printf x >> "$trial.damaged" || exit 1
            replay_session_disk --selector-pin "$selector_pin" "$trial.damaged" "$7" "$5" || exit 1
        fi
        cp "$trial.cold" "$trial.retry" || exit 1
        dd if="$disk" of="$trial.retry" bs=1 skip=32 seek=32 count=8 conv=notrunc 2>/dev/null || exit 1
        dd if="$page" of="$trial.retry" bs=512 seek=8 conv=notrunc 2>/dev/null || exit 1
        boot_decision "$trial.retry" || exit 1
        compare_session_copy "$disk.expected" "$trial.retry" || exit 1
    done
    boot_decision "$disk" || exit 1
    cmp "$disk" "$disk.expected" || exit 1
    dd if=/dev/zero of="$disk" bs=1 seek=32 count=8 conv=notrunc 2>/dev/null || exit 1
    dd if=/dev/zero of="$disk" bs=512 seek=8 count=8 conv=notrunc 2>/dev/null || exit 1
)
session_decision() (
    local answer expected work vz image
    source "$root/Приложения/FUMA/Симуляторы/ARM64/исполнить-решение-сеанса.sh.inc" || exit 1
    image=$(session_image) || exit 1
    if [[ -z $image ]]; then
        check_graph "$1" "$2" "$3" "" || exit 1
        exit 0
    fi
    vz="$images/vz"
    work=$(mktemp -d "$scratch/decision.XXXXXXXX") || exit 1
    plutil -extract шаги.0.аргументы.граф json -o "$work/program" "$1" || exit 1
    answer=$(guest_answer "$work/program" "$2" session) || exit 1
    expected=$(check_graph "$1" "$2" "$3" "") || exit 1
    [[ $answer == "$expected" ]] || exit 1
    if [[ -n ${4:-} ]]; then
        seal_session "$work/single" "$image" "" "$4" "${boot_profile:-}" || exit 1
    fi
    printf "%s\n" "$answer"
)
# Имя опубликованной квитанции создаётся однократно в отдельном каталоге опыта.
session_ticket() {
    local base candidate
    base=$(shasum -a 256 < "$1" | cut -d' ' -f1) || return 1
    candidate=$(shasum -a 256 < "$2/$3.raw" | cut -d' ' -f1) || return 1
    printf '%s %s %s\n' "$base" "$3" "$candidate"
}
session_choice() {
    local old=$1 dir=$2 ticket="$2/current" state=0 a=0 b=0
    local rule="$root/fuma/packages/обратная-связь/выбрать-образ-сеанса.fuma"
    if [[ -L $ticket || ( -e $ticket && ! -f $ticket ) ]]; then
        state=2
    elif [[ -f $ticket ]]; then
        state=1
        if [[ -f $dir/a.raw && ! -L $dir/a.raw ]] && session_ticket "$old" "$dir" a | cmp -s - "$ticket"; then a=1; fi
        if [[ -f $dir/b.raw && ! -L $dir/b.raw ]] && session_ticket "$old" "$dir" b | cmp -s - "$ticket"; then b=1; fi
    fi
    if [[ $# == 5 ]]; then
        local image work vz="$images/vz" result agreed
        local confirm="$root/fuma/packages/обратная-связь/подтвердить-образ-сеанса.fuma"
        source "$root/Приложения/FUMA/Симуляторы/ARM64/исполнить-решение-сеанса.sh.inc" || return 1
        image=$(session_image) || return 1
        if [[ -n $image ]]; then
            work=$(mktemp -d "$scratch/linked.XXXXXXXX") || return 1
            plutil -extract шаги.0.аргументы.граф json -o "$work/first" "$4" || return 1
            plutil -extract шаги.0.аргументы.граф json -o "$work/second" "$confirm" || return 1
            result=$(guest_answer "$work/first" "$5" linked "$work/second" "[$state,0,$a,$b]") || return 1
            case "$result" in 21|31) agreed=${result:0:1} ;; *) return 1 ;; esac
            seal_session "$work/single" "$image" "" "$work/sealed" "${boot_profile:-}" || return 1
            publish_decision "$work/sealed" "$dir/decision.disk" "$dir/prior.page" "$image" "${trusted%% *}" "$previous" "${old_hash%% *}" || return 1
        else
            agreed=$(check_graph "$4" "$5" "$3" "") || return 1
        fi
        [[ $agreed == "$3" ]] || return 1
        check_graph "$confirm" "[$state,$agreed,$a,$b]" 1 "" >/dev/null || return 1
        check_graph "$rule" "[$state,$a,$b]" "$agreed" "" >/dev/null || return 1
        printf '%s\n' "$agreed"
        return 0
    fi
    session_decision "$rule" "[$state,$a,$b]" "$3" "${4:-}"
}
check_session_switch() {
    local trusted selected previous old_hash
    local boot_profile="" adapter_path="$root/Приложения/FUMA/Симуляторы/ARM64/исполнить-решение-сеанса.sh.inc" receipt
    source "$root/Приложения/FUMA/Симуляторы/ARM64/исполнить-решение-сеанса.sh.inc" || return 1
    local check_dir
    check_dir=$(mktemp -d "$scratch/compare.XXXXXXXX") || return 1
    printf a > "$check_dir/result" || return 1
    printf b > "$check_dir/copy" || return 1
    if compare_session_copy "$check_dir/result" "$check_dir/copy" > "$check_dir/diff"; then return 1; fi
    [[ -s $check_dir/diff && -s $check_dir/copy ]] || return 1
    cp "$check_dir/result" "$check_dir/copy" || return 1
    compare_session_copy "$check_dir/result" "$check_dir/copy" || return 1
    [[ -s $check_dir/result && ! -e $check_dir/copy ]] || return 1
    selected=$(session_image) || return 1
    local FUMA_SESSION_SECTOR_IMAGE=${FUMA_SESSION_SECTOR_IMAGE-}
    if [[ -z $FUMA_SESSION_SECTOR_IMAGE && -f ${selected%/*}/выбор-сеанса.Image && -n $selected ]]; then
        FUMA_SESSION_SECTOR_IMAGE="${selected%/*}/выбор-сеанса.Image"
    fi
    if [[ -n $selected ]]; then
        trusted=$(shasum -a 256 < "$selected") || return 1
        previous=${FUMA_SESSION_PRIOR_EVALUATOR:-${selected%/*}/решение-диска.Image}
        if [[ ! -e $previous && ! -L $previous && -z ${FUMA_SESSION_PRIOR_EVALUATOR+x} ]]; then previous=$selected; fi
        [[ -s $previous && -f $previous ]] || return 1
        old_hash=$(shasum -a 256 < "$previous") || return 1
    fi
    local old=$1 fresh=$2 images=$3 dir="$1.switch" pid_a pid_b rc_a=0 rc_b=0
    local winner expected entry answer choice alternative="$scratch/запись-34-3-4.raw.cold"
    mkdir "$dir"
    # В опыте за диапазоном журнала зарезервирована ещё одна страница.
    local slot=$4 limit=$5 placement_input decision_index decision_va
    [[ $slot == 1 || $slot == 2 ]] || return 1
    dd if="$old" of="$dir/placement.catalog" bs=512 skip="$slot" count=1 2>/dev/null || return 1
    placement_input=$(/usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        read(STDIN,my $c,512)==512 or die;
        crc32(substr($c,0,508))==unpack("V",substr($c,508)) or die;
        my ($base,$pages)=unpack("Q<V",substr($c,24,12));
        $base%4096==0 or die;
        print "[",$base/4096,",$pages,$ARGV[0]]";
    ' "$limit" < "$dir/placement.catalog") || return 1
    local placement="$root/fuma/packages/обратная-связь/разместить-решение-сеанса"
    while IFS=$'\t' read -r entry answer; do
        session_decision "$placement.fuma" "$entry" "$answer" >/dev/null || return 1
    done < "$placement.tsv"
    decision_index=$(session_decision "$placement.fuma" "$placement_input" 268435488 "$dir/placement.page") || return 1
    printf -v decision_va '%x' "$((decision_index*4096))"
    local selector_block="$dir/selector.block" selector_pin
    if [[ -n $selected ]]; then
        [[ $(session_page_key "$dir/placement.page") == ${trusted%% *} ]] || return 1
        dd if="$dir/placement.page" bs=1024 skip=1 count=1 2>/dev/null |
            cmp - <(printf '\011\0\0\0\0\0\0\000268435488'; dd if=/dev/zero bs=1007 count=1 2>/dev/null) || return 1
        pack_session_selector "$root" "$selector_block" || return 1
        selector_pin=$(shasum -a 256 < "$selector_block") || return 1
        selector_pin=${selector_pin%% *}
        if [[ -n $FUMA_SESSION_SECTOR_IMAGE ]]; then
            local boot_hash
            boot_hash=$(shasum -a 256 < "$FUMA_SESSION_SECTOR_IMAGE") || return 1
            selector_pin="$selector_pin:${boot_hash%% *}"
            local bank_rule="$root/fuma/packages/обратная-связь/секторы-банка-журнала" sector pages plan
            while IFS=$'\t' read -r entry answer; do
                session_decision "$bank_rule.fuma" "$entry" "$answer" >/dev/null || return 1
            done < "$bank_rule.tsv"
            sector=$(od -An -tu4 -j4 -N4 "$dir/placement.catalog" | tr -d ' ') || return 1
            pages=$(od -An -tu4 -j32 -N4 "$dir/placement.catalog" | tr -d ' ') || return 1
            plan=$(session_decision "$bank_rule.fuma" "[$slot,$sector,$pages]" '[40,24,58,256]') || return 1
            session_journal_pages "$dir/placement.catalog" "$plan" "$old" > "$dir/placement.journal" || return 1
            local header_rule="$root/fuma/packages/обратная-связь/заголовок-банка-журнала" header_input words oracle crc
            while IFS=$'\t' read -r entry answer; do
                session_decision "$header_rule.fuma" "$entry" "$answer" >/dev/null || return 1
            done < "$header_rule.tsv"
            crc=$(od -An -tu4 -j8 -N4 "$dir/placement.catalog" | tr -d ' ') || return 1
            header_input="${placement_input%%,*},$crc]"
            session_bank_header "$dir/placement.catalog" > "$dir/header.expected" || return 1
            oracle=$(/usr/bin/perl -e '
                read(STDIN,my $h,4096)==4096 or die;
                print "[",join(",",unpack("V13",substr($h,0,52)),unpack("V6",substr($h,2048,24))),"]";
            ' < "$dir/header.expected") || return 1
            words=$(session_decision "$header_rule.fuma" "$header_input" "$oracle" "$dir/header.page") || return 1
            [[ $(session_page_key "$dir/header.page") == ${trusted%% *} ]] || return 1
            session_bank_header "$dir/placement.catalog" "$words" > "$dir/placement.header" || return 1
            cmp "$dir/header.expected" "$dir/placement.header" || return 1
            receipt=$(archive_session_boot "$dir/bootstrap" "$selector_pin" "${old_hash%% *}" "${trusted%% *}" "$dir/placement.page" "$dir/placement.catalog" "$dir/placement.journal" "$dir/header.page") || return 1
            boot_profile="$dir/bootstrap/profile"
        fi
    fi
    while IFS=$'\t' read -r entry answer; do
        check_graph "$root/fuma/packages/обратная-связь/выбрать-образ-сеанса.fuma" "$entry" "$answer" "" >/dev/null
    done < "$root/fuma/packages/обратная-связь/выбрать-образ-сеанса.tsv"
    head -c 1024 "$fresh" > "$dir/a.raw"
    session_choice "$old" "$dir" 1 >/dev/null
    for winner in a b; do
        if [[ $winner == a ]]; then cp "$fresh" "$dir/a.raw"; else cp "$alternative" "$dir/b.raw"; fi
        session_ticket "$old" "$dir" "$winner" > "$dir/$winner.ticket"
    done
    if [[ -n $selected ]]; then
        FUMA_SESSION_EVALUATOR="$previous" session_choice "$old" "$dir" 1 "$dir/prior.page" >/dev/null || return 1
    else
        session_choice "$old" "$dir" 1 >/dev/null || return 1
    fi
    # Одинаковое основание, но разные восстановленные страницы.
    cmp <(dd if="$dir/a.raw" bs=512 skip=1 count=1 2>/dev/null) <(dd if="$dir/b.raw" bs=512 skip=1 count=1 2>/dev/null)
    if cmp -s <(dd if="$dir/a.raw" bs=512 skip=16 count=8 2>/dev/null) <(dd if="$dir/b.raw" bs=512 skip=16 count=8 2>/dev/null); then echo "Страницы писателей совпали" >&2; return 1; fi
    ln "$dir/a.ticket" "$dir/current" 2>"$dir/a.err" & pid_a=$!
    ln "$dir/b.ticket" "$dir/current" 2>"$dir/b.err" & pid_b=$!
    wait "$pid_a" || rc_a=$?
    wait "$pid_b" || rc_b=$?
    local linked_a=0 linked_b=0
    local policy="$root/fuma/packages/обратная-связь/согласовать-публикацию-сеанса.fuma"
    [[ $dir/current -ef $dir/a.ticket ]] && linked_a=1
    [[ $dir/current -ef $dir/b.ticket ]] && linked_b=1
    while read -r entry answer; do
        check_graph "$policy" "$entry" "$answer" "" >/dev/null
    done < "$root/fuma/packages/обратная-связь/согласовать-публикацию-сеанса.tsv"
    # Независимый эталон стенда определён только по исходу двух попыток.
    case "$rc_a,$rc_b" in
        0,1) expected=2 ;;
        1,0) expected=3 ;;
        *) expected=0 ;;
    esac
    choice=$(session_choice "$old" "$dir" "$expected" "$policy" "[$rc_a,$rc_b,$linked_a,$linked_b]") || return 1
    case "$choice" in
        2) winner=a ;;
        3) winner=b ;;
        *) return 1 ;;
    esac
    case "$choice" in
        2) cp "$dir/a.raw" "$dir/read.raw" ;;
        3) cp "$dir/b.raw" "$dir/read.raw" ;;
        *) return 1 ;;
    esac
    dd if=/dev/zero of="$dir/read.raw" bs=512 seek=8 count=1 conv=notrunc 2>/dev/null
    dd if=/dev/zero of="$dir/read.raw" bs=512 seek=16 count=8 conv=notrunc 2>/dev/null
    "$images/vz" --проверить-arm64 "$images/vz-paging-fumos-session.Image" "$dir/read.raw" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    if [[ $winner == a ]]; then cmp "$dir/read.raw" "$fresh"; else cmp "$dir/read.raw" "$alternative"; fi
    session_choice "$fresh" "$dir" 0 >/dev/null
    printf X >> "$dir/$winner.raw"
    session_choice "$old" "$dir" 0 >/dev/null
    # После порчи кандидата повторяем прежнее решение без повторной публикации.
    if [[ -f $dir/decision.disk ]]; then
        (
            source "$root/Приложения/FUMA/Симуляторы/ARM64/исполнить-решение-сеанса.sh.inc" || exit 1
            vz="$images/vz"
            work="$dir"
            [[ $(od -An -tu8 -j1048 -N8 "$dir/decision.disk" | tr -d ' ') == 1099511758848 ]] || { echo "Адрес решения не следует за журналом" >&2; exit 1; }
            cp "$dir/decision.disk" "$dir/decision.cold" || exit 1
            "$vz" --проверить-arm64 "$images/vz-paging-fumos-session.Image" "$dir/decision.cold" --запись |
                cmp <(printf "FUMA:VZ:PSCI:OFF\n") - || exit 1
            dd if="$dir/decision.cold" of="$dir/decision.page" bs=512 skip=8 count=8 2>/dev/null || exit 1
            cp "$dir/decision.disk" "$dir/decision.expected" || exit 1
            dd if="$dir/decision.disk" bs=512 skip=49 count=8 2>/dev/null |
                dd of="$dir/decision.expected" bs=512 seek=8 conv=notrunc 2>/dev/null || exit 1
            compare_session_copy "$dir/decision.cold" "$dir/decision.expected" || exit 1
            (
                work=$(mktemp -d "$dir/legacy.XXXXXXXX") || exit 1
                cp "$dir/decision.cold" "$work/disk" || exit 1
                dd if=/dev/zero of="$work/disk" bs=512 seek=59 count=2 conv=notrunc 2>/dev/null || exit 1
                if replay_session_disk --selector-pin "$selector_pin" "$work/disk" "${trusted%% *}"; then exit 1; fi
                if [[ -n $boot_profile ]]; then
                    if replay_session_disk "$work/disk" "${trusted%% *}"; then exit 1; fi
                    session_footer "$dir/decision.page" "${trusted%% *}" "" | dd of="$work/disk" bs=1 seek=7168 conv=notrunc 2>/dev/null || exit 1
                fi
                replay_session_disk "$work/disk" "${trusted%% *}" || exit 1
            ) || exit 1
            unset image root selector_block
            if [[ -n ${FUMA_SESSION_SECTOR_IMAGE:-} ]]; then
                [[ $(tail -c 8 "$dir/selector.block") == FUMSEL02 ]] || exit 1
                if replay_session_disk --selector-pin "${selector_pin%%:*}" "$dir/decision.cold" "${old_hash%% *}" "${trusted%% *}"; then echo "Принят профиль без привязки образа" >&2; exit 1; fi
                if replay_session_disk --selector-pin "${selector_pin%%:*}:${trusted%% *}" "$dir/decision.cold" "${old_hash%% *}" "${trusted%% *}"; then exit 1; fi
            fi
            if [[ -n ${FUMA_SESSION_SECTOR_IMAGE:-} ]]; then
                (
                    for saved in "$dir/prior.page" "$dir/decision.page"; do
                        dd if="$saved" bs=1 skip=3208 count=269 2>/dev/null | cmp - "$dir/bootstrap/profile" || exit 1
                    done
                    mv "$dir/bootstrap/profile" "$dir/profile.expected" || exit 1
                    if replay_archived_session "$dir/bootstrap" "${trusted%% *}" "$dir/decision.cold"; then exit 1; fi
                    cp "$dir/decision.cold" "$dir/bad-profile.disk" || exit 1
                    printf "%064d" 0 | dd of="$dir/bad-profile.disk" bs=1 seek=$((4096+3208+139)) conv=notrunc 2>/dev/null || exit 1
                    if replay_archived_session "$dir/bootstrap" "$receipt" "$dir/bad-profile.disk"; then exit 1; fi
                    cp "$dir/decision.cold" "$dir/bad-boot.disk" || exit 1
                    local journal_pages
                    journal_pages=$(($(stat -f %z "$dir/placement.journal")/4096))
                    # Независимый эталон первого банка для опыта с разрывом каталога на байте 511.
                    [[ $journal_pages == 34 ]] || exit 1
                    {
                        dd if="$old" bs=512 skip=40 count=8 2>/dev/null &&
                        dd if="$old" bs=512 skip=24 count=8 2>/dev/null &&
                        dd if="$old" bs=512 skip=58 count=256 2>/dev/null
                    } | cmp - "$dir/placement.journal" || exit 1
                    dd if="$dir/decision.cold" bs=4096 skip=12 count="$journal_pages" 2>/dev/null | cmp - "$dir/placement.journal" || exit 1
                    dd if="$dir/decision.cold" bs=4096 skip=$((12+journal_pages)) count=1 2>/dev/null | cmp - "$dir/header.page" || exit 1
                    dd if=/dev/zero of="$dir/bad-boot.disk" bs=4096 seek=$((12+journal_pages)) count=1 conv=notrunc 2>/dev/null || exit 1
                    if replay_archived_session "$dir/bootstrap" "$receipt" "$dir/bad-boot.disk"; then exit 1; fi
                    dd if="$dir/header.page" of="$dir/bad-boot.disk" bs=4096 seek=$((12+journal_pages)) conv=notrunc 2>/dev/null || exit 1
                    dd if=/dev/zero of="$dir/bad-boot.disk" bs=4096 seek=$((13+journal_pages)) count=1 conv=notrunc 2>/dev/null || exit 1
                    if replay_archived_session "$dir/bootstrap" "$receipt" "$dir/bad-boot.disk"; then exit 1; fi
                    dd if="$dir/decision.cold" bs=4096 skip=8 count=1 2>/dev/null | cmp - "$dir/placement.page" || exit 1
                    cp "$dir/decision.cold" "$dir/bad-placement.disk" || exit 1
                    # Сверяем холодное чтение с исходным банком. Гость проверяет CRC без подсказки хоста.
                    local view="$dir/decision.cold" i sector crc_offset
                    local archive_image=${FUMA_SESSION_ARCHIVE_IMAGE:-$images/vz-paging-fumos-archive.Image}
                    if [[ ! -e $archive_image && -z ${FUMA_SESSION_ARCHIVE_IMAGE:-} ]]; then
                        archive_image=$(session_archive_image "$PWD" "$images" "$dir") || exit 1
                    fi
                    [[ -s $archive_image ]] || exit 1
                    cp "$view" "$view.expected" || exit 1
                    dd if="$old" of="$view.expected" bs=512 skip=8 seek=80 count=16 conv=notrunc 2>/dev/null || exit 1
                    cp "$view" "$view.read" || exit 1
                    "$vz" --проверить-arm64 "$archive_image" "$view.read" --запись |
                        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') - || exit 1
                    cmp "$view.read" "$view.expected" || exit 1
                    cp "$view" "$view.bad" || exit 1
                    for ((i=0;i<journal_pages;i++)); do
                        sector=$((96+8*i))
                        crc_offset=$((73*512+(i==0 ? 8 : i==1 ? 16 : 28+4*i)))
                        /usr/bin/perl -e '
                            open my $f,"+<:raw",$ARGV[0] or die;
                            seek($f,$ARGV[1],0) && read($f,my $b,1)==1 or die;
                            seek($f,$ARGV[1],0) && print $f chr(ord($b)^1) or die;
                            close $f or die;
                        ' "$view.bad" "$((sector*512))" || exit 1
                        scratch="$dir" check_crc_rejection "$view.bad" "$crc_offset" "$sector" "$archive_image" || exit 1
                        dd if="$view" of="$view.bad" bs=512 skip=4 seek=4 count=1 conv=notrunc 2>/dev/null || exit 1
                        dd if="$view" of="$view.bad" bs=1 skip=$((sector*512)) seek=$((sector*512)) count=1 conv=notrunc 2>/dev/null || exit 1
                        cmp "$view" "$view.bad" || exit 1
                    done
                    local page_no
                    for page_no in 12 $((11+journal_pages)); do
                        dd if=/dev/zero of="$dir/bad-placement.disk" bs=4096 seek="$page_no" count=1 conv=notrunc 2>/dev/null || exit 1
                        if replay_archived_session "" "$receipt" "$dir/bad-placement.disk"; then exit 1; fi
                        dd if="$dir/decision.cold" of="$dir/bad-placement.disk" bs=4096 skip="$page_no" seek="$page_no" count=1 conv=notrunc 2>/dev/null || exit 1
                    done
                    dd if="$dir/decision.cold" bs=512 skip=63 count=1 2>/dev/null | cmp - "$dir/placement.catalog" || exit 1
                    dd if=/dev/zero of="$dir/bad-placement.disk" bs=512 seek=63 count=1 conv=notrunc 2>/dev/null || exit 1
                    if replay_archived_session "" "$receipt" "$dir/bad-placement.disk"; then exit 1; fi
                    # Целый каталог с другой длиной и собственной квитанцией не соответствует входу графа.
                    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
                        read(STDIN,my $c,508)==508 or die;
                        substr($c,32,4)=pack("V",33);
                        print $c,pack("V",crc32($c));
                    ' < "$dir/placement.catalog" > "$dir/other.catalog" || exit 1
                    local other_receipt
                    dd if="$dir/other.catalog" of="$dir/bad-placement.disk" bs=512 seek=63 conv=notrunc 2>/dev/null || exit 1
                    session_bank_header "$dir/other.catalog" | dd of="$dir/bad-placement.disk" bs=4096 seek=9 conv=notrunc 2>/dev/null || exit 1
                    session_journal_pages "$dir/other.catalog" archive "$dir/bad-placement.disk" > "$dir/other.journal" || exit 1
                    [[ $(stat -f %z "$dir/other.journal") == $((33*4096)) ]] || exit 1
                    dd if="$dir/header.page" of="$dir/bad-placement.disk" bs=4096 seek=$((12+33)) conv=notrunc 2>/dev/null || exit 1
                    other_receipt=$(placement_receipt "$dir/profile.expected" "$dir/placement.page" "$dir/other.catalog" "$dir/other.journal" "$dir/header.page") || exit 1
                    if replay_archived_session "" "$other_receipt" "$dir/bad-placement.disk" 2>"$dir/range.err"; then exit 1; fi
                    grep -Fxq 'Диапазон журнала расходится со входом размещения' "$dir/range.err" || exit 1
                    dd if="$dir/placement.journal" of="$dir/bad-placement.disk" bs=4096 seek=12 conv=notrunc 2>/dev/null || exit 1
                    dd if="$dir/placement.catalog" of="$dir/bad-placement.disk" bs=512 seek=63 conv=notrunc 2>/dev/null || exit 1
                    session_bank_header "$dir/placement.catalog" | dd of="$dir/bad-placement.disk" bs=4096 seek=9 conv=notrunc 2>/dev/null || exit 1
                    printf x | dd of="$dir/bad-placement.disk" bs=1 seek=$((57*512+8)) conv=notrunc 2>/dev/null || exit 1
                    if replay_archived_session "" "$receipt" "$dir/bad-placement.disk"; then exit 1; fi
                    dd if="$dir/decision.cold" of="$dir/bad-placement.disk" bs=512 skip=57 seek=57 count=1 conv=notrunc 2>/dev/null || exit 1
                    dd if=/dev/zero of="$dir/bad-placement.disk" bs=4096 seek=8 count=1 conv=notrunc 2>/dev/null || exit 1
                    if replay_archived_session "" "$receipt" "$dir/bad-placement.disk"; then exit 1; fi
                    mv "$dir/bootstrap" "$dir/bootstrap.offline" || exit 1
                    unset FUMA_SESSION_SECTOR_IMAGE selector_pin trusted old_hash selected previous
                    bash -eu -o pipefail -c 'source "$1"; work=$2; vz=$3; replay_archived_session "" "$4" "$2/decision.cold"' _ "$adapter_path" "$dir" "$vz" "$receipt"
                    [[ $(grep -c "^real " "$dir"/extracted.*/placement-work/replay.time) == 1 ]] || exit 1
                ) || exit 1
            else
                replay_session_disk --selector-pin "$selector_pin" "$dir/decision.cold" "${old_hash%% *}" "${trusted%% *}" || exit 1
            fi
            [[ $(grep -c "^real " "$dir/select.time") == 1 ]] || exit 1
            cp "$dir/decision.cold" "$dir/rule.bad" || exit 1
            printf "\377" | dd of="$dir/rule.bad" bs=1 seek=$((59*512+12)) conv=notrunc 2>/dev/null || exit 1
            if replay_session_disk --selector-pin "$selector_pin" "$dir/rule.bad" "${old_hash%% *}" "${trusted%% *}"; then exit 1; fi
            [[ $(grep -c "^real " "$dir/select.time") == 1 ]] || exit 1
            if [[ $trusted != "$old_hash" ]]; then
                if replay_session_disk --selector-pin "$selector_pin" "$dir/decision.cold" "${old_hash%% *}"; then exit 1; fi
            fi
            if [[ -n $boot_profile ]]; then
                (
                    work=$(mktemp -d "$dir/missing.XXXXXXXX") || exit 1
                    cp "$dir/decision.cold" "$work/disk" || exit 1
                    printf x >> "$work/disk" || exit 1
                    if replay_archived_session "" "$receipt" "$work/disk"; then exit 1; fi
                    [[ -f $work/select.time && ! -e $work/replay.time ]] || { echo "Ожидался отказ графа FUMA до повтора" >&2; exit 1; }
                    [[ $(grep -c "^real " "$work/select.time") == 1 ]] || exit 1
                    cmp <(printf '[1,0,0]\t0\n') "$work"/extracted.*/selection.tsv || exit 1
                    for candidate in "$work"/extracted.*/{1,2,*.Image}; do [[ ! -e $candidate ]] || exit 1; done
                ) || exit 1
            fi
            cp "$dir/decision.cold" "$dir/short.disk" || exit 1
            truncate -s 32769 "$dir/short.disk" || exit 1
            if replay_session_disk --selector-pin "$selector_pin" "$dir/short.disk" "${trusted%% *}"; then exit 1; fi
            [[ $(grep -c "^real " "$dir/replay.time") == 1 ]] || exit 1
            cp "$dir/decision.disk" "$dir/decision.bad" || exit 1
            printf "\377" | dd of="$dir/decision.bad" bs=1 seek=$((49*512+2048+8)) conv=notrunc 2>/dev/null || exit 1
            check_crc_rejection "$dir/decision.bad" 1032 49 || exit 1
        ) || return 1
        session_choice "$old" "$dir" 0 >/dev/null || return 1
    fi
    echo "Победитель публикации $winner, чужое основание и порча отклонены"
}
move_session_root() {
    local source=$1 fresh=$2 slots busy=0 receipt=0 free=0 plan
    local rule="$root/fuma/packages/обратная-связь/перенести-корень-сеанса.fuma"
    slots=$(od -An -tu4 -j4 -N4 "$source" | tr -d ' ')
    dd if="$source" bs=512 skip=2 count=1 2>/dev/null > "$source.slot"
    dd if=/dev/zero bs=512 count=1 2>/dev/null > "$source.zero"
    if ! cmp -s "$source.slot" "$source.zero"; then busy=1; fi
    if dd if="$source" bs=512 skip=4 count=1 2>/dev/null |
        cmp -s - <(printf FUMADR01; tail -c 504 "$source.zero"); then receipt=1; fi
    if [[ ! -e $fresh && ! -L $fresh ]]; then free=1; fi
    plan=$(session_decision "$rule" "[$slots,$(cat "$source.root"),$busy,$receipt,$free]" "$3") || return 1
    [[ $plan == '[2,4]' ]] || return 0
    # В новом образе оставляем пустыми второй каталог и квитанцию отказа.
    (
        set -C
        {
            dd if="$source" bs=512 count=2 2>/dev/null
            cat "$source.zero"
            dd if="$source" bs=512 skip=3 count=1 2>/dev/null
            cat "$source.zero"
            dd if="$source" bs=512 skip=5 2>/dev/null
        } > "$fresh"
    )
}
check_torn_catalog() {
    local old="$1/запись-34-4-1.raw" new="$1/запись-34-3-1.raw"
    local cut trial chosen sector
    local entry expected
    while IFS=$'\t' read -r entry expected; do
        check_graph "$root/fuma/packages/обратная-связь/перенести-корень-сеанса.fuma" "$entry" "$expected" "" >/dev/null
    done < "$root/fuma/packages/обратная-связь/перенести-корень-сеанса.tsv"
    # Данные уже записаны. Публикуем только префикс сектора 2.
    for cut in 0 1 4 8 20 24 32 128 256 507 508 509 510 511 512; do
        trial="$1/каталог-$cut.raw"
        cp "$old.expected" "$trial"
        dd if="$old.cold" of="$trial" bs=512 count=1 conv=notrunc 2>/dev/null
        cp "$old.cold" "$trial.expected"
        chosen=1
        if [[ $cut == 512 ]]; then
            cp "$new.cold" "$trial.expected"
            chosen=2
        elif [[ $cut != 0 ]]; then
            dd if="$new.cold" of="$trial.expected" bs=1 skip=1024 seek=1024 count="$cut" conv=notrunc 2>/dev/null
        fi
        if [[ $cut != 0 ]]; then dd if="$new.cold" of="$trial" bs=1 skip=1024 seek=1024 count="$cut" conv=notrunc 2>/dev/null; fi
        check_root "$trial" "$chosen"
        "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        cmp "$trial" "$trial.expected"
        if [[ $chosen == 1 ]]; then
            dd if="$new.expected" of="$trial" bs=512 count=1 conv=notrunc 2>/dev/null
            if [[ $cut == 0 ]]; then
                # В свободном слоте публикация сохраняет предыдущие ответы до чтения.
                cp "$new.expected" "$trial.expected"
                for sector in 8 16; do
                    dd if="$old.cold" of="$trial.expected" bs=512 skip="$sector" seek="$sector" count="$((sector == 8 ? 1 : 8))" conv=notrunc 2>/dev/null
                done
                chosen=2
            else
                cp "$trial" "$trial.expected"
                printf FUMADR01 | dd of="$trial.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
            fi
            "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$trial" "$trial.expected"
            check_root "$trial" "$chosen"
            dd if="$new.cold" of="$trial" bs=512 count=1 conv=notrunc 2>/dev/null
            # Исключаем совпадение за счёт ответа предыдущего запуска.
            dd if=/dev/zero of="$trial" bs=512 seek=8 count=1 conv=notrunc 2>/dev/null
            dd if=/dev/zero of="$trial" bs=512 seek=16 count=8 conv=notrunc 2>/dev/null
            if [[ $chosen == 2 ]]; then
                cp "$new.cold" "$trial.expected"
            else
                dd if="$old.cold" of="$trial.expected" bs=512 count=1 conv=notrunc 2>/dev/null
            fi
            "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$trial" "$trial.expected"
            if [[ $chosen == 1 ]]; then
                local fresh="$trial.fresh"
                move_session_root "$trial" "$fresh" '[2,4]'
                cmp "$fresh" "$old.cold"
                move_session_root "$trial" "$fresh" '[]'
                cmp "$fresh" "$old.cold"
                dd if="$new.expected" of="$fresh" bs=512 count=1 conv=notrunc 2>/dev/null
                "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$fresh" --запись |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cp "$new.expected" "$fresh.expected"
                for sector in 8 16; do
                    dd if="$old.cold" of="$fresh.expected" bs=512 skip="$sector" seek="$sector" count="$((sector == 8 ? 1 : 8))" conv=notrunc 2>/dev/null
                done
                cmp "$fresh" "$fresh.expected"
                check_root "$fresh" 2
                dd if="$new.cold" of="$fresh" bs=512 count=1 conv=notrunc 2>/dev/null
                dd if=/dev/zero of="$fresh" bs=512 seek=8 count=1 conv=notrunc 2>/dev/null
                dd if=/dev/zero of="$fresh" bs=512 seek=16 count=8 conv=notrunc 2>/dev/null
                "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$fresh" --запись |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp "$fresh" "$new.cold"
                if [[ $cut == 511 ]]; then check_session_switch "$trial" "$fresh" "$2" "$(cat "$trial.root")" 268435489; fi
                cmp "$trial" "$trial.expected"
            fi
        fi
    done
    echo "15 границ каталога, 13 переносов после отказа и повтор в пустом слоте"
}
check_torn_frame() {
    local base="$1/первая-выгрузка.raw" published="$1/запись-34-3-1.raw"
    local cut trial bad offset target
    # Последняя страница второго банка. Остаток отличается от каждого байта образца.
    for cut in 1 128 129 511 512 513 1024 1536 2048 2560 3072 3584 4095; do
        offset=$((562*512+cut))
        trial="$1/разрыв-$cut.raw"
        cp "$base.expected" "$trial"
        dd if="$base.cold" of="$trial" bs=512 count=1 conv=notrunc 2>/dev/null
        cp "$base.cold" "$trial.expected"
        bad="$trial.published"
        cp "$published.cold" "$bad"
        for target in "$trial" "$trial.expected" "$bad"; do
            /usr/bin/perl -e 'print "\xa5" x (4096-$ARGV[0])' "$cut" |
                dd of="$target" bs=1 seek="$offset" conv=notrunc 2>/dev/null
        done
        cp "$trial" "$trial.retry"
        # Один и тот же разрыв до и после публикации каталога.
        "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        cmp "$trial" "$trial.expected"
        check_crc_rejection "$bad" "$((1024+28+4*33))" 562
        trial="$trial.retry"
        dd if="$published.expected" of="$trial" bs=512 count=1 conv=notrunc 2>/dev/null
        "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        cmp "$trial" "$published.expected"
    done
    echo "13 разрывов страницы до и после публикации, холодное чтение и повтор"
}
make_range() {
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        local $/; my $d=<STDIN>;
        $d .= "\0" x (9*512);
        substr($d,48,4)=pack("V",$ARGV[1]);
        substr($d,40,4)=pack("V",1) if $ARGV[0]>=27;
        substr($d,544,4)=pack("V",$ARGV[0]);
        if (length($ARGV[2])) {
            open(PAGES,"<:raw",$ARGV[2]) or die $!;
            seek(PAGES,8192,0) or die;
        }
        for my $i (2..$ARGV[0]-1) {
            my $p=pack("V",$i) x 1024;
            if (length($ARGV[2])) {
                read(PAGES,$p,4096)==4096 or die;
            }
            substr($d,540+4*$i,4)=pack("V",crc32($p));
            $d.=$p;
        }
        substr($d,1020,4)=pack("V",crc32(substr($d,512,508)));
        print $d;
    ' "$1" "$2" "${3:-}"
}
make_publication() {
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        local $/; my $d=<STDIN>;
        my ($file,$phase,$mode,$n)=@ARGV;
        my %cases=(split=>[4094,1], full=>[4096,1], reserve=>[4094,2], editor=>[0,$ARGV[5] // 0]);
        my ($used,$reserve)=@{$cases{$mode} || [4091,0]};
        $mode=6 if exists $cases{$mode};
        substr($d,4,8)=pack("V2",3,0);
        substr($d,32,16)=pack("V4",$phase,0,1,$mode);
        $d.="\0"x(($n-2)*4096);
        # Смещение 168 в каталоге хранит длину хвоста плюс один.
        my $suffix=$ARGV[2] eq "editor" ? join("",map { pack("Q<Q<",2,$_) } split /,/,($ARGV[4] // 84)) : "FUM\0\xff";
        die if length($suffix)>456;
        my $tail=$n-1-$reserve;
        my $end=$used+length($suffix);
        if ($mode==6) {
            substr($d,52,4+length($suffix))=pack("V",length($suffix)).$suffix;
            substr($d,512+168,8)=pack("V2",$used+1,$reserve);
            substr($d,512+188,4)=pack("V",$ARGV[6]) if defined $ARGV[6];
            substr($d,1020,4)=pack("V",crc32(substr($d,512,508)));
        }
        print $d;
        my $c=substr($d,512,508);
        substr($c,0,8)=pack("V2",2,32);
        substr($c,20,4)=pack("V",$mode==1 ? 0 : 3);
        my $mask=0;
        my $last=58+8*($n-3);
        my $bank=8*($n-2);
        for my $i (0..$n-1) {
            my $from=$i<2 ? (40,24)[$i] : 58+8*($i-2);
            my $to=$i<2 ? (49,32)[$i] : $from+$bank;
            my $p=substr($d,$from*512,4096);
            my $start=($i-$tail)*4096;
            if ($mode==1 || ($mode==5 && $i==$n-1) ||
                ($mode==6 && $start<$end && $start+4096>$used)) {
                if ($mode==6) {
                    for my $j (0..length($suffix)-1) {
                        my $at=$used+$j-$start;
                        substr($p,$at,1)=substr($suffix,$j,1) if $at>=0 && $at<4096;
                    }
                    my $advance=int(($end-1)/4096);
                    substr($c,168,8)=pack("V2",$end-4096*$advance+1,$reserve-$advance);
                } else {
                    substr($p,128,1)^="\xff";
                }
                substr($d,$to*512,4096)=$p;
                my $crc=crc32($p);
                substr($c,($i==0 ? 8 : $i==1 ? 16 : 28+4*$i),4)=pack("V",$crc);
                $mask|=1<<($i-2) if $i>=2;
                substr($d,57*512,24)="FUMPGC01".pack("Q< V2",0xffffffe000,2,$crc) if !$i;
            }
        }
        substr($c,$n==34 ? 164 : 160,4)=pack("V",$mask);
        substr($d,1024,512)=$c.pack("V",crc32($c)) if $phase==3;
        open my $f,">:raw","$file.expected" or die;
        print $f $d; close $f or die;
        substr($d,32,16)=pack("V4",0,0,1,0);
        substr($d,4096,4096)=substr($d,($phase==3 && $mode==1 ? 49 : 40)*512,4096);
        substr($d,8192,4096)=substr($d,($phase==3 && ($mask & (1<<($n-3))) ? $last+$bank : $last)*512,4096);
        open $f,">:raw","$file.cold" or die;
        print $f $d; close $f or die;
    ' "$@" > "$1"
}
root=$(cd "$(dirname "$0")/../../../.." && pwd -P)
probe=${FUMA_PROBE:-"$root/Прототипы/память-структурирующих-операторов/.build/debug/FUMStructuringOperatorMemoryProbe"}
check_graph() {
    local graph="$1" data="$2" expected="$3" binary="$4" chosen compiled
    chosen=$("$probe" исполнить --определение "$graph" --вход текст <<< "$data" |
        jq -cer '."результат"."значение"|fromjson') || exit 1
    [[ $chosen == "$expected" ]] || { echo "Результат FUMA $chosen, ожидалось $expected" >&2; exit 1; }
    if [[ -n $binary ]]; then
        compiled=$(jq -cn --arg data "$data" '[$data]' | "$binary" |
            jq -cer 'select(length==1) |.[0]|fromjson') || exit 1
        [[ $compiled == "$chosen" ]] || exit 1
    fi
    printf '%s\n' "$chosen"
}
append_end() {
    check_graph "$root/fuma/packages/обратная-связь/граница-дописывания.json" \
        "$1" "$2" "${FUMA_APPEND_SWIFT:-}" >/dev/null
}
graph="$root/fuma/packages/обратная-связь/корень-снимка.json"
# Адаптер читает оба каталога до запуска VM. Выбор выполняет граф.
check_root() {
    local data
    data=$(/usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        read(STDIN,my $d,2048)==2048 or die;
        my (@fields,@inherit);
        for my $i (1,2) {
            my $c=substr($d,$i*512,512);
            push @inherit, unpack("V",substr($c,20,4));
            push @fields, unpack("V2",$c), unpack("V",substr($c,508)), crc32(substr($c,0,508));
        }
        my $slots=unpack("V",substr($d,4,4));
        if ($slots==7) {
            my $c=substr($d,1536,512);
            push @inherit, unpack("V2",$c), unpack("V",substr($c,508)), crc32(substr($c,0,508)), unpack("V",substr($c,20,4));
        } else { push @inherit, $slots; }
        print "[",join(",",@fields,@inherit),"]";
    ' < "$1")
    check_graph "$graph" "$data" "$2" "${FUMA_ROOT_SWIFT:-}" > "$1.root"
}
source "$(dirname "$0")/проверить-продолжение-сеанса.sh"
make_third() {
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        local $/; my $d=<STDIN>;
        my ($file,$n,$phase,$suffix)=@ARGV;
        my $editor=defined $suffix;
        my $guest=defined($suffix) && $suffix eq "--guest-event";
        if ($guest) {
            my $position=0;
            $suffix=join("",map { pack("Q<Q<",++$position,$_) } split /,/,($ARGV[4] // 84));
        }
        $suffix //= "third";
        my $size=length($suffix);
        die unless $size>0 && $size<=456;
        my $bank=4096*($n-2);
        die unless length($d)==58*512+2*$bank;
        $d.="\0"x$bank;
        substr($d,4,4)=pack("V",7);
        substr($d,32,4)=pack("V",$phase);
        substr($d,44,4)=pack("V",6);
        substr($d,52,4+$size)=pack("V",$size).$suffix;
        substr($d,52,460)="FUME".("\0"x456) if $guest;
        print $d;
        my $c=substr($d,1024,508);
        my ($len,$reserve)=unpack("V2",substr($c,168,8));
        die unless $len==($guest ? $size+1 : $editor ? 17 : 4);
        my $i=$n-1-$reserve;
        my $src=58*512+$bank+4096*($i-2);
        my $page=substr($d,$src,4096);
        die unless $editor || substr($page,0,3) eq "M\0\xff";
        substr($page,$len-1,$size)=$suffix;
        substr($d,$src+$bank,4096)=$page;
        substr($c,0,8)=pack("V2",3,24);
        substr($c,28+4*$i,4)=pack("V",crc32($page));
        substr($c,168,4)=pack("V",$len+$size);
        substr($c,184,4)=pack("V",$size/16) if $guest;
        substr($c,176,4)=pack("V",1<<($i-2));
        substr($d,1536,512)=$c.pack("V",crc32($c)) if $phase==3;
        open my $f,">:raw","$file.expected" or die;
        print $f $d; close $f or die;
        substr($d,32,16)=pack("V4",0,0,1,0);
        substr($d,8192,4096)=$page if !$reserve && $phase==3;
        open $f,">:raw","$file.cold" or die;
        print $f $d; close $f or die;
    ' "$@" > "$1"
}
verify_publication() {
    local trial=$1 phase=$2 images=$3
    "$images/vz" --проверить-arm64 "$images/vz-paging-fumos-session.Image" "$trial" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$trial" "$trial.expected"
    dd if="$trial.cold" of="$trial" bs=1 skip=32 seek=32 count=16 conv=notrunc 2>/dev/null
    check_root "$trial" "$(( (phase == 3 ? 2 : 1) + ${4:-0} ))"
    "$images/vz" --проверить-arm64 "$images/vz-paging-fumos-session.Image" "$trial" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$trial" "$trial.cold"
}
# Вход — копия диска после ПроверкаСнимков.swift. Проверяем весь префикс
# стенда, включая разрывы и повреждённые записи, как непрозрачные страницы.
if [[ ${4:-} == --редактор ]]; then
    [[ $(stat -f %z "$1") -ge 81920 ]]
    head -c 81920 "$1" > "$3/исходный.raw"
    # Последняя пара стенда должна быть полной. Нулевой диск дал бы ложное совпадение.
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        local $/; my $d=<STDIN>;
        while (length($d) && substr($d,-512) eq "\0"x512) { substr($d,-512)=""; }
        my $n=length($d)/512;
        $n>144 or die "missing editor tail";
        for my $tag (1,2) {
            my $p=substr($d,($n-$tag)*512,512);
            my @h=unpack("V6",$p);
            substr($p,20,4)="\0"x4;
            $h[1]==$tag && $h[3]==$n-$tag && crc32($p)==$h[5] or die "invalid editor tail";
        }
    ' < "$3/исходный.raw"
    # Один каталог. Гость проверяет CRC всех страниц и возвращает края диапазона.
    head -c 4096 "$3/исходный.raw" > "$3/первая.raw"
    dd if="$3/исходный.raw" of="$3/вторая.raw" bs=4096 skip=1 count=1 2>/dev/null
    make_disk "$3/первая.raw" "$disk" 123456789000 "$3/вторая.raw"
    editor_root="$3/корень.raw"
    make_range 20 34 "$3/исходный.raw" < "$disk" > "$editor_root"
    cp "$editor_root" "$3/середина.raw"
    # Страница 10 расположена в секторе 58 + 8 × (10 − 2).
    printf '\377' | dd of="$3/середина.raw" bs=512 seek=122 conv=notrunc 2>/dev/null
    check_crc_rejection "$3/середина.raw" 580 122
    cp "$editor_root" "$3/ожидание.raw"
    dd if="$3/первая.raw" of="$3/ожидание.raw" bs=4096 seek=1 conv=notrunc 2>/dev/null
    tail -c 4096 "$3/исходный.raw" | dd of="$3/ожидание.raw" bs=4096 seek=2 conv=notrunc 2>/dev/null
    "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$editor_root" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$editor_root" "$3/ожидание.raw"
    # За журналом — отдельная страница событий. Ввод T в формате ВидеоFUMOS.
    cp "$3/исходный.raw" "$3/с-очередью.raw"
    dd if=/dev/zero bs=4096 count=1 2>/dev/null >> "$3/с-очередью.raw"
    make_range 21 34 "$3/с-очередью.raw" < "$disk" > "$3/очередь.raw"
    append_end '[21,0,1,16]' 81936
    for phase in 4 3; do
        trial="$3/ввод-$phase.raw"
        make_publication "$trial" "$phase" editor 21 < "$3/очередь.raw"
        verify_publication "$trial" "$phase" "$2"
    done
    # На стенде один источник и одно событие. Читаем ответ гостя после холодной загрузки.
    editor_step() {
        local data accepted
        data=$(perl -0777 -ne '
            my ($kind,$code)=unpack("Q<Q<",substr($_,8192,16));
            die unless $kind==2;
            my $saved=substr($_,8208,4080);
            $saved =~ s/\0+$//;
            $saved =~ s/.*\n//;
            # Последний снимок тестового журнала в странице 18, сектор 149.
            my $p=substr($_,(58+16*8+5)*512,512);
            die unless unpack("V",substr($p,12,4))==149;
            my $text=substr($p,25,ord(substr($p,24,1)));
            print "$code\n$text\n$saved\n";
        ' "$1" | jq -Rsc 'split("\n") | {"событие":{"начало":[1,0],"код":(.[0]|tonumber)},
            "память":(if .[2]=="" then {"текст":.[1],"начало":(.[1]|length),"конец":(.[1]|length),"номер":0}
                    else (.[2]|fromjson) end)} | ."позиция"=[1,."память"."номер"]')
        if [[ $2 == initial ]]; then
            jq -c '."память"' <<< "$data"
            return
        fi
        accepted=$("$probe" исполнить --определение "$root/fuma/packages/обратная-связь/принять-событие.json" --вход текст <<< "$data" |
            jq -ec '."результат"."значение"|fromjson')
        if [[ $(jq -r '."запись"==null' <<< "$accepted") == true ]]; then
            [[ $2 == skip ]] || return 1
            jq -c '."память"' <<< "$data"
            return
        fi
        [[ $2 == apply ]] || return 1
        jq -c --argjson a "$accepted" '{"память":."память","назначение":{"номер":$a."позиция"[1],
            "действие":{"операция":"вставить","текст":([$a."запись"."код"]|implode)}}}' <<< "$data" |
            "$probe" исполнить --определение "$root/fuma/packages/текстовый-буфер/переход.json" --вход текст |
            jq -ec '."результат"."значение"|fromjson|select(."изменилось")|."память"'
    }
    result=$(editor_step "$3/ввод-3.raw" apply)
    size=$(printf %s "$result" | wc -c | tr -d " ")
    append_end "[21,0,17,$size]" "$((81936+size))"
    jq -e '."номер"==1 and ."начало"==59 and ."конец"==59 and ."текст"==("ZBCDEFGHIJKLMNOP"+("Q"*40)+"RST")' <<< "$result" >/dev/null
    for phase in 4 3; do
        trial="$3/результат-$phase.raw"
        make_third "$trial" 21 "$phase" "$result" < "$3/ввод-3.raw"
        verify_publication "$trial" "$phase" "$2" 1
        action=apply
        if [[ $phase == 3 ]]; then action=skip; fi
        resumed=$(editor_step "$trial" "$action")
        [[ $resumed == "$result" ]]
    done
    bash "$(dirname "$0")/выпустить-очередь-ввода.sh" | cmp - "$(dirname "$0")/очередь-ввода.S.inc"
    # Команда без полезной нагрузки. Событие находится только на странице очереди.
    for phase in 4 3; do
        trial="$3/гость-$phase.raw"
        make_third "$trial" 21 "$phase" --guest-event < "$3/ввод-3.raw"
        verify_publication "$trial" "$phase" "$2" 1
    done
    # Скалярные позиции сохраняются и для нескольких кодов одной графемы.
    for codes in 1055,1077,776,128578,126 "$(seq 32 58 | paste -sd, -),1077" 55295,57344,1114111; do
        batch="$3/очередь-${codes%%,*}.raw"
        make_publication "$batch" 3 editor 21 "$codes" < "$3/очередь.raw"
        verify_publication "$batch" 3 "$2"
        for phase in 4 3; do
            make_third "$batch.$phase" 21 "$phase" --guest-event "$codes" < "$batch"
            verify_publication "$batch.$phase" "$phase" "$2" 1
        done
    done
    verify_editor_batches "$3" "$2" 21
    # Две страницы очереди после журнала редактора.
    dd if=/dev/zero bs=4096 count=1 2>/dev/null >> "$3/с-очередью.raw"
    make_range 22 34 "$3/с-очередью.raw" < "$disk" > "$3/резерв-ввода.raw"
    codes="$(seq 32 58 | paste -sd, -),1077"
    for held in 0 1; do
        make_publication "$3/начало-$held.raw" 3 editor 22 "$codes" 1 "$held" < "$3/резерв-ввода.raw"
        verify_publication "$3/начало-$held.raw" 3 "$2"
        make_third "$3/старт-$held.raw" 22 3 --guest-event "$codes" < "$3/начало-$held.raw"
        verify_publication "$3/старт-$held.raw" 3 "$2" 1
        verify_editor_batches "$3" "$2" 22 "$held"
    done
    # При повторе запроса после публикации допускается только квитанция отказа.
    duplicate="$3/повтор-команды.raw"
    cp "$3/гость-3.raw" "$duplicate"
    dd if="$3/гость-3.raw.expected" of="$duplicate" bs=1 skip=32 seek=32 count=16 conv=notrunc 2>/dev/null
    for codes in duplicate 31 84,55296 84,57343 84,1114112 84,4294967380; do
        rejected="$duplicate"
        if [[ $codes != duplicate ]]; then
            rejected="$3/отказ-$codes.raw"
            make_publication "$rejected.event" 3 editor 21 "$codes" < "$3/очередь.raw"
            verify_publication "$rejected.event" 3 "$2"
            make_third "$rejected" 21 3 --guest-event "$codes" < "$rejected.event"
        fi
        cp "$rejected" "$rejected.expected"
        printf FUMADR01 | dd of="$rejected.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
        (disk="$rejected"; compare_disk)
    done
    # Третья публикация фиксирует исходное состояние до обработки события.
    initial=$(editor_step "$3/ввод-3.raw" initial)
    make_third "$3/повтор.raw" 21 3 "$initial"$'\n' < "$3/ввод-3.raw"
    verify_publication "$3/повтор.raw" 3 "$2" 1
    verify_editor_retry "$3" "$2" "$result"
    # Независимая побайтная проверка каждой пары.
    for ((i=0; i<20; i+=2)); do
        dd if="$3/исходный.raw" of="$3/первая.raw" bs=4096 skip="$i" count=1 2>/dev/null
        dd if="$3/исходный.raw" of="$3/вторая.raw" bs=4096 skip=$((i+1)) count=1 2>/dev/null
        make_disk "$3/первая.raw" "$disk" "$(printf '%x' $((0x123456789000 + i*4096)))" "$3/вторая.raw"
        cp "$disk" "$3/ожидание.raw"
        dd if="$3/исходный.raw" of="$3/ожидание.raw" bs=4096 skip="$i" seek=1 count=2 conv=notrunc 2>/dev/null
        "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$disk" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        cmp "$disk" "$3/ожидание.raw"
        dd if="$disk" bs=4096 skip=1 count=2 2>/dev/null >> "$3/live.raw"
    done
    cmp "$3/исходный.raw" "$3/live.raw"
    exit 0
fi
# Формат относится только к сеансу. Журнал использует тот же путь страницы.
head -c 8 "$1" | grep -Eq '^FUMAINP[23]$'
make_disk "$1" "$disk"
cp "$disk" "$3/повреждение.raw"
cp "$disk" "$3/ожидание.raw"
dd if="$1" of="$3/ожидание.raw" bs=512 seek=8 conv=notrunc 2>/dev/null
"$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$disk" --запись |
    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
cmp "$disk" "$3/ожидание.raw"
dd if="$disk" of="$3/live.raw" bs=512 skip=8 count=8 2>/dev/null
cmp "$1" "$3/live.raw"
# Искажаем только первый байт данных. Каталог и подтверждение остаются прежними.
bad="$3/повреждение.raw"
printf '\000' | dd of="$bad" bs=512 seek=40 conv=notrunc 2>/dev/null
check_crc_rejection "$bad" 520 40
# Две разные страницы. Порядок задаёт только последовательность загрузок в госте.
for order in 1 2 0; do
    trial="$3/пара-$order.raw"
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        read(STDIN,my $d,49*512)==49*512 or die;
        my $common = pack("C*",0..255) x 16;
        substr($d,40,4)=pack("V",$ARGV[0]);
        substr($d,24*512,4096)=$common;
        substr($d,528,4)=pack("V",crc32($common));
        substr($d,1020,4)=pack("V",crc32(substr($d,512,508)));
        substr($d,4096,4096)="\0" x 4096;
        print $d;
    ' "$order" < "$disk" > "$trial"
    cp "$trial" "$trial.bad"
    printf 'X' | dd of="$trial.bad" bs=512 seek=24 conv=notrunc 2>/dev/null
    if [[ $order == 0 ]]; then
        # Без обращения к соседней странице её порча не влияет на чтение.
        trial="$trial.bad"
    else
        check_crc_rejection "$trial.bad" 528 24
    fi
    cp "$trial" "$trial.expected"
    dd if="$1" of="$trial.expected" bs=512 seek=8 conv=notrunc 2>/dev/null
    if [[ $order != 0 ]]; then
        dd if="$trial" of="$trial.expected" bs=512 skip=24 seek=16 count=8 conv=notrunc 2>/dev/null
    fi
    "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$trial" "$trial.expected"
done
# Проверяем выравнивание, пересечение с RAM и выход любой страницы за 48 бит.
for va in 8000000001 40000000 fffffffff000 1000000000000 request record overflow short oversized; do
    trial="$3/адрес-$va.raw"
    case $va in
        overflow|short|oversized)
            make_disk "$1" "$trial" ffffffffe000
            /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
                open my $f,"+<",$ARGV[0] or die;
                seek($f,512,0) or die;
                read($f,my $catalog,508)==508 or die;
                my %counts=(overflow=>3,short=>1,oversized=>4294967295);
                substr($catalog,32,4)=pack("V",$counts{$ARGV[1]});
                seek($f,512,0) or die;
                print $f $catalog,pack("V",crc32($catalog));
                close $f or die;
            ' "$trial" "$va" ;;
        request|record)
            make_disk "$1" "$trial" 8000000000
            offset=16
            if [[ $va == record ]]; then offset=$((48 * 512 + 8)); fi
            /usr/bin/perl -e 'print pack("Q<",0x9000000000)' |
                dd of="$trial" bs=1 seek="$offset" conv=notrunc 2>/dev/null ;;
        *) make_disk "$1" "$trial" "$va" ;;
    esac
    cp "$trial" "$trial.expected"
    printf 'FUMADR01' | dd of="$trial.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
    "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$trial" "$trial.expected"
done
if [[ $# == 4 ]]; then
    append_end '[3,0,1,456]' 8648
    append_end '[8,1,4097,456]' 29128
    append_end '[34,0,4092,5]' 139264
    for invalid in '[2,0,1,1]' '[35,0,1,1]' '[8,6,1,1]' '[8,-1,1,1]' \
        '[8,0,0,1]' '[8,0,4098,1]' '[8,0,4092,6]' '[8,1,1,457]' '[8,1,1,0]'; do
        append_end "$invalid" 0
    done
    table_budget() {
        check_graph "$root/fuma/packages/обратная-связь/таблицы-страниц.json" "[$1,$2]" "$3" "${FUMA_TABLE_SWIFT:-}"
    }
    # Непрерывные диапазоны страниц, включая обе границы.
    table_budget 134217728 134479871 515 >/dev/null
    table_budget 134217728 268435455 262658 >/dev/null
    table_budget 134217727 134217728 0 >/dev/null
    table_budget 134217729 134217728 0 >/dev/null
    table_budget 68719476735 68719476736 0 >/dev/null
fi
# Бюджет таблиц включает корень L0. Проверяем точное число и нехватку одной страницы.
for layout in 8000000000:4 80001ff000:5 803ffff000:6 fffffff000:7; do
    need=${layout#*:}
    if [[ $# == 4 ]]; then
        start=$((16#${layout%:*} / 4096))
        need=$(table_budget "$start" "$((start+1))" "$need")
    fi
    for grant in "$((need-1))" "$need"; do
        trial="$3/банк-$layout-$grant.raw"
        make_disk "$1" "$trial" "${layout%:*}"
        /usr/bin/perl -e 'print pack("V",$ARGV[0])' "$grant" |
            dd of="$trial" bs=1 seek=48 conv=notrunc 2>/dev/null
        cp "$trial" "$trial.expected"
        if [[ $grant == "$need" ]]; then
            dd if="$1" of="$trial.expected" bs=512 seek=8 conv=notrunc 2>/dev/null
        else
            /usr/bin/perl -e 'print "FUMRAM01",pack("V2",@ARGV)' "$need" "$grant" |
                dd of="$trial.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
        fi
        "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        cmp "$trial" "$trial.expected"
    done
done
if [[ $# == 4 ]]; then
    # Последние две страницы перед границей 1 ТиБ и продолжение за ней.
    for count in 3 8 27 28 34; do
        start=$((16#ffffffe000 / 4096))
        need=$(table_budget "$start" "$((start+count-1))" 7)
        trial="$3/диапазон-$count.raw"
        make_disk "$1" "$trial" ffffffe000
        make_range "$count" "$need" < "$trial" > "$trial.in"
        cp "$trial.in" "$trial.expected"
        cp "$trial.in" "$trial"
        dd if="$1" of="$trial.expected" bs=512 seek=8 conv=notrunc 2>/dev/null
        tail -c 4096 "$trial.in" | dd of="$trial.expected" bs=512 seek=16 conv=notrunc 2>/dev/null
        if [[ $count == 28 ]]; then
            # До поддержки выгрузки изменённой страницы запрещаем запись сверх банка.
            printf '\003' | dd of="$trial" bs=1 seek=32 conv=notrunc 2>/dev/null
            cp "$trial" "$trial.reject"
            /usr/bin/perl -e 'print "FUMRAM01",pack("V2",35,34)' |
                dd of="$trial.reject" bs=512 seek=4 conv=notrunc 2>/dev/null
            "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$trial" "$trial.reject"
        fi
        if [[ $count == 8 ]]; then
            cp "$trial.in" "$trial.bad"
            printf '\000' | dd of="$trial.bad" bs=512 seek=74 conv=notrunc 2>/dev/null
            check_crc_rejection "$trial.bad" 556 74
        fi
        "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial.in" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        cmp "$trial.in" "$trial.expected"
    done
    # Второй банк хранит только изменённые страницы продолжения.
    for count in 8 34; do
      for phase in 4 3; do
        for mode in split full reserve 6 5 4 1; do
            trial="$3/запись-$count-$phase-$mode.raw"
            make_publication "$trial" "$phase" "$mode" "$count" < "$3/диапазон-$count.raw"
            if [[ $mode == 6 && $phase == 3 && $count == 34 ]]; then
                # В последней странице свободно пять байт. При отказе меняется только квитанция.
                for malformed in 52:0 52:6 52:457 52:4294967295 44:0 44:1 44:5; do
                    bad="$3/отказ-${malformed%:*}-${malformed#*:}.raw"
                    cp "$trial" "$bad"
                    /usr/bin/perl -e 'print pack("V",$ARGV[0])' "${malformed#*:}" |
                        dd of="$bad" bs=1 seek="${malformed%:*}" conv=notrunc 2>/dev/null
                    cp "$bad" "$bad.expected"
                    printf FUMADR01 | dd of="$bad.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
                    "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$bad" --запись |
                        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                    cmp "$bad" "$bad.expected"
                done
            fi
            verify_publication "$trial" "$phase" "$2"
            case "$mode" in
                split|full|reserve|6)
                    # Сопоставляем исходный каталог и опубликованную границу гостя.
                    read -r input end < <(/usr/bin/perl -e '
                        read(STDIN,my $d,1536)==1536 or die;
                        my $n=unpack("V",substr($d,544,4));
                        my ($len,$reserve)=unpack("V2",substr($d,680,8));
                        my $size=unpack("V",substr($d,52,4));
                        my ($new,$left)=unpack("V2",substr($d,1192,8));
                        my $end=$ARGV[0]==3 ? ($n-1-$left)*4096+$new-1 : ($n-1-$reserve)*4096+$len-1+$size;
                        print "[$n,$reserve,$len,$size] $end\n";
                    ' "$phase" < "$trial")
                    append_end "$input" "$end" ;;
            esac
        done
      done
    done
    # Повторное дописывание в страницу из второго банка, без повторного использования секторов.
    for count in 8 34; do
      for layout in split reserve; do
        for phase in 4 3; do
            trial="$3/третье-$count-$layout-$phase.raw"
            make_third "$trial" "$count" "$phase" < "$3/запись-$count-3-$layout.raw"
            verify_publication "$trial" "$phase" "$2" 1
            if [[ $phase == 3 && $layout == split ]]; then
                # Последняя страница третьего банка граничит с началом журнала.
                sector=$((58 + 8 * (3 * (count - 2) - 1)))
                bad="$3/порча-$sector.raw"
                cp "$trial" "$bad"
                printf "\377" | dd of="$bad" bs=512 seek="$sector" conv=notrunc 2>/dev/null
                check_crc_rejection "$bad" "$((1536+28+4*(count-1)))" "$sector"
                # Маски 4, 5 и 6. Третий корень самодостаточен при порче ранних каталогов.
                for damage in 1 2 3; do
                    damaged="$trial.ранние-$damage"
                    /usr/bin/perl -e '
                        local $/; my $d=<STDIN>;
                        for my $slot (1,2) {
                            next unless $ARGV[0] & (1<<($slot-1));
                            my $p=$slot*512+508;
                            substr($d,$p,1)=chr(ord(substr($d,$p,1))^1);
                        }
                        print $d;
                    ' "$damage" < "$trial" > "$damaged"
                    cp "$damaged" "$damaged.expected"
                    dd if=/dev/zero of="$damaged" bs=4096 seek=1 count=2 conv=notrunc 2>/dev/null
                    check_root "$damaged" 3
                    "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$damaged" --запись |
                        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                    cmp "$damaged" "$damaged.expected"
                done
                bad="$trial.bad"
                cp "$trial" "$bad"
                # Меняем ровно один бит CRC третьего каталога.
                /usr/bin/perl -e 'open my $f,"+<",$ARGV[0] or die; seek($f,2044,0) or die;
                    read($f,my $b,1)==1 or die; seek($f,2044,0) or die;
                    print $f chr(ord($b)^1); close $f or die' "$bad"
                cp "$bad" "$bad.expected"
                dd if="$3/запись-$count-3-$layout.raw" of="$bad.expected" bs=512 skip=16 seek=16 count=8 conv=notrunc 2>/dev/null
                check_root "$bad" 2
                "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$bad" --запись |
                    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                cmp "$bad" "$bad.expected"
                # И занятый повреждённый слот, и отсутствие четвёртого слота требуют отказа.
                for source in "$bad" "$trial"; do
                    cp "$source" "$source.retry"
                    printf '\003' | dd of="$source.retry" bs=1 seek=32 conv=notrunc 2>/dev/null
                    printf '\006' | dd of="$source.retry" bs=1 seek=44 conv=notrunc 2>/dev/null
                    cp "$source.retry" "$source.reject"
                    printf FUMADR01 | dd of="$source.reject" bs=512 seek=4 conv=notrunc 2>/dev/null
                    "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$source.retry" --запись |
                        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
                    cmp "$source.retry" "$source.reject"
                done
            fi
        done
      done
    done
    verify_log "$3" "$2"
    # Остановка сразу после первого FLUSH при вытеснении. Успела лишь последняя страница.
    trial="$3/первая-выгрузка.raw"
    cp "$3/запись-34-4-1.raw.expected" "$trial"
    dd if=/dev/zero of="$trial" bs=512 seek=32 count=8 conv=notrunc 2>/dev/null
    dd if=/dev/zero of="$trial" bs=512 seek=49 count=9 conv=notrunc 2>/dev/null
    dd if=/dev/zero of="$trial" bs=512 seek=314 count=256 conv=notrunc 2>/dev/null
    printf '\005' | dd of="$trial" bs=1 seek=32 conv=notrunc 2>/dev/null
    cp "$3/запись-34-4-5.raw.expected" "$trial.expected"
    dd if="$trial" of="$trial.expected" bs=512 count=1 conv=notrunc 2>/dev/null
    cp "$3/запись-34-4-5.raw.cold" "$trial.cold"
    verify_publication "$trial" 5 "$2"
    check_torn_frame "$3" "$2"
    check_torn_catalog "$3" "$2"
    # В смешанном снимке проверяем данные из обоих банков и потерю нового корня.
    for sector in 74 146; do
        bad="$3/порча-$sector.raw"
        cp "$3/запись-8-3-5.raw.expected" "$bad"
        dd if="$3/запись-8-3-5.raw.cold" of="$bad" bs=512 count=1 conv=notrunc 2>/dev/null
        printf '\377' | dd of="$bad" bs=512 seek="$sector" conv=notrunc 2>/dev/null
        if [[ $sector == 74 ]]; then index=4; else index=7; fi
        check_crc_rejection "$bad" "$((1024+28+4*index))" "$sector"
    done
    trial="$3/откат-диапазона.raw"
    cp "$3/запись-8-3-5.raw.expected" "$trial"
    dd if="$3/запись-8-3-5.raw.cold" of="$trial" bs=512 count=1 conv=notrunc 2>/dev/null
    printf '\377' | dd of="$trial" bs=1 seek=1184 conv=notrunc 2>/dev/null
    check_root "$trial" 1
    cp "$trial" "$trial.expected"
    dd if="$3/запись-8-4-5.raw.cold" of="$trial.expected" bs=512 skip=8 seek=8 count=16 conv=notrunc 2>/dev/null
    "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$trial" "$trial.expected"
    if [[ $4 == --журнал ]]; then
        echo "Завершена проверка журнала без запуска окна"
        exit 0
    fi
    # Две независимые VM получают одинаковое первое действие после открытия.
    for source in "$1" "$3/live.raw"; do
        if [[ $source == "$1" ]]; then name=исходный; else name=возврат; fi
        next="$3/$name.raw"
        cp "$source" "$next"
        FUMA_A64_OPTION_LAYOUT="$4/option-keyboard.json" \
            "$4/window" "$4/guest.Image" "$next" --живой-сеанс --проверить-паузу-сеанса |
            cmp <(printf 'FUMA:VZ:HID:OK\n') -
        if cmp -s "$source" "$next"; then exit 65; fi
    done
    cmp "$3/исходный.raw" "$3/возврат.raw"
    cmp "$3/исходный.raw.hid.sha256" "$3/возврат.raw.hid.sha256"
    # Эталон третьего сеанса содержит 121 байт. Следующий Return дописывает LF.
    dd if="$3/возврат.raw" bs=1 skip=2584 count=123 2>/dev/null |
        cmp <(/usr/bin/perl -e 'print chr(122), ("x" x 28 . "\n" . "y" x 31) x 2, "\n\n"') -
    # Второй снимок получен из первого синтетическим Return. Выбор поколения делает гость.
    publish_pages() {
        local disk="$3/диск.raw" pair trial input phase bad
        pair="$3/поколения.raw"
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
            read(STDIN, my $base, 49*512) == 49*512 or die;
            open my $next, "<:raw", $ARGV[0] or die;
            read($next, my $page, 4096) == 4096 && eof($next) or die;
            my $crc = crc32($page);
            my $va = unpack("Q<",substr($base,512+24,8));
            my $shared = pack("C*",0..255) x 16;
            substr($base,24*512,8192)=$shared.$shared;
            substr($base,528,4)=pack("V",crc32($shared));
            substr($base,1020,4)=pack("V",crc32(substr($base,512,508)));
            my $catalog = pack("V6 Q<",2,32,$crc,0,crc32($shared),0,$va) . "\0" x 476;
            substr($base,4,8) = pack("V2",3,0);
            substr($base,1024,512) = $catalog . pack("V",crc32($catalog));
            substr($base,4096,4096) = "\0" x 4096;
            print $base, $page, "FUMPGC01", pack("Q< V2",$va || 0x123456789000,2,$crc), "\0" x 488;
        ' "$3/возврат.raw" < "$disk" > "$pair"
        # Хост подаёт только следующую страницу и команду. Каталог строит сам гость.
        for phase in 1 2 3; do
            trial="$3/публикация-$phase.raw"
            /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
                read(STDIN,my $d,58*512)==58*512 or die;
                my $p = substr($d,49*512,4096);
                substr($d,32,8) = pack("V2",$ARGV[0],crc32($p));
                substr($d,4096,4096) = $p;
                substr($d,1024,512) = "\0" x 512;
                substr($d,32*512,4096) = "\0" x 4096;
                substr($d,49*512) = "\0" x (9*512);
                print $d;
            ' "$phase" < "$pair" > "$trial"
            if [[ $phase == 3 ]]; then
                bad="$3/повреждение-входа.raw"
                cp "$trial" "$bad"
                printf '\000' | dd of="$bad" bs=512 seek=8 conv=notrunc 2>/dev/null
                check_crc_rejection "$bad" 36 8
                bad="$3/повреждение-переноса.raw"
                cp "$trial" "$bad"
                printf 'X' | dd of="$bad" bs=512 seek=24 conv=notrunc 2>/dev/null
                check_crc_rejection "$bad" 528 24
            fi
            cp "$trial" "$trial.expected"
            dd if="$pair" of="$trial.expected" bs=512 skip=49 seek=49 count=$((phase==1 ? 8 : 9)) conv=notrunc 2>/dev/null
            if [[ $phase == 3 ]]; then
                dd if="$pair" of="$trial.expected" bs=512 skip=32 seek=32 count=8 conv=notrunc 2>/dev/null
                dd if="$pair" of="$trial.expected" bs=512 skip=2 seek=2 count=1 conv=notrunc 2>/dev/null
            fi
            "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$trial" "$trial.expected"
            # Снимаем команду и стираем вход. Загружаем результат в новой VM.
            dd if=/dev/zero of="$trial" bs=1 seek=32 count=8 conv=notrunc 2>/dev/null
            dd if=/dev/zero of="$trial" bs=512 seek=8 count=8 conv=notrunc 2>/dev/null
            cp "$trial" "$trial.expected"
            check_root "$trial" "$((phase == 3 ? 2 : 1))"
            input="$1"
            if [[ $phase == 3 ]]; then input="$3/возврат.raw"; fi
            dd if="$input" of="$trial.expected" bs=512 seek=8 conv=notrunc 2>/dev/null
            "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$trial" "$trial.expected"
        done
    }
    publish_pages "$1" "$2" "$3"
    pair="$3/поколения.raw"
    # Гость меняет обе страницы через виртуальные адреса. Входные секторы пусты.
    for scenario in {legacy,boundary}-{1-1,1-2,1-4,1-3,3-1,3-2,2-3,3-3,4-3,2-4,3-4}; do
        phase=${scenario##*-}
        mode=${scenario#*-}
        trial="$3/совместно-$scenario.raw"
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
            read(STDIN,my $d,58*512)==58*512 or die;
            my ($phase,$file,$mode,$layout)=@ARGV;
            my $inherit=(0,0,2,1,3)[$mode];
            # Начало пары за одну страницу до границы 2 МиБ, 1 ГиБ или 512 ГиБ.
            my $va=(0,0x80001ff000,0x803ffff000,0xfffffff000,0xffffffffe000)[$mode];
            $va=0 if $layout eq "legacy";
            substr($d,16,8)=pack("Q<",0) if $va;
            substr($d,536,8)=pack("Q<",$va);
            substr($d,1020,4)=pack("V",crc32(substr($d,512,508)));
            substr($d,48*512+8,8)=pack("Q<",$va) if $va;
            my $common = pack("C*",0..255) x 16;
            my $page = substr($d,40*512,4096);
            substr($d,32,16)=pack("V4",$phase,0,2,$mode);
            substr($d,1024,512)="\0" x 512;
            substr($d,49*512)="\0" x (9*512);
            substr($d,32*512,4096)="\0" x 4096;
            print $d;
            my $old=$page.$common;
            substr($page,128,1) ^= "\xff" unless $inherit & 1;
            substr($common,128,1) ^= "\xff" unless $inherit & 2;
            my $crc=crc32($page);
            substr($d,49*512,4096)=$page unless $inherit & 1;
            if ($phase!=1 && !($inherit & 1)) {
                substr($d,57*512,24)="FUMPGC01".pack("Q< V2",$va || 0x123456789000,2,$crc);
            }
            if ($phase>=3 && !($inherit & 2)) { substr($d,32*512,4096)=$common; }
            if ($phase==3) {
                my $c=pack("V6 Q<",2,32,$crc,0,crc32($common),$inherit,$va)."\0" x 476;
                substr($d,1024,512)=$c.pack("V",crc32($c));
            }
            open my $f, ">:raw", "$file.expected" or die;
            print {$f} $d or die;
            close $f or die;
            substr($d,32,16)=pack("V4",0,0,1,0);
            substr($d,4096,8192)=($phase==3 ? $page.$common : $old);
            open $f, ">:raw", "$file.cold" or die;
            print {$f} $d or die;
            close $f or die;
        ' "$phase" "$trial" "${mode%-*}" "${scenario%%-*}" < "$pair" > "$trial"
        verify_publication "$trial" "$phase" "$2"
    done
    for state in first_only second_only latest old_bad fallback invalid misplaced wrong_sector wrong_mask self; do
        trial="$3/$state.raw"
        cp "$pair" "$trial"
        /usr/bin/perl -e '
            use Compress::Raw::Zlib qw(crc32);
            open my $f, "+<:raw", $ARGV[0] or die;
            if ($ARGV[1] =~ /^(first_only|second_only)$/) {
                seek($f,4,0) or die;
                print {$f} pack("V",$ARGV[1] eq "first_only" ? 1 : 2) or die;
                close $f or die;
                exit;
            } elsif ($ARGV[1] =~ /^(misplaced|wrong_sector|wrong_mask|self)$/) {
                my $start = $ARGV[1] eq "self" ? 512 : 1024;
                seek($f,$start,0) && read($f,my $c,512)==512 or die;
                if ($ARGV[1] eq "misplaced") {
                    seek($f,512,0) or die;
                    print {$f} $c, "\0" x 512 or die;
                } else {
                    if ($ARGV[1] eq "wrong_sector") { substr($c,4,4)=pack("V",24); }
                    else { substr($c,20,4)=pack("V",$start==512 ? 1 : 4); }
                    substr($c,508,4)=pack("V",crc32(substr($c,0,508)));
                    seek($f,$start,0) or die;
                    print {$f} $c or die;
                }
                close $f or die;
                exit;
            }
            for my $slot (1,2) {
                next if $ARGV[1] eq "latest" || ($slot == 1 && $ARGV[1] eq "fallback")
                    || ($slot == 2 && $ARGV[1] eq "old_bad");
                my $offset = $slot * 512 + 508;
                seek($f,$offset,0) && read($f,my $byte,1)==1 or die;
                seek($f,$offset,0) or die;
                print {$f} chr(ord($byte)^1) or die;
            }
            close $f or die;
        ' "$trial" "$state"
        cp "$trial" "$trial.expected"
        case $state in
            invalid|misplaced) check_root "$trial" 0 ;;
            first_only|fallback|wrong_sector|wrong_mask) check_root "$trial" 1 ;;
            *) check_root "$trial" 2 ;;
        esac
        if [[ $state == invalid || $state == misplaced ]]; then
            printf 'FUMCAT01' | dd of="$trial.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
        else
            input="$1"
            if [[ $state != first_only && $state != fallback && $state != wrong_sector && $state != wrong_mask ]]; then input="$3/возврат.raw"; fi
            dd if="$input" of="$trial.expected" bs=512 seek=8 conv=notrunc 2>/dev/null
        fi
        "$2/vz" --проверить-arm64 "$2/vz-paging-fumos-session.Image" "$trial" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        cmp "$trial" "$trial.expected"
    done
    # Писатели конкурируют за один адрес. После остановки читаем только байты из VM.
    work="$3/писатели"
    bash "$root/fuma/packages/обратная-связь/проверить-конкуренцию.sh" "$work" > "$3/конкуренция.out" 2> "$3/конкуренция.err"
    for first in A B; do
        dir="$work/$first"
        other=A
        if [[ $first == A ]]; then other=B; fi
        for packed in first both; do
            page="$dir/$packed.raw"
            if [[ $packed == both ]]; then page="$dir/возврат.raw"; fi
            # Последние 16 байт связывают длину и число записей с CRC страницы.
            /usr/bin/perl -e '
                local $/;
                my $entries = <STDIN>;
                my $len = length($entries);
                $len && $len <= 4080 && $len % 27 == 0 or die;
                print $entries, "\0" x (4080-$len), "FUMJNL01", pack("V2",$len,$len/27);
            ' < "$dir/$packed.pack" > "$page"
        done
        address=008000000000
        if [[ $first == B ]]; then address=ffffffffe000; fi
        make_disk "$dir/first.raw" "$dir/диск.raw" "$address"
        publish_pages "$dir/first.raw" "$2" "$dir"
        for phase in 1 2 3; do
            restored="$dir/холодный-$phase"
            mkdir "$restored"
            (
                cd "$restored"
                trial="../публикация-$phase.raw"
                count=$(dd if="$trial" bs=512 skip=8 count=8 2>/dev/null |
                    /usr/bin/perl -e '
                        read(STDIN,my $p,4096)==4096 or die;
                        my ($magic,$len,$n)=unpack("a8V2",substr($p,4080));
                        $magic eq "FUMJNL01" && $n && $len == $n*27 && $len <= 4080 or die;
                        open my $f, ">:raw", "base" or die;
                        print {$f} substr($p,0,$len) or die;
                        close $f or die;
                        print $n;
                    ') || exit 1
                [[ $count == "$(cat "$trial.root")" ]] || exit 1
                printf '0 0 0 %s\n' "$first" > expected
                if [[ $count == 2 ]]; then printf '0 0 0 %s\n' "$other" >> expected; fi
                ../../journal --mapped base "$count" | cmp - expected
                ../../journal --fork base "$count" branch
                cd branch
                [[ $(../../../journal --resume .base "$count" D append 44 2>events) == $((count + 1)) ]] || exit 1
                echo '44 0 0 D' >> ../expected
                ../../../journal --resume .base "$count" | cmp - ../expected
            )
        done
    done
fi
