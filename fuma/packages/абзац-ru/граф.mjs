import {readFileSync} from 'node:fs'

const rows = JSON.parse(readFileSync(new URL(
  '../../../Приложения/FUMA/Операторы/Лингвистика/источник/ru.json', import.meta.url))).table
const letters = {}, tokens = {}, consonants = {}, vowels = {}
for (const {scriptElements:{Latn:key, Cyrl:letter}, type, prefixContext:left, postfixContext:right} of rows) {
  if (!/^[а-яё]$/u.test(letter)) continue
  for (const c of key) {
    letters[c] = c
    letters[c.toUpperCase()] = c
  }
  if (type === 'consonant') consonants[key] = 1
  if (type === 'vowel') vowels[key] = 1
  const forms = tokens[key] ??= {}
  for (const l of ['consonant','nonConsonant']) for (const r of ['vowel','nonVowel']) {
    if ((left === 'any' || left === l) && (right === 'any' || right === r))
      forms[l+r] = ['массив',letter,letter.toUpperCase()]
  }
}
const vars = []
const v = name => ['переменная',name]
function bind(имя, значение) {
  vars.push({имя,значение})
  return v(имя)
}
const get = (x,...keys) => ['путь-или-null',x,...keys]
const eq = (x,y) => ['равно',x,y]
const lt = (x,y) => ['меньше',x,y]
const add = (x,y) => ['сложить',x,y]
const sub = (x,y) => ['вычесть',x,y]
const cat = (...x) => ['соединить',...x]
const iff = (x,y,z) => ['если',x,y,z]
const has = x => ['не-null',x]
const all = (...args) => args.reduceRight((a,b)=>iff(b,a,['ложь']))
const remove = (s,a,b) => get(['заменить-графемы',s,a,b,''],'текст')
const length = s => ['число-графем',s]
const input = v('вход')
const text = bind('текст',get(input,'текст'))
const end = bind('конец',length(text))
let start = 0
for (const [k,sep] of ['\n','\r','\r\n','\u2029'].entries()) {
  const pos = bind('граница-'+k,['найти-графемы',text,sep,end,-1])
  start = bind('начало-'+k,iff(has(pos),iff(lt(pos,start),start,add(pos,1)),start))
}
const line = bind('абзац',remove(text,0,start))
const n = bind('размер',sub(length(line),4))
const active = bind('применимо',all(eq(get(input,'источник'),'Keyboard'),
  eq(get(input,'команда'),'автодополнение'),lt(0,n),lt(n,129),
  eq(remove(line,0,n),' ru ')))
const idx = bind('индексы',iff(active,['соединить-массивы',...[0,64].map(offset=>
  ['массив',...Array.from({length:64},(_,i)=>offset+i)])],['массив']))
const i = v('номер')
const map = (name,expr) => bind(name,['отобразить',idx,'номер',expr])
const alphabet = bind('буквы',letters)
const table = bind('таблица',tokens)
const cons = bind('согласные',consonants)
const vow = bind('гласные',vowels)
const punctuation = bind('знаки',Object.fromEntries([...'0123456789 \t.,:;!?—–-()«»\'"'].map(c=>[c,1])))
const raw = map('графемы',iff(lt(i,n),remove(remove(line,add(i,1),length(line)),0,i),''))
const lower = map('строчные',get(alphabet,get(raw,i)))
const at = offset => get(lower,add(i,offset))
const pair = map('пары',iff(has(at(1)),iff(has(at(0)),cat(at(0),at(1)),''),''))
const triple = map('тройки',iff(all(has(at(0)),has(at(1)),has(at(2))),cat(get(pair,i),at(2)),''))
const key = map('ключи',iff(has(get(table,get(triple,i))),get(triple,i),
  iff(has(get(table,get(pair,i))),get(pair,i),iff(has(at(0)),at(0),''))))
// Переход переводит число занятых графем на входе в остаток на выходе.
// Композиция соседних отрезков удваивает длину обработанного префикса.
let transitions = map('переходы',['массив',iff(eq(get(key,i),''),0,sub(length(get(key,i)),1)),0,1])
for (let size=1;size<128;size*=2) {
  transitions = map('остатки-'+size,iff(lt(i,size),get(transitions,i),
    ['массив',...[0,1,2].map(k=>get(transitions,i,get(transitions,sub(i,size),k)))]))
}
const free = map('свободно',iff(eq(i,0),1,iff(eq(get(transitions,sub(i,1),0),0),1,0)))
const previous = map('слева',[1,2,3].reduceRight((fallback,d)=>
  iff(eq(get(free,sub(i,d)),1),get(key,sub(i,d)),fallback),''))
const next = map('справа',get(key,add(i,length(get(key,i)))))
const context = map('контекст',cat(iff(has(get(cons,get(previous,i))),'consonant','nonConsonant'),
  iff(has(['путь-при-совпадении',vow,get(next,i)]), 'vowel','nonVowel')))
const result = map('замены',iff(eq(get(free,i),0),'',
  iff(has(at(0)),get(table,get(key,i),get(context,i),iff(eq(at(0),get(raw,i)),0,1)),
    iff(eq(get(raw,i),''),'',iff(has(get(punctuation,get(raw,i))),get(raw,i),['null'])))))
const errors = map('ошибки',iff(has(get(result,i)),0,1))
const count = map('буквы-входа',iff(has(at(0)),1,0))
const output = iff(all(active,eq(['сумма',errors],0),lt(0,['сумма',count])),
  cat(remove(text,start,end),['соединить-строки','',result]),text)
const граф = {схема:'fuma.граф-JSON.2',числа:'целые64-без-дробей',переменные:vars,результат:output}
console.log(JSON.stringify({схема:'fum.определение-оператора.2',идентификатор:'абзац-ru',
  версия:1,правила:[],определения:[],шаги:[{идентификатор:'преобразовать',
  оператор:'вычислить-JSON',аргументы:{граф}}]}))
