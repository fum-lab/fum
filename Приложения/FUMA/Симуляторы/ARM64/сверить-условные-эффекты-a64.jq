["A64","control","hints","CHKFEAT_HF_hints"] as $path
| if ([."деталиФорм"[] | select(."путь" == $path and ."тип" == "Instruction.Instruction")] | length) != 1
  then error("В инвентаре нужна одна базовая форма CHKFEAT") else . end
| ."деталиФорм" |= map(
    if ."путь" == $path and ."тип" == "Instruction.Instruction" then
        ."архитектурныйЭффект" = {
            "источник":"https://documentation-service.arm.com/static/67e40f3398aa3c3b6eea6a85#page=153",
            "ветви":[
                {"признак":"FEAT_CHK","наличие":true,"чтение":["X16"],"запись":["X16"]},
                {"признак":"FEAT_CHK","наличие":false,"чтение":[],"запись":[]}
            ]
        }
    else . end)
