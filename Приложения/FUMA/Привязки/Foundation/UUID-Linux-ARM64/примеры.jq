(
 {id:"parse", key:"init(uuidString:String)", args:{"1":"\"01234567-89ab-cdef-0123-456789abcdef\""}, result:"\"01234567-89AB-CDEF-0123-456789ABCDEF\""},
 {id:"invalid", key:"init(uuidString:String)", args:{"1":"\"invalid\""}, result:"null"},
 {id:"short", key:"init(uuidString:String)", args:{"1":"\"01234567-89ab-cdef-0123-456789abcde\""}, result:"null"},
 {id:"format", key:"uuidString(UUID)", args:{"1":"\"01234567-89ab-cdef-0123-456789abcdef\""}, result:"\"01234567-89AB-CDEF-0123-456789ABCDEF\""}
),
(
  ({id:"eq",sign:"==",values:[true,false,false]},
   {id:"ne",sign:"!=",values:[false,true,true]},
   {id:"lt",sign:"<",values:[false,true,false]},
   {id:"le",sign:"<=",values:[true,true,false]},
   {id:"gt",sign:">",values:[false,false,true]},
   {id:"ge",sign:">=",values:[true,false,true]}) as $op |
  ({"case":"equal","1":"00000000-0000-0000-0000-0000000000ff","2":"00000000-0000-0000-0000-0000000000FF",i:0},
   {"case":"less","1":"00000000-0000-0000-0000-0000000000FF","2":"00000000-0000-0000-0000-000000000100",i:1},
   {"case":"greater","1":"00000000-0000-0000-0000-000000000100","2":"00000000-0000-0000-0000-0000000000FF",i:2}) |
  {id:($op.id+"-"+.case), key:($op.sign+"(UUID,UUID)"), args:{"1":(."1"|tojson),"2":(."2"|tojson)},
   result:($op.values[.i]|tostring)}
)
