ucd="$repo/Источники/URL/https/www.unicode.org/Public/17.0.0/ucd"
graph_options+=(--профиль-редактора)
editor_flags+=("-DFUMA_EDITOR_GCB=\"$ucd/auxiliary/GraphemeBreakProperty.txt/response.body.txt\""
    "-DFUMA_EDITOR_INCB=\"$ucd/DerivedCoreProperties.txt/response.body.txt\""
    "-DFUMA_EDITOR_EMOJI=\"$ucd/emoji/emoji-data.txt/response.body.txt\""
    "-DFUMA_EDITOR_UNICODE=\"$repo/Приложения/FUMA/Симуляторы/ARM64/начальные-данные/ucd/UnicodeData.txt\"")
