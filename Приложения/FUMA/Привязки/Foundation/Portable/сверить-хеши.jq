[.[] | select(.id == "hash-first" or .id == "hash-second")] as $hashes |
if ($hashes | map(.id)) != ["hash-first", "hash-second"] or
   any($hashes[]; (.["результат"] | type) != "string") or
   any($hashes[]; (.["результат"] | test("^-?[0-9]+$") | not)) or
   $hashes[0]["результат"] != $hashes[1]["результат"]
then error("Хеши равных значений внутри процесса расходятся")
else
  .[] | del(.["процесс"]) |
  if .id == "hash-first" or .id == "hash-second"
  then .["результат"] = ("хеш-внутри-процесса" | tojson)
  else . end
end
