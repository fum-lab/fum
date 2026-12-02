set -euo pipefail
src=Приложения/FUMA/Привязки/arm64-apple-macos27.3
dst=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
for n in 792 793 794 795 796;do
 {
 echo '// @generated привязки-VZ.sh | Правьте выпуск SDK или сценарий генерации.'
 echo '#if compiler(>=6.4) && canImport(AccessoryAccess)'
 sed '1{/^\/\/ @generated /d;}
/^extension КаталогAPI/i\
@available(macOS 27.3, *)\
' "$src/модуль-$n.swift"
 echo '#endif'
 } >"$dst/VZ$n.swift"
done
{
 echo '// @generated привязки-VZ.sh | Правьте выпуск SDK или сценарий генерации.'
 echo 'import Virtualization'
 echo 'extension КаталогAPI {'
 echo '    mutating func основаVZ() {'
 grep -E 'добавить.*\("Virtualization\.VZ(VirtualMachine\.(init\(configuration:|isSupported\(|(start|stop)\(VZVirtualMachine\))|VirtualMachineConfiguration.validate\()' "$src/модуль-792.swift"
 echo '    }'
 echo '}'
} >"$dst/VZОснова.swift"
