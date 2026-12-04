def sil_name:
  split("::SYNTHESIZED::")[0] | sub("^s:"; "$s") | sub("cfc$"; "cfC");

if length == 0 or all(.[]; .module.name != "Swift") or
   any(.[]; .module.platform.architecture != "aarch64" or .module.platform.operatingSystem.name != "linux")
then error("Нужны графы Swift Linux ARM64") else . end |
(reduce (.[].symbols[].identifier.precise | sil_name) as $id ({}; .[$id]=true)) as $ids |
($plan[0]."ключи" | to_entries | map(select(.value|length>1))) as $keys |
($keys | map(.key)) as $order |
if ($plan|length) != 1 or ($apple|length) != 1 or ($linux|length) != 1 or ($order|length) == 0 or
   $apple[0]."схема" != "fum.выбор-перегрузок-Swift.1" or $apple[0]."цель" != "arm64-apple-macos27.3" or
   $linux[0]."схема" != "fum.выбор-перегрузок-Swift-Linux.1" or
   $apple[0]."проверено" != ($order|length) or $linux[0]."проверено" != ($order|length) or
   $apple[0]."сопоставлениеSHA256" != $planSHA or
   $linux[0]."сопоставлениеSHA256" != $planSHA or $linux[0]."пробыSHA256" != $probesSHA or
   $linux[0]."цель" != "aarch64-unknown-linux-gnu" or
   ($apple[0]."выбор" | map(."ключ")) != $order or ($linux[0]."выбор" | map(."ключ")) != $order
then error("Разошлись сопоставления, пробы или порядок ключей") else . end |
[$keys | to_entries[] | .key as $i | .value as $key |
 ($apple[0]."выбор"[$i].sil) as $old | ($linux[0]."выбор"[$i].sil) as $new |
 [$key.value[] | select(sil_name==$new)] as $match |
 if ($match|length) != 1 or ($ids[$new] | not) or
    [$key.value[] | select(sil_name==$old)] != [$apple[0]."выбор"[$i]."кандидат"]
 then error("Не подтверждён кандидат " + $key.key)
 else {"ключ":$key.key, apple:$old, linux:$new} end] as $rows |
{"схема":"fum.различия-выбора-перегрузок-Swift.1",
 "проверено":($rows|length),
 "совпало":([$rows[]|select(.apple==.linux)]|length),
 "различия":[$rows[]|select(.apple!=.linux)]}
