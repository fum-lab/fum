# События проходят через привязки окна и консоль гостя.
# Время кадра произвольно. Допускаем вытеснение второго предпросмотра.
proc probeResult {message} {
    set file [open [lindex $::argv 3] {WRONLY CREAT EXCL}]
    puts $file $message
    close $file
}
proc probeEvent {pattern args} {
    event generate .screen $pattern -sendevent 1 {*}$args
}
proc swipe {dx {dy 0}} {
    probeEvent <TouchpadScroll> -delta [expr {($dx<<16)|($dy&65535)}]
}
proc checkSlide {frame left right offset} {
    set stride [expr {3*$::probeWidth}]
    if {[string length $frame]!=$stride*$::probeHeight} {fail "Размер кадра"}
    for {set y 0} {$y<$::probeHeight} {incr y} {
        set row [expr {$y*$stride}]
        set end [expr {$row+$stride-1}]
        set start [expr {$row+3*$offset}]
        set expected [string range $left $start $end]
        append expected [string range $right $row [expr {$start-1}]]
        if {[string range $frame $row $end] ne $expected} {
            fail "Сдвиг $offset, расхождение в строке $y"
        }
    }
}
proc tap {x y} {
    probeEvent <ButtonPress-1> -x $x -y $y
    probeEvent <ButtonRelease-1> -x $x -y $y
}
proc checkMark {pixels line} {
    set gray 0
    for {set y 6} {$y<36} {incr y} {
        set offset [expr {3*(400*($y+40*$line)+($line==4?347:16))}]
        for {set i $offset} {$i<$offset+30} {incr i 3} {
            if {[string range $pixels $i [expr {$i+2}]] eq "\xaa\xaa\xaa"} {incr gray}
        }
    }
    if {$gray<40} {fail "Нет заливки введённой буквы, строка $line"}
}
proc checkInput {pixels} {
    global sequence sample stage lastInput
    while {[llength $sequence]} {
        set action [lindex $sequence 0]
        set sequence [lrange $sequence 1 end]
        lassign $action op key
        switch $op {
            save {set sample($key) $pixels}
            mark {checkMark $pixels $key}
            afterDelete {
                # После удаления меняется метка первой буквы. Остальной кадр сохраняется.
                for {set y 0} {$y<801} {incr y} {
                    set row [expr {1200*$y}]
                    set line [string range $pixels $row [expr {$row+1199}]]
                    set expected [string range $sample($key) $row [expr {$row+1199}]]
                    if {$y>=6 && $y<36} {
                        set line [string replace $line 45 107 [string range $expected 45 107]]
                    }
                    if {$line ne $expected} {fail "После удаления изменился кадр в строке $y"}
                }
            }
            match {
                if {$pixels ne $sample($key)} {fail "Расхождение кадра ввода, $key после $lastInput"}
            }
            different {
                if {$pixels eq $sample($key)} {fail "Ввод не изменил кадр, $key"}
            }
            default {set lastInput $action; {*}$action; return}
        }
    }
    set stage done
    stop
}
proc checkBacklog {} {
    global busy queue
    if {$busy || [llength $queue]} {fail "Очередь уже занята"}
    # Удерживаем передачу, пока поступает серия событий.
    set busy 1
    for {set i 0} {$i<32} {incr i} {request 35000 0}
    set prefix $queue
    for {set i 0} {$i<50} {incr i} {pad 0 -1}
    if {[llength $queue]!=33 || [lindex $queue end] ne {400 801 50000 -50}} {
        fail "Не объединены промежуточные кадры"
    }
    finishPad
    set expected [linsert $prefix end {400 801 50000 -50} {400 801 0 -50}]
    if {$queue ne $expected} {
        fail "Потеря вертикального сдвига при занятом канале"
    }
    request 0 0
    request 0 0
    if {$queue ne [linsert $expected end {400 801 0 0}]} {
        fail "Потеря перерисовки при занятом канале"
    }
    set saved $queue
    pad -72 0
    cancelMotion
    finishPad
    if {$queue ne $saved} {fail "Отменённое движение осталось в очереди"}
    # При возврате с края сохраняется вся пройденная дистанция по обеим осям.
    set queue {}
    for {set i 0} {$i<24} {incr i} {swipe -100 100}
    if {$queue ne {{400 801 47952 2048}}} {fail "Выход за границы пакета сдвига"}
    for {set i 0} {$i<24} {incr i} {swipe 100 -100}
    finishPad
    if {$queue ne {{400 801 50000 0} {400 801 0 0}}} {
        fail "Возврат трекпада к началу оставил ложное смещение"
    }
    set queue {}
    swipe 3000 -3000
    finishPad
    if {$queue ne {{400 801 52048 -2048} {400 801 2048 -2048}}} {
        fail "Разные пределы предпросмотра и завершения"
    }
    set queue {}
    swipe -72
    probeEvent <ButtonPress-1> -x 120 -y 120
    probeEvent <B1-Motion> -x 192 -y 120
    probeEvent <ButtonRelease-1> -x 192 -y 120
    finishPad
    if {$queue ne {{400 801 49928 0} {400 801 -72 0} {400 801 50072 0} {400 801 53000 72 192 120 72 0}}} {
        fail "Перетаскивание мышью вытеснило движение трекпада"
    }
    set queue {}
    probeEvent <ButtonPress-1> -x 120 -y 120
    probeEvent <B1-Motion> -x 192 -y 120
    probeEvent <ButtonPress-1> -x 80 -y 120
    probeEvent <ButtonRelease-1> -x 80 -y 120
    if {$queue ne {{400 801 0 0} {400 801 53000 0 80 120 0 0}}} {
        fail "Новое нажатие сохранило прерванный сдвиг: $queue"
    }
    set queue {}
    # Tk Aqua вставляет искусственное отпускание с той же меткой события.
    foreach {phase time} {
        KeyPress 100 KeyRelease 600 KeyPress 600 KeyRelease 635 KeyPress 635
        KeyRelease 700 KeyPress 701 KeyRelease 800
    } {
        set event [string map [list %K a %s 0 %A a %k 97 %t $time %# 33] [bind . <$phase>]]
        {*}$event
    }
    update idletasks
    set pair {{400 801 35004 97} {400 801 39100 97}}
    if {$queue ne [concat $pair $pair]} {fail "Удержание и два нажатия: $queue"}
    set queue {}
    aquaKey 0 BackSpace 0 {} 0x33000008 100 1
    aquaKey 1 BackSpace 0 {} 0x33000008 600 2
    aquaKey 0 BackSpace 0 {} 0x33000008 600 2
    aquaKey 1 BackSpace 0 {} 0x33000008 700 3
    aquaKey 0 Right 0 {} 0x7c000000 700 3
    aquaKey 1 Right 0 {} 0x7c000000 701 4
    update idletasks
    if {$queue ne {{400 801 35042 0} {400 801 39138 0} {400 801 35079 0} {400 801 39175 0}}} {
        fail "Повтор удаления или потеря соседней клавиши: $queue"
    }
    set queue {}
    # Tk Aqua. Нажата двойка с Shift, отпущена после Shift.
    foreach {phase raw symbol state char} {
        KeyPress 322961472 at 1 @
        KeyRelease 318767154 2 0 2
        KeyPress 97 a 0 a
        KeyRelease 0x00000444 Cyrillic_ef 0 ф
        KeyPress 0xff000444 Cyrillic_ef 0 ф
    } {
        set event [string map [list %K $symbol %s $state %A $char %k $raw %t 900 %# 34] [bind . <$phase>]]
        {*}$event
    }
    if {$queue ne {{400 801 35287 64} {400 801 39127 50} {400 801 35004 97} {400 801 39100 1092} {400 801 35255 1092}}} {
        fail "Неверные HID и символы при смене Shift или раскладки: $queue"
    }
    set queue {}
    foreach binding {Up Down Option-Left Option-Right} {
        if {[bind . <$binding>] ne {}} {fail "Окно перехватило $binding"}
    }
    keyboard 0 Down 0 {} 0x7d000000
    keyboard 1 Down 0 {} 0x7d000000
    keyboard 0 Up 0 {} 0x7e000000
    keyboard 0 Right 16 {} 0x7c000000
    keyboard 0 Left 16 {} 0x7b000000
    if {$queue ne {{400 801 35081 0} {400 801 39177 0} {400 801 35082 0} {400 801 36103 0} {400 801 36104 0}}} {
        fail "Пакеты стрелок и Option расходятся с HID: $queue"
    }
    set queue {}
    set busy 0
}
proc queueKeys {} {
    set ::arrowStart [clock milliseconds]
    # Оба события повтора идут подряд через Tk. Отдельное нажатие через 1 мс.
    foreach {phase time} {
        KeyPress 100 KeyRelease 600 KeyPress 600 KeyRelease 700 KeyPress 701 KeyRelease 800
    } {
        probeEvent <$phase-Right> -time $time -serial 33 -when tail
    }
    foreach {phase time} {KeyPress 900 KeyRelease 910 KeyPress 920 KeyRelease 930} {
        probeEvent <$phase-Left> -time $time -serial 34 -when tail
    }
    foreach {phase key state time} {
        KeyPress Shift_L 0 940
        KeyPress Shift_R 1 950
        KeyRelease Shift_L 1 960
        KeyRelease Shift_R 1 970
    } {
        probeEvent <$phase-$key> -state $state -time $time -serial 35 -when tail
    }
}
proc checkSwipe {pixels preview} {
    if {$::visible} {
        if {![winfo viewable .screen] || [.screen cget -image] ne "sheet" ||
            [winfo width .]<$::probeWidth || [winfo height .]<$::probeHeight} {
            fail "Лист не помещается в видимом окне"
        }
    }
    global stage first second partial
    switch $stage {
        start {
            if {$::portrait} {checkBacklog}
            set first $pixels
            set stage next
            swipe -25
            swipe -47
        }
        next {
            if {$preview} {lappend partial $pixels; return}
            if {$first eq $pixels || ![llength $partial]} {fail "Нет сдвига вперёд"}
            set second $pixels
            if {[llength $partial]>2} {fail "Лишний кадр сдвига"}
            checkSlide [lindex $partial 0] $first $second 25
            if {[llength $partial]==2} {checkSlide [lindex $partial 1] $first $second 72}
            set stage back
            swipe 72
        }
        back {
            if {!$preview} {fail "Нет обратного сдвига"}
            checkSlide $pixels $first $second [expr {$::probeWidth-72}]
            set stage finish
        }
        finish {
            if {$preview || $first ne $pixels} {fail "Лист не восстановился"}
            set stage series
            # Внешний ввод в видимое окно не должен подменять кадр серии.
            if {$::visible} {
                event generate .screen <KeyPress-a>
                event generate .screen <KeyRelease-a>
                event generate .screen <ButtonPress-1> -x 120 -y 120
                event generate .screen <ButtonRelease-1> -x 120 -y 120
            }
            set ::frames {}
            set ::intervals {}
            set ::strips 0
            set ::totals {0 0 0 0}
            set ::readback 0
            probeEvent <ButtonPress-1> -x 200 -y 120
            set ::started [clock clicks -microseconds]
            probeEvent <B1-Motion> -x 192 -y 120
        }
        series {
            # Следующий запрос только после загрузки кадра в Tk. Сверяем пиксели после замера.
            set now $::receivedAt
            set readAt [clock clicks -microseconds]
            if {!$preview} {fail "Потерян промежуточный кадр серии"}
            if {[llength $::frames]} {
                if {![info exists ::strip] || $::strip!=-8} {fail "Нет полосы шириной 8 пикселей"}
                incr ::strips
                incr ::readback [expr {$readAt-$now}]
                lappend ::intervals [expr {$now-$::previous}]
                set start $::previous
                set ::totals [lmap total $::totals end [list $::firstChunk $::beforeTk $::afterTk $now] {
                    if {$end<$start} {fail "Нарушен порядок замеров сдвига"}
                    set sum [expr {$total+$end-$start}]
                    set start $end
                    set sum
                }]
            } else {
                set ::initial [expr {$now-$::started}]
                if {$::strip!=-8 || $::initial<=0} {fail "Нет полосы на первом шаге сдвига"}
            }
            # Не включаем контрольное чтение RGB из Tk в интервал передачи.
            set ::previous [clock clicks -microseconds]
            lappend ::frames $pixels
            set n [llength $::frames]
            if {$n<21} {
                probeEvent <B1-Motion> -x [expr {192-8*$n}] -y 120
                return
            }
            if {$::strips!=20} {fail "Неполная серия полос"}
            # После серии сверяем и саму фотографию Tk, включая границы листа.
            set rgb [expr {3*$::probeWidth*$::probeHeight}]
            if {[image width sheet]!=$::probeWidth || [image height sheet]!=$::probeHeight ||
                [string range [sheet data -format ppm] end-[expr {$rgb-1}] end] ne $pixels} {
                fail "Показанный в Tk кадр отличается от ответа гостя"
            }
            set offset 0
            foreach frame $::frames {
                checkSlide $frame $first $second [incr offset 8]
            }
            unset ::frames
            set times [lsort -integer $::intervals]
            if {[llength $times]!=20 || [lindex $times 0]<=0} {fail "Некорректные интервалы кадров"}
            set median [expr {([lindex $times 9]+[lindex $times 10])/2000.0}]
            set report [open "[lindex $::argv 3].motion" {WRONLY CREAT EXCL}]
            puts $report [format "${::probeWidth}x${::probeHeight} n=20 median=%.3fms p95=%.3fms max=%.3fms" \
                $median [expr {[lindex $times 18]/1000.0}] [expr {[lindex $times end]/1000.0}]]
            puts $report [format "mean first=%.3fms stream=%.3fms tk=%.3fms rest=%.3fms" \
                {*}[lmap total $::totals {expr {$total/20000.0}}]]
            puts $report [format "probe readback=%.3fms" [expr {$::readback/20000.0}]]
            puts $report [format "%s initial=%.3fms" [expr {$::visible?"visible":"hidden"}] [expr {$::initial/1000.0}]]
            close $report
            set stage reverseStrip
            probeEvent <B1-Motion> -x 55 -y 120
        }
        reverseStrip {
            if {!$preview || $::strip!=23} {fail "Нет обратной полосы"}
            checkSlide $pixels $first $second 145
            set stage seriesEnd
            probeEvent <ButtonRelease-1> -x 200 -y 120
        }
        seriesEnd {
            if {$preview || $first ne $pixels} {fail "После серии не восстановлен первый лист"}
            set stage padLimit
            swipe -3000
            swipe 3000
            finishPad
        }
        padLimit {
            if {!$preview || $pixels ne $second} {fail "При полном сдвиге не виден соседний лист"}
            set stage padOrigin
        }
        padOrigin {
            if {!$preview || $pixels ne $first} {fail "Трекпад не вернул исходный кадр"}
            set stage padRelease
        }
        padRelease {
            if {$preview || $pixels ne $first} {fail "После возврата трекпад сменил лист"}
            if {$::visible} {
                set stage arrows
                set ::arrowFrames {one one two two one one zero zero shifted shifted shifted zero}
                set ::arrowImage(zero) $pixels
                queueKeys
                return
            }
            if {!$::portrait} {set stage done; stop; return}
            # Весь жест успел завершиться до освобождения канала.
            set stage delayed
            set ::busy 1
            swipe -25
            swipe -47
            # Ввод до истечения таймера должен попасть на второй лист.
            keyboard 0 a 0 a
            keyboard 1 a 0 a
            set ::busy 0
            sendNext
        }
        delayed {
            if {!$preview} {fail "Занятый канал потерял весь предпросмотр трекпада"}
            checkSlide $pixels $first $second 72
            set stage delayedEnd
        }
        delayedEnd {
            if {$preview || $second ne $pixels} {fail "Клавиша опередила переход трекпада"}
            set stage padKeyDown
        }
        padKeyDown {
            set stage padKeyUp
        }
        padKeyUp {
            if {$preview || $second eq $pixels} {fail "Нет ввода на втором листе"}
            set second $pixels
            set stage delayedMouse
            set ::busy 1
            probeEvent <ButtonPress-1> -x 120 -y 120
            probeEvent <B1-Motion> -x 192 -y 120
            probeEvent <ButtonRelease-1> -x 192 -y 120
            set ::busy 0
            sendNext
        }
        delayedMouse {
            if {!$preview} {fail "Занятый канал потерял весь предпросмотр мыши"}
            checkSlide $pixels $first $second 328
            set stage delayedReturn
        }
        delayedReturn {
            if {$preview || $first ne $pixels} {fail "Не подтверждён возврат мышью"}
            set stage resize
            bind .screen <Configure> $::configureScript
            swipe -72
            probeEvent <Configure>
        }
        resize {
            if {$preview} {checkSlide $pixels $first $second 72; return}
            if {$first ne $pixels} {fail "Изменение размера подтвердило свайп"}
            set stage mouse
            probeEvent <ButtonPress-1> -x 200 -y 120
            probeEvent <B1-Motion> -x 128 -y 120
            probeEvent <Configure>
            probeEvent <ButtonRelease-1> -x 128 -y 120
        }
        mouse {
            if {$preview} {checkSlide $pixels $first $second 72; return}
            if {$first ne $pixels} {fail "Изменение размера подтвердило перетаскивание"}
            set stage dragReturn
            probeEvent <ButtonPress-1> -x 60 -y 726
            probeEvent <B1-Motion> -x 132 -y 726
            probeEvent <ButtonRelease-1> -x 60 -y 726
        }
        dragReturn {
            if {$preview} return
            if {$first ne $pixels} {fail "Возврат мыши сработал как нажатие"}
            set stage input
            checkInput $pixels
        }
        arrows {
            set name [lindex $::arrowFrames 0]
            set ::arrowFrames [lrange $::arrowFrames 1 end]
            if {[info exists ::arrowImage($name)]} {
                if {$pixels ne $::arrowImage($name)} {fail "Очередь клавиш Tk, кадр $name"}
            } else {
                foreach other [array names ::arrowImage] {
                    if {$pixels eq $::arrowImage($other)} {fail "Вместо кадра $name остался $other"}
                }
                set ::arrowImage($name) $pixels
            }
            if {![llength $::arrowFrames]} {
                if {[llength $::queue] || $::pendingRelease ne {}} {fail "Лишние события клавиш Tk"}
                set report [open "[lindex $::argv 3].motion" a]
                puts $report "arrows=8"
                puts $report "shift=4"
                close $report
                set stage done
                stop
            }
        }
        input {checkInput $pixels}
        default {fail "Лишний кадр"}
    }
}
set stage start
set partial {}
set sequence {
    {save plainKeys}
    {tap 36 755} {different plainKeys} {save shiftedKeys}
    {tap 362 755} {match plainKeys}
    {keyboard 0 Shift_R 0 {}} {match shiftedKeys}
    {request 35000 0} {match plainKeys}
    {keyboard 0 Shift_L 0 {}} {match shiftedKeys}
    {keyboard 0 Shift_R 1 {}} {match shiftedKeys}
    {keyboard 1 Shift_L 1 {}} {match shiftedKeys}
    {tap 73 675} {save heldAt}
    {keyboard 1 Shift_R 1 {}} {different heldAt} {save typedAt}
    {keyboard 0 BackSpace 0 {}} {different typedAt} {afterDelete plainKeys} {save deletedAt}
    {keyboard 0 at 1 @} {match typedAt} {keyboard 1 at 0 @}
    {keyboard 0 BackSpace 0 {}} {match deletedAt}
    {save homePage} {request -90 0} {different homePage} {save nextPage}
    {keyboard 0 Left 16 {}} {match homePage} {keyboard 1 Left 0 {}} {match homePage}
    {keyboard 0 Right 16 {}} {match nextPage} {keyboard 1 Right 16 {}} {match nextPage}
    {request 90 0} {match homePage}
    {keyboard 0 at 1 @} {save optionA} {keyboard 1 at 0 @} {keyboard 0 BackSpace 0 {}}
    {keyboard 0 a 0 a} {keyboard 0 Command_L 8 {}} {keyboard 0 comma 8 ,} {match optionA}
    {keyboard 1 comma 8 ,} {keyboard 1 Command_L 0 {}} {keyboard 1 a 0 a} {keyboard 0 BackSpace 0 {}}
    {keyboard 0 3 0 3} {save optionDot} {keyboard 1 3 0 3} {keyboard 0 BackSpace 0 {}}
    {keyboard 0 period 0 .} {keyboard 0 Command_L 8 {}} {keyboard 0 c 8 c} {match optionDot}
    {keyboard 1 c 8 c} {keyboard 1 Command_L 0 {}} {keyboard 1 period 0 .} {keyboard 0 BackSpace 0 {}}
    {keyboard 0 a 1 A} {save upper}
    {keyboard 1 a 0 a} {keyboard 0 BackSpace 0 {}}
    {keyboard 0 a 0 a} {different upper}
    {motionFrame -25 0} {request 0 0}
    {motionFrame -7 0} {request -7 0}
    {motionFrame -25 0} {request -25 0}
    {keyboard 0 Command_R 8 {}} {keyboard 0 e 8 e} {match upper}
    {keyboard 1 Command_R 0 {}} {keyboard 1 a 0 a} {keyboard 0 BackSpace 0 {}}
    {keyboard 0 a 0 a} {keyboard 0 Command_R 8 {}} {keyboard 0 Cyrillic_u 8 у 0x0e000443} {match upper}
    {keyboard 1 Cyrillic_u 8 у 0x0e000443} {keyboard 1 Command_R 0 {}} {keyboard 1 a 0 a} {keyboard 0 BackSpace 0 {}}
    {keyboard 0 Command_R 8 {}} {keyboard 0 Cyrillic_o 8 о} {save short}
    {keyboard 0 Cyrillic_be 8 б} {different short} {save search}
    {keyboard 0 Escape 8 {}} {keyboard 1 Command_R 0 {}}
    {keyboard 0 Command_R 8 {}} {keyboard 0 Cyrillic_o 8 о} {match short}
    {motionFrame -25 0} {request 0 0}
    {motionFrame 7 0} {match short} {request 7 0} {match short}
    {motionFrame 25 0} {request 25 0} {match short}
    {keyboard 0 Cyrillic_be 8 б} {match search}
    {keyboard 0 Escape 8 {}} {keyboard 1 Command_R 0 {}}
}
foreach {base direction symbol} {n period ₙ n r ⁿ 2 v ₂ 2 o ² y r ʸ z r ᶻ q r 𐞥} {
    lappend sequence [list keyboard 0 Text 0 $symbol] [list save index$symbol] \
        [list keyboard 1 Text 0 $symbol] {keyboard 0 BackSpace 0 {}} [list different index$symbol] \
        [list keyboard 0 $base 0 $base] {keyboard 0 Command_L 8 {}} \
        [list keyboard 0 $direction 8 {}] [list match index$symbol] \
        [list keyboard 1 $direction 8 {}] {keyboard 1 Command_L 0 {}} \
        [list keyboard 1 $base 0 $base] {keyboard 0 BackSpace 0 {}}
}
foreach {line x y} {0 20 20 1 20 60 4 353 180} {
    lappend sequence [list tap $x $y] [list save selection$line] \
        {tap 78 728} [list match selection$line] \
        {keyboard 0 a 0 a} {keyboard 1 a 0 a} [list different selection$line] [list save typed$line] \
        {keyboard 0 BackSpace 0 {}} {keyboard 1 BackSpace 0 {}} [list save deleted$line] \
        [list tap $x $y] [list match selection$line] \
        {tap 66 728} [list match typed$line] [list mark $line] \
        {tap 374 675} [list match deleted$line] [list tap $x $y] [list match selection$line]
}
# Центры четырёх стрелок на листе 400×801. Эталон движения задаём отдельно от HID.
lappend sequence {tap 20 20} {save startArrow} \
    {keyboard 0 Right 0 {}} {different startArrow} {save rightArrow} \
    {keyboard 1 Right 0 {}} {match rightArrow} \
    {tap 327 788} {match startArrow} {tap 380 788} {match rightArrow}
# Делаем текст заведомо выше видимой области и возвращаемся к его началу.
for {set line 0} {$line<12} {incr line} {
    lappend sequence {keyboard 0 Return 0 {}} {keyboard 1 Return 0 {}}
}
lappend sequence {request 0 1000} {save topArrow} \
    {request 0 -60} {different topArrow} {save scrolledArrow} \
    {tap 354 775} {match topArrow} {tap 354 788} {match scrolledArrow} \
    {keyboard 0 Up 0 {}} {match topArrow} {keyboard 1 Up 0 {}} {match topArrow} \
    {keyboard 0 Down 0 {}} {match scrolledArrow} {keyboard 1 Down 0 {}} {match scrolledArrow} \
    {request 0 -60} {different scrolledArrow} \
    {keyboard 0 Up 0 {}} {match scrolledArrow} {keyboard 1 Up 0 {}} {match scrolledArrow}
set configureScript [bind .screen <Configure>]
bind .screen <Configure> {}
wm withdraw .
pack forget .screen
set visible [expr {[lindex $argv 5] eq "visible"}]
set sizeName [lindex $argv 4]
if {$sizeName ni {400x801 800x570 1728x1084}} {fail "Неизвестный размер окна"}
set portrait [expr {$sizeName eq "400x801"}]
lassign [split $sizeName x] probeWidth probeHeight
place .screen -width $probeWidth -height $probeHeight
if {$visible} {
    # Только в тестовом окне пропускаем к обычным привязкам ввод с меткой сценария.
    foreach widget {. .screen} {
        bindtags $widget [linsert [bindtags $widget] 0 ProbeInput]
    }
    foreach pattern {KeyPress KeyRelease ButtonPress ButtonRelease B1-Motion MouseWheel TouchpadScroll} {
        bind ProbeInput <$pattern> {if {!%E} break}
    }
    wm title . "FUMA — проверка сдвига · $guest"
    wm geometry . $sizeName
    showWindow
}
update idletasks
winfo id .screen
if {[bind . <TouchpadScroll>] eq ""} {fail "Нет обработчика трекпада"}
set ::probeStart [clock milliseconds]
after 20000 {
    if {$::stage eq "arrows"} {
        fail "Нет ответа при проверке свайпа, этап arrows start=[expr {$::arrowStart-$::probeStart}]ms focus=[focus] remaining=[llength $::arrowFrames] busy=$::busy queued=[llength $::queue] pending=[llength $::pendingRelease]"
    }
    fail "Нет ответа при проверке свайпа, этап $::stage"
}
