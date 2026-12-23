def chunks: . as $s | [range(0;length;4096) as $i | $s[$i:$i+4096]];
def line:
    if endswith("\r") then [(rtrimstr("\r")|chunks), "\r"]
    else [chunks, ""] end;
split("\n") | [(.[0:-1] | map(line)), ((.[-1] // "") | chunks)]
