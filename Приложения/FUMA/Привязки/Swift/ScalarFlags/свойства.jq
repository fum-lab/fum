def callAPI($id; $key; $args; $result):
  if $mode=="входы" then {id:$id,"операция":$key,"аргументы":$args}
  elif $mode=="ожидания" then {id:$id,"результат":($result|tojson)}
  else error("Неизвестный режим") end;

# Первый скаляр обладает свойством, второй служит контрпримером.
def pairs: {
  isBidiControl:["200E","200D"], isCaseIgnorable:["0301","0041"],
  isDeprecated:["0149","0148"], isDiacritic:["0301","200D"],
  isEmoji:["1F600","0041"], isEmojiModifier:["1F3FB","1F3FA"],
  isEmojiModifierBase:["1F44D","1F600"], isEmojiPresentation:["1F600","2764"],
  isFullCompositionExclusion:["0340","0300"], isGraphemeBase:["4E00","0301"],
  isGraphemeExtend:["0301","0041"], isIDSBinaryOperator:["2FF0","2FF2"],
  isIDSTrinaryOperator:["2FF2","2FF0"], isIdeographic:["3007","0041"],
  isJoinControl:["200D","200E"], isLogicalOrderException:["0E40","0E01"],
  isMath:["2211","0041"], isNoncharacterCodePoint:["10FFFF","10FFFD"],
  isPatternSyntax:["002B","005F"], isQuotationMark:["201C","0041"],
  isRadical:["2F00","4E00"], isSentenceTerminal:["3002","002C"],
  isTerminalPunctuation:["002C","0041"], isUnifiedIdeograph:["20000","3007"],
  isVariationSelector:["E0100","E01F0"]
};

def number:
  if test("^[0-9A-F]{4,6}$") then
    reduce (split("")[]) as $d (0; . * 16 + ("0123456789ABCDEF"|index($d)))
  else error("Неверная запись скаляра") end;

def release($name): callAPI($name+"r"; "освободить-значение"; {"имя":$name}; true);
def view($id; $scalar; $encoding; $width):
  ($id+$encoding) as $v |
  ("Unicode.Scalar."+($encoding|ascii_upcase)+"View") as $type |
  callAPI($v; "Swift.Unicode.Scalar."+$encoding+"(Unicode.Scalar)";
    {"1":$scalar,"сохранить":$v}; "@"+$v),
  ({count:$width, startIndex:0, endIndex:$width, isEmpty:false, underestimatedCount:$width} |
    to_entries[] | callAPI($v+"."+.key; "Swift."+$type+"."+.key+"("+$type+")"; {"1":("@"+$v)}; .value)),
  release($v);

pairs | to_entries[] | .key as $flag | .value | to_entries[] |
(.value|number) as $n | (.key==0) as $expected |
($flag+"_"+.value) as $id | ("s"+$id) as $s | ("p"+$id) as $p |
("@!"+$s) as $scalar |
callAPI($s; "Swift.Unicode.Scalar.init(UInt32)"; {"1":($n|tostring),"сохранить":$s}; "@"+$s),
callAPI($p; "Swift.Unicode.Scalar.properties(Unicode.Scalar)"; {"1":$scalar,"сохранить":$p}; "@"+$p),
callAPI($id; "Swift.Unicode.Scalar.Properties."+$flag+"(Unicode.Scalar.Properties)"; {"1":("@"+$p)}; $expected),
view($id; $scalar; "utf8"; if $n<128 then 1 elif $n<2048 then 2 elif $n<65536 then 3 else 4 end),
view($id; $scalar; "utf16"; if $n<65536 then 1 else 2 end),
release($p), release($s)
