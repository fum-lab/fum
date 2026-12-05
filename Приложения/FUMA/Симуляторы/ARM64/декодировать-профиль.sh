#!/bin/bash
# Декодирует снимок гостя по закреплённой версии схемы регистров Arm.
set -euo pipefail
[[ $# == 2 && -f "$1" && -r "$2" ]] || exit 2
printf '%s  %s\n' 5bd76c3c3ce90322eb4fd179675dafe82df2fd1cb789beee516e5b29c471b874 "$1" |
    shasum -a 256 -c - >&2
jq -e --slurpfile registers "$1" '
  def bits:
    . as $word |
    if type != "string" or (test("^[0-9a-f]{16}$") | not) then
      error("Нужно 64-битное шестнадцатеричное слово")
    else
      ["0000","0001","0010","0011","0100","0101","0110","0111",
       "1000","1001","1010","1011","1100","1101","1110","1111"] as $nibbles |
      [$word | split("")[] | . as $digit | $nibbles["0123456789abcdef" | index($digit)]] | join("")
    end;
  def extract($word):
    . as $range |
    if ._type != "Range" or .start < 0 or .width < 1 or (.start + .width) > 64 then
      error("Недопустимый диапазон поля регистра")
    else
      $word[(64 - $range.start - $range.width):(64 - $range.start)]
    end;
  . as $snapshot |
  {
    "схема": "fum.arm64-register-profile.1",
    "источник": "b8b6041da4f27c5fd8974532ac8a0c40a5405450",
    "регистры": (
      $snapshot | to_entries | map(
        . as $record |
        ($record.value | bits) as $word |
        [$registers[0][] | select(.state == "AArch64" and .name == $record.key)] as $matches |
        if ($matches | length) != 1 then error("Неоднозначное имя регистра: " + $record.key)
        else $matches[0]
        end |
        if (.fieldsets | length) != 1 or .fieldsets[0].condition != {"_type":"AST.Bool","value":true}
        then error("Условные варианты полей пока не разрешаются: " + $record.key)
        else {
          key: $record.key,
          value: {
            "слово": $record.value,
            "поля": [.fieldsets[0].values[] | select(.name != null) |
              . as $field |
              [.rangeset[] | {"смещение":.start,"ширина":.width,"биты":extract($word)}] as $parts |
              [$field.value.constraints.values[]? | select(._type == "Values.Value") |
                .value | strings | sub("^\u0027";"") | sub("\u0027$";"")] as $encodings |
              {
                "имя": $field.name,
                "части": $parts,
                "допустимоеЗначение": (
                  if ($parts|length) == 1 and ($encodings|index($parts[0]."биты")) != null
                  then true else null end
                )
              }
            ]
          }
        }
        end
      ) | from_entries
    )
  }
' "$2"
