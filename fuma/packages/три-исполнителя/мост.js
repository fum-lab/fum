// Тело WKWebView.callAsyncJavaScript. Числа Int64 пересекают мост десятичными строками.
if (режим === "загрузить") {
  const начало = performance.now();
  const { instance } = await WebAssembly.instantiate(Uint8Array.from(байты));
  globalThis.вычислить = instance.exports.run;
  return String(performance.now() - начало);
}
const считать = globalThis.вычислить;
if (режим === "один") {
  try {
    return String(считать(...вход.map(BigInt)));
  } catch (ошибка) {
    if (ошибка instanceof WebAssembly.RuntimeError && /unreachable/i.test(ошибка.message)) {
      return "отказ";
    }
    throw ошибка;
  }
}
if (режим !== "серия") throw new Error("Неизвестный режим");
const строки = вход.map(ряд => ряд.map(BigInt));
let сумма = 0n;
const начало = performance.now();
for (let i = 0; i < повторы; i++) {
  const [a, b, c] = строки[i % строки.length];
  сумма += считать(a, b, c);
}
return JSON.stringify({ сумма: String(сумма), мс: performance.now() - начало });
