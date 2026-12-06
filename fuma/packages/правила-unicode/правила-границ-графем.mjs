import {gcb} from './классы-графем.mjs';
import {and, at, definition, digit, div, eq, equalsAny, get, or, v, valueOf} from './графы-исполнения.mjs';

const scalar = v('скаляр');
const isControl = value => equalsAny(value, [gcb.CR,gcb.LF,gcb.Control]);

export const classify = definition('свойства-графемного-скаляра', {
  скаляр: get('скаляр'),
  страница: at(get('страницы'), digit(div(scalar, 256))),
}, {
  gcb: valueOf('gcb', at(v('страница'), 'GCB'), scalar),
  incb: valueOf('incb', at(v('страница'), 'InCB'), scalar),
  ep: valueOf('ep', at(v('страница'), 'ExtPict'), scalar),
});

export const localRules = (left, right) => ({
  gb3: and(eq(left, gcb.CR), eq(right, gcb.LF)),
  gb45: or(isControl(left), isControl(right)),
  gb6: and(eq(left, gcb.L), equalsAny(right, [gcb.L,gcb.V,gcb.LV,gcb.LVT])),
  gb7: and(equalsAny(left, [gcb.LV,gcb.V]), equalsAny(right, [gcb.V,gcb.T])),
  gb8: and(equalsAny(left, [gcb.LVT,gcb.T]), eq(right, gcb.T)),
  gb9: equalsAny(right, [gcb.Extend,gcb.ZWJ,gcb.SpacingMark]),
  gb9b: eq(left, gcb.Prepend),
});
