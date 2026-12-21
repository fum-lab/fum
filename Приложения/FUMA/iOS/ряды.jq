."вниз"."0" as $table
| [[20,26,8,21,23,28,24,12,18,19], [4,22,7,9,10,11,13,14,15,51], [29,27,6,25,5,17,16,54,55,56]] as $rows | $rows
| map(map($table[tostring]."текст" | select(type=="string" and length==1)) | join(""))
| if . == ["',.pyfgcrl","aoeuidhtns",";qjkxbmwvz"] then
    "// Сгенерировано из таблицы FUMA.\nlet позицииДворака = " + ($rows|tojson) + "\nlet рядыДворака = " + tojson
  else error("Неверные ряды Dvorak") end
