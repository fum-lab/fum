import {fileURLToPath} from 'node:url';
import {readFileSync} from 'node:fs';
import {add, and, array, at, call, cat, chars, choose, coalesce, count, definition, digit, div, eq,
  equalsAny, get, indices, isScalar, lt, map, matchesInterval, mod, nil, no, not, optional, or,
  positionsUpTo, prefix, present, program, refusal, sub, sum, v, valueOf, yes} from './графы-исполнения.mjs';

const manifest = JSON.parse(readFileSync(new URL('./источники.json', import.meta.url), 'utf8'));
const scalar = v('скаляр');
const decomposed = v('раскрытие');
const compatible = v('совместимая');
const sequence = v('скаляры');
const index = v('номер');
const size = v('длина');
const max = 64;
const mul = (a,b) => ['умножить',a,b];
const inHalfOpen = (value,low,high) => and(lt(sub(low,1),value),lt(value,high));

const SBase = 0xac00, LBase = 0x1100, VBase = 0x1161, TBase = 0x11a7;
const LCount = 19, VCount = 21, TCount = 28, NCount = VCount*TCount, SCount = LCount*NCount;
const isHangul = point => inHalfOpen(point,SBase,SBase+SCount);

export const hangul = definition('разложить-хангыль-UCD', {
  скаляр:get('скаляр'),
  'хангыль':isHangul(scalar),
  слог:choose(v('хангыль'),sub(scalar,SBase),0),
  начало:add(LBase,div(v('слог'),NCount)),
  гласная:add(VBase,mod(div(v('слог'),TCount),VCount)),
  хвост:mod(v('слог'),TCount),
}, {скаляры:choose(v('хангыль'),
  choose(eq(v('хвост'),0),array(v('начало'),v('гласная')),
    array(v('начало'),v('гласная'),add(TBase,v('хвост')))),array(scalar))});

export const expandPoint = definition('раскрыть-скаляр-UCD', {
  скаляр:get('скаляр'),
  совместимая:get('совместимая'),
  раскрытие:optional(get('раскрытия'),digit(scalar)),
}, {скаляры:choose(present(decomposed),choose(compatible,at(decomposed,1),at(decomposed,0)),
  at(call('хангыль',hangul.идентификатор,{скаляр:scalar}),'скаляры'))});

const chunks = v('части');
const packHalf = (from, length) => ['соединить-массивы', ...positionsUpTo(length,
  offset => coalesce(optional(chunks,from+offset),array()))];
const pack = definition('собрать-скаляры-UCD', {
  части:get('части'),
  длина:count(chunks),
  'одна-часть':coalesce(optional(chunks,0),array()),
}, {скаляры:choose(lt(size,2),v('одна-часть'),choose(lt(size,9),packHalf(0,8),
  choose(lt(size,33),packHalf(0,32),['соединить-массивы',packHalf(0,32),packHalf(32,32)])))});
const flatten = (source, site) => at(call(site,pack.идентификатор,{части:source}),'скаляры');
const withoutNull = (source, site) => flatten(map(source,'слот',
  choose(present(v('слот')),array(v('слот')),array())),site);
const parts = (source, mode, data, site) => map(source,'скаляр',
  at(call(site,expandPoint.идентификатор,{скаляр:scalar,совместимая:mode,раскрытия:data}),'скаляры'));

const expansion = definition('ступень-декомпозиции-UCD', {
  код:get('код'),
  метка:get('метка'),
  скаляры:get('цели'),
  раскрытия:get('раскрытия'),
  канон:choose(present(v('метка')),array(array(v('код'))),parts(sequence,no,v('раскрытия'),'c')),
  совм:parts(sequence,yes,v('раскрытия'),'k'),
}, {код:v('код'), формы:array(flatten(v('канон'),'канон'),flatten(v('совм'),'совм'))});
const expansionRound = program('ступень-таблицы-декомпозиции', [hangul,expandPoint,pack,expansion], {},
  map(get('строки'),'строка',call('ступень',expansion.идентификатор,v('строка'))));

const group = v('группа');
const ccc = v('класс');
const other = v('другой');
const classes = v('классы');
const groups = v('группы');
const precedes = definition('предшествует-в-каноническом-порядке', {
  следующий:get('следующий'),
  текущий:get('текущий'),
  'его-группа':at(v('следующий'),0),
  'моя-группа':at(v('текущий'),0),
  'его-класс':at(v('следующий'),1),
  'мой-класс':at(v('текущий'),1),
}, {вклад:choose(or(lt(v('его-группа'),v('моя-группа')),
  and(eq(v('его-группа'),v('моя-группа')),or(lt(v('его-класс'),v('мой-класс')),
    and(eq(v('его-класс'),v('мой-класс')),lt(at(v('следующий'),2),at(v('текущий'),2)))))),1,0)});

const rank = definition('канонический-ранг-UCD', {
  номер:get('номер'),
  группы:get('группы'),
  классы:get('классы'),
  позиции:get('позиции'),
  длина:count(classes),
  группа:at(groups,add(index,1)),
  класс:at(classes,index),
  тройка:array(group,ccc,index),
}, {ранг:sum(map(v('позиции'),'другой',choose(lt(other,size),
  at(call('предшественник',precedes.идентификатор,{текущий:v('тройка'),
    следующий:array(at(groups,add(other,1)),at(classes,other),other)}),'вклад'),0)))});

export const classOf = definition('класс-скаляра-UCD', {
  скаляр:get('скаляр'),
  интервалы:at(get('страницы'),digit(div(scalar,256))),
}, {класс:valueOf('класс',v('интервалы'),scalar)});
const rankAlphabet = array(...Array.from('0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_'));
const ranks = v('ранги');
const orderedIndex = definition('позиция-канонического-ранга-UCD', {
  номер:get('номер'),
  метки:get('метки'),
  ранг:at(get('алфавит'),index),
}, {номер:sub(['найти-графемы',v('метки'),v('ранг'),0,1],1)});
const ordering = definition('канонически-упорядочить-UCD', {
  скаляры:get('скаляры'),
  страницы:get('страницы'),
  длина:count(sequence),
  классы:map(sequence,'скаляр',
    at(call('класс',classOf.идентификатор,{скаляр:scalar,страницы:v('страницы')}),'класс')),
  позиции:indices(sequence),
  группы:prefix(map(classes,'класс',choose(eq(ccc,0),1,0))),
  'уже-упорядочено':or(lt(size,2),eq(at(groups,size),size)),
  ранги:choose(v('уже-упорядочено'),array(),map(v('позиции'),'номер',choose(lt(index,size),
    at(call('ранг',rank.идентификатор,{номер:index,группы:groups,классы:classes,позиции:v('позиции')}),'ранг'),-1))),
  метки:cat('!',chars(ranks,'ранг',choose(lt(v('ранг'),0),'',at(rankAlphabet,v('ранг'))))),
  порядок:choose(v('уже-упорядочено'),array(),map(v('позиции'),'номер',choose(lt(index,size),
    at(call('место',orderedIndex.идентификатор,{номер:index,метки:v('метки'),алфавит:rankAlphabet}),'номер'),nil))),
}, choose(v('уже-упорядочено'),{скаляры:sequence,классы:classes},{
  скаляры:withoutNull(map(v('порядок'),'номер',choose(present(index),at(sequence,index),nil)),'текст'),
  классы:withoutNull(map(v('порядок'),'номер',choose(present(index),at(classes,index),nil)),'классы'),
}));

const lead = v('левый');
const follower = v('правый');
const lv = v('lv');
const tablePair = optional(get('пары'),cat(digit(lead),'/',digit(follower)));
const compositionPair = lazy => definition('композиция-пары-UCD', {
  левый:get('левый'),
  правый:get('правый'),
  l:inHalfOpen(lead,LBase,LBase+LCount),
  v:inHalfOpen(follower,VBase,VBase+VCount),
  t:inHalfOpen(follower,TBase+1,TBase+TCount),
  lv:choose(isHangul(lead),eq(mod(sub(lead,SBase),TCount),0),no),
  ...(lazy ? {} : {'табличная':tablePair}),
}, {результат:choose(and(v('l'),v('v')),
  add(SBase,mul(add(mul(sub(lead,LBase),VCount),sub(follower,VBase)),TCount)),
  choose(and(lv,v('t')),add(lead,sub(follower,TBase)),lazy ? tablePair : v('табличная')))});
export const pair = compositionPair(false);
export const lazyPair = compositionPair(true);

const state = v('состояние');
const starter = v('стартер');
const lastClass = v('последний-класс');
const output = v('выход');
const currentClass = v('текущий-класс');
const composite = v('композит');
const initial = {выход:array(),стартер:-1,'последний-класс':0};
const composeStep = definition('шаг-композиции-UCD', {
  состояние:get('состояние'),
  скаляр:get('скаляр'),
  'текущий-класс':get('класс'),
  выход:at(state,'выход'),
  стартер:at(state,'стартер'),
  'последний-класс':at(state,'последний-класс'),
  открыта:and(lt(-1,starter),or(eq(lastClass,0),lt(lastClass,currentClass))),
  композит:choose(v('открыта'),at(call('пара',pair.идентификатор,
    {левый:at(output,starter),правый:scalar,пары:get('пары')}),'результат'),nil),
  слияние:present(composite),
  'пустой-выход':count(output),
}, choose(v('слияние'),{
  выход:withoutNull(map(indices(output),'номер',choose(lt(index,v('пустой-выход')),
    choose(eq(index,starter),composite,at(output,index)),nil)),'замена'),
  стартер:starter, 'последний-класс':lastClass,
},{
  выход:['соединить-массивы',output,array(scalar)],
  стартер:choose(eq(currentClass,0),v('пустой-выход'),starter),
  'последний-класс':currentClass,
}));

const groupSize = 8;
const block = {};
for(let offset=0;offset<groupSize;++offset){
  const before = offset === 0 ? get('состояние') : v('шаг-'+(offset-1));
  const atIndex = add(v('сдвиг'),offset);
  block['шаг-'+offset] = choose(lt(atIndex,size),call('позиция-'+offset,composeStep.идентификатор,
    {состояние:before, скаляр:at(sequence,atIndex), класс:at(classes,atIndex), пары:v('пары')}),before);
}
const composeBlock = definition('порция-композиции-UCD', {
  скаляры:get('скаляры'), классы:get('классы'), пары:get('пары'), сдвиг:get('сдвиг'),
  длина:count(sequence), ...block,
}, v('шаг-'+(groupSize-1)));
const blocks = {};
const nBlocks = max/groupSize;
for(let part=0;part<nBlocks;++part){
  const before = part===0 ? initial : v('блок-'+(part-1));
  blocks['блок-'+part] = choose(lt(part*groupSize,size),call('блок-'+part,composeBlock.идентификатор,
    {скаляры:sequence,классы:classes,пары:v('пары'),сдвиг:part*groupSize,состояние:before}),before);
}
const compose = definition('скомпоновать-UCD', {
  скаляры:get('скаляры'), классы:get('классы'), пары:get('пары'), длина:count(sequence), ...blocks,
}, {скаляры:at(v('блок-'+(nBlocks-1)),'выход')});

const ordered = (site, source) => choose(lt(count(source),2),{скаляры:source,классы:array()},
  call(site,ordering.идентификатор,{скаляры:source,страницы:get('ccc')}));
const composed = (site, source) => at(call(site,compose.идентификатор,
  {скаляры:at(source,'скаляры'),классы:at(source,'классы'),пары:get('пары')}),'скаляры');
const form = v('форма');
const selected = v('допустимо');
const canonical = v('канон');
const compat = v('совм');
const sameSequence = v('условие-повтора');
const bad = v('первый-недопустимый');
const known = ['NFC','NFD','NFKC','NFKD','все'];
const select = answers => choose(eq(form,'все'),answers,{скаляры:at(answers,form)});
const result = program('нормализовать-Unicode', [
  matchesInterval,hangul,expandPoint,pack,precedes,rank,classOf,orderedIndex,ordering,pair,composeStep,composeBlock,compose,
], {
  скаляры:get('скаляры'),
  длина:count(sequence),
  версия:eq(get('версия'),manifest.ucd),
  форма:get('форма'),
  'известная-форма':equalsAny(form,known),
  'префикс-скаляров':prefix(map(sequence,'скаляр',choose(isScalar(scalar),1,0))),
  'первый-недопустимый':sum(map(indices(sequence),'номер',choose(lt(index,size),
    choose(eq(at(v('префикс-скаляров'),add(index,1)),add(index,1)),1,0),0))),
  допустимо:and(v('версия'),and(v('известная-форма'),and(eq(bad,size),not(lt(max,size))))),
  'канон-части':choose(selected,parts(sequence,no,get('раскрытия'),'c'),array()),
  'совм-части':choose(selected,parts(sequence,yes,get('раскрытия'),'k'),array()),
  канон:flatten(v('канон-части'),'c-pack'),
  совм:flatten(v('совм-части'),'k-pack'),
  'условие-повтора':eq(canonical,compat),
  помещается:and(not(lt(max,count(canonical))),not(lt(max,count(compat)))),
  'канон-порядок':choose(and(selected,v('помещается')),ordered('c-order',canonical),{скаляры:array(),классы:array()}),
  'совм-порядок':choose(sameSequence,v('канон-порядок'),
    choose(v('помещается'),ordered('k-order',compat),{скаляры:array(),классы:array()})),
  NFD:at(v('канон-порядок'),'скаляры'),
  NFKD:at(v('совм-порядок'),'скаляры'),
  NFC:choose(lt(count(v('NFD')),2),v('NFD'),composed('c-compose',v('канон-порядок'))),
  NFKC:choose(sameSequence,v('NFC'),
    choose(lt(count(v('NFKD')),2),v('NFKD'),composed('k-compose',v('совм-порядок')))),
  ответы:{NFC:v('NFC'),NFD:v('NFD'),NFKC:v('NFKC'),NFKD:v('NFKD')},
}, choose(v('версия'),choose(v('известная-форма'),choose(eq(bad,size),
  choose(and(selected,v('помещается')),select(v('ответы')),refusal('предел',nil)),
  refusal('не-скаляр',bad)),refusal('форма-нормализации',nil)),refusal('версия-данных',nil)));

const ranges = v('диапазоны');
const interval = v('диапазон');
const identity = definition('проверить-диапазон-тождества-UCD', {
  диапазон:get('диапазон'),
  первый:at(interval,0),
  последний:at(interval,1),
  следующий:at(interval,2),
  'нет-декомпозиции':choose(present(v('следующий')),lt(v('последний'),v('следующий')),yes),
  'нет-хангыль':or(lt(v('последний'),SBase),lt(SBase+SCount-1,v('первый'))),
}, {скаляров:choose(and(v('нет-декомпозиции'),v('нет-хангыль')),
  add(sub(v('последний'),v('первый')),1),0)});
const identities = program('доказать-тождество-назначенных-UCD',[identity],{диапазоны:get('диапазоны')},{
  скаляров:sum(map(ranges,'диапазон',at(call('диапазон',identity.идентификатор,{диапазон:interval}),'скаляров'))),
});

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const outputGraph = {раскрытия:expansionRound,'формы-нормализации':result,тождества:identities}[process.argv[2]];
  if (!outputGraph) throw new Error('Неизвестный граф нормализации');
  process.stdout.write(JSON.stringify(outputGraph) + '\n');
}
