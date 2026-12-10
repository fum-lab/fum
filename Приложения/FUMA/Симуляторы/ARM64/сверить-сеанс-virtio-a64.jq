def sha256: type == "string" and test("^[0-9a-f]{64}$");
if $mode != "--исполнение" then .
elif ($transition | length) != 1 or
    ($transition[0] | (."прямаяКодировка" == true and ."совпалоСИнтерпретатором" == true) | not)
then error("Нет сверки прямого перехода листа с интерпретатором")
elif ($session | length) != 1 or
    ($session[0] | (
        ."сценарий" == "--vz-журнал-сеанса-из-отчётов"
        and all([."образSHA256", ."журналПервогоСеансаSHA256", ."журналСледующегоСеансаSHA256"][]; sha256)
        and (."смещениеПереходаВОбразе" | type == "number" and . > 0 and . % 4 == 0)
        and ."повторыПобайтно" == true
        and ."пустойВводСохранилДиск" == true
        and ."неверныйВводОтклонён" == true
    ) | not)
then error("Нет полной квитанции сеанса VirtIO")
else ."проверкаПереходаЛистаVZ" = $transition[0] | ."проверкаСеансаVirtIOVZ" = $session[0]
end
