# null означает неизвестное условие. Доступность исполнения проверяется отдельно.
def conjunction($a; $b):
  if $a == false or $b == false then false
  elif $a == true and $b == true then true
  else null end;

def disjunction($a; $b):
  if $a == true or $b == true then true
  elif $a == false and $b == false then false
  else null end;

def evaluate($features):
  if ._type == "AST.Bool" and (.value | type) == "boolean" then .value
  elif ._type == "AST.Function" and .name == "IsFeatureImplemented" and .parameters == []
       and (.arguments | length) == 1 and .arguments[0]._type == "AST.Identifier" then
    $features[.arguments[0].value]
  elif ._type == "AST.UnaryOp" and .op == "!" then
    (.expr | evaluate($features)) as $value |
    if $value == null then null else $value | not end
  elif ._type == "AST.BinaryOp" and (.op == "&&" or .op == "||") then
    (.left | evaluate($features)) as $left |
    (.right | evaluate($features)) as $right |
    if .op == "&&" then conjunction($left; $right)
    else disjunction($left; $right) end
  else null end;

if ."схема" != "fum.a64-form-inventory.1" or ($profile | length) != 1
   or $profile[0]."схема" != "fum.arm64-register-profile.1"
   or ($profile[0]."источник" != ."источник") then
  error("Неизвестный каталог форм или профиль регистров")
else
  [$profile[0]."регистры".ID_AA64ISAR0_EL1."поля"[]? |
    select(."имя" == "CRC32") | ."части"] as $crc32 |
  (if $crc32 == [[{"смещение":16,"ширина":4,"биты":"0001"}]] then true
   elif $crc32 == [[{"смещение":16,"ширина":4,"биты":"0000"}]] then false
   else null end) as $crc32Available |
  {FEAT_CRC32: $crc32Available} as $features |
  {
    "схема": "fum.a64-form-conditions.1",
    "источник": ."источник",
    "признаки": $features,
    "формы": [."формы"[] | {
      "путь": ."путь",
      "тип": ."тип",
      "условие": (reduce ."условия"[]."условие" as $condition
        (true; conjunction(.; ($condition | evaluate($features)))))
    }]
  }
end
