set -euo pipefail
src=Приложения/FUMA/Привязки/arm64-apple-macos27.3
dst=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
tool=${1:-.build/release/фум-привязки}
part() {
    if [[ -f "$src/библиотека.tsv" ]]; then
        "$tool" --проверить-библиотеку-sdk "$src" "модуль-$1.swift"
    else
        cat "$src/модуль-$1.swift"
    fi
}
publish() {
    if [[ -e $1 ]]; then cmp "$1" -; else (set -C; cat >"$1"); fi
}
for n in 792 793 794 795 796;do
 code=$(part "$n")
 if [[ $n == 792 ]]; then first=$code; fi
 {
 echo '// @generated привязки-VZ.sh | Правьте выпуск SDK или сценарий генерации.'
 echo '#if compiler(>=6.4) && canImport(AccessoryAccess)'
 sed '1{/^\/\/ @generated /d;}
/^extension КаталогAPI/i\
@available(macOS 27.3, *)\
' <<<"$code"
 echo '#endif'
 } | publish "$dst/VZ$n.swift"
done
{
 echo '// @generated привязки-VZ.sh | Правьте выпуск SDK или сценарий генерации.'
 echo 'import Virtualization'
 echo 'extension КаталогAPI {'
 echo '    mutating func основаVZ() {'
 grep -E 'добавить.*\("Virtualization\.VZ(VirtualMachine\.(init\(configuration:|isSupported\(|(start|stop)\(VZVirtualMachine\))|VirtualMachineConfiguration.validate\()' <<<"$first"
 echo '    }'
 echo '}'
} | publish "$dst/VZОснова.swift"
