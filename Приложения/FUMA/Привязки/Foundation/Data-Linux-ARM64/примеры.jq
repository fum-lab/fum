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
,
(
  ({id:"subscript-first", key:"subscript(Data,Data.Index)", i:"0", result:"0"},
   {id:"subscript-last", key:"subscript(Data,Data.Index)", i:"2", result:"128"},
   {id:"subscript-end", key:"subscript(Data,Data.Index)", i:"3"},
   {id:"subscript-negative", key:"subscript(Data,Data.Index)", i:"-1"},
   {id:"subscript-empty", key:"subscript(Data,Data.Index)", i:"0", data:"\"\""},
   {id:"after-last", key:"index(Data,after:Data.Index)", i:"2", result:"3"},
   {id:"after-end", key:"index(Data,after:Data.Index)", i:"3"},
   {id:"after-negative", key:"index(Data,after:Data.Index)", i:"-1"},
   {id:"before-end", key:"index(Data,before:Data.Index)", i:"3", result:"2"},
   {id:"before-start", key:"index(Data,before:Data.Index)", i:"0"},
   {id:"before-outside", key:"index(Data,before:Data.Index)", i:"4"}) |
  {id, "операция":("FoundationEssentials.Data."+.key),
   "аргументы":{"1":(.data // "\"AP+A\""),"2":.i}} +
  (if has("result") then {"результат":.result}
   else {"ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":34}} end)
)
,
(
  ({id:"bytes-equal", op:"==", other:"\"AP+A\"", result:"true"},
   {id:"bytes-not-unequal", op:"!=", other:"\"AP+A\"", result:"false"},
   {id:"bytes-different", op:"==", other:"\"AP+B\"", result:"false"},
   {id:"bytes-unequal", op:"!=", other:"\"AP+B\"", result:"true"},
   {id:"bytes-different-length", op:"==", other:"\"AP8=\"", result:"false"}) |
  {id, "операция":("FoundationEssentials.Data."+.op+"(Data,Data)"),
   "аргументы":{"1":"\"AP+A\"","2":.other}, "результат":.result}
),
(
  ({id:"underestimated-empty", input:"\"\"", result:"0"},
   {id:"underestimated-bytes", input:"\"AP+A\"", result:"3"}) |
  {id, "операция":"FoundationEssentials.Data.underestimatedCount(Data)",
   "аргументы":{"1":.input}, "результат":.result}
)
,
(
  ({id:"trim-init", key:"init()", args:{"сохранить":"trim"}, result:"\"@trim\""},
   {id:"trim-load", key:"append(Data,[UInt8]) mutating", args:{"1":"@trim","2":"[0,255,128]"}, result:"null"},
   {id:"trim-first-overflow", key:"removeFirst(Data,Int) mutating", args:{"1":"@trim","2":"4"}},
   {id:"trim-last-negative", key:"removeLast(Data,Int) mutating", args:{"1":"@trim","2":"-1"}},
   {id:"trim-after-refusals", key:"count(Data)", args:{"1":"@trim"}, result:"3"},
   {id:"trim-first", key:"removeFirst(Data,Int) mutating", args:{"1":"@trim","2":"1"}, result:"null"},
   {id:"trim-start", key:"startIndex(Data)", args:{"1":"@trim"}, result:"1"},
   {id:"trim-before-start", key:"subscript(Data,Data.Index)", args:{"1":"@trim","2":"0"}},
   {id:"trim-byte", key:"subscript(Data,Data.Index)", args:{"1":"@trim","2":"1"}, result:"255"},
   {id:"trim-last", key:"removeLast(Data,Int) mutating", args:{"1":"@trim","2":"1"}, result:"null"},
   {id:"trim-last-overflow", key:"removeLast(Data,Int) mutating", args:{"1":"@trim","2":"2"}},
   {id:"trim-survivor", key:"subscript(Data,Data.Index)", args:{"1":"@trim","2":"1"}, result:"255"},
   {id:"trim-all", key:"removeFirst(Data,Int) mutating", args:{"1":"@trim","2":"1"}, result:"null"},
   {id:"trim-zero", key:"removeLast(Data,Int) mutating", args:{"1":"@trim","2":"0"}, result:"null"},
   {id:"trim-empty", key:"isEmpty(Data)", args:{"1":"@trim"}, result:"true"}) |
  {id, "операция":("FoundationEssentials.Data."+.key), "аргументы":.args} +
  (if has("result") then {"результат":.result}
   else {"ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":34}} end)
)
,
(
  ({id:"iter-data", key:"init()", args:{"сохранить":"iter-data"}, result:"\"@iter-data\""},
   {id:"iter-load", key:"append(Data,[UInt8]) mutating", args:{"1":"@iter-data","2":"[0,255,128]"}, result:"null"},
   {id:"iter-new", key:"makeIterator(Data)", args:{"1":"@iter-data","сохранить":"iter"}, result:"\"@iter\""},
   {id:"iter-remove-byte", key:"removeFirst(Data,Int) mutating", args:{"1":"@iter-data","2":"1"}, result:"null"},
   {id:"iter-first", key:"Iterator.next(Data.Iterator) mutating", args:{"1":"@iter"}, result:"0"},
   {id:"iter-second", key:"Iterator.next(Data.Iterator) mutating", args:{"1":"@iter"}, result:"255"},
   {id:"iter-third", key:"Iterator.next(Data.Iterator) mutating", args:{"1":"@iter"}, result:"128"},
   {id:"iter-end", key:"Iterator.next(Data.Iterator) mutating", args:{"1":"@iter"}, result:"null"},
   {id:"iter-still-end", key:"Iterator.next(Data.Iterator) mutating", args:{"1":"@iter"}, result:"null"},
   {id:"iter-trimmed", key:"makeIterator(Data)", args:{"1":"@iter-data","сохранить":"iter-trimmed"}, result:"\"@iter-trimmed\""},
   {id:"iter-trimmed-first", key:"Iterator.next(Data.Iterator) mutating", args:{"1":"@iter-trimmed"}, result:"255"},
   {id:"iter-empty", key:"makeIterator(Data)", args:{"1":"\"\"","сохранить":"iter-empty"}, result:"\"@iter-empty\""},
   {id:"iter-empty-end", key:"Iterator.next(Data.Iterator) mutating", args:{"1":"@iter-empty"}, result:"null"}) |
  {id, "операция":("FoundationEssentials.Data."+.key), "аргументы":.args, "результат":.result}
)
,
(
  ({id:"advance-load", key:"init()", args:{"сохранить":"advance-source"}, result:"\"@advance-source\""},
   {id:"advance-fill", key:"append(Data,[UInt8]) mutating", args:{"1":"@advance-source","2":"[0,255,128]"}, result:"null"},
   {id:"advance-remove", key:"removeFirst(Data,Int) mutating", args:{"1":"@advance-source","2":"1"}, result:"null"},
   {id:"advance-zero", key:"advanced(Data,Int)", args:{"1":"@advance-source","2":"0"}, result:"\"/4A=\""},
   {id:"advance-one", key:"advanced(Data,Int)", args:{"1":"@advance-source","2":"1"}, result:"\"gA==\""},
   {id:"advance-end", key:"advanced(Data,Int)", args:{"1":"@advance-source","2":"2"}, result:"\"\""},
   {id:"advance-negative", key:"advanced(Data,Int)", args:{"1":"@advance-source","2":"-1"}},
   {id:"advance-too-far", key:"advanced(Data,Int)", args:{"1":"@advance-source","2":"3"}},
   {id:"advance-overflow", key:"advanced(Data,Int)", args:{"1":"@advance-source","2":"9223372036854775807"}},
   {id:"advance-empty", key:"advanced(Data,Int)", args:{"1":"\"\"","2":"0"}, result:"\"\""},
   {id:"advance-source-byte", key:"subscript(Data,Data.Index)", args:{"1":"@advance-source","2":"1"}, result:"255"}) |
  {id, "операция":("FoundationEssentials.Data."+.key), "аргументы":.args} +
  (if has("result") then {"результат":.result}
   else {"ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":34}} end)
)
,
(
  ({id:"copy-original", key:"init(Data)", args:{"1":"\"/w==\"","сохранить":"copy-original"}, result:"\"@copy-original\""},
   {id:"copy-clone", key:"init(Data)", args:{"1":"@copy-original","сохранить":"copy-clone"}, result:"\"@copy-clone\""},
   {id:"copy-append", key:"append(Data,UInt8) mutating", args:{"1":"@copy-clone","2":"0"}, result:"null"},
   {id:"copy-original-count", key:"count(Data)", args:{"1":"@copy-original"}, result:"1"},
   {id:"copy-clone-count", key:"count(Data)", args:{"1":"@copy-clone"}, result:"2"},
   {id:"copy-clone-bad-byte", key:"append(Data,UInt8) mutating", args:{"1":"@copy-clone","2":"256"}, error:"неверные-аргументы"},
   {id:"copy-clone-byte", key:"subscript(Data,Data.Index)", args:{"1":"@copy-clone","2":"1"}, result:"0"},
   {id:"copy-clone-final", key:"count(Data)", args:{"1":"@copy-clone"}, result:"2"}) |
  {id, "операция":("FoundationEssentials.Data."+.key), "аргументы":.args} +
  (if has("error") then {"ошибка":.error} else {"результат":.result} end)
)
,
(
  ({id:"indexed-buffer", key:"init()", args:{"сохранить":"indexed-bytes"}, result:"\"@indexed-bytes\""},
   {id:"indexed-load", key:"append(Data,[UInt8]) mutating", args:{"1":"@indexed-bytes","2":"[0,255,128]"}, result:"null"},
   {id:"indexed-trim", key:"removeFirst(Data,Int) mutating", args:{"1":"@indexed-bytes","2":"1"}, result:"null"},
   {id:"indexed-insert-end", key:"insert(Data,UInt8,Data.Index) mutating", args:{"1":"@indexed-bytes","2":"7","3":"3"}, result:"null"},
   {id:"indexed-remove-middle", key:"remove(Data,Data.Index) mutating", args:{"1":"@indexed-bytes","2":"2"}, result:"128"},
   {id:"indexed-insert-start", key:"insert(Data,UInt8,Data.Index) mutating", args:{"1":"@indexed-bytes","2":"6","3":"1"}, result:"null"},
   {id:"indexed-insert-below", key:"insert(Data,UInt8,Data.Index) mutating", args:{"1":"@indexed-bytes","2":"3","3":"0"}},
   {id:"indexed-insert-above", key:"insert(Data,UInt8,Data.Index) mutating", args:{"1":"@indexed-bytes","2":"3","3":"5"}},
   {id:"indexed-remove-end", key:"remove(Data,Data.Index) mutating", args:{"1":"@indexed-bytes","2":"4"}},
   {id:"indexed-remove-below", key:"remove(Data,Data.Index) mutating", args:{"1":"@indexed-bytes","2":"0"}},
   {id:"indexed-final-start", key:"startIndex(Data)", args:{"1":"@indexed-bytes"}, result:"1"},
   {id:"indexed-final-end", key:"endIndex(Data)", args:{"1":"@indexed-bytes"}, result:"4"}) |
  {id, "операция":("FoundationEssentials.Data."+.key), "аргументы":.args} +
  (if has("result") then {"результат":.result}
   else {"ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":34}} end)
),
{id:"indexed-final-bytes","операция":"Foundation.Data.base64EncodedString(Data)","аргументы":{"1":"@indexed-bytes"},"результат":"\"Bv8H\""}
,
(
  ({id:"range-buffer", key:"init()", args:{"сохранить":"range-bytes"}, result:"\"@range-bytes\""},
   {id:"range-load", key:"append(Data,[UInt8]) mutating", args:{"1":"@range-bytes","2":"[0,10,20,30,40]"}, result:"null"},
   {id:"range-trim", key:"removeFirst(Data,Int) mutating", args:{"1":"@range-bytes","2":"1"}, result:"null"},
   {id:"range-read", key:"subdata(Data,Range<Data.Index>)", args:{"1":"@range-bytes","2":"[1,3]"}, result:"\"ChQ=\""},
   {id:"range-replace", key:"replaceSubrange(Data,Range<Data.Index>,Data) mutating", args:{"1":"@range-bytes","2":"[2,4]","3":"\"Yw==\""}, result:"null"},
   {id:"range-remove", key:"removeSubrange(Data,Range<Data.Index>) mutating", args:{"1":"@range-bytes","2":"[1,2]"}, result:"null"},
   {id:"range-empty-at-end", key:"subdata(Data,Range<Data.Index>)", args:{"1":"@range-bytes","2":"[3,3]"}, result:"\"\""},
   {id:"range-read-below", key:"subdata(Data,Range<Data.Index>)", args:{"1":"@range-bytes","2":"[0,1]"}},
   {id:"range-replace-above", key:"replaceSubrange(Data,Range<Data.Index>,Data) mutating", args:{"1":"@range-bytes","2":"[2,4]","3":"\"Yw==\""}},
   {id:"range-remove-below", key:"removeSubrange(Data,Range<Data.Index>) mutating", args:{"1":"@range-bytes","2":"[0,1]"}},
   {id:"range-remove-reversed", key:"removeSubrange(Data,Range<Data.Index>) mutating", args:{"1":"@range-bytes","2":"[3,1]"}, invalid:true},
   {id:"range-final", key:"subdata(Data,Range<Data.Index>)", args:{"1":"@range-bytes","2":"[1,3]"}, result:"\"Yyg=\""}) |
  {id, "операция":("FoundationEssentials.Data."+.key), "аргументы":.args} +
  (if has("result") then {"результат":.result}
   elif .invalid then {"ошибка":"неверные-аргументы"}
   else {"ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":34}} end)
)
