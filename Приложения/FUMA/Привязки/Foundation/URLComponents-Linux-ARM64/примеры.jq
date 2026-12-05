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
,
(
  def check($id;$name;$args;$result):
    {id:$id,"операция":("FoundationEssentials."+$name),"аргументы":$args,"результат":$result};
  (
    ({id:"flag",name:"k",value:"null"},{id:"blank",name:"k",value:"\"\""},{id:"value",name:"k",value:"\"a b\""}) |
    check(("item-"+.id);"URLQueryItem.init(name:String,value:String?)";
      {"1":(.name|tojson),"2":.value,"сохранить":.id};("@" + .id | tojson))
  ),
  check("item-name";"URLQueryItem.name(URLQueryItem)";{"1":"@flag"};"\"k\""),
  check("item-nil";"URLQueryItem.value(URLQueryItem)";{"1":"@flag"};"null"),
  check("item-empty";"URLQueryItem.value(URLQueryItem)";{"1":"@blank"};"\"\""),
  check("item-equal";"URLQueryItem.==(URLQueryItem,URLQueryItem)";{"1":"@flag","2":"@flag"};"true"),
  check("item-different";"URLQueryItem.!=(URLQueryItem,URLQueryItem)";{"1":"@flag","2":"@blank"};"true"),
  row("query-parse";"init(string:String)";{"1":"\"https://example.invalid/?k&k=&k=a%20b\"","сохранить":"query-source"};"\"@query-source\""),
  row("query-items";"queryItems(URLComponents)";{"1":"@!query-source","сохранить":"query-items"};"\"@query-items\""),
  row("query-target";"init()";{"сохранить":"query-target"};"\"@query-target\""),
  row("write-query-items";"queryItems(URLComponents,[URLQueryItem]?) set";{"1":"@query-target","2":"@query-items"};"null"),
  row("query-roundtrip";"percentEncodedQuery(URLComponents)";{"1":"@query-target"};"\"k&k=&k=a%20b\""),
  row("clear-query-items";"queryItems(URLComponents,[URLQueryItem]?) set";{"1":"@query-target","2":"null"};"null"),
  row("cleared-query-items";"query(URLComponents)";{"1":"@query-target"};"null"),
  row("url-base";"url(URLComponents)";{"1":"@!query-source","сохранить":"url-base"};"\"@url-base\""),
  check("url-appending-items";"URL.appending(URL,[URLQueryItem])";
    {"1":"@!url-base","2":"@[\"flag\",\"blank\",\"value\"]","сохранить":"url-items"};"\"@url-items\""),
  check("url-append-item";"URL.append(URL,[URLQueryItem]) mutating";
    {"1":"@url-items","2":"@[\"blank\"]"};"null"),
  row("components-from-url";"init(url:URL,resolvingAgainstBaseURL:Bool)";
    {"1":"@url-items","2":"false","сохранить":"from-url"};"\"@from-url\""),
  row("url-items-order";"percentEncodedQuery(URLComponents)";{"1":"@!from-url"};
    "\"k&k=&k=a%20b&k&k=&k=a%20b&k=\"")
)
,
(
  def check($id;$name;$args;$result):
    {id:$id,"операция":("FoundationEssentials.URL."+$name),"аргументы":$args,"результат":$result};
  "https://h.example.invalid:8443/dir/" as $base |
  "a%20b.txt?q=x%2By#f%20g" as $relative |
  "https://u%20x:p%40s@h.example.invalid:8443/a%20b.txt?q=x%2By#f%20g" as $url |
  check("address-base";"init(string:String)";{"1":($base|tojson),"сохранить":"address-base"};"\"@address-base\""),
  check("address-relative";"init(string:String,relativeTo:URL?)";
    {"1":($relative|tojson),"2":"@address-base","сохранить":"address-relative"};"\"@address-relative\""),
  check("address-absolute";"init(string:String)";{"1":($url|tojson),"сохранить":"address-absolute"};"\"@address-absolute\""),
  check("address-reject";"init(string:String,encodingInvalidCharacters:Bool)";
    {"1":"\"https://h.example.invalid/a b\"","2":"false"};"null"),
  check("address-encode";"init(string:String,encodingInvalidCharacters:Bool)";
    {"1":"\"https://h.example.invalid/a b\"","2":"true"};"\"https://h.example.invalid/a%20b\""),
  (
    ({name:"absoluteString",value:($base+$relative)},{name:"absoluteURL",value:($base+$relative)},
     {name:"relativeString",value:$relative},{name:"relativePath",value:"a b.txt"},
     {name:"baseURL",value:$base},{name:"pathComponents",value:["/","dir","a b.txt"]},
     {name:"lastPathComponent",value:"a b.txt"},{name:"pathExtension",value:"txt"}) |
    check(("relative-"+.name);(.name+"(URL)");{"1":"@!address-relative"};(.value|tojson))
  ),
  (
    ({name:"scheme",value:"https"},{name:"port",value:8443},
     {name:"isFileURL",value:false},{name:"hasDirectoryPath",value:false}) |
    check(("address-"+.name);(.name+"(URL)");{"1":"@!address-absolute"};(.value|tojson))
  ),
  check("address-directory";"hasDirectoryPath(URL)";{"1":"@!address-base"};"true"),
  (
    ({name:"host",values:["h.example.invalid","h.example.invalid"]},
     {name:"user",values:["u x","u%20x"]},{name:"password",values:["p@s","p%40s"]},
     {name:"path",values:["/a b.txt","/a%20b.txt"]},{name:"query",values:["q=x+y","q=x%2By"]},
     {name:"fragment",values:["f g","f%20g"]}) as $component |
    ({id:"decoded",flag:"false",i:0},{id:"encoded",flag:"true",i:1}) |
    check(("address-"+.id+"-"+$component.name);($component.name+"(URL,Bool)");
      {"1":"@!address-absolute","2":.flag};($component.values[.i]|tojson))
  )
)
,
(
  def check($id;$name;$args;$result):
    {id:$id,"операция":("FoundationEssentials.URL."+$name),"аргументы":$args,"результат":$result};
  "https://h.example.invalid/dir/a%20b.txt?q=x#f" as $url |
  "https://h.example.invalid/dir/?q=x#f" as $parent |
  check("path-source";"init(string:String)";{"1":($url|tojson),"сохранить":"path-source"};"\"@path-source\""),
  check("adding-extension";"appendingPathExtension(URL,String)";
    {"1":"@!path-source","2":"\"gz\"","сохранить":"path-edit"};"\"@path-edit\""),
  check("added-extension-url";"absoluteString(URL)";{"1":"@path-edit"};"\"https://h.example.invalid/dir/a%20b.txt.gz?q=x#f\""),
  check("different-after-extension";"!=(URL,URL)";{"1":"@path-edit","2":"@!path-source"};"true"),
  check("extract-parent";"deletingLastPathComponent(URL)";{"1":"@!path-source"};($parent|tojson)),
  check("extract-stem";"deletingPathExtension(URL)";{"1":"@!path-source"};"\"https://h.example.invalid/dir/a%20b?q=x#f\""),
  check("delete-extension";"deletePathExtension(URL) mutating";{"1":"@path-edit"};"null"),
  check("equal-after-delete";"==(URL,URL)";{"1":"@path-edit","2":"@!path-source"};"true"),
  check("append-extension";"appendPathExtension(URL,String) mutating";{"1":"@path-edit","2":"\"tar\""};"null"),
  check("appended-extension-url";"absoluteString(URL)";{"1":"@path-edit"};"\"https://h.example.invalid/dir/a%20b.txt.tar?q=x#f\""),
  check("delete-component";"deleteLastPathComponent(URL) mutating";{"1":"@path-edit"};"null"),
  check("edited-parent";"absoluteString(URL)";{"1":"@path-edit"};($parent|tojson)),
  check("untouched-source";"absoluteString(URL)";{"1":"@!path-source"};($url|tojson))
)
,
(
  def check($id;$name;$args;$result):
    {id:$id,"операция":("FoundationEssentials.URL."+$name),"аргументы":$args,"результат":$result};
  (
    ("isDirectory","notDirectory","inferFromPath","checkFileSystem") |
    check(("hint-"+.);("DirectoryHint."+.+"()");{"сохранить":.};("@" + . | tojson))
  ),
  check("modern-path-source";"init(string:String)";
    {"1":"\"https://h.example.invalid/root/\"","сохранить":"modern-path-source"};"\"@modern-path-source\""),
  check("modern-path";"appending(URL,path:String,directoryHint:URL.DirectoryHint)";
    {"1":"@!modern-path-source","2":"\"a/b\"","3":"@isDirectory"};"\"https://h.example.invalid/root/a/b/\""),
  check("modern-component";"appending(URL,component:String,directoryHint:URL.DirectoryHint)";
    {"1":"@!modern-path-source","2":"\"a/b\"","3":"@notDirectory","сохранить":"modern-component"};"\"@modern-component\""),
  check("modern-component-url";"absoluteString(URL)";{"1":"@modern-component"};"\"https://h.example.invalid/root/a%2Fb\""),
  check("modern-mutate-path";"append(URL,path:String,directoryHint:URL.DirectoryHint) mutating";
    {"1":"@modern-component","2":"\"d/\"","3":"@inferFromPath"};"null"),
  check("modern-mutate-component";"append(URL,component:String,directoryHint:URL.DirectoryHint) mutating";
    {"1":"@modern-component","2":"\"e/f\"","3":"@isDirectory"};"null"),
  check("modern-mutation-url";"absoluteString(URL)";{"1":"@modern-component"};
    "\"https://h.example.invalid/root/a%2Fb/d/e%2Ff/\""),
  check("modern-source-unchanged";"absoluteString(URL)";{"1":"@!modern-path-source"};
    "\"https://h.example.invalid/root/\""),
  check("modern-file-root";"init(string:String)";{"1":"\"file:///\"","сохранить":"modern-file-root"};
    "\"@modern-file-root\""),
  check("modern-filesystem-directory";"appending(URL,component:String,directoryHint:URL.DirectoryHint)";
    {"1":"@!modern-file-root","2":"\"dev\"","3":"@checkFileSystem","сохранить":"modern-dev"};"\"@modern-dev\""),
  check("modern-filesystem-directory-url";"absoluteString(URL)";{"1":"@modern-dev"};"\"file:///dev/\""),
  check("modern-filesystem-file";"appending(URL,component:String,directoryHint:URL.DirectoryHint)";
    {"1":"@modern-dev","2":"\"null\"","3":"@checkFileSystem"};"\"file:///dev/null\"")
)
,
row("encoded-host";"encodedHost(URLComponents)";{"1":"@!url"};"\"example.invalid\""),
row("empty-encoded-host";"encodedHost(URLComponents)";{"1":"@empty"};"null"),
row("relative-components";"init(string:String)";
  {"1":"\"a%20b?q=x%2By\"","сохранить":"relative-components"};"\"@relative-components\""),
row("components-relative-to-base";"url(URLComponents,URL?)";
  {"1":"@!relative-components","2":"@modern-path-source","сохранить":"components-resolved"};
  "\"@components-resolved\""),
{id:"components-resolved-absolute","операция":"FoundationEssentials.URL.absoluteString(URL)",
 "аргументы":{"1":"@!components-resolved"},"результат":"\"https://h.example.invalid/root/a%20b?q=x%2By\""}
,
row("encoded-query-source";"init(string:String)";
  {"1":"\"https://example.invalid/?k&k=&a%20b=x%2By\"","сохранить":"encoded-query-source"};
  "\"@encoded-query-source\""),
row("encoded-query-items";"percentEncodedQueryItems(URLComponents)";
  {"1":"@!encoded-query-source","сохранить":"encoded-query-items"};"\"@encoded-query-items\""),
row("missing-encoded-query-items";"percentEncodedQueryItems(URLComponents)";
  {"1":"@empty","сохранить":"missing-encoded-items"};"\"@missing-encoded-items\""),
row("transfer-encoded-items-as-literal";"queryItems(URLComponents,[URLQueryItem]?) set";
  {"1":"@query-target","2":"@encoded-query-items"};"null"),
row("literal-encoded-items";"percentEncodedQuery(URLComponents)";
  {"1":"@query-target"};"\"k&k=&a%2520b=x%252By\""),
row("transfer-absent-items";"queryItems(URLComponents,[URLQueryItem]?) set";
  {"1":"@query-target","2":"@missing-encoded-items"};"null"),
row("absent-items-clear-query";"percentEncodedQuery(URLComponents)";{"1":"@query-target"};"null")
,
(
  ({name:"User",type:"String?",good:"u%2Fx",bad:"u@x",empty:null},
   {name:"Password",type:"String?",good:"p%3Ax",bad:"p%Q1",empty:null},
   {name:"Path",type:"String",good:"/a;b%20c",bad:"/a?b",empty:""},
   {name:"Query",type:"String?",good:"a=%00&b=%fF",bad:"a=%4",empty:null},
   {name:"Fragment",type:"String?",good:"f/a?b%23",bad:"f#b",empty:null}) |
  . as $case | ("percentEncoded"+.name) as $property |
  ($property+"(URLComponents,"+.type+") set") as $setter |
  ($property+"(URLComponents)") as $getter |
  row(("encoded-write-"+.name);$setter;{"1":"@query-target","2":(.good|tojson)};"null"),
  ({id:("encoded-reject-"+.name),"операция":key($setter),
    "аргументы":{"1":"@query-target","2":(.bad|tojson)},
    "ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":22}}),
  row(("encoded-kept-"+.name);$getter;{"1":"@query-target"};($case.good|tojson)),
  row(("encoded-clear-"+.name);$setter;{"1":"@query-target","2":($case.empty|tojson)};"null"),
  row(("encoded-cleared-"+.name);$getter;{"1":"@query-target"};($case.empty|tojson))
)
,
(
  "percentEncodedQueryItems(URLComponents,[URLQueryItem]?) set" as $setter |
  row("write-encoded-items";$setter;{"1":"@query-target","2":"@encoded-query-items"};"null"),
  row("encoded-items-written";"percentEncodedQuery(URLComponents)";
      {"1":"@query-target"};"\"k&k=&a%20b=x%2By\""),
  (
    ({id:"name",query:"ok=1&a%26b=2"},{id:"value",query:"ok=1&bad=%25GG"}) as $case |
    ("bad-encoded-"+$case.id) as $id |
    row($id;"init(string:String)";
        {"1":("https://example.invalid/?"+$case.query|tojson),"сохранить":$id};("@"+$id|tojson)),
    row($id+"-items";"queryItems(URLComponents)";
        {"1":("@!"+$id),"сохранить":($id+"-items")};("@"+$id+"-items"|tojson)),
    {id:($id+"-rejected"),"операция":key($setter),
     "аргументы":{"1":"@query-target","2":("@"+$id+"-items")},
     "ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":22}},
    row($id+"-kept";"percentEncodedQuery(URLComponents)";
        {"1":"@query-target"};"\"k&k=&a%20b=x%2By\"")
  ),
  row("empty-query-source";"init(string:String)";
      {"1":"\"https://example.invalid/?\"","сохранить":"empty-query-source"};"\"@empty-query-source\""),
  row("empty-encoded-items";"percentEncodedQueryItems(URLComponents)";
      {"1":"@!empty-query-source","сохранить":"empty-encoded-items"};"\"@empty-encoded-items\""),
  row("write-empty-encoded-items";$setter;{"1":"@query-target","2":"@empty-encoded-items"};"null"),
  row("explicit-empty-query";"percentEncodedQuery(URLComponents)";{"1":"@query-target"};"\"\""),
  row("clear-encoded-items";$setter;{"1":"@query-target","2":"null"};"null"),
  row("encoded-items-cleared";"percentEncodedQuery(URLComponents)";{"1":"@query-target"};"null")
)
,
(
  "encodedHost(URLComponents,String?) set" as $setter |
  "encodedHost(URLComponents)" as $getter |
  (
    ({id:"name",value:"%65xample.invalid"},{id:"ipv6",value:"[::1]"},
     {id:"ipv6-zone",value:"[fe80::1%25en%2D0]"},{id:"ipvfuture",value:"[v1.a:b]"}) |
    row("write-host-"+.id;$setter;{"1":"@query-target","2":(.value|tojson)};"null"),
    row("read-host-"+.id;$getter;{"1":"@query-target"};(.value|tojson))
  ),
  (
    ({id:"port",value:"example.invalid:80"},{id:"zone-delimiter",value:"[fe80::1%20en0]"},
     {id:"zone-char",value:"[fe80::1%25en!0]"},{id:"escape",value:"example%4.invalid"},
     {id:"bracket",value:"[::1"}) |
    {id:("reject-host-"+.id),"операция":key($setter),
     "аргументы":{"1":"@query-target","2":(.value|tojson)},
     "ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":22}},
    row("keep-host-"+.id;$getter;{"1":"@query-target"};"\"[v1.a:b]\"")
  ),
  row("write-empty-host";$setter;{"1":"@query-target","2":"\"\""};"null"),
  row("read-empty-host";$getter;{"1":"@query-target"};"\"\""),
  row("clear-encoded-host";$setter;{"1":"@query-target","2":"null"};"null"),
  row("read-cleared-host";$getter;{"1":"@query-target"};"null")
)
,
(
  def check($id;$name;$args;$result):
    {id:$id,"операция":("FoundationEssentials.URL."+$name),"аргументы":$args,"результат":$result};
  (
    ({id:"web",source:"https://h.example.invalid/a/./b/../c?q=../#./",target:"https://h.example.invalid/a/c?q=../#./"},
     {id:"file",source:"file:///fum-fixture/./a/../b/",target:"file:///fum-fixture/b/"}) |
    . as $case | ("standard-"+.id) as $slot |
    check($slot+"-source";"init(string:String)";{"1":(.source|tojson),"сохранить":$slot};("@"+$slot|tojson)),
    check($slot+"-copy";"standardized(URL)";
          {"1":("@!"+$slot),"сохранить":($slot+"-copy")};("@"+$slot+"-copy"|tojson)),
    check($slot+"-normalized";"absoluteString(URL)";{"1":("@"+$slot+"-copy")};($case.target|tojson)),
    check($slot+"-unchanged";"absoluteString(URL)";{"1":("@!"+$slot)};($case.source|tojson)),
    check($slot+"-mutable";"absoluteURL(URL)";
          {"1":("@!"+$slot),"сохранить":($slot+"-mutable")};("@"+$slot+"-mutable"|tojson)),
    check($slot+"-edit";"standardize(URL) mutating";{"1":("@"+$slot+"-mutable")};"null"),
    check($slot+"-same";"==(URL,URL)";{"1":("@"+$slot+"-mutable"),"2":("@"+$slot+"-copy")};"true")
  )
)
,
(
  def check($id;$name;$args;$result):
    {id:$id,"операция":("FoundationEssentials.URL."+$name),"аргументы":$args,"результат":$result};
  "a%20b.txt?q=x%2By#f%20g" as $relative |
  "https://h.example.invalid:8443/dir/a%20b.txt?q=x%2By#f%20g" as $absolute |
  "init(dataRepresentation:Data,relativeTo:URL?,isAbsolute:Bool)" as $initializer |
  check("relative-url-bytes";"dataRepresentation(URL)";{"1":"@!address-relative"};($relative|@base64|tojson)),
  check("relative-bytes-saved";"dataRepresentation(URL)";
        {"1":"@!address-relative","сохранить":"relative-url-bytes"};"\"@relative-url-bytes\""),
  check("relative-url-from-bytes";$initializer;
        {"1":"@relative-url-bytes","2":"@address-base","3":"false","сохранить":"relative-from-bytes"};
        "\"@relative-from-bytes\""),
  check("relative-from-bytes-absolute";"absoluteString(URL)";
        {"1":"@!relative-from-bytes"};($absolute|tojson)),
  check("relative-bytes-preserved";"dataRepresentation(URL)";
        {"1":"@!relative-from-bytes"};($relative|@base64|tojson)),
  check("absolute-url-from-bytes";$initializer;
        {"1":($absolute|@base64|tojson),"2":"null","3":"true","сохранить":"absolute-from-bytes"};
        "\"@absolute-from-bytes\""),
  check("absolute-from-bytes-string";"absoluteString(URL)";
        {"1":"@!absolute-from-bytes"};($absolute|tojson)),
  check("absolute-bytes-preserved";"dataRepresentation(URL)";
        {"1":"@!absolute-from-bytes"};($absolute|@base64|tojson)),
  check("compatibility-url-from-bytes";$initializer;
        {"1":("https://[broken"|@base64|tojson),"2":"null","3":"true"};"\"https://%5Bbroken\""),
  check("empty-url-from-bytes";$initializer;{"1":"\"\"","2":"null","3":"true"};"null"),
  check("relative-bytes-as-absolute";$initializer;
        {"1":($relative|@base64|tojson),"2":"@address-base","3":"true","сохранить":"forced-absolute"};
        "\"@forced-absolute\""),
  check("forced-absolute-string";"absoluteString(URL)";
        {"1":"@!forced-absolute"};($absolute|tojson)),
  check("forced-absolute-base";"baseURL(URL)";{"1":"@!forced-absolute"};"null")
)
,
(
  def check($id;$name;$args;$result):
    {id:$id,"операция":("FoundationEssentials.URL."+$name),"аргументы":$args,"результат":$result};
  ("file://" + ($fixture|split("/")|map(@uri)|join("/"))) as $root |
  check("file-fixture-alias";"init(string:String)";
        {"1":($root+"/alias/value"|tojson),"сохранить":"fixture-alias"};"\"@fixture-alias\""),
  check("file-fixture-copy";"resolvingSymlinksInPath(URL)";
        {"1":"@!fixture-alias","сохранить":"fixture-copy"};"\"@fixture-copy\""),
  check("file-fixture-resolved";"path(URL,Bool)";
        {"1":"@fixture-copy","2":"false"};($fixture+"/target/value"|tojson)),
  check("file-fixture-source-intact";"path(URL,Bool)";
        {"1":"@!fixture-alias","2":"false"};($fixture+"/alias/value"|tojson)),
  check("file-fixture-mutable";"absoluteURL(URL)";
        {"1":"@!fixture-alias","сохранить":"fixture-mutable"};"\"@fixture-mutable\""),
  check("file-fixture-in-place";"resolveSymlinksInPath(URL) mutating";{"1":"@fixture-mutable"};"null"),
  check("file-fixture-same";"==(URL,URL)";{"1":"@fixture-mutable","2":"@fixture-copy"};"true"),
  check("file-fixture-dot-source";"init(string:String)";
        {"1":($root+"/target/step/../value"|tojson),"сохранить":"fixture-dots"};"\"@fixture-dots\""),
  check("file-fixture-standardize";"standardizedFileURL(URL)";
        {"1":"@!fixture-dots","сохранить":"fixture-standardized"};"\"@fixture-standardized\""),
  check("file-fixture-standardized";"path(URL,Bool)";
        {"1":"@fixture-standardized","2":"false"};($fixture+"/target/value"|tojson)),
  (
    ("resolvingSymlinksInPath","standardizedFileURL") |
    check("web-"+.;.+ "(URL)";{"1":"@!standard-web"};"\"https://h.example.invalid/a/./b/../c?q=../#./\"")
  )
)
,
(
  def check($id;$name;$args;$result):
    {id:$id,"операция":("FoundationEssentials.URL."+$name),"аргументы":$args,"результат":$result};
  ("file://" + ($fixture|split("/")|map(@uri)|join("/")) + "/") as $base |
  check("file-init-base";"init(string:String)";{"1":($base|tojson),"сохранить":"file-init-base"};
        "\"@file-init-base\""),
  (
    ({id:"explicit-dir",path:"missing",hint:"isDirectory",dir:true,relative:true},
     {id:"explicit-file",path:"target/",hint:"notDirectory",dir:false,relative:true},
     {id:"infer-dir",path:"missing/",hint:"inferFromPath",dir:true,relative:true},
     {id:"check-dir",path:"target",hint:"checkFileSystem",dir:true,relative:true},
     {id:"check-file",path:"target/value",hint:"checkFileSystem",dir:false,relative:true},
     {id:"absolute-dir",path:($fixture+"/target"),hint:"checkFileSystem",dir:true,relative:false}) as $case |
    ("file-init-"+$case.id) as $slot |
    check($slot;"init(filePath:String,directoryHint:URL.DirectoryHint,relativeTo:URL?)";
          {"1":($case.path|tojson),"2":("@"+$case.hint),
           "3":(if $case.relative then "@file-init-base" else "null" end),"сохранить":$slot};
          ("@"+$slot|tojson)),
    check($slot+"-directory";"hasDirectoryPath(URL)";{"1":("@"+$slot)};($case.dir|tojson))
  ),
  check("file-init-relative-string";"relativeString(URL)";{"1":"@file-init-explicit-dir"};"\"missing/\""),
  check("file-init-absolute-string";"absoluteString(URL)";{"1":"@file-init-absolute-dir"};
        ($base+"target/"|tojson)),
  check("file-init-checked-file-string";"absoluteString(URL)";{"1":"@file-init-check-file"};
        ($base+"target/value"|tojson))
)
,
(
  def check($id;$name;$args;$result):
    {id:$id,"операция":("FoundationEssentials.URL."+$name),"аргументы":$args,"результат":$result};
  ("file://" + ($fixture|split("/")|map(@uri)|join("/")) + "/") as $base |
  check("cwd-value";"currentDirectory()";{"сохранить":"cwd"};"\"@cwd\""),
  check("cwd-url";"absoluteString(URL)";{"1":"@cwd"};($base|tojson)),
  check("cwd-directory";"hasDirectoryPath(URL)";{"1":"@cwd"};"true"),
  check("cwd-as-implicit-base";"init(filePath:String,directoryHint:URL.DirectoryHint,relativeTo:URL?)";
        {"1":"\"target/value\"","2":"@checkFileSystem","3":"null","сохранить":"cwd-relative"};
        "\"@cwd-relative\""),
  check("cwd-implicit-base";"baseURL(URL)";
        {"1":"@cwd-relative","сохранить":"cwd-saved-base"};"\"@cwd-saved-base\""),
  check("cwd-base-matches";"==(URL,URL)";{"1":"@cwd","2":"@!cwd-saved-base"};"true"),
  check("cwd-relative-resolved";"absoluteString(URL)";{"1":"@cwd-relative"};($base+"target/value"|tojson)),
  check("cwd-relative-is-file";"hasDirectoryPath(URL)";{"1":"@cwd-relative"};"false")
)
,
(
  def check($id;$op;$args;$result):
    {id:$id,"операция":$op,"аргументы":$args,"результат":$result};
  "FoundationEssentials.URL.Template.Value.list([String])" as $list |
  "Foundation.URL.Template.init(String)" as $template |
  "Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])" as $expand |
  "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws" as $dictionary |
  check("template-list-name";"Foundation.URL.Template.VariableName.init(String)";
        {"1":"\"items\"","сохранить":"template-list-name"};"\"@template-list-name\""),
  (
    ({id:"nonempty",items:["a/b","x y","a/b"]},{id:"empty",items:[]}) as $case |
    ("template-list-"+$case.id) as $slot |
    check($slot;$list;{"1":($case.items|tojson),"сохранить":$slot};("@"+$slot|tojson)),
    check($slot+"-dictionary";$dictionary;
          {"1":"@[\"template-list-name\"]","2":("@"+([$slot]|tojson)),"сохранить":($slot+"-dictionary")};
          ("@"+$slot+"-dictionary"|tojson))
  ),
  (
    ({id:"expand",pattern:"https://h.example.invalid/search{?items*}",values:"nonempty",
      address:"https://h.example.invalid/search?items=a%2Fb&items=x%20y&items=a%2Fb"},
     {id:"join",pattern:"https://h.example.invalid/search{?items}",values:"nonempty",
      address:"https://h.example.invalid/search?items=a%2Fb,x%20y,a%2Fb"},
     {id:"omit",pattern:"https://h.example.invalid/search{?items*}",values:"empty",
      address:"https://h.example.invalid/search"}) as $case |
    ("template-list-"+$case.id) as $slot |
    check($slot;$template;{"1":($case.pattern|tojson),"сохранить":$slot};("@"+$slot|tojson)),
    check($slot+"-url";$expand;
          {"1":("@!"+$slot),"2":("@template-list-"+$case.values+"-dictionary"),"сохранить":($slot+"-url")};
          ("@"+$slot+"-url"|tojson)),
    check($slot+"-result";"FoundationEssentials.URL.absoluteString(URL)";
          {"1":("@!"+$slot+"-url")};($case.address|tojson))
  )
)
,
(
  def check($id;$op;$args;$result):
    {id:$id,"операция":$op,"аргументы":$args,"результат":$result};
  "FoundationEssentials.URL.Template.Value.associativeList([[String]])" as $list |
  "Foundation.URL.Template.init(String)" as $template |
  "Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])" as $expand |
  "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws" as $dictionary |
  (
    ({id:"short",pairs:[["x"]],code:22},{id:"long",pairs:[["x","y","z"]],code:22},
     {id:"duplicate",pairs:[["x","1"],["x","2"]],code:17},
     {id:"unicode-duplicate",pairs:[["é","1"],["e\u0301","2"]],code:17}) |
    {id:("template-pairs-reject-"+.id),"операция":$list,
     "аргументы":{"1":(.pairs|tojson),"сохранить":"template-pairs-nonempty"},
     "ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":.code}}
  ),
  (
    ({id:"nonempty",pairs:[["z/b","v &"],["a",""]]}, {id:"empty",pairs:[]}) as $case |
    ("template-pairs-"+$case.id) as $slot |
    check($slot;$list;{"1":($case.pairs|tojson),"сохранить":$slot};
          ("@"+$slot|tojson)),
    check($slot+"-dictionary";$dictionary;
          {"1":"@[\"template-list-name\"]","2":("@"+([$slot]|tojson)),
           "сохранить":($slot+"-dictionary")};("@"+$slot+"-dictionary"|tojson))
  ),
  (
    ({id:"expand",pattern:"https://h.example.invalid/search{?items*}",values:"nonempty",
      address:"https://h.example.invalid/search?z%2Fb=v%20%26&a="},
     {id:"join",pattern:"https://h.example.invalid/search{?items}",values:"nonempty",
      address:"https://h.example.invalid/search?items=z%2Fb,v%20%26,a,"},
     {id:"omit",pattern:"https://h.example.invalid/search{?items*}",values:"empty",
      address:"https://h.example.invalid/search"}) as $case |
    ("template-pairs-"+$case.id) as $slot |
    check($slot;$template;{"1":($case.pattern|tojson),"сохранить":$slot};("@"+$slot|tojson)),
    check($slot+"-url";$expand;
          {"1":("@!"+$slot),"2":("@template-pairs-"+$case.values+"-dictionary"),"сохранить":($slot+"-url")};
          ("@"+$slot+"-url"|tojson)),
    check($slot+"-result";"FoundationEssentials.URL.absoluteString(URL)";
          {"1":("@!"+$slot+"-url")};($case.address|tojson))
  )
)
,
(
  "https://u%20x:p%40s@example.invalid:8443/a%20b?q=x%2By#f%20g" as $encoded |
  row("range-source";"init(string:String)";{"1":($encoded|tojson),"сохранить":"range-source"};"\"@range-source\""),
  (
    ({property:"Scheme",part:"https"},{property:"User",part:"u%20x"},
     {property:"Password",part:"p%40s"},{property:"Host",part:"example.invalid"},
     {property:"Port",part:"8443"},{property:"Path",part:"/a%20b"},
     {property:"Query",part:"q=x%2By"},{property:"Fragment",part:"f%20g"}) as $case |
    ($encoded|index($case.part)) as $lower |
    row("range-"+$case.property;("rangeOf"+$case.property+"(URLComponents)");
        {"1":"@!range-source"};([$lower,($lower+($case.part|length))]|tojson))
  ),
  row("range-empty-query-source";"init(string:String)";
      {"1":"\"https://example.invalid/?\"","сохранить":"range-empty-query"};"\"@range-empty-query\""),
  row("range-empty-query";"rangeOfQuery(URLComponents)";{"1":"@!range-empty-query"};"[25,25]"),
  row("range-absent-fragment";"rangeOfFragment(URLComponents)";{"1":"@!range-empty-query"};"null"),
  row("range-change-path";"path(URLComponents,String) set";{"1":"@query-target","2":"\"/a b\""};"null"),
  row("range-updated-path";"rangeOfPath(URLComponents)";{"1":"@query-target"};"[0,6]")
)
,
(
  def check($id;$name;$args;$result):
    {id:$id,"операция":("FoundationEssentials.URL."+$name),"аргументы":$args,"результат":$result};
  "appending(URL,components:[String],directoryHint:URL.DirectoryHint)" as $copy |
  "append(URL,components:[String],directoryHint:URL.DirectoryHint) mutating" as $edit |
  check("components-many-copy";$copy;
        {"1":"@!modern-path-source","2":(["a/b","x y","z"]|tojson),"3":"@isDirectory","сохранить":"components-many-copy"};
        "\"@components-many-copy\""),
  check("components-many-result";"absoluteString(URL)";
        {"1":"@components-many-copy"};"\"https://h.example.invalid/root/a%2Fb/x%20y/z/\""),
  check("components-many-source";"absoluteString(URL)";
        {"1":"@!modern-path-source"};"\"https://h.example.invalid/root/\""),
  check("components-many-edit";$edit;
        {"1":"@components-many-copy","2":(["d/e","f"]|tojson),"3":"@notDirectory"};
        "null"),
  check("components-many-edited";"absoluteString(URL)";
        {"1":"@components-many-copy"};"\"https://h.example.invalid/root/a%2Fb/x%20y/z/d%2Fe/f\""),
  (
    ({id:"copy",name:$copy,source:"@!modern-path-source"},{id:"edit",name:$edit,source:"@components-many-copy"}) |
    {id:("components-many-empty-"+.id),"операция":("FoundationEssentials.URL."+.name),
      "аргументы":{"1":.source,"2":"[]","3":"@isDirectory"},
      "ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":22}}
  ),
  check("components-many-kept";"absoluteString(URL)";
        {"1":"@components-many-copy"};"\"https://h.example.invalid/root/a%2Fb/x%20y/z/d%2Fe/f\""),
  (
    ({id:"directory",last:"step",dir:true},{id:"file",last:"value",dir:false}) as $case |
    ("components-many-checked-"+$case.id) as $slot |
    check($slot;$copy;
          {"1":"@!file-init-base","2":(["target",$case.last]|tojson),"3":"@checkFileSystem","сохранить":$slot};
          ("@"+$slot|tojson)),
    check($slot+"-flag";"hasDirectoryPath(URL)";{"1":("@"+$slot)};($case.dir|tojson))
  )
)
