write_trusted_page_recipe() {
    jq -er --argjson address "$page_cache_address" '
        ."рецепты"[] | select(."адресРезультата" == $address) |
        [."адресРезультата", ."смещение", ."начало", ."вход"] |
        all(.[]; type == "number" and . == floor and . >= 0) as $valid |
        if $valid then ".quad " + (map(tostring) | join(", ")) else error("Неверный рецепт") end
    ' "$page_recipes" > "$trusted_recipe"
}
if "$page_cache_timing"; then page_args+=(-DFUMA_PAGE_CACHE_TIMING); fi
if "$page_cache_adaptive"; then page_args+=(-DFUMA_PAGE_HISTORY_CHOICE); fi
page_image=vz-history-auto
if "$page_cache_immutable_test"; then
    page_args+=(-DFUMA_TEST_IMMUTABLE_PAGE)
    page_image=vz-history-immutable
fi
if "$page_cache_extend"; then
    page_args+=(-DFUMA_EXTEND_PAGE)
    if ((page_chain_length>=4)); then
        bash "$source_dir/выпустить-операцию-страницы.sh" "$probe" "$temp"
        page_args+=("-DFUMA_PAGE_OPERATION=\"$temp/operation.s\"")
        trusted_recipe="$temp/chain-recipe.s"
        write_trusted_page_recipe
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne '
            die "short history" if length($_) < 4120;
            printf ".word 0x%08x\n.balign 8\n",crc32(substr($_,24,4096))
        ' "$temp/early" >> "$trusted_recipe"
        page_args+=("-DFUMA_PAGE_TRUSTED_RECIPE=\"$trusted_recipe\"" -DFUMA_CHAIN_RECIPE)
    fi
    page_image=vz-history-extend
fi
if [[ $page_cache_format == FUMPGC01 ]]; then
    page_args+=(-DFUMA_PAGE_CACHE_LEGACY)
    page_image=vz-history-auto-legacy
fi
assemble "$page_image" "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
    "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_PAGE_HISTORY -DFUMA_PAGE_HISTORY_DISK -DFUMA_PAGE_AUTO
[[ $(wc -c < "$output/$page_image.Image") -le 65536 ]] || exit 1
cache_history="$temp/early"
if [[ $page_cache_address == "${history_recipes[5]}" ]]; then
    cache_history="$temp/history"
else
    [[ $page_cache_address == "${history_recipes[0]}" ]] || exit 2
fi
cp "$temp/seed" "$temp/auto-seed"
truncate -s $((112 * 512)) "$temp/auto-seed"
/usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
    open(my $history,"<:raw",$ARGV[0]) or die $!;
    local $/;
    my $data=<$history>;
    my $length=length($data);
    die "history size" if $length>12288;
    $data .= "\0" x (12288-$length);
    open(my $disk,"+<:raw",$ARGV[1]) or die $!;
    seek($disk,56*512,0) or die $!;
    print {$disk} $data or die $!;
    my $record = "FUMHIS01" . pack("Q< V3",$length,map {crc32(substr($data,4096*$_,4096))} 0..2) . "\0" x 480;
    seek($disk,82*512,0) or die $!;
    print {$disk} $record,pack("V",crc32($record)) or die $!;
    close($disk) or die $!;
' -- "$cache_history" "$temp/auto-seed"
if "$page_cache_provenance"; then
    trusted_recipe="$temp/доверенный-рецепт.s"
    write_trusted_page_recipe
    assemble vz-history-provenance "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
        "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_PAGE_HISTORY -DFUMA_PAGE_HISTORY_DISK -DFUMA_PAGE_AUTO \
        "-DFUMA_PAGE_TRUSTED_RECIPE=\"$trusted_recipe\""
    [[ $(wc -c < "$output/vz-history-provenance.Image") -le 65536 ]] || exit 1
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        my ($file,$original,$modified,$address)=@ARGV;
        open(my $input,"<:raw",$file) or die $!;
        local $/;
        my $data=<$input>;
        sub save {
            my ($path,$bytes)=@_;
            open(my $disk,">:raw",$path) or die $!;
            print {$disk} $bytes or die $!;
            close($disk) or die $!;
        }
        substr($data,0,512)=pack("V4 Q<3",0,1,1,0,0x123456789000,0,$address)
            . ("\0"x32) . pack("V",8) . ("\0"x436);
        save($original,$data);
        my $bank=56*512;
        my ($params,$input_offset)=unpack("Q<2",substr($data,$bank+$address+16,16));
        my ($bias,$start)=unpack("Q<2",substr($data,$bank+$params,16));
        my $value=unpack("Q<",substr($data,$bank+$input_offset,8));
        die "recipe" unless $bias >= $value && $start < 15;
        substr($data,$bank+$params,16)=pack("Q<2",$bias-$value,$start+1);
        my $header=82*512;
        substr($data,$header+16,12)=pack("V3",map {crc32(substr($data,$bank+4096*$_,4096))} 0..2);
        substr($data,$header+508,4)=pack("V",crc32(substr($data,$header,508)));
        save($modified,$data);
    ' -- "$temp/auto-seed" "$temp/provenance-original" "$temp/provenance-equivalent" "$page_cache_address"
    for case_name in unpinned-equivalent pinned-original pinned-equivalent; do
        case "$case_name" in
            unpinned-equivalent) page_image=vz-history-auto; variant=equivalent; expected_status=0 ;;
            pinned-original) page_image=vz-history-provenance; variant=original; expected_status=0 ;;
            pinned-equivalent) page_image=vz-history-provenance; variant=equivalent; expected_status=4 ;;
        esac
        cp "$temp/provenance-$variant" "$disk"
        status=0
        guest_pages > "$temp/provenance.stdout" 2> "$temp/provenance.stderr" || status=$?
        [[ $status == "$expected_status" ]] || exit 1
        if [[ $status == 0 ]]; then
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/provenance.stdout"
            [[ ! -s "$temp/provenance.stderr" ]] || exit 1
        else
            cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/provenance.stderr"
            [[ ! -s "$temp/provenance.stdout" ]] || exit 1
        fi
        cmp "$temp/provenance-$variant" "$disk"
        printf 'Apple VM: рецепт %s, %s — код %s\n' "$page_cache_address" "$case_name" "$status"
    done
    recipe_page="$temp/рецепт-эталон.bin"
    dd if="$cache_history" of="$recipe_page" bs=1 skip="$((page_cache_address-4096))" count=4096 2>/dev/null
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne 'printf ".word 0x%08x\n",crc32($_)' "$recipe_page" >> "$trusted_recipe"
    page_image=vz-history-recipe-only
    assemble "$page_image" "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
        "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_PAGE_HISTORY -DFUMA_PAGE_HISTORY_DISK -DFUMA_PAGE_AUTO \
        "-DFUMA_PAGE_TRUSTED_RECIPE=\"$trusted_recipe\"" -DFUMA_PAGE_RECIPE_ONLY -DFUMA_PAGE_ARCHIVE -DFUMA_PAGE_SEGMENT_INDEX
    [[ $(wc -c < "$output/$page_image.Image") -le 65536 ]] || exit 1
    projection_dir="$temp/каталог-проекции"
    mkdir "$projection_dir" "$temp/unix-cache"
    node_digest() {
        local digest
        cat > "$projection_dir/узел.json"
        digest=$(shasum -a 256 < "$projection_dir/узел.json" | cut -d' ' -f1)
        mv "$projection_dir/узел.json" "$projection_dir/$digest.json"
        printf '%s\n' "$digest"
    }
    leaf_digest() {
        local address=$1 profile
        profile=$(jq -e --argjson address "$address" '
            ."рецепты" |= map(select(."адресРезультата" == $address))
        ' "$page_recipes" | node_digest)
        jq -n --argjson address "$address" --arg digest "$profile" '
            {"схема":"fum.каталог-рецептов-страниц.1",
             "сегменты":[{"начало":$address,"конец":$address,"sha256":$digest}]}
        ' | node_digest
    }
    projected_early=$(leaf_digest 4120)
    projected_late=$(leaf_digest 8280)
    projected_branch=$(jq -n --arg digest "$projected_late" '
        {"схема":"fum.индекс-рецептов-страниц.1",
         "сегменты":[{"начало":8192,"конец":12287,"sha256":$digest}]}
    ' | node_digest)
    jq -n --arg early "$projected_early" --arg late "$projected_branch" '
        {"схема":"fum.индекс-рецептов-страниц.1",
         "сегменты":[{"начало":4096,"конец":8191,"sha256":$early},
                     {"начало":8192,"конец":12287,"sha256":$late}]}
    ' > "$projection_dir/корень.json"
    projected_root=$(shasum -a 256 < "$projection_dir/корень.json" | cut -d' ' -f1)
    bank=0
    [[ $page_cache_address != 8280 ]] || bank=1
    "$probe" восстановить-страницу-из-каталога "$repo" "$projection_dir/корень.json" \
        "$projected_root" "$temp/unix-cache" "$page_cache_address" > "$temp/unix.json"
    cmp "$recipe_page" "$temp/unix-cache/$page_cache_address.bin"
    "$probe" проекция-индекса-apple-vm "$projection_dir/корень.json" "$projected_root" \
        "$page_cache_address" "$bank" "$temp/index.raw"
    "$probe" полный-индекс-apple-vm "$projection_dir/корень.json" "$projected_root" \
        2:4120 17:8280 "$temp/full-index.raw"
    extra_bank=2
    [[ $bank == 0 ]] || extra_bank=17
    "$probe" проекция-индекса-apple-vm "$projection_dir/корень.json" "$projected_root" \
        "$page_cache_address" "$extra_bank" "$temp/extra-index.raw"
    other_history="$temp/history"
    other_address=8280
    if [[ $bank == 1 ]]; then
        other_history="$temp/early"
        other_address=4120
    fi
    /usr/bin/perl -0777 -pe 'BEGIN { $address=shift @ARGV }
        substr($_, $address-4096, 4096)="\0"x4096
    ' -- "$other_address" "$other_history" > "$temp/other-history"
    cp "$temp/auto-seed" "$temp/other-disk"
    pack_page_history "$temp/other-history" "$temp/other-disk" archive
    for variant in original full-index extra-bank equivalent corrupt-index leaf-outside; do
        source_variant=$variant
        index_image="$temp/index.raw"
        case "$variant" in
            full-index) source_variant=original; index_image="$temp/full-index.raw" ;;
            extra-bank) source_variant=original; index_image="$temp/extra-index.raw" ;;
            corrupt-index|leaf-outside) source_variant=original ;;
        esac
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
            my ($file,$address)=@ARGV;
            open(my $input,"<:raw",$file) or die $!;
            local $/;
            my $data=<$input>;
            my $bank=56*512;
            substr($data,$bank+$address-4096,4096)="\0"x4096;
            my $header=82*512;
            substr($data,$header+16,12)=pack("V3",map {crc32(substr($data,$bank+4096*$_,4096))} 0..2);
            substr($data,$header+508,4)=pack("V",crc32(substr($data,$header,508)));
            substr($data,76,4)=pack("V",1);
            print $data;
        ' -- "$temp/provenance-$source_variant" "$page_cache_address" > "$disk"
        dd if="$disk" bs=512 skip=56 count=24 2>/dev/null |
            head -c "$(wc -c < "$cache_history" | tr -d '[:space:]')" > "$temp/recipe-history"
        pack_page_history "$temp/recipe-history" "$disk" archive
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
            my ($file,$address,$variant)=@ARGV;
            open(my $disk,"+<:raw",$file) or die $!;
            local $/;
            my $data=<$disk>;
            die "disk size" unless length($data)==112*512;
            if ($address == 8280) {
                substr($data,88*512,4096)=substr($data,56*512,4096);
                substr($data,83*512,512)=substr($data,82*512,512);
                substr($data,56*512,4096)="\0"x4096;
                substr($data,82*512,512)="\0"x512;
            }
            if ($variant eq "full-index") {
                open(my $other,"<:raw",$ARGV[4]) or die $!;
                my $bytes=<$other>;
                close($other) or die $!;
                my ($old_bank,$old_header)= $address == 4120 ? (56,82) : (88,83);
                my ($current,$alternate) = $address == 4120 ? (128,263) : (263,128);
                $data .= "\0"x(272*512-length($data));
                substr($data,$current*512,4096)=substr($data,$old_bank*512,4096);
                substr($data,($current+8)*512,512)=substr($data,$old_header*512,512);
                substr($data,$alternate*512,4096)=substr($bytes,56*512,4096);
                substr($data,($alternate+8)*512,512)=substr($bytes,82*512,512);
                substr($data,$old_bank*512,4096)="\0"x4096;
                substr($data,$old_header*512,512)="\0"x512;
            }
            open(my $image,"<:raw",$ARGV[3]) or die $!;
            my $index=<$image>;
            close($image) or die $!;
            die "index size" unless length($index)==128*512;
            substr($data,84*512,512)=substr($index,84*512,512);
            substr($data,112*512,16*512)=substr($index,112*512,16*512);
            if ($variant eq "extra-bank") {
                my ($old_bank,$old_header)= $address == 4120 ? (56,82) : (88,83);
                my $bank=128+9*($ARGV[5]-2);
                $data .= "\0"x(($bank+9)*512-length($data));
                substr($data,$bank*512,4096)=substr($data,$old_bank*512,4096);
                substr($data,($bank+8)*512,512)=substr($data,$old_header*512,512);
                substr($data,$old_bank*512,4096)="\0"x4096;
                substr($data,$old_header*512,512)="\0"x512;
            }
            if ($variant eq "corrupt-index") {
                my $byte=84*512+508;
                substr($data,$byte,1)=chr(ord(substr($data,$byte,1)) ^ 1);
            }
            if ($variant eq "leaf-outside") {
                my $leaf=($address == 4120 ? 112 : 114)*512;
                substr($data,$leaf+8,8)=pack("Q<",0);
                substr($data,$leaf+508,4)=pack("V",crc32(substr($data,$leaf,508)));
            }
            seek($disk,0,0) or die $!;
            print {$disk} $data or die $!;
            close($disk) or die $!;
        ' -- "$disk" "$page_cache_address" "$variant" "$index_image" "$temp/other-disk" "$extra_bank"
        if [[ $variant == full-index && $page_cache_address == 4120 ]]; then
            cp "$disk" "$temp/three-bank-seed"
        fi
        cp "$disk" "$expected"
        status=0
        guest_pages > "$temp/recipe-only.stdout" 2> "$temp/recipe-only.stderr" || status=$?
        if [[ $variant == original || $variant == full-index || $variant == extra-bank ]]; then
            [[ $status == 0 && ! -s "$temp/recipe-only.stderr" ]] || exit 1
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/recipe-only.stdout"
            dd if="$disk" of="$temp/recipe-only-page" bs=512 skip=40 count=8 2>/dev/null
            cmp "$recipe_page" "$temp/recipe-only-page"
        else
            [[ $status == 4 && ! -s "$temp/recipe-only.stdout" ]] || exit 1
            cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/recipe-only.stderr"
            cmp "$expected" "$disk"
        fi
        printf 'Apple VM: рецепт %s без копии, %s — код %s\n' "$page_cache_address" "$variant" "$status"
    done
    if [[ $page_cache_address == 4120 ]]; then
        # Третий граф вычисляет смещение минус произведение.
        sed 's/"сложить"/"вычесть"/' "$graph" > "$temp/alternate.json"
        alternate_sha=$(shasum -a 256 < "$temp/alternate.json" | cut -d' ' -f1)
        /usr/bin/perl -e '
            print pack("q<",3-2*(4+$_)) . chr(0x20+$_) x 504 for 0..7
        ' > "$temp/expected-4200.bin"
        third_sha=$(shasum -a 256 < "$temp/expected-4200.bin" | cut -d' ' -f1)
        third_profile=$(jq -e --arg graph "$alternate_sha" --arg page "$third_sha" '
            ."рецепты" = [."рецепты"[0] | ."адресРезультата" = 4200 |
                ."граф" = "alternate.json" | ."графSHA256" = $graph | ."страницаSHA256" = $page]
        ' "$page_recipes" | node_digest)
        third_leaf=$(jq -n --arg digest "$third_profile" '
            {"схема":"fum.каталог-рецептов-страниц.1",
             "сегменты":[{"начало":4200,"конец":4200,"sha256":$digest}]}
        ' | node_digest)
        /usr/bin/perl -e 'print join("",map {chr($_)} 0..255) x 16' > "$temp/observation-source"
        /bin/cat "$temp/observation-source" > "$temp/expected-4280.bin"
        mv "$temp/observation-source" "$temp/observation-source-closed"
        observation_sha=$(shasum -a 256 < "$temp/expected-4280.bin" | cut -d' ' -f1)
        cp "$temp/expected-4280.bin" "$projection_dir/$observation_sha.bin"
        observation_profile=$(jq -n --arg digest "$observation_sha" '
            {"схема":"fum.эталон-восстановления-страницы.2","размерСтраницы":4096,
             "рецепты":[],"наблюдения":[{"адресРезультата":4280,"страницаSHA256":$digest}]}
        ' | node_digest)
        observation_leaf=$(jq -n --arg digest "$observation_profile" '
            {"схема":"fum.каталог-рецептов-страниц.1",
             "сегменты":[{"начало":4280,"конец":4280,"sha256":$digest}]}
        ' | node_digest)
        /usr/bin/perl -e 'print join("",map {chr(255-$_)} 0..255) x 16' > "$temp/expected-4320.bin"
        second_observation_sha=$(shasum -a 256 < "$temp/expected-4320.bin" | cut -d' ' -f1)
        cp "$temp/expected-4320.bin" "$projection_dir/$second_observation_sha.bin"
        second_profile=$(jq -n --arg digest "$second_observation_sha" '
            {"схема":"fum.эталон-восстановления-страницы.2","размерСтраницы":4096,
             "рецепты":[],"наблюдения":[{"адресРезультата":4320,"страницаSHA256":$digest}]}
        ' | node_digest)
        second_leaf=$(jq -n --arg digest "$second_profile" '
            {"схема":"fum.каталог-рецептов-страниц.1",
             "сегменты":[{"начало":4320,"конец":4320,"sha256":$digest}]}
        ' | node_digest)
        {
            dd if="$temp/expected-4320.bin" bs=512 skip=1 count=3 2>/dev/null
            dd if="$temp/expected-4280.bin" bs=512 skip=2 count=5 2>/dev/null
        } > "$temp/expected-4360.bin"
        view_sha=$(shasum -a 256 < "$temp/expected-4360.bin" | cut -d' ' -f1)
        view_profile=$(jq -n --arg digest "$view_sha" '
            {"схема":"fum.эталон-восстановления-страницы.2","размерСтраницы":4096,"рецепты":[],
             "представления":[{"адресРезультата":4360,"страницаSHA256":$digest,"диапазоны":[
                {"адрес":4320,"смещение":512,"длина":1536},
                {"адрес":4280,"смещение":1024,"длина":2560}]}]}
        ' | node_digest)
        view_leaf=$(jq -n --arg digest "$view_profile" '
            {"схема":"fum.каталог-рецептов-страниц.1",
             "сегменты":[{"начало":4360,"конец":4360,"sha256":$digest}]}
        ' | node_digest)
        {
            dd if="$recipe_page" bs=512 skip=1 count=3 2>/dev/null
            dd if="$temp/expected-4280.bin" bs=512 skip=2 count=5 2>/dev/null
        } > "$temp/expected-4400.bin"
        mixed_sha=$(shasum -a 256 < "$temp/expected-4400.bin" | cut -d' ' -f1)
        mixed_profile=$(jq -n --arg digest "$mixed_sha" '
            {"схема":"fum.эталон-восстановления-страницы.2","размерСтраницы":4096,"рецепты":[],
             "представления":[{"адресРезультата":4400,"страницаSHA256":$digest,"диапазоны":[
                {"адрес":4120,"смещение":512,"длина":1536},
                {"адрес":4280,"смещение":1024,"длина":2560}]}]}
        ' | node_digest)
        mixed_leaf=$(jq -n --arg digest "$mixed_profile" '
            {"схема":"fum.каталог-рецептов-страниц.1",
             "сегменты":[{"начало":4400,"конец":4400,"sha256":$digest}]}
        ' | node_digest)
        {
            dd if="$recipe_page" bs=512 skip=2 count=2 2>/dev/null
            dd if="$temp/expected-4280.bin" bs=512 count=6 2>/dev/null
        } > "$temp/expected-4440.bin"
        nested_sha=$(shasum -a 256 < "$temp/expected-4440.bin" | cut -d' ' -f1)
        nested_profile=$(jq -n --arg digest "$nested_sha" '
            {"схема":"fum.эталон-восстановления-страницы.2","размерСтраницы":4096,"рецепты":[],
             "представления":[{"адресРезультата":4440,"страницаSHA256":$digest,"диапазоны":[
                {"адрес":4400,"смещение":512,"длина":1024},
                {"адрес":4280,"смещение":0,"длина":3072}]}]}
        ' | node_digest)
        nested_leaf=$(jq -n --arg digest "$nested_profile" '
            {"схема":"fum.каталог-рецептов-страниц.1",
             "сегменты":[{"начало":4440,"конец":4440,"sha256":$digest}]}
        ' | node_digest)
        jq -n --arg early "$projected_early" --arg middle "$third_leaf" --arg late "$projected_branch" \
            --arg observation "$observation_leaf" --arg second "$second_leaf" --arg view "$view_leaf" --arg mixed "$mixed_leaf" --arg nested "$nested_leaf" '
            {"схема":"fum.индекс-рецептов-страниц.1",
             "сегменты":[{"начало":4120,"конец":4120,"sha256":$early},
                         {"начало":4200,"конец":4200,"sha256":$middle},
                         {"начало":4280,"конец":4280,"sha256":$observation},
                         {"начало":4320,"конец":4320,"sha256":$second},
                         {"начало":4360,"конец":4360,"sha256":$view},
                         {"начало":4400,"конец":4400,"sha256":$mixed},
                         {"начало":4440,"конец":4440,"sha256":$nested},
                         {"начало":8192,"конец":12287,"sha256":$late}]}
        ' > "$projection_dir/три-банка.json"
        third_root=$(shasum -a 256 < "$projection_dir/три-банка.json" | cut -d' ' -f1)
        graph_dir="$temp/graphs"
        original_relative=${graph#"$repo/"}
        mkdir -p "$graph_dir/$(dirname "$original_relative")" "$temp/before-cache" "$temp/after-cache"
        cp "$graph" "$graph_dir/$original_relative"
        cp "$temp/alternate.json" "$graph_dir/alternate.json"
        cp "$recipe_page" "$temp/expected-4120.bin"
        dd if="$temp/history" of="$temp/expected-8280.bin" bs=1 skip=4184 count=4096 2>/dev/null
        active_catalog="$projection_dir/опубликованный.json"
        jq -e '."сегменты" |= .[0:2]' "$projection_dir/три-банка.json" > "$active_catalog"
        cp "$active_catalog" "$temp/before-catalog.json"
        before_sha=$(shasum -a 256 < "$active_catalog" | cut -d' ' -f1)
        publish_three_banks() {
            local rc=0
            "$probe" дописать-каталог-страниц "$active_catalog" "$before_sha" \
                "$projection_dir/три-банка.json" "$third_root" "$1" || rc=$?
            [[ $rc == 75 ]]
        }
        check_unix_page() {
            local sha=$1 cache=$2 address=$3
            "$probe" восстановить-страницу-из-каталога "$graph_dir" "$active_catalog" \
                "$sha" "$cache" "$address" > "$cache/$address.json"
            jq -e '."вычислений" == 8' "$cache/$address.json" >/dev/null
            cmp "$temp/expected-$address.bin" "$cache/$address.bin"
        }
        publish_three_banks --остановить-до-замены
        cmp "$active_catalog" "$temp/before-catalog.json"
        check_unix_page "$before_sha" "$temp/before-cache" 4120
        check_unix_page "$before_sha" "$temp/before-cache" 4200
        if "$probe" восстановить-страницу-из-каталога "$graph_dir" "$active_catalog" \
            "$before_sha" "$temp/before-cache" 8280 > "$temp/unpublished.stdout" 2> "$temp/unpublished.stderr"; then
            exit 1
        fi
        [[ ! -s "$temp/unpublished.stdout" && ! -e "$temp/before-cache/8280.bin" ]]
        grep -q 'неизвестныйАдрес' "$temp/unpublished.stderr"
        publish_three_banks --остановить-после-замены
        cmp "$active_catalog" "$projection_dir/три-банка.json"
        for third_address in 4120 4200 8280; do
            check_unix_page "$third_root" "$temp/after-cache" "$third_address"
        done
        printf 'Unix: после остановок сохранился префикс 4120, 4200 и добавился 8280\n'
        "$probe" восстановить-страницу-из-каталога "$graph_dir" "$active_catalog" \
            "$third_root" "$temp/after-cache" 4280 > "$temp/unix-observation.json"
        jq -e '."вычислений" == 0 and ."прочитаноНаблюдений" == 1' "$temp/unix-observation.json" >/dev/null
        cmp "$temp/expected-4280.bin" "$temp/after-cache/4280.bin"
        "$probe" восстановить-страницу-из-каталога "$graph_dir" "$active_catalog" \
            "$third_root" "$temp/after-cache" 4360 > "$temp/unix-view.json"
        jq -e '."вычислений" == 0 and ."прочитаноНаблюдений" == 2' "$temp/unix-view.json" >/dev/null
        cmp "$temp/expected-4360.bin" "$temp/after-cache/4360.bin"
        "$probe" восстановить-страницу-из-каталога "$graph_dir" "$active_catalog" \
            "$third_root" "$temp/after-cache" 4400 > "$temp/unix-mixed-view.json"
        jq -e '."вычислений" == 8 and ."прочитаноНаблюдений" == 1' "$temp/unix-mixed-view.json" >/dev/null
        cmp "$temp/expected-4400.bin" "$temp/after-cache/4400.bin"
        "$probe" восстановить-страницу-из-каталога "$graph_dir" "$active_catalog" \
            "$third_root" "$temp/after-cache" 4440 > "$temp/unix-nested-view.json"
        cmp "$temp/expected-4440.bin" "$temp/after-cache/4440.bin"
        "$probe" полный-индекс-apple-vm "$active_catalog" "$third_root" \
            2:4120 7:4200 8:4280 9:4320 10:4360 11:4400 12:4440 17:8280 "$temp/three-bank-index.raw"
        translate_arithmetic "$temp/alternate.json" |
            jq -ej '."результат"."значение" | fromjson | .arm64 | strings' |
            sed -e 's/_fum_arithmetic/_fum_alternate/g' -e 's/Lrange/Lalternate_range/g' > "$temp/alternate.s"
        for third_address in 4120 4200 8280; do
            graph_slot=0
            recipe_graph_sha=$page_graph_sha
            source_address=$third_address
            if [[ $third_address == 4200 ]]; then
                graph_slot=1
                recipe_graph_sha=$alternate_sha
                source_address=4120
            fi
            recipe_fields=$(jq -er --argjson address "$source_address" '
                ."рецепты"[] | select(."адресРезультата" == $address) |
                [."смещение", ."начало", ."вход"] | map(tostring) | join(", ")
            ' "$page_recipes")
            recipe_crc=$(/usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne 'printf "0x%08x",crc32($_)' \
                "$temp/expected-$third_address.bin")
            printf '.quad %s, %s, %s, %s\n' "$third_address" "$recipe_fields" "$recipe_crc" "$graph_slot"
            /usr/bin/perl -e '
                die "graph digest" unless $ARGV[0]=~/^[0-9a-f]{64}$/;
                print ".byte ",join(", ",unpack("C*",pack("H*",$ARGV[0]))),"\n";
            ' -- "$recipe_graph_sha"
        done > "$temp/three-recipes.s"
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne '
            printf ".quad 4280, 0, 0, 0, 0x%08x, 2\n.space 32, 0\n",crc32($_)
        ' "$temp/expected-4280.bin" >> "$temp/three-recipes.s"

        for address in 4320 4360 4400 4440; do
            graph_slot=2
            [[ $address == 4320 ]] || graph_slot=3
            /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne '
                BEGIN { ($address,$slot)=splice(@ARGV,0,2) }
                printf ".quad %d, 0, 0, 0, 0x%08x, %d\n.space 32, 0\n",$address,crc32($_),$slot
            ' -- "$address" "$graph_slot" "$temp/expected-$address.bin" >> "$temp/three-recipes.s"
        done
        page_image=vz-history-three-banks
        assemble "$page_image" "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
            "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_PAGE_HISTORY -DFUMA_PAGE_HISTORY_DISK \
            -DFUMA_PAGE_AUTO -DFUMA_TEST_IMMUTABLE_PAGE "-DFUMA_PAGE_TRUSTED_TABLE=\"$temp/three-recipes.s\"" \
            "-DFUMA_PAGE_ALTERNATE_GRAPH=\"$temp/alternate.s\"" \
            -DFUMA_PAGE_RECIPE_ONLY -DFUMA_PAGE_ARCHIVE -DFUMA_PAGE_SEGMENT_INDEX
        [[ $(wc -c < "$output/$page_image.Image") -le 65536 ]]

        /usr/bin/perl -0777 -pe '
            die "history" unless length($_)==4160;
            my $record=substr($_,4120,40);
            substr($_,24,4096)="\0"x4096;
            $_ .= "\0"x(4200-length($_)) . $record;
        ' "$temp/early" > "$temp/third-history"
        cp "$temp/auto-seed" "$temp/third-disk"
        pack_page_history "$temp/third-history" "$temp/third-disk" archive
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
            local $/;
            sub read_file {
                open(my $file,"<:raw",$_[0]) or die $!;
                return <$file>;
            }
            my ($standard,$alternate)=splice(@ARGV,0,2);
            my ($seed,$index,$third)=map { read_file($_) } @ARGV;
            die "image sizes" unless length($seed)==272*512 && length($index)==227*512;
            substr($seed,84*512,512)=substr($index,84*512,512);
            substr($seed,112*512,16*512)=substr($index,112*512,16*512);
            substr($seed,182*512,18*512)=substr($index,182*512,18*512);
            substr($seed,208*512,512)=substr($index,208*512,512);
            substr($seed,217*512,512)=substr($index,217*512,512);
            substr($seed,226*512,512)=substr($index,226*512,512);
            my $bank=128+9*(7-2);
            substr($seed,$bank*512,4096)=substr($third,56*512,4096);
            substr($seed,($bank+8)*512,512)=substr($third,82*512,512);
            for my $placement ([2,$standard],[7,$alternate],[17,$standard]) {
                my ($bank,$digest)=@$placement;
                die "graph digest" unless $digest=~/^[0-9a-f]{64}$/;
                my $header=(128+9*($bank-2)+8)*512;
                substr($seed,$header+48,32)=pack("H*",$digest);
                substr($seed,$header+508,4)=pack("V",crc32(substr($seed,$header,508)));
            }
            print $seed;
        ' -- "$page_graph_sha" "$alternate_sha" \
            "$temp/three-bank-seed" "$temp/three-bank-index.raw" "$temp/third-disk" > "$temp/three-bank-disk"
        indexed_receipts="$output/vz-three-banks-замеры.jsonl"
        : > "$indexed_receipts"
        for third_address in 4120 4200 4280 4320 4360 4400 4440 8280; do
            /usr/bin/perl -0777 -pe 'BEGIN { $address=shift @ARGV }
                substr($_,32,8)=pack("Q<",$address);
                substr($_,88,8)=pack("Q<",$address==4440 ? 31 : ($address==4360 || $address==4400) ? 21 : $address==8280 ? 12 : 11);
                substr($_,72,4)=pack("V",0) if $address>=4280 && $address<=4360;
            ' -- "$third_address" "$temp/three-bank-disk" > "$disk"
            if [[ $third_address == 4440 ]]; then
                cp "$disk" "$temp/исходный-диск-4440.raw"
            fi
            FUMA_A64_GUEST_RUSAGE="$temp/three-bank.rusage" guest_pages \
                > "$temp/three-bank.stdout" 2> "$temp/three-bank.stderr"
            [[ ! -s "$temp/three-bank.stderr" ]]
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/three-bank.stdout"
            dd if="$disk" of="$temp/three-bank-page" bs=512 skip=40 count=8 2>/dev/null
            cmp "$temp/expected-$third_address.bin" "$temp/three-bank-page"
            if [[ $third_address == 4440 ]]; then
                cp "$temp/three-bank-page" "$temp/проверенная-4440.bin"
            fi
            /usr/bin/perl -MCompress::Raw::Zlib=crc32 -MJSON::PP -e '
                local $/;
                sub read_file {
                    open(my $file,"<:raw",$_[0]) or die $!;
                    return <$file>;
                }
                my ($file,$seed_file,$address,$rusage_file)=@ARGV;
                my $rusage=read_file($rusage_file);
                my ($rss)=$rusage=~/^\s*([1-9][0-9]*)\s+maximum resident set size$/m;
                my ($wall)=$rusage=~/^real ([0-9]+[.][0-9]+)$/m;
                die "host rusage" unless defined($rss) && defined($wall);
                my $disk=read_file($file);
                my $seed=read_file($seed_file);
                substr($seed,32,8)=pack("Q<",$address);
                substr($seed,88,8)=pack("Q<",$address==4440 ? 31 : ($address==4360 || $address==4400) ? 21 : $address==8280 ? 12 : 11);
                substr($seed,72,4)=pack("V",0) if $address>=4280 && $address<=4360;
                my $receipt=substr($disk,87*512,512);
                die "receipt" unless substr($receipt,0,8) eq "FUMMET03"
                    && crc32(substr($receipt,0,508))==unpack("V",substr($receipt,508,4));
                my ($actual,$hz,$start,$end,$reads,$calls,$frames)=unpack("Q<7",substr($receipt,8,56));
                die "metrics" unless $actual==$address && $hz>0 && $end>$start
                    && $reads==($address==4440 ? 31 : ($address==4360 || $address==4400) ? 21 : $address==8280 ? 12 : 11)
                    && $calls==($address>=4280 && $address<=4360 ? 0 : 8) && $frames==1;
                my ($count,$truncated)=unpack("Q<2",substr($receipt,64,16));
                die "trace capacity" if $count>26 || $truncated;
                my @trace=unpack("Q<*",substr($receipt,80,16*$count));
                my @expected_trace =
                    $address==4440 ? (4440,1,4400,1,4120,1,4120,2,4280,1,4280,2,4400,2,4280,1,4280,2,4440,2) :
                    $address==4400 ? (4400,1,4120,1,4120,2,4280,1,4280,2,4400,2) :
                    $address==4360 ? (4360,1,4320,1,4320,2,4280,1,4280,2,4360,2) : ();
                die "range trace: @trace" unless "@trace" eq "@expected_trace";
                my @events;
                while (@trace) {
                    my ($page,$event)=splice(@trace,0,2);
                    push @events,{address=>$page,event=>$event==1 ? "request" : "ready"};
                }
                my ($logical,$encoded)=(0,0);
                for my $bank (2,7,17) {
                    my $header=substr($seed,(128+9*($bank-2)+8)*512,512);
                    die "archive" unless substr($header,0,8) eq "FUMHIS02";
                    $logical+=unpack("Q<",substr($header,8,8));
                    $encoded+=unpack("Q<",substr($header,32,8));
                }
                my @writes=(40..47,86,87);
                for my $lba (@writes) {
                    die "write missing" if substr($seed,$lba*512,512) eq substr($disk,$lba*512,512);
                    substr($disk,$lba*512,512)=substr($seed,$lba*512,512);
                }
                die "extra write" unless $disk eq $seed;
                print JSON::PP->new->canonical->encode({
                    address=>0+$address, ticks=>$end-$start, frequencyHz=>$hz,
                    hostPeakRSSBytes=>0+$rss, hostWallSeconds=>0+$wall,
                    readSectors=>$reads, graphCalls=>$calls, resultFrames=>$frames, rangeTrace=>\@events,
                    logicalArchiveBytes=>$logical, encodedArchiveBytes=>$encoded,
                    archiveSectors=>27, observationSectors=>18, changedSectors=>scalar(@writes),
                }),"\n";
            ' -- "$disk" "$temp/three-bank-disk" "$third_address" "$temp/three-bank.rusage" >> "$indexed_receipts"
            printf 'Apple VM: адрес %s восстановлен на диске с рецептами и сохранённым наблюдением\n' "$third_address"
        done
        # Отдельный проход хоста по уже проверенным квитанциям FUMMET03.
        request_graph="$repo/fuma/packages/обратная-связь/запросы-страницы.fuma"
        request_counts="$output/vz-three-banks-запросы.jsonl"
        # Время хоста бывает дробным. Для целочисленного графа выделяем только адрес и след.
        /usr/bin/perl -MJSON::PP -ne '
            my $r=decode_json($_);
            print encode_json({address=>$r->{address},rangeTrace=>$r->{rangeTrace}}),"\n";
        ' "$indexed_receipts" |
        while IFS= read -r receipt; do
            "$probe" исполнить --определение "$request_graph" --вход текст <<< "$receipt" |
                jq -ce '."результат"."значение" | fromjson'
        done > "$request_counts"
        printf '%s\n' '[1,0]' '[1,0]' '[1,0]' '[1,0]' '[1,3]' '[1,3]' '[1,5]' '[2,0]' | cmp - "$request_counts"
        window_graph="$repo/fuma/packages/обратная-связь/окно-запросов.fuma"
        budget_graph="$repo/fuma/packages/обратная-связь/бюджет-окон.fuma"
        transition="$temp/переход-окон.fuma"
        bash "$(dirname "$window_graph")/собрать-переход-окон.sh" "$probe" > "$transition"
        advance_windows() {
            local next reference
            next=$(printf '[%s,%s]' "$windows" "$1" |
                "$probe" исполнить --определение "$transition" --вход текст |
                jq -ce '."результат"."значение" | fromjson | select(length==2)') || return 1
            reference=$(reference_windows "$1") || return 1
            [[ $next == "$reference" ]] || return 1
            windows=$next
        }
        reference_windows() {
            local measurement=$1 selected state retained next_window
            selected=$(printf '[%s,%s]' "$windows" "$measurement" |
                "$probe" исполнить --определение "$budget_graph" --вход текст |
                jq -ce '."результат"."значение" | fromjson | select(length==2)') || return 1
            state=$(jq -ce '.[0]' <<< "$selected") || return 1
            retained=$(jq -ce '.[1]' <<< "$selected") || return 1
            next_window=$(printf '[%s,%s]' "$state" "$measurement" |
                "$probe" исполнить --определение "$window_graph" --вход текст |
                jq -ce '."результат"."значение" | fromjson | select(length==2)') || return 1
            printf '[%s,%s]\n' "$next_window" "$retained"
        }
        windows='[[-1,[]],[-1,[]]]'
        while read -r measurement; do
            advance_windows "$measurement"
        done < "$request_counts"
        [[ $windows == '[[2,[0]],[1,[0,3,3,5]]]' ]]
        # Синтетическое продолжение после восьми фактических квитанций.
        advance_windows '[1,2]'
        refused=$(printf '[%s,[3,27]]' "$windows" |
            "$probe" исполнить --определение "$transition" --вход текст |
            jq -ce '."результат"."значение" | fromjson')
        [[ $refused == "$windows" ]]
        [[ $windows == '[[1,[3,3,5,2]],[2,[0]]]' ]]
        advance_windows '[3,1]'
        [[ $windows == '[[3,[1]],[1,[3,3,5,2]]]' ]]
        for middle in 4400 4440; do
            middle_budget=21
            [[ $middle == 4400 ]] || middle_budget=31
            /usr/bin/perl -0777 -pe 'BEGIN { ($middle,$budget)=splice(@ARGV,0,2) }
                substr($_,32,8)=pack("Q<",4120);
                substr($_,76,4)=pack("V",0);
                substr($_,88,24)=pack("Q<3",11,$middle,$budget);
                $_ .= "\0"x(24*512);
            ' -- "$middle" "$middle_budget" "$temp/three-bank-disk" > "$disk"
            cp "$disk" "$expected"
            guest_pages > "$temp/sequence.stdout" 2> "$temp/sequence.stderr"
            [[ ! -s "$temp/sequence.stderr" ]]
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/sequence.stdout"
            dd if="$disk" bs=512 skip=272 count=24 2>/dev/null |
                cmp <(cat "$temp/expected-4120.bin" "$temp/expected-$middle.bin" "$temp/expected-4120.bin") -
            cmp <(head -c "$((272*512))" "$expected") <(head -c "$((272*512))" "$disk")
            printf 'Apple VM: один кадр, адреса 4120 → %s → 4120 в одном запуске\n' "$middle"
        done
        for refusal in wrong-semantics budget missing-leaf corrupt-observation view-missing-source mixed-wrong-semantics \
            nested-missing-source nested-cycle nested-budget \
            nested-missing-source-receipt nested-cycle-receipt nested-budget-receipt; do
            /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -pe 'BEGIN { $variant=shift @ARGV; $receipt=($variant =~ s/-receipt$//) }
                substr($_,32,8)=pack("Q<",8280);
                substr($_,88,8)=pack("Q<",$variant eq "budget" ? 11 : 12);
                substr($_,119*512,512)="\0"x512 if $variant eq "missing-leaf";
                if ($variant eq "wrong-semantics") {
                    my $header=271*512;
                    my $source=$header+48;
                    substr($_,$source,1)=chr(ord(substr($_,$source,1)) ^ 1);
                    substr($_,$header+508,4)=pack("V",crc32(substr($_,$header,508)));
                }
                if ($variant eq "corrupt-observation") {
                    substr($_,32,8)=pack("Q<",4280);
                    substr($_,72,4)=pack("V",0);
                    substr($_,182*512,1)=chr(255);
                }
                if ($variant eq "mixed-wrong-semantics") {
                    substr($_,32,8)=pack("Q<",4400);
                    substr($_,88,8)=pack("Q<",21);
                    my $header=136*512;
                    my $digest=$header+48;
                    substr($_,$digest,1)=chr(ord(substr($_,$digest,1)) ^ 1);
                    substr($_,$header+508,4)=pack("V",crc32(substr($_,$header,508)));
                }
                if ($variant =~ /^nested-/) {
                    substr($_,120,8)=pack("Q<",$receipt);
                    substr($_,32,8)=pack("Q<",4440);
                    substr($_,88,8)=pack("Q<",$variant eq "nested-budget" ? 30 : 31);
                    substr($_,136*512,512)="\0"x512 if $variant eq "nested-missing-source";
                    if ($variant eq "nested-cycle") {
                        my $header=217*512;
                        substr($_,$header+32,8)=pack("Q<",4440);
                        substr($_,$header+48,8)=pack("Q<",12);
                        substr($_,$header+508,4)=pack("V",crc32(substr($_,$header,508)));
                    }
                }
                if ($variant eq "view-missing-source") {
                    substr($_,32,8)=pack("Q<",4360);
                    substr($_,72,4)=pack("V",0);
                    substr($_,88,8)=pack("Q<",21);
                    substr($_,199*512,512)="\0"x512;
                }
            ' -- "$refusal" "$temp/three-bank-disk" > "$disk"
            cp "$disk" "$expected"
            status=0
            guest_pages > "$temp/three-bank-refusal.stdout" 2> "$temp/three-bank-refusal.stderr" || status=$?
            printf 'Apple VM: отказ восстановления, %s — код %s\n' "$refusal" "$status"
            if [[ $refusal == *-receipt ]]; then
                [[ $status == 0 && ! -s "$temp/three-bank-refusal.stderr" ]]
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/three-bank-refusal.stdout"
                /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
                    local $/;
                    sub read_file {
                        open(my $file,"<:raw",$_[0]) or die $!;
                        return <$file>;
                    }
                    my ($variant,$disk,$before)=@ARGV;
                    ($disk,$before)=map { read_file($_) } ($disk,$before);
                    my $receipt=substr($disk,87*512,512);
                    die "rejection receipt" unless substr($receipt,0,8) eq "FUMREJ01"
                        && crc32(substr($receipt,0,508))==unpack("V",substr($receipt,508,4));
                    my ($root,$source,$code,$depth)=unpack("Q<4",substr($receipt,8,32));
                    my %expected=(
                        "nested-missing-source-receipt"=>[4120,1,1],
                        "nested-cycle-receipt"=>[4440,2,1],
                        "nested-budget-receipt"=>[4280,3,0]
                    );
                    die "rejection reason" unless $root==4440 && "@{$expected{$variant}}" eq "$source $code $depth";
                    substr($disk,87*512,512)=substr($before,87*512,512);
                    die "rejection changed disk" unless $disk eq $before;
                    print "Apple VM: подтверждена причина $code, источник $source, глубина $depth\n";
                ' -- "$refusal" "$disk" "$expected"
                # Меняем команду и освобождаем сектор квитанции, не исправляя источник отказа.
                /usr/bin/perl -0777 -pe '
                    substr($_,32,8)=pack("Q<",4280);
                    substr($_,72,8)=pack("V2",0,1);
                    substr($_,88,8)=pack("Q<",11);
                    substr($_,120,8)=pack("Q<",0);
                    substr($_,87*512,512)="\0"x512;
                ' -- "$disk" > "$temp/reopen-disk"
                cp "$temp/reopen-disk" "$disk"
                guest_pages > "$temp/reopen.stdout" 2> "$temp/reopen.stderr"
                [[ ! -s "$temp/reopen.stderr" ]]
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/reopen.stdout"
                dd if="$disk" bs=512 skip=40 count=8 2>/dev/null |
                    cmp "$temp/expected-4280.bin" -
                /usr/bin/perl -0777 -e '
                    my $expected=<>;
                    my $disk=<>;
                    for my $lba (40..47,86,87) {
                        substr($disk,$lba*512,512)=substr($expected,$lba*512,512);
                    }
                    die "reopen changed history" unless $disk eq $expected;
                ' -- "$temp/reopen-disk" "$disk"
                printf 'Apple VM: после %s подтверждённое наблюдение 4280 совпало с эталоном\n' "$refusal"
            else
                [[ $status == 4 && ! -s "$temp/three-bank-refusal.stdout" ]] || exit 1
                cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/three-bank-refusal.stderr"
                cmp "$expected" "$disk"
            fi
        done
        # Сохраняем исходники и проверенный гостевой результат для независимого холодного повтора.
        nested_output="$output/вложенные-страницы"
        [[ ! -e "$nested_output" && ! -L "$nested_output" ]] || exit 2
        nested_stage=$(mktemp -d "$output/.вложенные-страницы.XXXXXX")
        cp -R "$projection_dir" "$nested_stage/каталог"
        cp -R "$graph_dir" "$nested_stage/графы"
        printf '%s\n' "$third_root" > "$nested_stage/корень.sha256"
        cp "$temp/проверенная-4440.bin" "$nested_stage/vz-page-4440.bin"
        cp "$temp/исходный-диск-4440.raw" "$nested_stage/диск-4440.raw"
        shasum -a 256 < "$nested_stage/диск-4440.raw" | cut -d ' ' -f1 > "$nested_stage/диск-4440.sha256"
        mv "$nested_stage" "$nested_output"
    fi
    return 0
fi
cache_receipts="$temp/auto-receipts.jsonl"
: > "$cache_receipts"
record_cache_result() {
    local variant=$1 status=$2 count=$3
    if "$page_cache_receipt"; then
        jq -cn --arg variant "$variant" --argjson status "$status" --argjson count "$count" --argjson reason "${4:-0}" \
            --arg diskSHA256 "$(shasum -a 256 < "$disk" | cut -d' ' -f1)" '
            {"режим":$variant,"кодВыхода":$status,"дискSHA256":$diskSHA256}
            + (if $reason != 0 then {"причинаОтказа":$reason} else {} end)
            + (if $status == 0 then {"вычислений":$count} else {} end)' >> "$cache_receipts"
    fi
}
cache_variants=(hit absent wrong-key corrupt wrong-bytes false-hit)
timing_samples=1
if "$page_cache_timing"; then cache_variants=(hit absent); timing_samples=20; fi
if "$page_cache_three"; then timing_samples=24; fi
if "$page_cache_adaptive"; then
    policy="$repo/fuma/packages/обратная-связь/выбрать-путь-страницы.fuma"
    prior='[0,0]'
    : > "$temp/choices"
    : > "$temp/peaks"
fi
for ((sample=1; sample<=timing_samples; sample++)); do
if "$page_cache_adaptive"; then
    # До начала тройки известны только две задержки прошлой тройки.
    printf %s "$prior" | /usr/bin/perl -MTime::HiRes=clock_gettime,CLOCK_MONOTONIC -e '
        my $file=shift;
        my $start=clock_gettime(CLOCK_MONOTONIC);
        system @ARGV;
        die "policy" if $?;
        open(my $out,">",$file) or die $!;
        printf {$out} "%.0f\n",1e9*(clock_gettime(CLOCK_MONOTONIC)-$start);
    ' "$temp/choice-time" "$probe" исполнить --определение "$policy" --вход текст > "$temp/choice"
    choice=$(jq -er '."результат"."значение" | select(.=="0" or .=="1")' "$temp/choice")
    page_cache_address=4120
    if ((sample>12)); then page_cache_address=8280; fi
    jq -cn --argjson previous "$prior" --argjson read "$choice" --argjson ns "$(cat "$temp/choice-time")" \
        --argjson address "$page_cache_address" '{previousTicks:$previous,read:$read,hostChoiceNs:$ns,address:$address}' >> "$temp/choices"
fi
if "$page_cache_three"; then
    case $((sample % 3)) in
        1) cache_variants=(disk recompute mixed) ;;
        2) cache_variants=(recompute mixed disk) ;;
        0) cache_variants=(mixed disk recompute) ;;
    esac
fi
for strategy in "${cache_variants[@]}"; do
    variant=$strategy
    if "$page_cache_three"; then
        variant=absent
        if [[ $strategy == disk || ( $strategy == mixed && $((sample % 2)) == 1 ) ]]; then variant=hit; fi
        if "$page_cache_adaptive" && [[ $strategy == mixed ]]; then
            strategy=adaptive
            variant=absent
            if [[ $choice == 1 ]]; then variant=hit; fi
        fi
    fi
    cp "$temp/auto-seed" "$disk"
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        my ($history,$file,$variant,$address,$first_address,$format)=@ARGV;
        open(my $input,"<:raw",$history) or die $!;
        local $/;
        my $bytes=<$input>;
        my $page=substr($bytes,$address-4096,4096);
        my $candidate=$page;
        substr($candidate,160,1)=chr(ord(substr($candidate,160,1))^1)
            if $variant eq "corrupt" || $variant eq "wrong-bytes";
        my $key=$address + ($variant eq "wrong-key" ? 8 : 0);
        my $earlier_page = $address != $first_address
            && ($variant eq "wrong-key" || $variant eq "false-hit");
        if ($earlier_page) {
            $key=$first_address;
            $candidate=substr($bytes,$key-4096,4096);
            die "different result expected" if $candidate eq $page;
        }
        my $crc=crc32($variant eq "corrupt" ? $page : $candidate);
        my $record="FUMPGC02" . pack("Q<2 V",0x123456789000,$key,$crc) . "\0"x480;
        my $count=$variant eq "hit" || $variant eq "false-hit" ? 0 : 8;
        open(my $disk,"+<:raw",$file) or die $!;
        print {$disk} pack("V4 Q<3",0,1,1,0,0x123456789000,0,$address),
            "\0"x32,pack("V",$count),"\0"x436 or die $!;
        seek($disk,40*512,0) or die $!;
        print {$disk} $candidate or die $!;
        if ($earlier_page || ($variant ne "absent" && $variant ne "false-hit")) {
            if ($format eq "FUMPGC01") {
                seek($disk,48*512,0) or die $!;
                print {$disk} "FUMPGC01",pack("Q< V2",0x123456789000,2,$crc),"\0"x488 or die $!;
            } else {
                seek($disk,86*512,0) or die $!;
                print {$disk} $record,pack("V",crc32($record)) or die $!;
            }
        }
        close($disk) or die $!;
    ' -- "$cache_history" "$disk" "$variant" "$page_cache_address" "${history_recipes[0]}" "$page_cache_format"
    cp "$disk" "$expected"
    status=0
    if "$page_cache_adaptive"; then
        dd if="$cache_history" bs=1 skip="$((page_cache_address-4096))" count=4096 2>/dev/null |
            dd of="$expected" bs=512 seek=88 conv=notrunc 2>/dev/null
        FUMA_A64_GUEST_RUSAGE="$temp/choice.rusage" guest_pages > "$temp/auto.stdout" 2> "$temp/auto.stderr" || status=$?
        /usr/bin/perl -0777 -ne 'die "peak" unless /^\s*([1-9][0-9]*)\s+maximum resident set size$/m; print "$1\n"' "$temp/choice.rusage" >> "$temp/peaks"
    else
        guest_pages > "$temp/auto.stdout" 2> "$temp/auto.stderr" || status=$?
    fi
    if [[ $variant == false-hit ]]; then
        [[ $status == 4 && ! -s "$temp/auto.stdout" ]] || exit 1
        cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/auto.stderr"
    else
        [[ $status == 0 && ! -s "$temp/auto.stderr" ]] || exit 1
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/auto.stdout"
    fi
    if "$page_cache_timing"; then
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -MJSON::PP -e '
            my ($file,$sample,$mode,$destination,$strategy)=@ARGV;
            open(my $disk,"<:raw",$file) or die $!;
            seek($disk,84*512,0) or die $!;
            read($disk,my $receipt,512)==512 or die "length";
            my ($magic,$hz,$start,$end,$ramStart,$ramEnd,$count)=unpack("a8 Q<6",$receipt);
            my $requests=unpack("V",substr($receipt,56,4));
            die "invalid timing receipt" unless $magic eq "FUMPTM01" && $hz>0 &&
                $end>$start && $ramStart>=$end && $ramEnd>=$ramStart &&
                $count==($mode eq "hit" ? 0 : 8) &&
                crc32(substr($receipt,0,508))==unpack("V",substr($receipt,508,4));
            open(my $expected,"+<:raw",$destination) or die $!;
            seek($expected,84*512,0) or die $!;
            print {$expected} $receipt or die $!;
            close($expected) or die $!;
            print JSON::PP->new->canonical->encode({
                sample=>0+$sample, mode=>$mode, frequencyHz=>$hz, firstStart=>$start,
                ($strategy eq $mode ? () : (strategy=>$strategy)),
                ($requests ? (virtioCacheReads=>$requests) : ()),
                firstEnd=>$end, ramStart=>$ramStart, ramEnd=>$ramEnd, computations=>$count
            }),"\n";
        ' -- "$disk" "$sample" "$variant" "$expected" "$strategy" >> "$cache_receipts"
    fi
    cmp "$disk" "$expected"
    if "$page_cache_timing"; then continue; fi
    if "$page_cache_receipt"; then
        count=8
        if [[ $variant == hit ]]; then count=0; fi
        record_cache_result "$variant" "$status" "$count"
    else
    printf "Apple VM: %s — код %s\n" "$variant" "$status"
    fi
done
if "$page_cache_adaptive"; then
    prior=$(tail -3 "$cache_receipts" | jq -ces 'select(length==3 and (map(.frequencyHz)|unique|length)==1)
        | map(select(.strategy!="adaptive")) | sort_by(.strategy) | map(.firstEnd-.firstStart) | select(length==2)')
fi
done
if "$page_cache_adaptive"; then
    jq -es --slurpfile choices "$temp/choices" --slurpfile peaks "$temp/peaks" \
        --arg policy "$(shasum -a 256 < "$policy" | cut -d' ' -f1)" --argjson size "$(wc -c < "$policy")" \
        --arg image "$(shasum -a 256 < "$output/$page_image.Image" | cut -d' ' -f1)" \
        --arg history "$(shasum -a 256 < "$cache_history" | cut -d' ' -f1)" '
        select(length==72 and ($choices|length)==24 and ($peaks|length)==72)
        | {schema:"fum.a64-vz-history-choice.1",historySHA256:$history,imageSHA256:$image,
           policySHA256:$policy,policyBytes:$size,choices:$choices,
           samples:[range(72) as $i | .[$i] + {hostPeakRSS:$peaks[$i]}]}' "$cache_receipts"
    return
fi
if "$page_cache_timing"; then
    page_sha256=$(dd if="$cache_history" bs=1 skip="$((page_cache_address-4096))" count=4096 2>/dev/null |
        shasum -a 256 | cut -d' ' -f1)
    jq -es --arg format "$page_cache_format" --arg pageSHA256 "$page_sha256" --arg imageSHA256 "$(shasum -a 256 < "$output/$page_image.Image" | cut -d' ' -f1)" '
        (if .[0].strategy then select(length==72) | "fum.a64-vz-page-strategies.1"
         else select(length==40) | "fum.a64-vz-page-path-timing.1" end) as $schema
        | {schema:$schema, format:$format, pageSHA256:$pageSHA256, imageSHA256:$imageSHA256, samples:.}
    ' "$cache_receipts"
    return
fi
if ! "$page_cache_receipt"; then
    printf 'Apple VM: попадание без вычисления; отсутствие, чужой адрес и два повреждения привели к восьми вычислениям; ложное попадание отклонено\n'
fi

# Эталон полезной нагрузки и подтверждения от независимого читателя истории.
/usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
    open(my $history,"<:raw",$ARGV[0]) or die $!;
    local $/;
    my $address=$ARGV[2];
    my $page=substr(<$history>,$address-4096,4096);
    open(my $data,">:raw",$ARGV[1]) or die $!;
    print {$data} $page or die $!;
    close($data) or die $!;
    my $record="FUMPGC02" . pack("Q<2 V",0x123456789000,$address,crc32($page)) . "\0"x480;
    print $record,pack("V",crc32($record));
' -- "$cache_history" "$temp/auto-payload" "$page_cache_address" > "$temp/auto-publication"
cp "$temp/auto-seed" "$disk"
for operation in prepare cold publish cached reject; do
    case "$operation" in
        prepare) count=8; publish=2 ;;
        cold) count=8; publish=0 ;;
        publish) count=8; publish=1 ;;
        cached) count=0; publish=0 ;;
        reject) count=0; publish=1 ;;
    esac
    /usr/bin/perl -e '
        my ($address,$count,$publish)=@ARGV;
        print pack("V4 Q<3",0,1,1,0,0x123456789000,0,$address),
            "\0"x32,pack("V2",$count,$publish),"\0"x432;
    ' -- "$page_cache_address" "$count" "$publish" > "$temp/auto-command"
    dd if="$temp/auto-command" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
    cp "$disk" "$expected"
    case "$operation" in
        prepare) dd if="$temp/auto-payload" of="$expected" bs=512 seek=40 conv=notrunc 2>/dev/null ;;
        publish) dd if="$temp/auto-publication" of="$expected" bs=512 seek=86 conv=notrunc 2>/dev/null ;;
    esac
    status=0
    guest_pages > "$temp/auto.stdout" 2> "$temp/auto.stderr" || status=$?
    if [[ $operation == reject ]]; then
        [[ $status == 4 && ! -s "$temp/auto.stdout" ]] || exit 1
        cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/auto.stderr"
    else
        [[ $status == 0 && ! -s "$temp/auto.stderr" ]] || exit 1
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/auto.stdout"
    fi
    cmp "$disk" "$expected"
    record_cache_result "$operation" "$status" "$count"
done
# После контрольного отказа на диске должна остаться ранее опубликованная страница.
dd if="$disk" of="$temp/auto-verified-page" bs=512 skip=40 count=8 2>/dev/null
cmp "$temp/auto-verified-page" "$temp/auto-payload" || exit 1
cp "$temp/auto-verified-page" "$output/vz-page-$page_cache_address.bin"
if "$page_cache_extend"; then
    source "$source_dir/продолжить-страницу.sh.inc"
fi
if "$page_cache_receipt"; then
    jq -es --argjson address "$page_cache_address" --arg imageSHA256 "$(shasum -a 256 < "$output/$page_image.Image" | cut -d' ' -f1)" '
        {"схема":"fum.a64-vz-page-cache.1","адресСтраницы":"0x0000123456789000",
         "адресРезультата":$address,"образSHA256":$imageSHA256,"случаи":.}' "$cache_receipts"
else
    printf 'Apple VM: незавершённая публикация потребовала пересчёта; после подтверждения — подкачка без вычислений; повторная публикация отклонена\n'
fi
