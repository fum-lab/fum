import {readFileSync} from 'node:fs';
// Сборка определения. Входные адреса и ответы здесь не читаются.
const field = JSON.parse(readFileSync(new URL('поле.json', import.meta.url)));
const base = field.шаги[0].аргументы.граф;
const shared = Object.fromEntries(base.переменные.map(x => [x.имя, x.значение]));
const variables = [];
const v = name => ['переменная', name];
const bind = (имя, значение = shared[имя]) => {
  if (значение === undefined) throw Error(имя);
  variables.push({имя, значение});
  return v(имя);
};
const eq = (a,b) => ['равно',a,b];
const lt = (a,b) => ['меньше',a,b];
const add = (a,b=1) => ['сложить',a,b];
const iff = (a,b,c) => ['если',a,b,c];
const nil = ['null'];
const yes = ['истина'], no = ['ложь'];
const and = (...args) => args.reduceRight((b,a) => iff(a,b,no));
const or = (...args) => args.reduceRight((b,a) => iff(a,yes,b));
const between = (x,l,h) => and(lt(l,x),lt(x,h));
const bytes = bind('байты'), n = bind('длина');
bind('таблица');
const classes = bind('классы'), indices = bind('номера');
const i = v('i');
const map = body => ['отобразить',indices,'i',iff(lt(i,n),body,0)];
const byte = j => ['путь-или-null',bytes,j];
const match = (j, chars) => or(...Array.from(chars,ch => eq(byte(j),ch.charCodeAt(0))));
const is = chars => match(i,chars);
// Первый разделитель в [от, до), при отсутствии возвращается до.
function first(name, from, to, chars) {
  const hits = bind('метки-'+name,map(iff(lt(i,from),0,iff(is(chars),1,0))));
  const sums = bind('счёт-'+name,['префиксные-суммы',hits]);
  return bind(name,['сумма',map(iff(and(lt(i,to),eq(['путь',sums,add(i)],0)),1,0))]);
}
const hash = first('решётка',0,n,'#');
const query = first('вопрос',0,hash,'?');
const cut = first('разделитель',0,query,':/');
const scheme = bind('есть-схема',match(cut,':'));
const body = bind('тело',iff(scheme,add(cut),0));
const authority = bind('есть-узел',and(match(body,'/'),match(add(body),'/')));
const start = bind('узел',iff(authority,add(body,2),body));
const path = bind('путь',iff(authority,first('косая',start,query,'/'),body));
const at = first('собака',start,path,'@');
const user = first('пароль',start,at,':');
const host = bind('хост',iff(lt(at,path),add(at),start));
const bracket = bind('скобка',and(lt(host,path),match(host,'[')));
const close = first('закрытие',host,path,']');
const end = bind('конец-хоста',iff(bracket,add(close),first('порт',host,path,':')));
const range = (l,h) => ['массив',l,h];
const part = (l,h) => iff(lt(l,h),range(add(l),h),nil);
const result = {
  схема: iff(scheme,range(0,cut),nil),
  пользователь: iff(lt(at,path),range(start,user),nil),
  пароль: iff(lt(at,path),part(user,at),nil), хост: iff(authority,range(host,end),nil),
  порт: part(end,path), путь: range(path,query),
  запрос: part(query,hash), фрагмент: part(hash,n)
};
const x = ['путь',bytes,i], c = ['путь',classes,i];
const digit = between(x,47,58);
const alpha = or(between(x,64,91),between(x,96,123));
const invalid = (ok,reason) => iff(ok,0,reason);
const level = bind('уровни',map(iff(lt(i,path),2,iff(lt(i,query),3,4))));
const ordinary = invalid(and(lt(0,c),iff(lt(['путь',level,i],c),no,yes)),'символ');
// Вложенная проверка пары после % из оператора поля.
const percent = shared.отказы[3][2][2];
if (shared.отказы[3][2][1][2] !== 5 || percent[0] !== 'если') throw Error('Изменилась проверка %');
const inside = and(bracket,between(i,host,close));
const mark = (name,condition) => ['путь',bind(name,map(condition)),i];
const sep = mark('границы', or(eq(i,hash),eq(i,query),and(scheme,eq(i,cut)),between(i,add(body,-1),start)));
const extra = mark('границы-узла',or(and(lt(at,path),eq(i,at)),and(lt(end,path),eq(i,end)),
  and(bracket,or(eq(i,host),eq(i,close)))));
const letter = mark('буквы',alpha);
const suffix = mark('продолжение',or(digit,is('+-.')));
const validScheme = mark('знаки-схемы',or(letter,and(lt(0,i),suffix)));
const validIP = mark('знаки-литерала',or(letter,digit,is(':.')));
const hex = mark('пара',percent);
const plain = mark('простые',ordinary);
const enc = mark('экранирование',iff(eq(c,5),iff(eq(hex,0),0,'кодировка'),plain));
const ip = mark('литерал',iff(inside,invalid(validIP,'скобки'),enc));
const port = mark('цифры-порта',iff(between(i,end,path),invalid(digit,'порт'),ip));
const main = mark('данные',iff(or(sep,extra),0,port));
const openError = mark('открывающая',and(bracket,eq(i,host),or(eq(close,path),eq(close,add(host)))));
const closeError = and(bracket,eq(i,end),lt(i,path),iff(is(':'),no,yes));
const broken = mark('закрывающая',closeError);
const brackets = mark('проверка-скобок',iff(or(openError,broken),'скобки',main));
const err = bind('причины',map(iff(eq(c,-1),'не-байт',
  iff(and(scheme,lt(i,cut)),invalid(validScheme,'схема'),brackets))));
bind('отказы',['отобразить',err,'причина',iff(eq(v('причина'),0),0,1)]);
bind('накоплено');
const bad = bind('первая');
const output = iff(and(scheme,eq(cut,0)),{отказ:'схема',смещение:0},
  iff(lt(bad,n),{отказ:['путь',err,bad],смещение:bad},result));
const name = 'разобрать-URL';
const graph = {...base,переменные:variables,результат:output};
const program = {...field,идентификатор:name,шаги:[{идентификатор:name,оператор:'вычислить-JSON',аргументы:{граф:graph}}]};
process.stdout.write(JSON.stringify(program)+'\n');
