#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
r=fuma/packages/конструктор/заменить-индекс
z=$(dirname "$r")/переставить-входы
probe=Прототипы/память-структурирующих-операторов/.build/debug/FUMStructuringOperatorMemoryProbe
for rule in тип-бинарной-операции допуск-операндов тип-ветвей; do
    cmp "fuma/packages/типизация/$rule.fuma" "Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemoryProbe/$rule.fuma"
done
before=$(shasum -a 256 "$probe")
node - "$probe" "$r" "$z" <<'END'
const fs=require('fs'), assert=require('node:assert/strict'), cp=require('child_process')
const [probe,r,z]=process.argv.slice(2)
function run(file,input){
const out=cp.execFileSync(probe,['исполнить','--определение',file,'--вход','текст'],{input:JSON.stringify(input)})
return JSON.parse(JSON.parse(out).результат.значение)
}
for(const n of [r,z]){
const tests=JSON.parse(fs.readFileSync(n+'.json')).cases
for(const t of tests)assert.deepEqual(run(n+'.fuma',t.вход),t.ожидание)
console.log(n, tests.length, "PASS")
}
const src=JSON.parse(fs.readFileSync(r+'.fuma')), vars=src.шаги[0].аргументы.граф.переменные
const [,b,c]=vars.map(v=>v.значение)
const input=[b,2,1]
const [ok,pair,expected]=run(z+'.fuma',[b,c,input])
assert.equal(ok,true)
assert.deepEqual(run(r+'.fuma',input),[false,b])
vars[1].значение=pair[0]
vars[2].значение=pair[1]
const dir=fs.mkdtempSync('.build/graph-test-'), path=dir+'/candidate.fuma'
try{
fs.writeFileSync(path,JSON.stringify(src),{flag:'wx'})
assert.deepEqual(run(path,input),expected)
assert.deepEqual(expected,[true,c])
const graph = src.шаги[0].аргументы.граф
function reject(expression, data, code, before) {
  graph.результат = expression
  fs.writeFileSync(path,JSON.stringify(src))
  const p = cp.spawnSync(probe,['исполнить','--определение',path,'--вход','текст'],
    {input:JSON.stringify(data),encoding:'utf8'})
  assert.equal(p.status,1)
  assert.equal(p.stdout,'')
  const error = JSON.parse(p.stderr)
  assert.equal(error.код,code)
  assert.equal(error.пояснение.startsWith('До исполнения'),before)
}
const ops = ['меньше','сложить','вычесть','умножить','побитовое-и','побитовое-или','побитовое-исключающее-или']
for (const op of ops) {
  for (const args of [[1,'текст'],['текст',1]]) {
    reject(['если',['переменная','допуск'],42,[op,...args]],input,'тип-JSON',true)
  }
}
graph.переменные = []
const x = ['переменная','вход']
for (const op of ops) {
  for (const args of [[x,"строка"],["строка",x]]) {
    reject(["если",["истина"],42,[op,...args]],1,"тип-JSON",true)
  }
}
for (const op of ops) {
  for (const args of [[1,x],[x,1]]) {
    reject([op,...args],'текст',op==='меньше'?'схема':'тип-JSON',false)
  }
}
graph.результат = ['сложить',x,1]
fs.writeFileSync(path,JSON.stringify(src))
assert.equal(run(path,41),42)
assert.equal(run(path,null),null)
const ref = name => ["переменная",name]
graph.переменные = [
  {имя:"метка",значение:["если",x,"а","б"]},
  {имя:"копия",значение:ref("метка")}
]
reject(["если",["истина"],42,["сложить",ref("копия"),1]],true,"тип-JSON",true)
reject(["если",["истина"],42,["если",ref("копия"),1,2]],true,"тип-JSON",true)
graph.переменные[0].значение = ["если",x,41,"б"]
graph.результат = ["сложить",ref("копия"),1]
fs.writeFileSync(path,JSON.stringify(src))
assert.equal(run(path,true),42)
reject(graph.результат,false,"тип-JSON",false)
graph.переменные[0].значение = ["если",x,40,41]
fs.writeFileSync(path,JSON.stringify(src))
assert.equal(run(path,false),42)
const nested = JSON.parse(fs.readFileSync(z+'.fuma'))
nested.определения[0].граф.переменные.push({имя:"метка",значение:"строка"})
nested.шаги[0].аргументы.граф.переменные.push(
  {имя:"метка",значение:41},{имя:"итог",значение:["сложить",ref("метка"),1]})
fs.writeFileSync(path,JSON.stringify(nested))
assert.deepEqual(run(path,[b,c,input]),[ok,pair,expected])
console.log("PASS branch bindings and independent scopes")
graph.переменные = []
for (const args of [[["null"],x],[x,["null"]]]) {
  reject(["сложить",...args],"текст","тип-JSON",false)
}
console.log("PASS null does not mask invalid operand")
console.log('PASS 28 static, 14 dynamic, integer and null')
console.log('PASS candidate',expected)
}finally{fs.unlinkSync(path);fs.rmdirSync(dir)}
END
test "$before" = "$(shasum -a 256 "$probe")"

compile_pair() {
    swiftc -typecheck -I "$(dirname "$probe")" - <<END
@testable import FUMStructuringOperatorMemory
func проверить(_ вход: [ЗначениеГрафаJSON]) throws {
  let действие = ЦелочисленнаяПара.вычесть
  let левый = try действие.план.левый.проверить(вход)
  let правый = try действие.план.правый.проверить(вход)
  _ = try действие.применить($1)
}
END
}
compile_pair 'левый, правый'
for pair in 'левый, вход[1].узел' 'вход[0].узел, правый' 'правый, левый' 'левый, левый'; do
    if log=$(compile_pair "$pair" 2>&1); then exit 1; fi
    grep -q 'cannot convert .*expected .*ype' <<< "$log" || { echo "$log" >&2; exit 1; }
done
echo 'PASS 4 compile-time rejections'
if log=$(swiftc -typecheck -I "$(dirname "$probe")" - 2>&1 <<'SWIFT'
@testable import FUMStructuringOperatorMemory
let обход = ЦелочисленнаяПара.сложить.проверяемоеДействие
SWIFT
); then exit 1; fi
grep -q "inaccessible due to 'private'" <<< "$log"
echo 'PASS private primitive'
