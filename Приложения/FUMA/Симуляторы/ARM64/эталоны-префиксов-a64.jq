def test_case($bytes; $declared; $extent; $capacity; $expected):
    "    .quad \($extent), \($declared), \($capacity), \($expected | if . == null then -1 else length end)",
    "    .quad \($bytes | length)",
    ("    .byte \($bytes | map(tostring) | join(", "))" | select($bytes | length > 0)),
    "    .zero \(72 - ($bytes | length))",
    (if $expected != null and ($expected | length > 0) then "    .quad \($expected | map(tostring) | join(", "))" else empty end),
    "    .zero \(8 * (65 - ($expected // [] | length)))";

test_case([7,0,9]; 3; 11; 65; if $identity then [0,7,7,16] else [0,1,2,3] end),
test_case([]; 0; 8; 1; [0]),
test_case([range(64) | 255]; 64; 72; 65; [range(65) * (if $identity then 255 else 1 end)]),
test_case([range(65) | 255]; 65; 73; 65; []),
test_case([7,0,9]; 2; 11; 0; []),
test_case([7,0,9]; -1; 11; 0; []),
test_case([7,0,9]; 3; 10; 65; null),
test_case([7,0,9]; 3; 11; 3; null)
