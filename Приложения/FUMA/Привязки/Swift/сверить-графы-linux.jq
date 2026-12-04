# Входные файлы — граф Swift и графы модулей с его дополнениями в Linux.
# Наличие точного идентификатора сверяется отдельно от допуска компилятором.
if length == 0 or all(.[]; .module.name != "Swift") or
   any(.[]; .module.platform.architecture != "aarch64" or .module.platform.operatingSystem.name != "linux")
then error("Нужны графы Swift Linux ARM64") else . end |
(reduce (.[].symbols[].identifier.precise) as $id ({}; .[$id] = true)) as $ids |
($plan[0]."ключи" | to_entries) as $methods |
($proof[0]."выбор") as $chosen |
{
  "схема":"fum.сверка-графов-Swift-Linux.1",
  "графы":map({"модуль":.module.name,"символов":(.symbols | length)}),
  "уникальныхИдентификаторов":($ids | length),
  "ключейМетодовApple":($methods | length),
  "сТочнымИдентификатором":([$methods[] | select(any(.value[]; $ids[.]))] | length),
  "отказыТипизацииСредиМетодов":([$methods[] | select($rejected[0][.key] != null)] | length),
  "типизируютсяБезТочногоИдентификатора":[
    $methods[] | select((any(.value[]; $ids[.]) | not) and $rejected[0][.key] == null) | .key
  ],
  "выборAppleСредиНеоднозначных":($chosen | length),
  "сТемЖеИдентификаторомВыбораВГрафах":([$chosen[] | select($ids[."кандидат"])] | length)
}
