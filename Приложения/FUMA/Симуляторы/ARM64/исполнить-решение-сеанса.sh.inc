# Два блока по 1024 байта. Вход второго содержит место для ответа первого.
block() {
    local n
    n=$(wc -c < "$1") || return 1
    (( ${#2} <= 255 && n > 0 && n + ${#2} <= 1016 )) || exit 1
    printf "\\$(printf '%03o' "$((n%256))")\\$(printf '%03o' "$((n/256))")\0\0\\$(printf '%03o' "${#2}")\0\0\0" || return 1
    cat "$1" || return 1
    printf '%s' "$2" || return 1
}
run() {
    LC_ALL=C /usr/bin/time -p "$vz" --проверить-arm64 "$image" "$1" --запись > "$work/log" 2>> "$work/$2.time" || return 1
    cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
}
single() {
    (( ${#3} <= 255 )) || return 1
    block "$1" "$2" > "$work/single" || return 1
    truncate -s 4096 "$work/single" || return 1
    cp "$work/single" "$work/control" || return 1
    printf "\\$(printf '%03o' "${#3}")\0\0\0\0\0\0\0%s" "$3" | dd of="$work/control" bs=1 seek=1024 conv=notrunc 2>/dev/null || return 1
    run "$work/single" "${4:-separate}" || return 1
    cmp "$work/single" "$work/control"
}
session_image() {
    local candidate="${FUMA_SESSION_EVALUATOR-$images/пара-графов.Image}"
    if [[ -z ${FUMA_SESSION_EVALUATOR+x} && ! -e $candidate && ! -L $candidate ]]; then
        return 0
    fi
    [[ -f $candidate && -r $candidate && -s $candidate ]] || return 1
    printf '%s\n' "$candidate"
}
guest_answer() {
    local size answer LC_ALL=C
    block "$1" "$2" > "$work/single" || return 1
    if [[ $# == 5 ]]; then
        truncate -s 2048 "$work/single" || return 1
        block "$4" "$5" >> "$work/single" || return 1
    elif [[ $# != 3 ]]; then return 1; fi
    truncate -s 4096 "$work/single" || return 1
    cp "$work/single" "$work/control" || return 1
    run "$work/single" "$3" || return 1
    size=$(od -An -tu1 -j1024 -N1 "$work/single") || return 1
    (( size > 0 && size <= 255 )) || return 1
    answer=$(dd if="$work/single" bs=1 skip=1032 count="$((size))" 2>/dev/null) || return 1
    (( ${#answer} == size )) || return 1
    printf "\\$(printf "%03o" "$((size))")\0\0\0\0\0\0\0%s" "$answer" |
        dd of="$work/control" bs=1 seek=1024 conv=notrunc 2>/dev/null || return 1
    cmp -s "$work/single" "$work/control" || return 1
    printf '%s\n' "$answer"
}
session_pin() {
    local page_hash image_hash
    [[ $(wc -c < "$1") -eq 4096 ]] || return 1
    page_hash=$(shasum -a 256 < "$1") || return 1
    image_hash=$(shasum -a 256 < "$2") || return 1
    printf '%s %s\n' "${page_hash%% *}" "${image_hash%% *}"
}
replay_session() (
    if [[ $# == 3 ]]; then
        [[ $2 =~ ^[0-9a-f]{64}[[:space:]][0-9a-f]{64}$ ]] || exit 1
        image="$3/${2#* }.Image"
        [[ -d $3 && ! -L $3 && -f $image && ! -L $image ]] || exit 1
    elif [[ $# != 2 ]]; then exit 1; fi
    local pin
    work=$(mktemp -d "$work/replay.XXXXXXXX") || exit 1
    cp "$1" "$work/saved" || exit 1
    cp "$image" "$work/evaluator.Image" || exit 1
    image="$work/evaluator.Image"
    pin=$(session_pin "$work/saved" "$image") || exit 1
    [[ $pin == "$2" ]] || exit 1
    cp "$work/saved" "$work/repeat" || exit 1
    dd if=/dev/zero of="$work/repeat" bs=1024 seek=1 count=1 conv=notrunc 2>/dev/null || exit 1
    run "$work/repeat" ../replay || exit 1
    cmp "$work/saved" "$work/repeat"
)
archive_evaluator() (
    local digest target tmp actual
    [[ -d $1 && ! -L $1 && -s $2 && -f $2 ]] || exit 1
    digest=$(shasum -a 256 < "$2") || exit 1
    target="$1/${digest%% *}.Image"
    if [[ ! -e $target && ! -L $target ]]; then
        tmp=$(mktemp "$1/.image.XXXXXXXX") || exit 1
        trap 'unlink "$tmp"' EXIT
        cp "$2" "$tmp" || exit 1
        actual=$(shasum -a 256 < "$tmp") || exit 1
        [[ $actual == "$digest" ]] || exit 1
        ln "$tmp" "$target" 2>/dev/null || [[ -f $target ]] || exit 1
    fi
    [[ -f $target && ! -L $target ]] || exit 1
    actual=$(shasum -a 256 < "$target") || exit 1
    [[ $actual == "$digest" ]] || exit 1
    printf '%s\n' "$target"
)
# Последний блок страницы не занят графами и ответом.
session_footer() (
    local hash tag=FUMHIS01 padding=888
    if [[ -n $3 ]]; then
        [[ ${#3} == 268 && $3 == FUMBOOT1* ]] || exit 1
        tag=FUMHIS02; padding=619
    fi
    payload() { if [[ -n $3 ]]; then printf "%s\n" "$3"; fi; }
    hash=$({ head -c 3072 "$1" && printf "%s" "$2" && payload "$@"; } | shasum -a 256) || exit 1
    printf "%s%s%s" "$tag" "${hash%% *}" "$2" && payload "$@" && dd if=/dev/zero bs="$padding" count=1 2>/dev/null
)
seal_session() (
    local archived key profile=""
    [[ $(wc -c < "$1") -eq 4096 ]] || exit 1
    tail -c 1024 "$1" | cmp -s - <(dd if=/dev/zero bs=1024 count=1 2>/dev/null) || exit 1
    if [[ -n $3 ]]; then
        archived=$(archive_evaluator "$3" "$2") || exit 1
        key=${archived##*/}
        key=${key%.Image}
    else
        key=$(shasum -a 256 < "$2") || exit 1
        key=${key%% *}
    fi
    [[ $key =~ ^[0-9a-f]{64}$ ]] || exit 1
    if [[ -n ${5:-} ]]; then profile=$(cat "$5") || exit 1; [[ -n $profile ]] || exit 1; fi
    set -C
    { head -c 3072 "$1" && session_footer "$1" "$key" "$profile"; } > "$4" || exit 1
)
session_page_key() (
    local page=$1 key profile=""
    [[ $(wc -c < "$page") -eq 4096 ]] || exit 1
    key=$(dd if="$page" bs=1 skip=3144 count=64 2>/dev/null) || exit 1
    [[ $key =~ ^[0-9a-f]{64}$ ]] || exit 1
    if [[ $(dd if="$page" bs=1 skip=3072 count=8 2>/dev/null) == FUMHIS02 ]]; then
        profile=$(dd if="$page" bs=1 skip=3208 count=269 2>/dev/null) || exit 1
    fi
    session_footer "$page" "$key" "$profile" | cmp -s - <(tail -c 1024 "$page") || exit 1
    printf "%s" "$key"
)
replay_page() (
    local key hash page
    page=$(mktemp "$work/page.XXXXXXXX") || exit 1
    cp "$1" "$page" || exit 1
    key=$(session_page_key "$page") || exit 1
    hash=$(shasum -a 256 < "$page") || exit 1
    replay_session "$page" "${hash%% *} $key" "$2"
)
pack_session_selector() (
    local bytes
    plutil -extract шаги.0.аргументы.граф json -o "$2.graph" \
        "$1/fuma/packages/обратная-связь/выбрать-интерпретатор-сеанса.fuma" || exit 1
    bytes=$(stat -f %z "$2.graph") || exit 1
    (( bytes > 0 && bytes <= 1009 )) || exit 1
    if [[ -n ${FUMA_SESSION_SECTOR_IMAGE:-} ]]; then
        sector_block "$2.graph" "$2" || exit 1
        exit 0
    fi
    { printf "FUMSEL01%04d" "$bytes" && cat "$2.graph"; } > "$2" || exit 1
    truncate -s 1024 "$2"
)
# Отдельный формат опыта с двумя поколениями и одним или двумя интерпретаторами.
replay_session_disk() (
    set -o pipefail
    local pin=legacy boot_pin=
    if [[ $1 == --selector-pin ]]; then
        pin=${2%%:*}
        if [[ $pin != "$2" ]]; then
            boot_pin=${2#*:}
            [[ $boot_pin =~ ^[0-9a-f]{64}$ ]] || exit 1
        fi
        [[ $pin =~ ^[0-9a-f]{64}$ ]] || exit 1
        shift 2
    fi
    local key extracted actual allowed matched=0
    extracted=$(mktemp -d "$work/extracted.XXXXXXXX") || exit 1
    dd if="$1" of="$extracted/page" bs=512 skip=8 count=8 2>/dev/null || exit 1
    key=$(session_page_key "$extracted/page") || exit 1
    if [[ $(dd if="$extracted/page" bs=1 skip=3072 count=8 2>/dev/null) == FUMHIS02 ]]; then
        [[ $# == 3 && -n $boot_pin ]] || exit 1
        printf "FUMBOOT1 %s:%s %s %s\n" "$pin" "$boot_pin" "$2" "$3" |
            cmp -s - <(dd if="$extracted/page" bs=1 skip=3208 count=269 2>/dev/null) || exit 1
    fi
    for allowed in "${@:2}"; do
        [[ $allowed =~ ^[0-9a-f]{64}$ ]] || exit 1
        if [[ $allowed == "$key" ]]; then matched=1; fi
    done
    (( matched )) || exit 1
    local boundary total layout boot_pages start boot_start=8
    total=$(stat -f %z "$1") || exit 1
    layout=$(/usr/bin/perl -e 'seek(STDIN,58*512,0) or die; read(STDIN,my $h,24)==24 or die;
        if ($h eq "\0"x24) { print "0 0" }
        elsif ($h =~ /^FUMIMG02([0-9]{8})\0{8}$/ && $1>0) {print 0+$1," 0"}
        elsif ($h =~ /^FUMIMG03([0-9]{8})([0-9]{8})$/ && $2>0) {print 0+$1," ",0+$2}
        elsif ($h =~ /^FUMIMG0[45]([0-9]{8})([0-9]{8})$/ && $2>0) {print 0+$1," ",0+$2," 9"}
        elsif ($h =~ /^FUMIMG0[678]([0-9]{8})([0-9]{8})$/ && $2>0) {
            my ($prior,$boot)=(0+$1,0+$2);
            seek(STDIN,63*512+32,0) && read(STDIN,my $n,4)==4 or die;
            my $pages=unpack("V",$n); $pages>=2 && $pages<=34 or die;
            print "$prior $boot ",(substr($h,7,1) eq "8" ? 13 : substr($h,7,1) eq "7" ? 12 : 9)+$pages;
        }
        else {die}' < "$1") || exit 1
    read -r boundary boot_pages boot_start <<< "$layout" || exit 1
    boot_start=${boot_start:-8}
    start=$((boot_start+boot_pages))
    (( total > (start+boundary)*4096 )) || exit 1
    local image first=0 second=0 choice current
    read_candidate() {
        if [[ $2 == 1 ]]; then
            (( boundary )) || return 1
            dd if="$1" bs=4096 skip="$start" count="$boundary" 2>/dev/null
        else
            dd if="$1" bs=4096 skip=$((start+boundary)) 2>/dev/null
        fi
    }
    current=$(read_candidate "$1" 2 | shasum -a 256) || exit 1
    if [[ ${current%% *} == "$key" ]]; then second=1; fi
    if (( boundary )); then
        actual=$(read_candidate "$1" 1 | shasum -a 256) || exit 1
        if [[ ${actual%% *} == "$key" ]]; then first=1; fi
    fi
    # Правило читается до запуска гостя.
    dd if="$1" of="$extracted/block" bs=512 skip=59 count=2 2>/dev/null || exit 1
    if [[ $pin == legacy ]]; then
        cmp -s "$extracted/block" <(dd if=/dev/zero bs=1024 count=1 2>/dev/null) || exit 1
        FUMA_SESSION_SECTOR_IMAGE="" pack_session_selector "$root" "$extracted/block" || exit 1
    else
        actual=$(shasum -a 256 < "$extracted/block") || exit 1
        [[ ${actual%% *} == "$pin" ]] || exit 1
    fi
    if [[ $(tail -c 8 "$extracted/block") == FUMSEL02 ]]; then
        [[ -n $boot_pin ]] || exit 1
        image="$extracted/boot.Image"
        if (( boot_pages )); then
            dd if="$1" of="$image" bs=4096 skip="$boot_start" count="$boot_pages" 2>/dev/null || exit 1
        else
            [[ -f ${FUMA_SESSION_SECTOR_IMAGE:-} ]] || exit 1
            cp -L "$FUMA_SESSION_SECTOR_IMAGE" "$image" || exit 1
        fi
        actual=$(shasum -a 256 < "$image") || exit 1
        [[ ${actual%% *} == "$boot_pin" ]] || exit 1
        choice=$(sector_answer "$1" "[$matched,$first,$second]" "$extracted" "$pin") || exit 1
        rm -- "$image" || exit 1
    else
        [[ -z $boot_pin ]] || exit 1
        # В старой раскладке правило исполняет один из самих интерпретаторов.
        local candidate=1
        for allowed in "${@:2}"; do
            if [[ $allowed == "${current%% *}" ]]; then candidate=2; fi
        done
        (( candidate == 2 || first )) || exit 1
        image="$extracted/$candidate"
        read_candidate "$1" "$candidate" > "$image" || exit 1
        actual=$(shasum -a 256 < "$image") || exit 1
        if (( candidate == 2 )); then [[ $actual == "$current" ]] || exit 1
        else [[ ${actual%% *} == "$key" ]] || exit 1; fi
        /usr/bin/perl -e 'read(STDIN,my $b,1024)==1024 or die;
            $b =~ /\AFUMSEL01([0-9]{4})/ or die;
            my $n=0+$1; $n>0 && $n<=1009 && substr($b,12+$n) eq "\0"x(1012-$n) or die;
            print substr($b,12,$n)' < "$extracted/block" > "$extracted/select" || exit 1
        choice=$(guest_answer "$extracted/select" "[$matched,$first,$second]" select) || exit 1
    fi
    printf '[%s,%s,%s]\t%s\n' "$matched" "$first" "$second" "$choice" > "$extracted/selection.tsv" || exit 1
    [[ $choice == 1 || $choice == 2 ]] || exit 1
    if [[ ! -f $extracted/$choice ]]; then
        read_candidate "$1" "$choice" > "$extracted/$choice" || exit 1
    fi
    mv "$extracted/$choice" "$extracted/$key.Image" || exit 1
    if [[ -n ${archived_placement:-} ]]; then
        [[ $boot_start -ge 9 && $(session_page_key "$archived_placement") == "$key" ]] || exit 1
        mkdir "$extracted/placement-work" || exit 1
        work="$extracted/placement-work" replay_page "$archived_placement" "$extracted" || exit 1
    fi
    if [[ -n ${archived_header:-} ]]; then
        [[ $(session_page_key "$archived_header") == "$key" ]] || exit 1
        mkdir "$extracted/header-work" || exit 1
        work="$extracted/header-work" replay_page "$archived_header" "$extracted" || exit 1
    fi
    replay_page "$extracted/page" "$extracted"
)
sector_block() (
    [[ $(stat -f %z "$1") -le 1001 ]] || exit 1
    block "$1" '[0,0,0]' > "$2" || exit 1
    truncate -s 1016 "$2" || exit 1
    printf FUMSEL02 >> "$2"
)
sector_answer() (
    local tmp disk expected size answer digest
    tmp=$(mktemp -d "$3/request.XXXXXXXX") || exit 1
    disk="$tmp/query"
    expected="$tmp/expected"
    cp "$1" "$disk" || exit 1
    # Для VirtIO дополняем только рабочую копию повреждённого хвоста.
    size=$(stat -f %z "$disk") || exit 1
    truncate -s "$(((size+511)/512*512))" "$disk" || exit 1
    dd if="$disk" of="$tmp/input" bs=512 skip=59 count=2 2>/dev/null || exit 1
    digest=$(shasum -a 256 < "$tmp/input") || exit 1
    [[ ${digest%% *} == "$4" && ${#2} == 7 ]] || exit 1
    size=$(od -An -tu4 -N4 "$tmp/input") || exit 1
    (( size > 0 && size <= 1001 )) || exit 1
    printf '%s' "$2" | dd of="$disk" bs=1 seek=$((59*512+8+size)) conv=notrunc 2>/dev/null || exit 1
    cp "$disk" "$expected" || exit 1
    run "$disk" select || exit 1
    answer=$(dd if="$disk" bs=1 skip=$((61*512+8)) count=1 2>/dev/null) || exit 1
    [[ $answer == [012] ]] || exit 1
    printf '\001\0\0\0\0\0\0\0%s' "$answer" | dd of="$expected" bs=512 seek=61 conv=notrunc 2>/dev/null || exit 1
    cmp -s "$disk" "$expected" || exit 1
    # При любом отказе до совпадения сохраняем материалы для разбора.
    rm -- "$tmp/input" "$disk" "$expected" || exit 1
    rmdir "$tmp" || exit 1
    printf '%s' "$answer"
)

# Доверенный отпечаток записи передаётся отдельно от архива.
archive_session_boot() (
    local target
    mkdir "$1" || exit 1
    target=$(archive_evaluator "$1" "$FUMA_SESSION_SECTOR_IMAGE") || exit 1
    [[ $target == "$1/${2#*:}.Image" ]] || exit 1
    set -C
    printf 'FUMBOOT1 %s %s %s\n' "$2" "$3" "$4" > "$1/profile" || exit 1
    placement_receipt "$1/profile" "$5" "$6" "$7" "$8"
)
# Первые восемь секторов автономного окна драйвера, за ними два выходных буфера.
session_bank_header() (
    /usr/bin/perl -e '
        read(STDIN,my $c,512)==512 && eof(STDIN) or die;
        my ($h,$r);
        if (@ARGV) {
            my $words=$ARGV[0];
            $words =~ /\A\[([0-9]{1,10}(?:,[0-9]{1,10}){18})\]\z/ or exit 1;
            my @w=split /,/,$1;
            grep { $_>4294967295 } @w and exit 1;
            $h=pack("V13",@w[0..12]);
            $r=pack("V6",@w[13..18]);
        } else {
            # Независимый эталон формата FUMIMG07 для холодного чтения.
            $h=pack("V13",0,3,0,0,0,0,2,2,0,0,1,0,7);
            $r="FUMPGC01".substr($c,24,8).pack("V",2).substr($c,8,4);
        }
        print $h,"\0"x(512-length($h)),$c,"\0"x1024,$r,"\0"x(2048-length($r)) or die;
        close STDOUT or die;
    ' "${@:2}" < "$1"
)
# Из тех же входов собираем контрольный профиль и профиль прямого чтения.
session_archive_image() (
    set -euo pipefail
    local src="$1/Приложения/FUMA/Симуляторы/ARM64" llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
    local frames=${FUMA_SESSION_FRAMES:-0x71000000} name
    local flags=()
    [[ $frames =~ ^(0x[0-9a-fA-F]+|[0-9]+)$ ]] || exit 1
    for name in session archive; do
        if [[ $name == archive ]]; then flags=(-DFUMA_SESSION_ARCHIVE); fi
        "$llvm/clang" --target=aarch64-none-elf -I "$1/fuma/packages/три-исполнителя/ARM64" -I "$src" \
            -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK -DFUMA_VZ_WRITE \
            -DFUMA_EXPECTED=0 -DFUMA_VZ_PAGE_PROBE "-DFUMA_GRAPH=\"$2/vz-page-graph.s\"" \
            -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE "-DFUMA_PAGE_FRAMES=$frames" \
            "-DFUMA_PAGE_BANK_CODE=\"$2/vz-page-bank.bin\"" -DFUMA_TEST_PAGE_CACHED -DFUMA_SESSION_PAGE \
            ${flags[@]+"${flags[@]}"} -c "$src/загрузка.S" -o "$3/$name.o" || exit 1
        local relocs undefined
        relocs=$("$llvm/llvm-objdump" --reloc "$3/$name.o") || exit 1
        undefined=$("$llvm/llvm-nm" --undefined-only "$3/$name.o") || exit 1
        [[ $relocs != *"RELOCATION RECORDS FOR"* && -z $undefined ]] || exit 1
        "$llvm/llvm-objcopy" -O binary --only-section=.text "$3/$name.o" "$3/$name.Image" || exit 1
        [[ -s $3/$name.Image && $(stat -f %z "$3/$name.Image") -le 65536 ]] || exit 1
        if [[ $name == session ]]; then cmp "$3/session.Image" "$2/vz-paging-fumos-session.Image" >&2 || exit 1; fi
    done
    printf '%s\n' "$3/archive.Image"
)
# В исходном первом банке две начальные страницы размещены отдельно.
session_journal_pages() (
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        open my $cat,"<:raw",$ARGV[0] or die;
        read($cat,my $c,512)==512 && eof($cat) or die;
        crc32(substr($c,0,508))==unpack("V",substr($c,508)) or exit 1;
        my $n=unpack("V",substr($c,32));
        $n>=2 && $n<=34 or exit 1;
        my $packed=$ARGV[1] eq "archive";
        my $start=9;
        if ($packed) {
            seek(STDIN,58*512,0) && read(STDIN,my $tag,8)==8 or die;
            $start=12 if $tag =~ /^FUMIMG0[78]$/;
        }
        my @plan;
        unless ($packed) {
            @plan=$ARGV[1] =~ /\A\[([0-9]{1,3}),([0-9]{1,3}),([0-9]{1,3}),([0-9]{1,3})\]\z/;
            @plan==4 && $plan[3]==8*($n-2) or exit 1;
        }
        for my $i (0..$n-1) {
            my $sector=$packed ? 8*($start+$i) : $i<2 ? $plan[$i] : $plan[2]+8*($i-2);
            seek(STDIN,512*$sector,0) && read(STDIN,my $p,4096)==4096 or die;
            my $off=$i<2 ? (8,16)[$i] : 28+4*$i;
            crc32($p)==unpack("V",substr($c,$off,4)) or exit 1;
            print $p or die;
        }
        close STDOUT or die;
    ' "$1" "$2" < "$3"
)
placement_receipt() (
    set -o pipefail
    local hash
    [[ $(stat -f %z "$1") == 269 && $(stat -f %z "$2") == 4096 ]] || exit 1
    if [[ $# -ge 3 ]]; then [[ $(stat -f %z "$3") == 512 ]] || exit 1; fi
    if [[ $# -eq 5 ]]; then [[ $(stat -f %z "$5") == 4096 ]] || exit 1; fi
    hash=$(cat "$@" | shasum -a 256) || exit 1
    printf '%s' "${hash%% *}"
)
replay_archived_session() (
    local version pin old current digest profile
    [[ $2 =~ ^[0-9a-f]{64}$ && ( -z $1 || ( -d $1 && ! -L $1 ) ) ]] || exit 1
    profile=$(mktemp "$work/profile.XXXXXXXX") || exit 1
    dd if="$3" of="$profile" bs=1 skip=7304 count=269 2>/dev/null || exit 1
    if [[ $(dd if="$3" bs=1 skip=7168 count=8 2>/dev/null) == FUMHIS01 ]]; then
        [[ -n $1 && -f $1/profile && ! -L $1/profile ]] || exit 1
        profile="$1/profile"
    fi
    [[ $(stat -f %z "$profile") == 269 ]] || exit 1
    IFS=" " read -r version pin old current < "$profile" || exit 1
    [[ $version == FUMBOOT1 && $pin =~ ^[0-9a-f]{64}:[0-9a-f]{64}$ ]] || exit 1
    digest=$(printf 'FUMBOOT1 %s %s %s\n' "$pin" "$old" "$current" | shasum -a 256) || exit 1
    local archived_placement="" archived_header=""
    local format catalog="" journal=""
    format=$(dd if="$3" bs=512 skip=58 count=1 2>/dev/null | head -c 8) || exit 1
    if [[ $format == FUMIMG0[45678] ]]; then
        archived_placement=$(mktemp "$work/placement.XXXXXXXX") || exit 1
        dd if="$3" of="$archived_placement" bs=4096 skip=8 count=1 2>/dev/null || exit 1
        if [[ $format == FUMIMG0[5678] ]]; then
            catalog=$(mktemp "$work/catalog.XXXXXXXX") || exit 1
            dd if="$3" of="$catalog" bs=512 skip=63 count=1 2>/dev/null || exit 1
            if [[ $format == FUMIMG0[78] ]]; then
                session_bank_header "$catalog" | cmp -s - <(dd if="$3" bs=4096 skip=9 count=1 2>/dev/null) || exit 1
            fi
            if [[ $format == FUMIMG0[678] ]]; then
                journal=$(mktemp "$work/journal.XXXXXXXX") || exit 1
                session_journal_pages "$catalog" archive "$3" > "$journal" || exit 1
                if [[ $format == FUMIMG08 ]]; then
                    archived_header=$(mktemp "$work/header.XXXXXXXX") || exit 1
                    dd if="$3" of="$archived_header" bs=4096 skip=$((12+$(stat -f %z "$journal")/4096)) count=1 2>/dev/null || exit 1
                    digest=$(placement_receipt "$profile" "$archived_placement" "$catalog" "$journal" "$archived_header") || exit 1
                else
                    digest=$(placement_receipt "$profile" "$archived_placement" "$catalog" "$journal") || exit 1
                fi
            else
                digest=$(placement_receipt "$profile" "$archived_placement" "$catalog") || exit 1
            fi
        else
            digest=$(placement_receipt "$profile" "$archived_placement") || exit 1
        fi
    fi
    [[ ${digest%% *} == "$2" ]] || exit 1
    if [[ -n $archived_placement ]]; then
        # Независимая сверка индекса страницы с квитанцией публикации гостя.
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
            open my $f,"<:raw",$ARGV[0] or die;
            if (length $ARGV[1]) {
                open my $cat,"<:raw",$ARGV[1] or die;
                read($cat,my $c,512)==512 or die;
                crc32(substr($c,0,508))==unpack("V",substr($c,508)) or exit 1;
                my ($base,$pages)=unpack("Q<V",substr($c,24,12));
                $base%4096==0 or exit 1;
                read($f,my $q,1024)==1024 or die;
                my ($g,$n)=unpack("V2",$q);
                8+$g+$n<=1024 or exit 1;
                my $prefix="[".($base/4096).",$pages,";
                substr($q,8+$g,$n) =~ /\A\Q$prefix\E[1-9][0-9]*\]\z/ or die "Диапазон журнала расходится со входом размещения\n";
                if (length $ARGV[2]) {
                    open my $h,"<:raw",$ARGV[2] or die;
                    read($h,my $page,2048)==2048 or die;
                    my ($graph,$len)=unpack("V2",$page);
                    my $input="[".($base/4096).",".unpack("V",substr($c,8,4))."]";
                    8+$graph+$len<=1024 && substr($page,8+$graph,$len) eq $input or exit 1;
                    seek(STDIN,9*4096,0) && read(STDIN,my $bank,4096)==4096 or die;
                    my $out="[".join(",",unpack("V13",$bank),unpack("V6",substr($bank,2048)))."]";
                    substr($page,1024,8+length($out)) eq pack("Q<",length($out)).$out or exit 1;
                }
            }
            seek($f,1024,0) && read($f,my $b,1024)==1024 or die;
            my $n=unpack("Q<",$b); $n>=1 && $n<=11 or exit 1;
            my $i=substr($b,8,$n);
            $i =~ /\A[1-9][0-9]*\z/ && $i<68719476736 or exit 1;
            seek(STDIN,57*512,0) && read(STDIN,my $r,16)==16 or die;
            $r eq "FUMPGC01".pack("Q<",$i*4096) or exit 1;
        ' "$archived_placement" "$catalog" "$archived_header" < "$3" || exit 1
    fi
    FUMA_SESSION_SECTOR_IMAGE=""
    if [[ -n $1 ]]; then FUMA_SESSION_SECTOR_IMAGE="$1/${pin#*:}.Image"; fi
    [[ ! -L $FUMA_SESSION_SECTOR_IMAGE ]] || exit 1
    replay_session_disk --selector-pin "$pin" "$3" "$old" "$current"
)

# Оставляем обе копии при расхождении или ошибке чтения.
compare_session_copy() {
    [[ -f $1 && -f $2 && ! -L $2 && ! $1 -ef $2 ]] || return 1
    cmp "$1" "$2" || return 1
    unlink "$2"
}
