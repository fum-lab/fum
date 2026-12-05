(
 {id:"plus", key:"+(Date,TimeInterval)", args:{"1":"@unix","2":"2.5","сохранить":"plus"}, result:"\"@plus\""},
 {id:"plus-value", key:"timeIntervalSince1970(Date)", args:{"1":"@plus"}, result:"2.5"},
 {id:"minus", key:"-(Date,TimeInterval)", args:{"1":"@unix","2":"2.5","сохранить":"minus"}, result:"\"@minus\""},
 {id:"minus-value", key:"timeIntervalSince1970(Date)", args:{"1":"@minus"}, result:"-2.5"},
 {id:"advance", key:"advanced(Date,TimeInterval)", args:{"1":"@minus","2":"5","сохранить":"advance"}, result:"\"@advance\""},
 {id:"advance-value", key:"timeIntervalSince1970(Date)", args:{"1":"@advance"}, result:"2.5"},
 {id:"distance", key:"distance(Date,Date)", args:{"1":"@advance","2":"@minus"}, result:"-5"}
),
(
  ({id:"eq",sign:"==",values:[true,false,false]},
   {id:"ne",sign:"!=",values:[false,true,true]},
   {id:"lt",sign:"<",values:[false,true,false]},
   {id:"le",sign:"<=",values:[true,true,false]},
   {id:"gt",sign:">",values:[false,false,true]},
   {id:"ge",sign:">=",values:[true,false,true]}) as $op |
  ({order:"equal",a:"@advance",b:"@plus",i:0},
   {order:"earlier",a:"@minus",b:"@plus",i:1},
   {order:"later",a:"@plus",b:"@minus",i:2}) |
  {id:($op.id+"-"+.order), key:($op.sign+"(Date,Date)"),
   args:{"1":.a,"2":.b}, result:($op.values[.i]|tostring)}
)
,
(
 {id:"mutation-date", key:"init(timeIntervalSince1970:TimeInterval)", args:{"1":"-1.5","сохранить":"mutation-date"}, result:"\"@mutation-date\""},
 {id:"mutation-plus", key:"+=(Date,TimeInterval) mutating", args:{"1":"@mutation-date","2":"2.25"}, result:"null"},
 {id:"mutation-plus-value", key:"timeIntervalSince1970(Date)", args:{"1":"@mutation-date"}, result:"0.75"},
 {id:"mutation-minus", key:"-=(Date,TimeInterval) mutating", args:{"1":"@mutation-date","2":"1.75"}, result:"null"},
 {id:"mutation-minus-value", key:"timeIntervalSince1970(Date)", args:{"1":"@mutation-date"}, result:"-1"}
)
,
(
  ({id:"interval-a", key:"init(start:Date,duration:TimeInterval)", args:{"1":"1","2":"4","сохранить":"interval-a"}, result:"\"@interval-a\""},
   {id:"interval-b", key:"init(start:Date,end:Date)", args:{"1":"3","2":"5","сохранить":"interval-b"}, result:"\"@interval-b\""},
   {id:"interval-negative", key:"init(start:Date,duration:TimeInterval)", args:{"1":"1","2":"-1"}},
   {id:"interval-reversed", key:"init(start:Date,end:Date)", args:{"1":"3","2":"1"}},
   {id:"interval-contains-start", key:"contains(DateInterval,Date)", args:{"1":"@interval-a","2":"1"}, result:"true"},
   {id:"interval-contains-end", key:"contains(DateInterval,Date)", args:{"1":"@interval-a","2":"5"}, result:"true"},
   {id:"interval-before-start", key:"contains(DateInterval,Date)", args:{"1":"@interval-a","2":"0"}, result:"false"},
   {id:"interval-intersects", key:"intersects(DateInterval,DateInterval)", args:{"1":"@interval-a","2":"@interval-b"}, result:"true"},
   {id:"interval-intersection", key:"intersection(DateInterval,DateInterval)", args:{"1":"@interval-a","2":"@interval-b"}, result:"{\"duration\":2,\"start\":3}"},
   {id:"interval-touch", key:"intersection(DateInterval,DateInterval)", args:{"1":"@interval-a","2":"{\"duration\":2,\"start\":5}"}, result:"{\"duration\":0,\"start\":5}"},
   {id:"interval-disjoint", key:"intersection(DateInterval,DateInterval)", args:{"1":"@interval-a","2":"{\"duration\":2,\"start\":6}"}, result:"null"},
   {id:"interval-invalid-value", key:"intersection(DateInterval,DateInterval)", args:{"1":"@interval-a","2":"{\"duration\":-2,\"start\":6}"}}) |
  {id, key:("DateInterval."+.key), args} +
  (if has("result") then {result} else {error:"ошибка-api", failure:{"домен":"NSPOSIXErrorDomain","код":34}} end)
)
,
(
  ({id:"start", type:"Date", result:"1"},
   {id:"end", type:"Date", result:"5"},
   {id:"duration", type:"TimeInterval", result:"4"}) |
  {id:("interval-"+.id), key:("DateInterval."+ .id +"(DateInterval)"), args:{"1":"@interval-a"}, result}
),
(
  ({id:"eq", sign:"==", values:[true,false,false]},
   {id:"ne", sign:"!=", values:[false,true,true]},
   {id:"lt", sign:"<", values:[false,true,false]},
   {id:"le", sign:"<=", values:[true,true,false]},
   {id:"gt", sign:">", values:[false,false,true]},
   {id:"ge", sign:">=", values:[true,false,true]}) as $op |
  ("{\"duration\":5,\"start\":1}") as $longer |
  ({order:"equal",a:"@interval-a",b:"@interval-a",i:0},
   {order:"shorter",a:"@interval-a",b:$longer,i:1},
   {order:"longer",a:$longer,b:"@interval-a",i:2}) |
  {id:("interval-"+$op.id+"-"+.order), key:("DateInterval."+$op.sign+"(DateInterval,DateInterval)"),
   args:{"1":.a,"2":.b}, result:($op.values[.i]|tostring)}
),
(
  ({id:"interval-property-invalid",key:"DateInterval.duration(DateInterval)",args:{"1":"{\"duration\":-2,\"start\":1}"}},
   {id:"interval-order-invalid",key:"DateInterval.<(DateInterval,DateInterval)",args:{"1":"@interval-a","2":"{\"duration\":-2,\"start\":1}"}}) |
  . + {error:"ошибка-api", failure:{"домен":"NSPOSIXErrorDomain","код":34}}
)
,
(
  ({id:"interval-set-end", key:"DateInterval.end(DateInterval,Date) set", args:{"1":"@interval-a","2":"7"}, result:"null"},
   {id:"interval-set-end-duration", key:"DateInterval.duration(DateInterval)", args:{"1":"@interval-a"}, result:"6"},
   {id:"interval-set-end-invalid", key:"DateInterval.end(DateInterval,Date) set", args:{"1":"@interval-a","2":"0"}},
   {id:"interval-set-end-retained", key:"DateInterval.end(DateInterval)", args:{"1":"@interval-a"}, result:"7"},
   {id:"interval-set-duration", key:"DateInterval.duration(DateInterval,TimeInterval) set", args:{"1":"@interval-a","2":"0"}, result:"null"},
   {id:"interval-set-duration-end", key:"DateInterval.end(DateInterval)", args:{"1":"@interval-a"}, result:"1"},
   {id:"interval-set-duration-invalid", key:"DateInterval.duration(DateInterval,TimeInterval) set", args:{"1":"@interval-a","2":"-1"}},
   {id:"interval-set-duration-retained", key:"DateInterval.duration(DateInterval)", args:{"1":"@interval-a"}, result:"0"},
   {id:"interval-set-start-retained", key:"DateInterval.start(DateInterval)", args:{"1":"@interval-a"}, result:"1"}) |
  if has("result") then . else . + {error:"ошибка-api", failure:{"домен":"NSPOSIXErrorDomain","код":34}} end
)
