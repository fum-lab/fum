def field:
    if test("^[A-Za-z0-9-]+:") and (test("[\u0000-\u0008\u000a-\u001f\u007f]")|not) then
        index(":") as $i |
        [(.[:$i]|ascii_downcase),
         (.[$i+1:]|gsub("^[ \t]+|[ \t]+$";"")|sub("^0+(?=[0-9])";""))]
    else ["",""] end;
index("\r\n\r\n") as $i | select($i != null) |
(.[:$i] | split("\r\n")) as $head | .[$i+4:] as $body |
[$head[0], ($body|split("\n")), utf8bytelength,
 ($head[1:] | map(field)), ($body|utf8bytelength)]
