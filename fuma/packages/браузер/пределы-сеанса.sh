#!/bin/bash
set -euo pipefail
# Отступы состоят из однобайтовых пробелов. Заголовок содержит многобайтовый скаляр.
jq -cn '
    def padded($n): . + (" " * ($n - utf8bytelength));
    def example($data; $size; $valid):
        if ($data|utf8bytelength)!=$size then error("Неверная длина серии") end |
        {"байтыСеанса":true,"вход":[0,4,["1\nnull\ntrue\n",$data,"t","r","u","e","\n"]],
         "ожидание":[$valid,([[0,[]]] + (if $valid then [[4,["ё"]]] else [] end))]};
    "[[\"title\",\"ё\"],[\"/title\",\"\"]]" as $title |
    [(-1,0,1) as $delta |
        example("1\n"+($title|padded(262140+$delta))+"\nnull\n";262148+$delta;$delta<=0),
        example("1\n"+$title+"\n"+("[]"|padded(262144+$delta))+"\nnull\n";
            262153+($title|utf8bytelength)+$delta;$delta<=0),
        example("1\n"+($title|padded(262140))+"\n"+(("[]"|padded(262144))+"\n")*2+
            ("[]"|padded(262137+$delta))+"\nnull\n";1048576+$delta;$delta<=0)]
    + [example("1\n"+$title+"\n"+("[]\n"*32768)+"null\n";8+($title|utf8bytelength)+3*32768;true)]'
