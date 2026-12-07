def functionBody($name):
    [scan("(?m)^function " + $name + " \\([^\\n]*\\) = \\{\\n(?<body>[\\s\\S]*?)\\n\\}")
      | .[0]]
    | if length == 1 then .[0] else error("Ожидалось одно определение Sail: " + $name) end;
