# События проходят через привязки окна и консоль гостя.
# Время кадра произвольно. Допускаем вытеснение второго предпросмотра.
proc probeResult {message} {
    set file [open [lindex $::argv 3] {WRONLY CREAT EXCL}]
    puts $file $message
    close $file
}
proc swipe {dx} {
    event generate .screen <TouchpadScroll> -delta [expr {$dx<<16}]
}
proc checkSlide {frame left right offset} {
    for {set y 0} {$y<801} {incr y} {
        set row [expr {$y*1200}]
        set end [expr {$row+1199}]
        set start [expr {$row+3*$offset}]
        set expected [string range $left $start $end]
        append expected [string range $right $row [expr {$start-1}]]
        if {[string range $frame $row $end] ne $expected} {
            fail "Сдвиг $offset, расхождение в строке $y"
        }
    }
}
proc checkSwipe {pixels preview} {
    global stage first second partial
    switch $stage {
        start {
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
            checkSlide $pixels $first $second 328
            set stage finish
        }
        finish {
            if {$preview || $first ne $pixels} {fail "Лист не восстановился"}
            set stage done
            stop
        }
        default {fail "Лишний кадр"}
    }
}
set stage start
set partial {}
wm withdraw .
pack forget .screen
place .screen -width 400 -height 801
update idletasks
winfo id .screen
if {[bind . <TouchpadScroll>] eq ""} {fail "Нет обработчика трекпада"}
after 20000 {fail "Нет ответа при проверке свайпа, этап $::stage"}
