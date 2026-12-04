set -euo pipefail
inc=ядро/arch/arm64/include/generated
awk -f таблица.awk ядро/System.map "$inc/uapi/asm/unistd_64.h" "$inc/asm/syscall_table_64.h" > вызовы.tsv
test "$(grep -c 'bound$' вызовы.tsv)" = 6
