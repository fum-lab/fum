index("\r\n\r\n") as $i | select($i != null) |
(.[:$i] | split("\r\n")) as $head | .[$i+4:] as $body |
($head[1:] | map(ascii_downcase)) as $headers |
[$head[0], ($body|split("\n")), utf8bytelength,
 ($headers|map(select((test("^[a-z0-9-]+:")|not) or test("[\r\n]")))|length),
 ($headers|map(select(startswith("transfer-encoding:")))|length),
 ($headers|map(select(startswith("content-encoding:")))|length),
 ($headers|map(select(startswith("content-length:")) |
    sub("^content-length: *";"") | sub("^0+(?=[0-9])";""))),
 ($body|utf8bytelength)]
