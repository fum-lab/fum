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
| . as $report
| [."деталиФорм"[] | select(any(."неизвестныеУсловия"[]?;
    ."имя" | IN("FEAT_F16F32DOT","FEAT_F16MM")))] as $fp16Forms
| if ($fp16Forms | length) != 3 then
    error("Нужны три формы с неопределённым расширением FP16")
  else . end
| reduce $fp16Forms[] as $form (.;
    ([($report."проверкаFP16VZ"[], $report."проверкаFP16EL1VZ"[])
        | select(."кодировка"."путь" == $form."путь")]
        | sort_by(."уровеньОтказа")) as $receipts
    | if ($receipts | map(."уровеньОтказа")) == [0,1]
        and ($receipts | all(."классИсключения" == 0))
        and $receipts[0]."слово" == $receipts[1]."слово"
        and ($form."квитанцииГостевогоОтказа" | sort_by(."уровеньОтказа")) == $receipts
        and $form."границаПодтверждения"."уровниИсполнения" == []
      then .
      else error("Не согласованы квитанции отказа FP16: \($form."путь" | join("/"))")
      end)
