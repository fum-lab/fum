# Слой NSView имеет начало координат внизу. Родитель NSScrollView отсчитывает от верха.
def call($id;$op;$args): {id:$id,"операция":$op,"аргументы":$args};
def save($name): {"сохранить":$name};
def layer($name;$op;$args): call($name;"QuartzCore.CALayer."+$op;$args);
42 as $h | 2 as $scale | (1/$scale) as $dy |
call("triangle";"AppKit.NSView.init(frame:Foundation.NSRect)";save("triangle")+{"1":([[15,300-16-$h],[50,$h]]|tojson)}),
layer("base";"init()";save("base")),
call("assignBase";"AppKit.NSView.layer(NSView,QuartzCore.CALayer?) set";{"1":"@triangle","2":"@?base"}),
call("backBase";"AppKit.NSView.wantsLayer(NSView,Bool) set";{"1":"@triangle","2":"true"}),
call("blue";"AppKit.NSColor.init(srgbRed:CGFloat,green:CGFloat,blue:CGFloat,alpha:CGFloat)";save("blue")+{"1":"0.07","2":"0.37","3":"0.95","4":"1"}),
call("blueCG";"AppKit.NSColor.cgColor(NSColor)";save("blueCG")+{"1":"@blue"}),
(range(0;$h*$scale) as $i |
  ("stripe"+($i|tostring)) as $name |
  ($i*$dy) as $y |
  (($h-$y-$dy/2)/(3|sqrt)) as $half |
  layer($name;"init()";save($name)),
  layer($name+"Frame";"frame(CALayer,CGRect) set";{"1":("@"+$name),"2":([[25-$half,$y],[2*$half,$dy]]|tojson)}),
  layer($name+"Color";"backgroundColor(CALayer,CoreGraphics.CGColor?) set";{"1":("@"+$name),"2":"@?blueCG"}),
  layer($name+"Add";"addSublayer(CALayer,CALayer)";{"1":"@base","2":("@"+$name)})
),
call("insertTriangle";"AppKit.NSView.addSubview(NSView,NSView)";{"1":"@host","2":"@triangle"}),
call("frontTriangle";"AppKit.NSWindow.orderFrontRegardless(NSWindow)";{"1":"@window"}),
call("displayTriangle";"AppKit.NSWindow.display(NSWindow)";{"1":"@window"}),
call("numberTriangle";"AppKit.NSWindow.windowNumber(NSWindow)";{"1":"@window"})
