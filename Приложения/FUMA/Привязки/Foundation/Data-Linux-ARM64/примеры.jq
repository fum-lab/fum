{id:"empty", "операция":"FoundationEssentials.Data.init()", "аргументы":{"сохранить":"empty"}, "результат":"\"@empty\""},
(
  ({id:"empty", input:"@empty", count:"0", empty:"true"},
   {id:"bytes", input:"\"AP+A\"", count:"3", empty:"false"}) as $sample |
  ({key:"count", result:$sample.count}, {key:"endIndex", result:$sample.count},
   {key:"startIndex", result:"0"}, {key:"isEmpty", result:$sample.empty}) |
  {id:($sample.id+"-"+.key), "операция":("FoundationEssentials.Data."+.key+"(Data)"),
   "аргументы":{"1":$sample.input}, "результат":.result}
)
