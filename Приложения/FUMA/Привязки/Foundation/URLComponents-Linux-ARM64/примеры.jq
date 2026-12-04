def key($name): "FoundationEssentials.URLComponents." + $name;
def row($id; $name; $args; $result):
  {id:$id,"операция":key($name),"аргументы":$args,"результат":$result};
"https://u%20x:p%40s@example.invalid:8443/a%20b?q=x%2By#f%20g" as $url |
row("parse";"init(string:String)";{"1":($url|tojson),"сохранить":"url"};"\"@url\""),
row("empty";"init()";{"сохранить":"empty"};"\"@empty\""),
row("reject";"init(string:String,encodingInvalidCharacters:Bool)";
    {"1":"\"https://example.invalid/a b\"","2":"false"};"null"),
row("encode";"init(string:String,encodingInvalidCharacters:Bool)";
    {"1":"\"https://example.invalid/a b\"","2":"true","сохранить":"encoded"};"\"@encoded\""),
row("encoded-path";"percentEncodedPath(URLComponents)";{"1":"@!encoded"};"\"/a%20b\""),
row("empty-host";"host(URLComponents)";{"1":"@empty"};"null"),
row("empty-path";"path(URLComponents)";{"1":"@empty"};"\"\""),
(
  ({name:"string",value:$url},{name:"url",value:$url},{name:"scheme",value:"https"},
   {name:"user",value:"u x"},{name:"password",value:"p@s"},{name:"host",value:"example.invalid"},
   {name:"port",value:8443},{name:"path",value:"/a b"},{name:"query",value:"q=x+y"},
   {name:"fragment",value:"f g"},{name:"percentEncodedUser",value:"u%20x"},
   {name:"percentEncodedPassword",value:"p%40s"},{name:"percentEncodedPath",value:"/a%20b"},
   {name:"percentEncodedQuery",value:"q=x%2By"},{name:"percentEncodedFragment",value:"f%20g"}) |
  row(.name;(.name+"(URLComponents)");{"1":"@!url"};(.value|tojson))
),
row("same";"==(URLComponents,URLComponents)";{"1":"@!url","2":"@!url"};"true"),
row("different";"!=(URLComponents,URLComponents)";{"1":"@!url","2":"@!encoded"};"true")
,
row("edit-new";"init()";{"сохранить":"edit"};"\"@edit\""),
(
  ({name:"scheme",type:"String?",value:"https"},
   {name:"host",type:"String?",value:"example.invalid"},
   {name:"port",type:"Int?",value:8443},
   {name:"user",type:"String?",value:"u x"},
   {name:"password",type:"String?",value:"p@s"},
   {name:"path",type:"String",value:"/a b"},
   {name:"query",type:"String?",value:"q=x y"},
   {name:"fragment",type:"String?",value:"f/g"}) |
  row(("set-"+.name);(.name+"(URLComponents,"+.type+") set");
    {"1":"@edit","2":(.value|tojson)};"null")
),
row("built-url";"url(URLComponents)";{"1":"@edit"};
  "\"https://u%20x:p%40s@example.invalid:8443/a%20b?q=x%20y#f/g\""),
(
   ({id:"bad-scheme",key:"scheme(URLComponents,String?) set",value:"\"1bad\"",code:22},
    {id:"bad-port",key:"port(URLComponents,Int?) set",value:"-1",code:34}) |
   {id,"операция":key(.key),"аргументы":{"1":"@edit","2":.value},
    "ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":.code}}
),
row("kept-scheme";"scheme(URLComponents)";{"1":"@edit"};"\"https\""),
row("kept-port";"port(URLComponents)";{"1":"@edit"};"8443"),
(
  ({name:"user",type:"String?"},{name:"password",type:"String?"},
   {name:"port",type:"Int?"},{name:"query",type:"String?"},{name:"fragment",type:"String?"}) |
  row(("clear-"+.name);(.name+"(URLComponents,"+.type+") set");{"1":"@edit","2":"null"};"null")
),
row("cleared-url";"string(URLComponents)";{"1":"@edit"};"\"https://example.invalid/a%20b\""),
row("relative-path";"path(URLComponents,String) set";{"1":"@edit","2":"\"relative\""};"null"),
row("no-url";"url(URLComponents)";{"1":"@edit"};"null")
