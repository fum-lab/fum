# Вход — видимая рамка главного экрана в пунктах AppKit.
# Выход — команды штатного потока нативных вызовов FUMA.
def call($id; $op; $args; $save):
  {id:$id, "операция":(if ($op|test("^(QuartzCore|CoreGraphics)\\.")) then $op else "AppKit."+$op end),
   "аргументы":(($args | to_entries | map({key:(.key+1|tostring), value:
       (.value | if type=="string" and startswith("@") then . else tojson end)}) | from_entries)
     + (if $save == null then {} else {"сохранить":$save} end))};
def doCall($id; $op; $args): call($id; $op; $args; null);
def obj($id; $op; $args): call($id; $op; $args; $id);
def rect($name; $r): obj($name;"CoreGraphics.CGRect.init(x:CGFloat,y:CGFloat,width:CGFloat,height:CGFloat)";$r);
def window($id; $title; $subtitle; $r):
  rect($id+"Rect";$r),
  obj($id;"NSWindow.init(contentRect:Foundation.NSRect,styleMask:NSWindow.StyleMask,backing:NSWindow.BackingStoreType,defer:Bool)";
    ["@"+$id+"Rect","@style","@back",false]),
  doCall($id+"Keep";"NSWindow.isReleasedWhenClosed(NSWindow,Bool) set";["@"+$id,false]),
  doCall($id+"Name";"NSWindow.title(NSWindow,String) set";["@"+$id,$title]),
  doCall($id+"Hint";"NSWindow.subtitle(NSWindow,String) set";["@"+$id,$subtitle]),
  doCall($id+"Title";"NSWindow.title(NSWindow)";["@"+$id]);
def paint($id; $rgb):
  obj($id;"NSColor.init(srgbRed:CGFloat,green:CGFloat,blue:CGFloat,alpha:CGFloat)";$rgb+[1]),
  obj($id+"CG";"NSColor.cgColor(NSColor)";["@"+$id]);
def layer($id; $r; $radius; $paint):
  rect($id+"Rect";$r),
  obj($id;"QuartzCore.CALayer.init()";[]),
  doCall($id+"Frame";"QuartzCore.CALayer.frame(CALayer,CGRect) set";["@"+$id,"@"+$id+"Rect"]),
  doCall($id+"Radius";"QuartzCore.CALayer.cornerRadius(CALayer,CGFloat) set";["@"+$id,$radius]),
  doCall($id+"Fill";"QuartzCore.CALayer.backgroundColor(CALayer,CoreGraphics.CGColor?) set";["@"+$id,"@?"+$paint+"CG"]),
  doCall($id+"Attach";"QuartzCore.CALayer.addSublayer(CALayer,CALayer)";["@surface","@"+$id]);
def show($id):
  doCall("show"+$id;"NSWindow.orderFrontRegardless(NSWindow)";["@"+$id]),
  doCall("show"+$id+"Display";"NSWindow.display(NSWindow)";["@"+$id]),
  doCall("show"+$id+"Number";"NSWindow.windowNumber(NSWindow)";["@"+$id]),
  doCall("show"+$id+"Visible";"NSWindow.isVisible(NSWindow)";["@"+$id]);

. as [[$x,$y],[$w,$h]] |
if ([$x,$y,$w,$h]|all(type=="number")) and $w>=920 and $h>=440 then . else error("Для двух окон нужно 920 × 440 пунктов") end |
($x+(($w-904)/2|floor)) as $left | ($y+(($h-380)/2|floor)) as $bottom |
obj("app";"NSApplication.shared()";[]),
obj("regular";"NSApplication.ActivationPolicy.regular()";[]),
doCall("showPolicy";"NSApplication.setActivationPolicy(NSApplication,NSApplication.ActivationPolicy)";["@app","@regular"]),
obj("style";"NSWindow.StyleMask.init(rawValue:UInt)";[7]),
obj("back";"NSWindow.BackingStoreType.buffered()";[]),
window("canvas";"FUMA · Сигнал";"QuartzCore   /   33 слоя";[$left,$bottom,480,300]),
rect("bounds";[0,0,480,300]),
obj("view";"NSView.init(frame:Foundation.NSRect)";["@bounds"]),
doCall("backed";"NSView.wantsLayer(NSView,Bool) set";["@view",true]),
doCall("mount";"NSWindow.contentView(NSWindow,NSView?) set";["@canvas","@?view"]),
obj("surface";"QuartzCore.CALayer.init()";[]),
doCall("host";"NSView.layer(NSView,QuartzCore.CALayer?) set";["@view","@?surface"]),
paint("night";[0.055,0.083,0.155]),
doCall("background";"QuartzCore.CALayer.backgroundColor(CALayer,CoreGraphics.CGColor?) set";["@surface","@?nightCG"]),
(range(0;33) as $i | ($i/32) as $t |
  ([10,18,30,48,32,20,42,76,124,170,112,66,42,64,116,180,224,168,106,68,38,54,88,132,96,60,32,20,38,52,32,18,10][$i]) as $height |
  ("ink"+($i|tostring)) as $ink |
  paint($ink;[0.12+0.87*$t,0.83-0.47*($t*3.14159|sin),0.86-0.50*pow($t;3)]),
  layer("bar"+($i|tostring);[44+12*$i,150-$height/2,8,$height];4;$ink)),
doCall("lastBar";"QuartzCore.CALayer.frame(CALayer)";["@bar32"]),
window("editor";"FUMA · Блокнот";"AppKit   /   Введите текст";[$left+504,$bottom,400,300]),
obj("scroll";"NSTextView.scrollableTextView()";[]),
obj("doc";"NSScrollView.documentView(NSScrollView)";["@scroll"]),
# Два перехода к родителю дают NSView? самой прокрутки. Сохраняем
# редактор внутри NSClipView, чтобы текст начинался сверху.
obj("clip";"NSView.superview(NSView)";["@!doc"]),
obj("viewport";"NSView.superview(NSView)";["@!clip"]),
doCall("edit";"NSWindow.contentView(NSWindow,NSView?) set";["@editor","@viewport"]),
obj("toolbar";"NSToolbar.init()";[]),
obj("fonts";"NSToolbarItem.Identifier.showFonts()";[]),
obj("colors";"NSToolbarItem.Identifier.showColors()";[]),
doCall("tools";"NSWindow.toolbar(NSWindow,NSToolbar?) set";["@editor","@?toolbar"]),
doCall("addFonts";"NSToolbar.insertItem(NSToolbar,NSToolbarItem.Identifier,Int)";["@toolbar","@fonts",0]),
doCall("addColors";"NSToolbar.insertItem(NSToolbar,NSToolbarItem.Identifier,Int)";["@toolbar","@colors",1]),
doCall("visible";"NSToolbar.isVisible(NSToolbar,Bool) set";["@toolbar",true]),
doCall("toolbarVisible";"NSToolbar.isVisible(NSToolbar)";["@toolbar"]),
doCall("editorBounds";"NSView.bounds(NSView)";["@!viewport"]),
obj("attached";"NSView.enclosingScrollView(NSView)";["@!doc"]),
obj("document";"NSScrollView.documentView(NSScrollView)";["@!attached"]),
doCall("documentBounds";"NSView.bounds(NSView)";["@!document"]),
doCall("canvasVisible";"NSWindow.isVisible(NSWindow)";["@canvas"]),
doCall("editorVisible";"NSWindow.isVisible(NSWindow)";["@editor"]),
show("canvas"),show("editor"),
doCall("showKey";"NSWindow.makeKey(NSWindow)";["@editor"]),
obj("showProcess";"NSRunningApplication.current()";[]),
obj("showOptions";"NSApplication.ActivationOptions.activateAllWindows()";[]),
doCall("showFront";"NSRunningApplication.activate(NSRunningApplication,NSApplication.ActivationOptions)";["@showProcess","@showOptions"]),
doCall("showActive";"NSApplication.activate(NSApplication)";["@app"]),
doCall("run";"NSApplication.run(NSApplication)";["@app"])
