{id:"empty", "операция":"FoundationEssentials.Data.init()", "аргументы":{"сохранить":"empty"}, "результат":"\"@empty\""},
(
  ({id:"empty", input:"@empty", count:"0", empty:"true"},
   {id:"bytes", input:"\"AP+A\"", count:"3", empty:"false"}) as $sample |
  ({key:"count", result:$sample.count}, {key:"endIndex", result:$sample.count},
   {key:"startIndex", result:"0"}, {key:"isEmpty", result:$sample.empty}) |
  {id:($sample.id+"-"+.key), "операция":("FoundationEssentials.Data."+.key+"(Data)"),
   "аргументы":{"1":$sample.input}, "результат":.result}
)
,
((
  {id:"append-data", operation:"FoundationEssentials.Data.append(Data,Data) mutating", args:{"1":"@empty","2":"\"AP+A\""}, result:"null"},
  {id:"append-array", operation:"FoundationEssentials.Data.append(Data,[UInt8]) mutating", args:{"1":"@empty","2":"[1,0]"}, result:"null"},
  {id:"bytes-added", operation:"Foundation.Data.base64EncodedString(Data)", args:{"1":"@empty"}, result:"\"AP+AAQA=\""},
  {id:"bad-byte", operation:"FoundationEssentials.Data.append(Data,[UInt8]) mutating", args:{"1":"@empty","2":"[256]"}, error:"неверные-аргументы"},
  {id:"bytes-after-error", operation:"Foundation.Data.base64EncodedString(Data)", args:{"1":"@empty"}, result:"\"AP+AAQA=\""},
  {id:"reverse", operation:"FoundationEssentials.Data.reverse(Data) mutating", args:{"1":"@empty"}, result:"null"},
  {id:"bytes-reversed", operation:"Foundation.Data.base64EncodedString(Data)", args:{"1":"@empty"}, result:"\"AAGA/wA=\""},
  {id:"sort", operation:"FoundationEssentials.Data.sort(Data) mutating", args:{"1":"@empty"}, result:"null"},
  {id:"bytes-sorted", operation:"Foundation.Data.base64EncodedString(Data)", args:{"1":"@empty"}, result:"\"AAABgP8=\""},
  {id:"remove-all", operation:"FoundationEssentials.Data.removeAll(Data,Bool) mutating", args:{"1":"@empty","2":"false"}, result:"null"},
  {id:"bytes-removed", operation:"Foundation.Data.base64EncodedString(Data)", args:{"1":"@empty"}, result:"\"\""}
) | . as $row |
{id:$row.id, "операция":$row.operation, "аргументы":$row.args} +
  (if $row | has("error") then {"ошибка":$row.error} else {"результат":$row.result} end))
