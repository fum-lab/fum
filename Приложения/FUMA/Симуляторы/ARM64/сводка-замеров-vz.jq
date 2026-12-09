# jq -Rs -f сводка-замеров-vz.jq замеры.tsv
def elapsed:
  map(.["секунды"]) | add;

split("\n") as $lines
| if $lines[0] != "этап\tсценарий\tартефакт\tсекунды\tuser\tsys"
  then error("Неверный заголовок замеров Apple VM") else $lines[1:] end
| map(select(length > 0) | split("\t")
    | if length != 6 or any(.[3:][]; test("^[0-9]+([.][0-9]+)?$") | not)
      then error("Неверная строка замеров Apple VM")
      else {
        "этап":.[0], "сценарий":.[1], "артефакт":.[2],
        "секунды":(.[3]|tonumber), "user":(.[4]|tonumber), "sys":(.[5]|tonumber)
      } end) as $samples
| if ($samples|length)==0 then error("Нет завершённых замеров Apple VM") else
    {
      "замеров":($samples|length),
      "этапы":($samples | group_by(.["этап"])
        | map({"этап":.[0]["этап"],"замеров":length,"секунды":elapsed})
        | sort_by(-.["секунды"])),
      "контроли":($samples | map(select(.["этап"]=="гость-контроль"))
        | group_by(.["сценарий"])
        | map({"сценарий":.[0]["сценарий"],"запусков":length,"секунды":elapsed})
        | sort_by(-.["секунды"]))
    }
  end
