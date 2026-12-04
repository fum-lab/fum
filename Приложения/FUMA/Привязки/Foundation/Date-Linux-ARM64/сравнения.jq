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
