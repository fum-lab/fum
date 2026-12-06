export const nil = ['null'];
export const yes = ['истина'];
export const no = ['ложь'];
export const v = (name) => ['переменная', name];
export const at = (value, ...path) => ['путь', value, ...path];
export const optional = (value, ...path) => ['путь-или-null', value, ...path];
export const eq = (a, b) => ['равно', a, b];
export const lt = (a, b) => ['меньше', a, b];
export const add = (a, b) => ['сложить', a, b];
export const sub = (a, b) => ['вычесть', a, b];
export const choose = (condition, ok, fail) => ['если', condition, ok, fail];
export const and = (a, b) => choose(a, b, no);
export const or = (a, b) => choose(a, yes, b);
export const present = (value) => ['не-null', value];
export const coalesce = (value, fallback) => choose(present(value), value, fallback);
export const min = (a, b) => choose(lt(a, b), a, b);
export const array = (...values) => ['массив', ...values];
export const map = (source, name, expression) => ['отобразить', source, name, expression];
export const len = (source) => ['число-графем', source];
export const cat = (...parts) => ['соединить', ...parts];
export const join = (source) => ['соединить-строки', '', source];
export const find = (source, pattern, from = 0) => ['найти-графемы', source, pattern, from, 1];
const erase = (text, start, end) => at(['заменить-графемы', text, start, end, ''], 'текст');
export const slice = (text, start, end) => erase(erase(text, end, len(text)), 0, start);
export const call = (site, name, value) => ['вызвать', site, name, 1, value];

export function graph(bindings, result) {
  return {
    схема: 'fuma.граф-JSON.2',
    числа: 'целые64-без-дробей',
    переменные: Object.entries(bindings).map(([имя, значение]) => ({ имя, значение })),
    результат: result,
  };
}

export function definition(name, bindings, result, input = 'объект', output = 'объект') {
  return { идентификатор: name, версия: 1, вход: input, выход: output, граф: graph(bindings, result) };
}

export function program(name, definitions, bindings, result) {
  return {
    схема: 'fum.определение-оператора.2', идентификатор: name, версия: 1,
    правила: [], определения: definitions,
    шаги: [{ идентификатор: name, оператор: 'вычислить-JSON', аргументы: { граф: graph(bindings, result) } }],
  };
}
