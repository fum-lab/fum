-- Необязательная имитация пользовательского ввода в уже открытую сцену.
on run args
    if (count args) is not 1 then error "Укажите PID из ответа показа"
    set targetPID to (item 1 of args) as integer
    set sampleText to "Привет из FUMA!\n\nЭти два окна открыл Codex через рантайм FUMA. Сигнал слева построен из 33 слоёв QuartzCore.\n\nВыделите эту строку и попробуйте кнопки шрифта и цвета."
    tell application "System Events"
        set p to first application process whose unix id is targetPID
        tell p
            if name is not "fum" then error "Ожидается fum"
            set canvas to first window whose name starts with "FUMA · Сигнал"
            set editor to first window whose name starts with "FUMA · Блокнот"
            set frontmost to true
            perform action "AXRaise" of canvas
            perform action "AXRaise" of editor
            set field to text area 1 of scroll area 1 of editor
            set focused of field to true
            if value of field is "" then set value of field to sampleText
            if value of field is not sampleText then error "В блокноте уже есть другой текст. Сохранён без изменений."
            set n to count of windows
            click button 1 of toolbar 1 of editor
            delay 0.5
            return {n, count of windows, name of every window}
        end tell
    end tell
end run
