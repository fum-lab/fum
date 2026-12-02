set -euo pipefail
src=Приложения/FUMA/Привязки/arm64-apple-macos27.3
dst=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
for n in 792 793 794 795 796;do
 {
 echo '#if compiler(>=6.4) && canImport(AccessoryAccess)'
 sed '/^extension КаталогAPI/i\
@available(macOS 27.3, *)\
' "$src/модуль-$n.swift"
 echo '#endif'
 } >"$dst/VZ$n.swift"
done
{
 echo 'import Virtualization'
 echo 'extension КаталогAPI {'
 echo '    mutating func основаVZ() {'
 grep -E 'добавить.*\("Virtualization\.VZ(VirtualMachine\.(init\(configuration:|isSupported\(|(start|stop)\(VZVirtualMachine\))|VirtualMachineConfiguration.validate\()' "$src/модуль-792.swift"
 echo '    }'
 echo '}'
} >"$dst/VZОснова.swift"
