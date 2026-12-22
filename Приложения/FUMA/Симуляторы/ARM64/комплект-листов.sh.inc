if [[ -n ${FUMA_SHEETS:-} ]]; then
    [[ $FUMA_SHEETS == /* ]]
    source "$here/состав-листов.sh.inc"
    for leaf in "${sheet_files[@]}" комплект.sha256; do
        [[ -f "$FUMA_SHEETS/$leaf" && ! -L "$FUMA_SHEETS/$leaf" ]] || {
            echo "Неполный комплект листов FUMOS. Требуется $leaf" >&2
            exit 1
        }
        cp "$FUMA_SHEETS/$leaf" .
    done
    sheet_manifest | cmp -s - комплект.sha256 || { echo "Состав листов FUMOS изменён" >&2; exit 1; }
    check_sheet_sources "$here" inputs.sha256
    if [[ -n ${FUMA_CANVAS_DIR:-} ]]; then check_sheet_images "$here" картины.sha256; fi
else
    bash "$here/собрать-листы.sh" "$PWD"
fi
