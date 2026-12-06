#!/bin/bash
# Печатает сводку AARCHMRS. Входные материалы Arm остаются вне Git.
set -euo pipefail
[[ $# -ge 1 && $# -le 2 && -d "$1" && "${2:---сводка}" =~ ^--(сводка|формы|признаки|регистры)$ ]] || exit 2
cd "$1"
shasum -a 256 -c - >&2 <<'HASHES'
633259000ffd3da32900bd0c0c1beae4a9eea7095c278f74d62a00c846b41187  Features.json
a1ad2c6538a47cd97d8762791ac5af88bce1d5f6aff096c9b77aef853e76acfe  Instructions.json
5bd76c3c3ce90322eb4fd179675dafe82df2fd1cb789beee516e5b29c471b874  Registers.json
HASHES
if [[ "${2:---сводка}" == --формы ]]; then
    jq -e '
      def walk($ancestors):
        . as $node |
        {"имя":.name,"тип":._type,"условие":.condition} as $here |
        if ._type == "Instruction.Instruction" or ._type == "Instruction.InstructionAlias" then
          {
            "путь": (($ancestors | map(."имя")) + [$node.name]),
            "тип": $node._type,
            "операция": $node.operation_id,
            "битКодировки": ($node.encoding.width // null),
            "поляКодировки": [
              $node.encoding.values[]? | {
                "имя": (.name // null),
                "смещение": .range.start,
                "ширина": .range.width,
                "шаблон": (if .value._type == "Values.Value" and (.value.value | type) == "string"
                             then .value.value | sub("^\u0027";"") | sub("\u0027$";"")
                             else null end)
              }
            ],
            "условия": ($ancestors + [$here])
          } + (if $node._type == "Instruction.InstructionAlias" then {"предпочтение": $node.preferred} else {} end),
          ($node.children[]? | walk($ancestors + [$here]))
        elif ._type == "Instruction.InstructionSet" or ._type == "Instruction.InstructionGroup" then
          $node.children[]? | walk($ancestors + [$here])
        else
          error("Неопознанный узел A64: " + $node._type)
        end;
      [.instructions[] | select(.name == "A64")] as $sets |
      if ($sets | length) != 1 then error("Нужен один набор A64") else
        [$sets[0] | walk([])] as $forms |
        if ($forms | length) != ($forms | unique_by([."тип", ."путь"]) | length) then
          error("Неоднозначный путь формы A64")
        else {
          "схема": "fum.a64-form-inventory.1",
          "источник": "b8b6041da4f27c5fd8974532ac8a0c40a5405450",
          "формы": $forms
        } end
      end
    ' Instructions.json
    exit
fi
if [[ "${2:---сводка}" == --признаки ]]; then
    jq -e '
      def featureAlternatives:
        if ._type == "AST.Identifier" and (.value | startswith("FEAT_")) then [.value]
        elif ._type == "AST.BinaryOp" and .op == "||" then
          (.left | featureAlternatives) as $left
          | (.right | featureAlternatives) as $right
          | if $left == null or $right == null then null else ($left + $right | unique) end
        else null end;
      {
      "схема": "fum.a64-el1-feature-rules.1",
      "источник": "b8b6041da4f27c5fd8974532ac8a0c40a5405450",
      "следствия": ([
        .parameters[].constraints[] |
        select(.op == "==>" and .left._type == "AST.Identifier" and .right._type == "AST.Identifier"
          and (.left.value | startswith("FEAT_")) and (.right.value | startswith("FEAT_"))) |
        {"признак": .left.value, "требует": .right.value}
      ] | unique),
      "альтернативныеПредпосылки": ([
        .parameters[].constraints[] |
        select(.op == "==>" and .left._type == "AST.Identifier" and (.left.value | startswith("FEAT_"))) |
        (.right | featureAlternatives) as $alternatives |
        select($alternatives != null and ($alternatives | length) >= 2) |
        {"признак": .left.value, "хотяБыОдин": $alternatives}
      ] | unique),
      "правила": [
        .parameters[] | .name as $feature | .constraints[] |
        select(.op == "==>" and .left == {"_type":"AST.Identifier","value":"FEAT_AA64EL1"}
          and .right.op == "<=>" and .right.left == {"_type":"AST.Identifier","value":$feature}) |
        {"признак":$feature,"условие":.right.right}
      ]
    } | select(."правила"|length > 0)' Features.json
    exit
fi
if [[ "${2:---сводка}" == --регистры ]]; then
    jq -e '
      [.[] | select(.state == "AArch64")] as $registers |
      if ($registers|length) == 0 or ($registers|length) != ($registers|unique_by(._type,.name)|length)
      then error("Пустой или неоднозначный каталог регистров AArch64")
      else {
        "схема": "fum.a64-system-register-access.1",
        "источник": "b8b6041da4f27c5fd8974532ac8a0c40a5405450",
        "регистры": [$registers[] | {
          "имя": .name,
          "тип": ._type,
          "условие": .condition,
          "экземпляры": .instances,
          "доступ": [
            .accessors[]? | {
              "операция": .name,
              "тип": ._type,
              "условие": .condition,
              "кодировка": .encoding,
              "правилаДоступа": .access
            }
          ]
        }]
      } end
    ' Registers.json
    exit
fi
jq -ne --slurpfile features Features.json --slurpfile instructions Instructions.json --slurpfile registers Registers.json '
  def counts(key): group_by(key) | map({"категория": (.[0] | key), "записей": length});
  [$features[0].parameters[].name] as $parameters |
  [$instructions[0].instructions[] | select(.name == "A64")] as $a64 |
  if ($a64 | length) != 1 or ($parameters | length) != ($parameters | unique | length) then
    error("Неоднозначный инвентарь AARCHMRS")
  else {
    "источник": "b8b6041da4f27c5fd8974532ac8a0c40a5405450",
    "выпуск": $features[0]._meta.version.ref,
    "версияСхемы": $features[0]._meta.version.schema,
    "параметрыАрхитектуры": ($parameters | length),
    "параметрыFEAT": ([$parameters[] | select(startswith("FEAT_"))] | length),
    "деревоA64": ([$a64[0] | recurse(.children[]?)] | counts(._type)),
    "записиРегистров": ($registers[0] | counts(.state))
  } end
'
