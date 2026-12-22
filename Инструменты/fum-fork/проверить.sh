#!/bin/bash
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd -P)
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
export PATH="$tmp:$PATH" LOG="$tmp/запросы" XDG_STATE_HOME="$tmp"
cat > "$tmp/gh" <<'STUB'
#!/bin/bash
echo "$*" >> "$LOG"
case "$*" in
    *POST*) [[ $MODE != lost ]] || exit 1; echo '{}' ;;
    *repos/example/demo*) echo '{"id":7,"full_name":"example/demo","visibility":"public","fork":false}' ;;
    *repos/fum-lab/demo*)
        if [[ $MODE == outage ]]; then echo 'HTTP/2 503'; exit 1; fi
        if [[ $MODE != exists && $MODE != conflict ]] && ! grep -q POST "$LOG"; then
            echo 'HTTP/2 404'; exit 1
        fi
        echo 'HTTP/2 200'
        echo
        id=7
        if [[ $MODE == conflict ]]; then id=8; fi
        echo '{"id":9,"full_name":"fum-lab/demo","visibility":"public","fork":true,"parent":{"full_name":"example/demo","id":'"$id"'}}' ;;
    *) exit 2 ;;
esac
STUB
chmod +x "$tmp/gh"
run() { MODE=$1 "$dir/fum-fork" example/demo --создать; }
reject() { if run "$1"; then exit 1; fi; }
run exists
reject conflict
reject outage
! grep -q POST "$LOG" || exit 1
run new
run exists
[[ $(grep -c POST "$LOG") == 1 ]]
: > "$LOG"
reject lost
[[ $(grep -c POST "$LOG") == 1 ]]
: > "$LOG"
reject lost
! grep -q POST "$LOG" || exit 1
echo 'PASS fum-fork'
