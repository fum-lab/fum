#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
r=fuma/packages/конструктор/заменить-индекс
z=$(dirname "$r")/переставить-входы
probe=Прототипы/память-структурирующих-операторов/.build/debug/FUMStructuringOperatorMemoryProbe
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
console.log('PASS candidate',expected)
}finally{fs.unlinkSync(path);fs.rmdirSync(dir)}
END
test "$before" = "$(shasum -a 256 "$probe")"
