def operations:
  if type == "array" then .[] | operations
  elif type == "object" and (.["операция"] | type == "string") then .["операция"]
  else error("Ожидался запрос FUMA или массив запросов")
  end;

[
  "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws",
  "FUMA.Set.fromArray([URLResourceKey])",
  "FUMA.URLError.Code.fromKnownRawValue(Int) throws",
  "освободить-значение"
] as $support
| $manifest[0]["ключи"] as $selected
| [$exclusions[] | keys_unsorted[]] as $excluded
| ([inputs | operations] | unique) as $requested
| ($selected - $requested) as $untested
| ($requested - $selected - $support) as $unknown
| ($selected - ($selected - $excluded) | unique) as $includedExclusions
| if ($selected | length) != ($selected | unique | length) then error("Дублирование ключей выпуска")
  elif ($excluded | length) != ($excluded | unique | length) then error("Дублирование исключений")
  elif ([$untested, $unknown, $includedExclusions] | any(length > 0)) then
    error({untested: $untested, unknown: $unknown, includedExclusions: $includedExclusions} | tojson)
  else {"ключей": ($selected | length), "служебных": ($requested - $selected | length)}
  end
