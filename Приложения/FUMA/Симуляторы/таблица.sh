set -euo pipefail
inc=ядро/arch/arm64/include/generated
awk -f таблица.awk ядро/System.map "$inc/uapi/asm/unistd_64.h" "$inc/asm/syscall_table_64.h" > вызовы.tsv
test "$(grep -c 'bound$' вызовы.tsv)" = 6
{
  echo '// @generated таблица.sh | Правьте таблицу вызовов или сценарий генерации.'
  echo 'import Glibc'
  echo 'extension КаталогAPI {'
  echo '    mutating func подключитьLinux() {'
  while read -r id name symbol status binding;do
    test "$binding" = bound || continue
    expr="{ Int(Glibc.$name()) } as @Sendable () -> Int"
    echo "        добавить(\"Glibc.$name()\", \"Int\", \"$expr\", $expr)"
  done < вызовы.tsv
  echo '    }'
  echo '}'
} > ЯдроAPI.swift
