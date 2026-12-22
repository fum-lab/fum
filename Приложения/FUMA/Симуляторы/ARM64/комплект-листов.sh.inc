if [[ -n ${FUMA_SHEETS:-} ]]; then
    [[ $FUMA_SHEETS == /* ]]
    cp "$FUMA_SHEETS"/{graph.c,drag.c,0.ppm,1.ppm,2.ppm,комплект.sha256} .
    shasum -a 256 -c комплект.sha256 >&2
else
    bash "$here/собрать-листы.sh" "$PWD"
fi
