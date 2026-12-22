bundle=fum.app.sheet.simulator
name=FUMA
opt=-Onone
case "$1" in
    default) ;;
    release) opt=-O ;;
    test) bundle+=.test; name="FUMA Test" ;;
    *) exit 64 ;;
esac
