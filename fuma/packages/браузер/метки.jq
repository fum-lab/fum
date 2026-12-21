# Для каждой метки сохраняем имя и текст до следующей метки.
join("\n") as $s |
[$s | match("<!--|-->|</?[A-Za-z][A-Za-z0-9:-]*(?=[\\s/>])(?:[^<>\"']|\"[^\"]*\"|'[^']*')*>|<";"g")] as $m |
range(0; $m|length; 64) as $start |
[range($start; ([$start+65, ($m|length)] | min)) as $i |
 $m[$i] as $t |
 [($t.string | if test("^</?[A-Za-z]") then
      .[1:] | match("^/?[A-Za-z][A-Za-z0-9:-]*").string | ascii_downcase
    else . end),
  $s[$t.offset+$t.length:($m[$i+1].offset // ($s|length))]]]
