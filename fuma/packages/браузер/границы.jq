def chunks: . as $s | [range(0;length;4096) as $i | $s[$i:$i+4096]];
"\r\n\r\n" as $separator | split($separator) | select(length>1) |
(.[0]|split("\r\n")) as $head | (.[1:]|join($separator)) as $body |
[$head[0], [[(.[0]+$separator|chunks)], ($body|split("\n")|map(chunks))],
 $head[1:]]
