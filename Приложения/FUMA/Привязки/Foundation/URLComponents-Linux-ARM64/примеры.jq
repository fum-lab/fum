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
