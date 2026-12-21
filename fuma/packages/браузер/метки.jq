# Для каждой метки сохраняем имя и текст до следующей метки.
def blocks:
join("\n") as $s |
[$s | match("<!--|-->|</?[A-Za-z][A-Za-z0-9:-]*(?=[\\s/>])(?:[^<>\"']|\"[^\"]*\"|'[^']*')*>|<";"g")] as $m |
range(0; $m|length; 64) as $start |
[range($start; ([$start+65, ($m|length)] | min)) as $i |
 $m[$i] as $t |
 [($t.string | if test("^</?[A-Za-z]") then
      .[1:] | match("^/?[A-Za-z][A-Za-z0-9:-]*").string | ascii_downcase
    else . end),
  $s[$t.offset+$t.length:($m[$i+1].offset // ($s|length))]]];
if $ARGS.named.series then
    if type == "array" and length > 0 and length <= 1024 and
        all(.[]; type == "array" and all(.[]; type == "string")) then
        length, (.[] | blocks, null), (if $ARGS.named.series == "session" then true else empty end)
    else error("Ожидалось от 1 до 1024 документов из строк") end
else blocks end
