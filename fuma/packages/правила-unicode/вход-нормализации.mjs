import {intervalPages, run, tables} from './исполнить-правила.mjs';

export const chunk = (rows, size) => Array.from({length:Math.ceil(rows.length/size)}, (_, index) =>
  rows.slice(index*size,(index+1)*size));
const same = (left,right) => JSON.stringify(left) === JSON.stringify(right);

export function normalizationInputs(runner, scratch) {
  const data = tables();
  let expanded = new Map();
  for (let round=1; round<=18; ++round) {
    const inputs = chunk(data.decomposition, 48).map(batch => ({строки:batch.map(([point, tag, goals]) => ({
      код:point, метка:tag, цели:goals,
      раскрытия:Object.fromEntries(goals.filter(goal=>expanded.has(goal)).map(goal=>[goal,expanded.get(goal)])),
    }))}));
    const responses = run(runner,scratch,'раскрытия',inputs).flat();
    if (responses.length !== data.decomposition.length) throw new Error('Неполная таблица раскрытий');
    const next = new Map(responses.map(record=>[record.код,record.формы]));
    if (next.size !== responses.length) throw new Error('Повтор кода декомпозиции');
    const stable = next.size===expanded.size && [...next].every(([point,value])=>same(value,expanded.get(point)));
    expanded = next;
    if (stable) {
      process.stdout.write(`Декомпозиции достигли неподвижной точки на шаге ${round}.\n`);
      break;
    }
    if (round===18) throw new Error('Не завершено раскрытие декомпозиций');
  }

  const combining = intervalPages(data.ranges,{CCC:value=>value});
  const bySecond = new Map();
  for (const [first,second,composite] of data.composition) {
    if (!bySecond.has(second)) bySecond.set(second,[]);
    bySecond.get(second).push([`${first}/${second}`,composite]);
  }

  function request(input, pending = []) {
    const direct = input.скаляры;
    const reachable = new Set([0x1100, ...direct]); // Выходная страница алгоритмической декомпозиции хангыль.
    const mappings = {};
    for (const point of direct) {
      if (!expanded.has(point)) continue;
      const entry = expanded.get(point);
      mappings[point] = entry;
      for (const target of entry.flat()) reachable.add(target);
    }
    const pages = Object.fromEntries(Object.entries(combining([...reachable])).map(([key,value])=>[key,value.CCC]));
    const pairs = Object.fromEntries([...new Set([...reachable, ...pending])].flatMap(point=>bySecond.get(point) ?? []));
    return {...input, раскрытия:mappings, ccc:pages, пары:pairs};
  }
  return {request, data, expanded};
}
