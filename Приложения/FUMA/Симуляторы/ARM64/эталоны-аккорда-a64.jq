# Младшие биты выбирают прежние события по порядку, бит 2 — новое.
def encode($in):
    $in."состояние"."буфер" as $old
    | $in."событие" as $event
    | ($old + [$event]) as $events
    | if length == 0 then 0
      else . as $out
        | [range($events|length) as $j | select($out|index($events[$j])) | $j] as $chosen
        | if [$chosen[] | $events[.]] == $out then
            [$chosen[] | if . == ($old|length) then 4 else pow(2;.) end] | add
          else error("Потерян порядок событий") end
      end;

.[] | . as $case
| (if ."раскладка" == "дворак" then $dvorak[0] elif ."раскладка" == "латиница" then $latin[0]
   else error("Неизвестная раскладка") end) as $layout
| ."вход" as $i | $i."событие" as $event | $i."состояние" as $state
| ({"вниз":1,"вверх":2,"повтор":3,"потеря-фокуса":4}[$event."фаза"]) as $phase
| ($layout."вниз"."0"[($event."клавиша"|tostring)]."текст") as $symbol
| ."ожидание" as $o
| {input:[($state."буфер"|length), $state."команда", $state."буква", $state."маска",
          $event."клавиша", $event."модификаторы", $phase, (if $symbol == "j" then 106 else 0 end)],
   expected:[($o."состояние"."буфер"|encode($i)), $o."состояние"."команда",
       $o."состояние"."буква", $o."состояние"."маска", ($o."дальше"|encode($i)),
       (if $o."вставка" == "\n" then 10 elif $o."вставка" == "" then 0 else error("Неизвестная вставка") end)]}
| if .input[0] <= 2 and all((.input + .expected)[]; type == "number" and . == floor and . >= 0 and . <= 255)
  then . else error("Поле вне ABI: \($case."имя")") end
