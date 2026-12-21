select(utf8bytelength <= 65536) |
index("\r\n\r\n") as $i | select($i != null) |
(.[:$i] | split("\r\n")) as $head | .[$i+4:] as $body |
($head[1:] | map(ascii_downcase)) as $headers |
select(all($headers[]; test("^[a-z0-9-]+:") and (test("^(transfer-encoding|content-encoding):")|not))) |
($headers|map(select(startswith("content-length:")))) as $length |
select($length==[] or ($length|length==1 and (.[0]|test("^content-length: *[0-9]+$")) and
    ((.[0]|split(":")[1]|tonumber)==($body|utf8bytelength)))) |
[$head[0],($body|split("\n"))]
