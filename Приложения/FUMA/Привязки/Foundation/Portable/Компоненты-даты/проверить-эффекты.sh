#!/bin/bash
set -euo pipefail
fum=${1:?Нужен исполняемый файл FUMA}
shift
rules='{
  "Foundation.TimeZone.init(identifier:String)": "версия-данных-часовых-поясов",
  "Foundation.TimeZone.secondsFromGMT(TimeZone,Date)": "версия-данных-часовых-поясов",
  "Foundation.TimeZone.isDaylightSavingTime(TimeZone,Date)": "версия-данных-часовых-поясов",
  "Foundation.Calendar.date(Calendar,Calendar.Component,Int,Date,Bool)": "версия-данных-часовых-поясов",
  "Foundation.Calendar.component(Calendar,Calendar.Component,Date)": "версия-данных-часовых-поясов",
  "Foundation.Calendar.isDate(Calendar,Date,Date)": "версия-данных-часовых-поясов",
  "Foundation.Calendar.init(identifier:Calendar.Identifier)": "настройки-календаря-процесса"
}'
jq -cn --argjson rules "$rules" '$rules | keys[] | {id: ., "операция": "каталог-функций",
  "аргументы": {"префикс": ., "эффекты": "да"}}' |
  "${@}" "$fum" --поток-нативных-вызовов |
  jq -es --argjson rules "$rules" '
    (map(.id) | sort) == ($rules | keys) and
    all(.[]; .id as $key | (.["результат"] | fromjson) |
      .["всего"] == 1 and .["функции"][0]["операция"] == $key and
      .["функции"][0]["эффекты"] == {
        "чистота": "нечистая", "вводВывод": "чтение-состояния-процесса",
        "состояние": "нет", "основание": $rules[$key]})' > /dev/null
