# Общие вызовы Foundation с явными датами и интервалами.
({id:"unix", key:"init(timeIntervalSince1970:TimeInterval)", args:{"1":"0","сохранить":"unix"}, result:"\"@unix\""},
 {id:"reference", key:"init(timeIntervalSinceReferenceDate:TimeInterval)", args:{"1":"0","сохранить":"reference"}, result:"\"@reference\""},
 {id:"difference", key:"timeIntervalSince(Date,Date)", args:{"1":"@reference","2":"@unix"}, result:"978307200"},
 {id:"offset", key:"timeIntervalBetween1970AndReferenceDate()", args:{}, result:"978307200"},
 {id:"earlier", key:"init(timeInterval:TimeInterval,since:Date)", args:{"1":"-0.5","2":"@unix","сохранить":"earlier"}, result:"\"@earlier\""},
 {id:"earlier-unix", key:"timeIntervalSince1970(Date)", args:{"1":"@earlier"}, result:"-0.5"},
 {id:"later", key:"addingTimeInterval(Date,TimeInterval)", args:{"1":"@reference","2":"1.25","сохранить":"later"}, result:"\"@later\""},
 {id:"later-reference", key:"timeIntervalSinceReferenceDate(Date)", args:{"1":"@later"}, result:"1.25"},
 {id:"negative-difference", key:"timeIntervalSince(Date,Date)", args:{"1":"@reference","2":"@later"}, result:"-1.25"}) |
{id, "операция":("Foundation.Date."+.key), "аргументы":.args, "результат":.result}
