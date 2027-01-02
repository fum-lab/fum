# Хост передаёт события и показывает полученный от гостя кадр PPM.
lassign $argv kernel ramdisk
set probe [expr {[lindex $argv 2] eq "--проверить-свайп"}]
if {[file tail $kernel] eq "FUMOS.Image"} {
    set guest FUMOS
    set boot fumos
} else {
    set guest "Linux ARM64"
    set boot {console=hvc0 quiet panic=1 rdinit=/init}
}
set check [expr {[info exists env(FUMA_CHECK_LINUX)] && $env(FUMA_CHECK_LINUX) eq "1"}]
wm title . "FUMA — $guest · Apple VM"
wm geometry . 800x570
wm minsize . 240 320
image create photo sheet
image create photo alternate
set cached 0
set alternateFrame 0
set lastSize {}
proc restartBlink {} {
    after cancel blink
    .screen configure -image sheet
    if {!$::check && !$::closing && [focus] ne ""} {after 500 blink}
}
proc blink {} {
    if {$::closing || $::check || [focus] eq ""} {return}
    if {!$::busy && ![llength $::queue] && [llength $::lastSize]} {
        if {!$::cached} {
            # Запросить у гостя вторую фазу только один раз для этого кадра.
            lappend ::queue [list {*}$::lastSize 34816 34816]
            sendNext
            return
        }
        .screen configure -image [expr {[.screen cget -image] eq "sheet" ? "alternate" : "sheet"}]
    }
    after 500 blink
}
label .screen -image sheet -background white -borderwidth 0 -highlightthickness 0
pack .screen -fill both -expand 1
set ready 0
set busy 0
set closing 0
set count 0
set buffer ""
set queue {}
proc fail {why} {
    if {$::probe} {
        if {!$::closing && [info exists ::vm]} {catch {puts $::vm "0 0 0 0"}}
        probeResult "FAIL $why"
    }
    puts stderr $why
    if {!$::check && !$::probe} {tk_messageBox -icon error -message $why}
    exit 1
}
proc bgerror {why} {fail $why}
proc stop {} {
    if {$::closing} return
    set ::closing 1
    wm withdraw .
    puts $::vm "0 0 0 0"
    after 4000 {fail "$::guest не завершился"}
}
proc sendNext {} {
    global busy ready closing queue vm header size
    if {!$ready || $busy || $closing || ![llength $queue]} return
    set command [lindex $queue 0]
    lassign $command w h dx dy
    set ::alternateFrame [expr {$dx==34816 && $dy==34816}]
    set ::preview [expr {abs($dx-50000)<=2048}]
    set ::strip 0
    if {$::preview && $::stripsEnabled} {lset command 2 [expr {$dx+10000}]}
    set ::lastSize [list $w $h]
    set queue [lrange $queue 1 end]
    set header "P6\n$w $h\n255\n"
    set size [expr {[string length $header]+3*$w*$h}]
    set busy 1
    if {$::probe} {unset -nocomplain ::firstChunk}
    puts $vm [join $command]
}
proc dropPendingMotion {} {
    if {[llength $::queue] && abs([lindex $::queue end 2]-50000)<=2048} {
        set ::queue [lrange $::queue 0 end-1]
    }
}
proc request {dx dy args} {
    if {$::closing || !$::ready} return
    after cancel blink
    .screen configure -image sheet
    set w [expr {min(2048,[winfo width .screen])}]
    set h [expr {min(2048,[winfo height .screen])}]
    if {$w<2 || $h<2} return
    # Объединяем соседние движения. Отпускание идёт за последним предпросмотром.
    if {abs($dx-50000)<=2048} {
        dropPendingMotion
    } elseif {($dx || $dy) && [info exists ::padX]} {
        # Дискретный ввод не должен обгонять ожидающее завершение жеста.
        finishPad
    }
    # Нулевой dx бывает и у завершённого вертикального жеста.
    # Объединяем только соседние одинаковые запросы перерисовки.
    set command [list $w $h $dx $dy {*}$args]
    if {$dx!=0 || $dy!=0 || [lindex $::queue end] ne $command} {
        lappend ::queue $command
    }
    sendNext
}
proc receive {} {
    global vm buffer ready busy closing count size header check queue
    append buffer [read $vm 65536]
    if {$::probe && ![info exists ::firstChunk] && [string length $buffer]} {
        set ::firstChunk [clock clicks -microseconds]
    }
    if {[eof $vm]} {
        if {!$closing || $buffer ne "FUMA:OK\n"} {fail "Обрыв сеанса $::guest"}
        if {$::probe && $::stage eq "done"} {probeResult PASS}
        if {$check} {
            if {$count!=4} {fail "Неполная проверка $::guest"}
            set result [open [file join [file dirname $::ramdisk] checked] {WRONLY CREAT EXCL}]
            puts $result $count
            close $result
        }
        exit 0
    }
    if {!$ready} {
        if {[string length $buffer]<11} return
        set greeting [string range $buffer 0 10]
        set ::stripsEnabled [expr {$greeting eq "FUMA:RGB01\n"}]
        # READY встречается и у гостей, читающих только четыре поля вместо восьми.
        if {$::boot eq "fumos" && $greeting eq "FUMA:READY\n"} {
            fail "Устаревший протокол FUMOS. Обновите образ через сборку macOS."
        }
        if {!$::stripsEnabled && $greeting ne "FUMA:READY\n"} {fail "Ошибка запуска FUMA в $::guest"}
        set buffer [string range $buffer 11 end]
        if {$::boot eq "fumos" && [info exists ::env(FUMA_TYPING)]} {
            switch -exact -- $::env(FUMA_TYPING) {
                1 {puts $::vm "FUMA:TYPING01"}
                en - ru {puts $::vm "FUMA:TYPING01 $::env(FUMA_TYPING)"}
            }
        }
        set ready 1
        if {$check} {
            set queue {{800 570 0 0} {400 801 -90 0} {640 480 -90 0} {800 570 -90 0}}
            sendNext
        } else {request 0 0}
    }
    if {!$busy} return
    if {$::preview && !$::strip && [string length $buffer]>=3 && [string index $buffer 0] ne "P"} {
        set prefix [string range $buffer 0 23]
        if {![regexp {^([LR])6\n([1-9][0-9]{0,3}) } $prefix _ dir n]} {
            if {[string length $buffer]<8} return
            fail "Ошибка заголовка полосы"
        }
        lassign $::lastSize w h
        if {$n>=$w || [image width sheet]!=$w || [image height sheet]!=$h} {fail "Размер полосы"}
        set ::strip [expr {$dir eq "L"?-$n:$n}]
        set header "${dir}6\n$n $h\n255\n"
        set size [expr {[string length $header]+3*$n*$h}]
    }
    if {[string length $buffer]<$size} return
    # Сравниваем только префикс, сохраняя RGB в байтовом представлении.
    if {[string range $buffer 0 [expr {[string length $header]-1}]] ne $header} {
        fail "Ошибка заголовка кадра $::guest"
    }
    set data [string range $buffer 0 [expr {$size-1}]]
    set buffer [string range $buffer $size end]
    if {$::alternateFrame} {
        set busy 0
        if {![llength $queue] && !$closing} {
            alternate configure -data $data -format ppm
            set ::cached 1
            if {[focus] ne ""} {after cancel blink; blink}
        }
        sendNext
        return
    }
    if {$::probe} {set ::beforeTk [clock clicks -microseconds]}
    # put заменяет пиксели на месте, но не уменьшает фотографию при смене размера.
    if {$::strip} {
        lassign $::lastSize w h
        set n [expr {abs($::strip)}]
        set x [expr {$::strip<0?$n:0}]
        sheet copy sheet -from $x 0 [expr {$x+$w-$n}] $h -to [expr {$n-$x}] 0
        sheet put [string replace $data 0 0 P] -format ppm -to [expr {$x?$w-$n:0}] 0
    } elseif {$::preview && $::lastSize eq [list [image width sheet] [image height sheet]]} {
        sheet put $data -format ppm
    } else {
        sheet configure -data $data -format ppm
    }
    if {$::probe} {set ::afterTk [clock clicks -microseconds]}
    set ::cached 0
    if {!$check && !$::probe && !$::preview} {restartBlink}
    incr count
    if {!$check && !$::probe && $count==1} {
        close [open [file join [file dirname $::ramdisk] ready] w]
        showWindow
    }
    set busy 0
    if {$::probe} {
        set ::receivedAt [clock clicks -microseconds]
        if {$::strip} {
            lassign $::lastSize w h
            set rgb [string range [sheet data -format ppm] end-[expr {3*$w*$h-1}] end]
        } else {set rgb [string range $data [string length $header] end]}
        checkSwipe $rgb $::preview
    }
    if {$check} {
        if {$data ne [read $::ref $size]} {fail "Расхождение кадра $count"}
        if {$count==4} {stop; return}
    }
    sendNext
}
if {$check} {
    wm withdraw .
    set ref [open [file join [file dirname $ramdisk] листы.ppm] rb]
    after 20000 {fail "Истекло время проверки $::guest"}
}
# vfkit требует терминал на входе. Сохраняем канал Tk в дескрипторе 3 до
# открытия терминала и возвращаем его на stdout гостя для прямой передачи RGB.
set cmd [list /bin/bash -c {exec 3>&1; exec "$@"} bash \
    /usr/bin/script -q /dev/null /bin/bash -c {stty raw -echo; exec "$@" >&3 3>&-} bash \
    vfkit --log-level error -m 256 -k $kernel -i $ramdisk -C $boot -d virtio-serial,stdio]
set vm [open [linsert $cmd 0 |] r+]
fconfigure $vm -translation binary -buffersize 65536 -buffering none -blocking 0
fileevent $vm readable receive
after 12000 {if {!$ready} {fail "$::guest не подтвердил готовность"}}
wm protocol . WM_DELETE_WINDOW stop
bind . <Command-w> stop
set commandHID 0
# Tk Aqua 9 хранит виртуальный код macOS в старшем байте %k.
# Позиции kVK_ANSI по порядку USB HID 4–56, с пропусками для служебных клавиш.
set ansiCodes {
    0 11 8 2 14 3 5 4 34 38 40 37 46 45 31 35 12 15 1 17 32 9 13 7 16 6
    18 19 20 21 23 22 26 28 25 29
    - - - - - 27 24 33 30 42 - 41 39 50 43 47 44
}
proc keyboard {release key state chars {raw {}}} {
    set special {Return 40 Escape 41 BackSpace 42 space 44 Right 79 Left 80 Down 81 Up 82 KP_Enter 88
                 comma 54 less 54 period 55 greater 55
                 Shift_L 225 Shift_R 229 Command_L 227 Command_R 231 Meta_L 227 Meta_R 231}
    set position -1
    if {$raw ne {} && [tk windowingsystem] eq "aqua" && $::tk_version >= 9} {
        set position [lsearch -exact $::ansiCodes [expr {($raw >> 24) & 255}]]
    }
    if {$position >= 0} {
        set hid [expr {4+$position}]
    } elseif {[dict exists $special $key]} {
        set hid [dict get $special $key]
    } elseif {[regexp {^[0-9]$} $key]} {
        set hid [expr {$key==0 ? 39 : 29+$key}]
    } elseif {[regexp {^[A-Za-z]$} $key]} {
        set hid [expr {4+[scan [string tolower $key] %c]-97}]
    } else {set hid 255}
    set cp 0
    if {[string length $chars]==1} {scan $chars %c cp}
    set flags [expr {($state & 1) | (($state & 4)>>1) | (($state & 16)>>2) | ($state & 8)}]
    # Tk может передать модификатор только маской следующего события.
    if {$hid==227 || $hid==231} {
        set ::commandHID [expr {$release ? 0 : $hid}]
        set flags [expr {$release ? ($flags & ~8) : ($flags | 8)}]
    } elseif {($flags & 8) && !$::commandHID} {
        set ::commandHID 227
        request [expr {35000+227+256*$flags}] 0
    } elseif {!($flags & 8) && $::commandHID} {
        request [expr {35000+$::commandHID+256*$flags+4096}] 0
        set ::commandHID 0
    }
    request [expr {35000+$hid+256*$flags+4096*$release}] $cp
}
# Tk Aqua превращает один isARepeat в два соседних события с общими
# номером, временем, кодом и модификаторами. Ждём только до опустошения очереди.
set pendingRelease {}
proc flushRelease {} {
    if {$::pendingRelease eq {}} return
    lassign $::pendingRelease stamp args
    set ::pendingRelease {}
    after cancel flushRelease
    keyboard 1 {*}$args
}
proc aquaKey {release key state chars raw time serial} {
    set stamp [list $serial $time $raw $state]
    if {!$release && [lindex $::pendingRelease 0] eq $stamp} {
        after cancel flushRelease
        set ::pendingRelease {}
        return
    }
    flushRelease
    if {$release} {
        set ::pendingRelease [list $stamp [list $key $state $chars $raw]]
        after idle flushRelease
    } else {
        keyboard 0 $key $state $chars $raw
    }
}
bind . <KeyPress> {aquaKey 0 %K %s %A %k %t %#}
bind . <KeyRelease> {aquaKey 1 %K %s %A %k %t %#}
proc motionDelta {d} {
    return [expr {max(-2048,min(2048,$d))}]
}
proc motionFrame {x y} {
    request [expr {50000+[motionDelta $x]}] [motionDelta $y]
}
proc finishPad {} {
    after cancel finishPad
    if {![info exists ::padX]} return
    set x [motionDelta $::padX]
    set y [motionDelta $::padY]
    unset ::padX ::padY
    request $x $y
}
proc pad {x y} {
    if {![info exists ::padX]} {set ::padX 0; set ::padY 0}
    # Tk передаёт приращения. Ограничиваем только координаты пакета гостя.
    incr ::padX $x
    incr ::padY $y
    motionFrame $::padX $::padY
    after cancel finishPad
    after 100 finishPad
}
if {[llength [info commands tk::PreciseScrollDeltas]]} {
    bind . <TouchpadScroll> {flushRelease; pad {*}[tk::PreciseScrollDeltas %D]}
}
bind . <Shift-MouseWheel> {flushRelease; pad [expr {%D*12}] 0}
bind . <MouseWheel> {flushRelease; request 0 [expr {max(-600,min(600,%D*12))}]}
bind .screen <B1-Motion> {
    if {[info exists startX]} {
        set peak [expr {max($peak,abs(%x-$startX),abs(%y-$startY))}]
        motionFrame [expr {%x-$startX}] [expr {%y-$startY}]
    }
}
bind .screen <ButtonPress-1> {
    flushRelease
    finishPad
    if {[info exists startX]} {
        dropPendingMotion
        request 0 0
    }
    set startX %x; set startY %y; set peak 0
}
bind .screen <ButtonRelease-1> {
    if {[info exists startX]} {
        set dx [expr {%x-$startX}]
        set dy [expr {%y-$startY}]
        set x [expr {%x-max(0,([winfo width .screen]-2048)/2)}]
        set y [expr {%y-max(0,([winfo height .screen]-2048)/2)}]
        request 53000 [expr {min(2048,max($peak,abs($dx),abs($dy)))}] $x $y \
            [motionDelta $dx] [motionDelta $dy]
        unset startX startY peak
    }
}
proc cancelMotion {} {
    if {[info exists ::padX] || [info exists ::startX]} {dropPendingMotion}
    after cancel finishPad
    unset -nocomplain ::padX ::padY ::startX ::startY ::peak
}
bind .screen <Configure> {
    cancelMotion
    after cancel {request 0 0}
    after 100 {request 0 0}
}
proc showWindow {} {
    wm deiconify .
    raise .
    focus -force .screen
}
if {$probe} {
    source [file join [file dirname [info script]] проверить-свайп.tcl]
} elseif {!$check} {
    bind . <FocusIn> {restartBlink}
    bind . <FocusOut> {flushRelease; cancelMotion; after cancel blink; .screen configure -image sheet; set ::commandHID 0; request 35000 0}
    set activate [open [file join [file dirname $ramdisk] activate] r+]
    fconfigure $activate -blocking 0
    fileevent $activate readable {if {[gets $activate command]>=0 && $command eq "show"} {showWindow}}
    showWindow
}
