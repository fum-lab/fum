def binary:
  sub("^'";"") | sub("'$";"") | explode | reduce .[] as $bit (0; . * 2 + ($bit - 48));
def rawWord($read; $target):
  .encodings
  | (if $read then 3575644160 else 3573547008 end) + $target
    + (.op0.value|binary)*524288 + (.op1.value|binary)*65536
    + (.CRn.value|binary)*4096 + (.CRm.value|binary)*256 + (.op2.value|binary)*32;
def hexWord:
    . as $word | [range(7;-1;-1) as $i |
      (($word / pow(16;$i) | floor) % 16) as $n | "0123456789abcdef"[$n:$n+1]] | join("");
