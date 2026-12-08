def functionBody($name):
    [scan("(?m)^function " + $name + " \\([^\\n]*\\) = \\{\\n(?<body>[\\s\\S]*?)\\n\\}")
      | .[0]]
    | if length == 1 then .[0] else error("Ожидалось одно определение Sail: " + $name) end;

def simdDecodeClauses($prefix):
    ([scan("(?m)^function clause __DecodeA64_DataProcFPSIMD \\(\\(pc, \\(\\[([^\\]]+)\\][^\\n]*\\n([\\s\\S]*?)\\n\\}")
      | select(.[1]|contains($prefix))
      | {mask:(.[0]|split(", ")|map({"bitzero":"0","bitone":"1","_":"x"}[.])|join("")),
         decoder:(.[1]|capture("(?<name>decode_[a-z0-9_]+"+$prefix+"[a-z0-9_]+)\\(").name)}]);
