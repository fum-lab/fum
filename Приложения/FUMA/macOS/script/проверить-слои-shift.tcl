# Отдельный сеанс проверки окна FUMOS с листом 400×801.
if {[llength $argv] != 3} {exit 2}
lassign $argv kernel ramdisk result
set argv [list $kernel $ramdisk --проверить-свайп $result 400x801 hidden]
source [file join [file dirname [info script]] окно-linux.tcl]
set stage input

# Эталонные кадры различаются только слоем клавиатуры.
set sequence {
    {save plainKeys}
    {tap 36 755} {different plainKeys} {save shiftedKeys}
    {tap 362 755} {match plainKeys}
}
proc shiftFrame {bit} {
    lappend ::sequence [list match [lindex {plainKeys shiftedKeys} $bit]]
}
foreach triple {000 001 010 011 100 101 110 111} {
    lassign [split $triple {}] screenShift leftShift rightShift
    foreach probeKey {screen left right} {
        # Заново создаём исходное состояние перед каждой пробой.
        if {$screenShift} {lappend sequence {tap 36 755}}
        if {$leftShift} {lappend sequence {keyboard 0 Shift_L 0 {}}}
        if {$rightShift} {lappend sequence [list keyboard 0 Shift_R $leftShift {}]}
        shiftFrame [expr {$triple ne "000"}]
        if {$probeKey ne "left"} {
            lappend sequence [list keyboard 1 Shift_L [expr {$leftShift || $rightShift}] {}]
        }
        if {$probeKey ne "right"} {
            lappend sequence [list keyboard 1 Shift_R [expr {$rightShift || ($probeKey eq "left" && $leftShift)}] {}]
        }
        if {$probeKey ne "screen" && $screenShift} {lappend sequence {tap 362 755}}
        shiftFrame [set ${probeKey}Shift]
        if {$probeKey eq "screen" && $screenShift} {lappend sequence {tap 362 755}}
        lappend sequence {request 35000 0} {match plainKeys}
    }
}
