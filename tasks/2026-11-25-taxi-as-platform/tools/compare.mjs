// Порівняння відповідей Laravel і ядра на тих самих запитах. Запити з токеном — від локального клієнта
// з tools/seed-compare-client.sh (запустити перед цим). `id` у відповідях не порівнюється (різні бази).
// node compare.mjs [laravelBase] [coreBase]
const L = process.argv[2] ?? 'http://localhost:8010';
const C = process.argv[3] ?? 'http://localhost:3100';
const P = '/api/taxi/v1/client';
const bad = { Authorization: 'Bearer ' + 'x'.repeat(64) };
const cases = [];
for (const loc of ['uk', 'ru', 'en', undefined]) {
  const h = loc ? { 'X-Locale': loc } : {};
  const tag = loc ?? '-';
  cases.push(
    [`GET me без токена [${tag}]`, 'GET', '/me', h],
    [`GET me чужий токен [${tag}]`, 'GET', '/me', { ...h, ...bad }],
    [`PATCH me без токена [${tag}]`, 'PATCH', '/me', h, { name: 'A' }],
    [`PUT push-token без токена [${tag}]`, 'PUT', '/push-token', h, { token: 't', platform: 'android' }],
    [`logout без токена [${tag}]`, 'POST', '/auth/logout', h],
    [`phone порожнє тіло [${tag}]`, 'POST', '/auth/phone', h, {}],
    [`phone пробіли [${tag}]`, 'POST', '/auth/phone', h, { firebase_id_token: '   ' }],
    [`phone число [${tag}]`, 'POST', '/auth/phone', h, { firebase_id_token: 123 }],
    [`phone сміття [${tag}]`, 'POST', '/auth/phone', h, { firebase_id_token: 'abc.def.ghi' }],
    [`phone не JWT [${tag}]`, 'POST', '/auth/phone', h, { firebase_id_token: 'notajwt' }],
  );
}
// З токеном — по черзі (стан бази): профіль і «Мої адреси».
const me = { Authorization: 'Bearer ' + 'c'.repeat(64) };
const home = { address: 'вул. Басейна, 2а', lat: 50.123456789, lng: '30.52', place_id: 'abc' };
cases.push(
  ['GET me', 'GET', '/me', me],
  ['PATCH me імʼя', 'PATCH', '/me', me, { name: '  Порівняння  ' }],
  ['PATCH me без name', 'PATCH', '/me', me, {}],
  ['PATCH me null', 'PATCH', '/me', me, { name: null }],
  ['PUT push-token погано', 'PUT', '/push-token', me, { token: 5, platform: 'web' }],
  ['GET saved-places порожньо', 'GET', '/saved-places', me],
  ['PUT home', 'PUT', '/saved-places/home', me, home],
  ['PUT work рядки-числа', 'PUT', '/saved-places/work', me, { address: ' Офіс ', lat: '1e1', lng: '.5', place_id: '' }],
  ['GET saved-places обидві', 'GET', '/saved-places', me],
  ['PUT home погано', 'PUT', '/saved-places/home', { ...me, 'X-Locale': 'en' }, { lat: 'abc', lng: 181, place_id: 5 }],
  ['PUT home порожньо ru', 'PUT', '/saved-places/home', { ...me, 'X-Locale': 'ru' }, {}],
  ['PUT home межі', 'PUT', '/saved-places/home', me, { address: 'a'.repeat(256), lat: -91, lng: true }],
  ['PUT gym', 'PUT', '/saved-places/gym', me, home],
  ['DELETE gym без токена', 'DELETE', '/saved-places/gym', {}],
  ['PUT home без токена', 'PUT', '/saved-places/home', {}, home],
  ['DELETE work', 'DELETE', '/saved-places/work', me],
  ['DELETE work ще раз', 'DELETE', '/saved-places/work', me],
  ['GET saved-places після', 'GET', '/saved-places', me],
);
// Пошук адрес (локально без ключа Google: усе, що йде в Google, — 503 в обох).
const S = '5f0c2b8e-3f6a-4d2b-9c1e-7a8b9c0d1e2f';
const enc = encodeURIComponent;
for (const [name, path, headers = me] of [
  ['autocomplete порожньо', '/places/autocomplete'],
  ['autocomplete коротко + lat', `/places/autocomplete?q=${enc('хр')}&lat=1`],
  ['autocomplete lng без lat ru', `/places/autocomplete?q=${enc('хрещ')}&session=${S}&lng=30`, { ...me, 'X-Locale': 'ru' }],
  ['autocomplete погані числа en', `/places/autocomplete?q=${enc('хрещ')}&session=${S}&lat=x&lng=200`, { ...me, 'X-Locale': 'en' }],
  ['autocomplete session не uuid', `/places/autocomplete?q=${enc('хрещ')}&session=nope`],
  ['autocomplete довге q', `/places/autocomplete?q=${'a'.repeat(201)}&session=${S}`],
  ['autocomplete у Google (503)', `/places/autocomplete?q=${enc('хрещ')}&session=${S}&lat=50.45&lng=30.52`],
  ['reverse порожньо', '/places/reverse'],
  ['reverse межі', '/places/reverse?lat=91&lng=abc'],
  ['reverse поза зоною', '/places/reverse?lat=49.8397&lng=24.0297'],
  ['reverse поза зоною en', '/places/reverse?lat=49.8397&lng=24.0297', { ...me, 'X-Locale': 'en' }],
  ['reverse у Google (503)', '/places/reverse?lat=50.4433&lng=30.521'],
  ['place без session', '/places/ChIJ1'],
  ['place у Google (503)', `/places/ChIJ1?session=${S}`],
  ['place не за шаблоном', `/places/ab.c?session=${S}`],
  ['place не за шаблоном без токена', '/places/ab.c', {}],
  ['reverse без токена', '/places/reverse?lat=50.4433&lng=30.521', {}],
]) cases.push([name, 'GET', path, headers]);
// Ціна (локально без ключа Google: маршрут — 503 в обох).
const K = { lat: 50.4433, lng: 30.521 };
const lviv = { lat: 49.8397, lng: 24.0297 };
cases.push(
  ['quote порожньо', 'POST', '/quote', me, {}],
  ['quote from.lat не число', 'POST', '/quote', me, { from: { lat: 'x' }, to: K }],
  ['quote from рядок', 'POST', '/quote', me, { from: 'abc', to: K }],
  ['quote from список', 'POST', '/quote', me, { from: [1, 2], to: K }],
  ['quote from {} en', 'POST', '/quote', { ...me, 'X-Locale': 'en' }, { from: {}, to: K }],
  ['quote адреса не рядок ru', 'POST', '/quote', { ...me, 'X-Locale': 'ru' }, { from: { ...K, address: 5, place_id: [] }, to: K }],
  ['quote межі', 'POST', '/quote', me, { from: { lat: 91, lng: -181 }, to: { lat: '50.4', lng: '30.5', address: 'a'.repeat(256) } }],
  ['quote Львів from', 'POST', '/quote', me, { from: lviv, to: K }],
  ['quote Львів обидва', 'POST', '/quote', me, { from: lviv, to: lviv }],
  ['quote у Google (503)', 'POST', '/quote', me, { from: K, to: { ...K, address: 'Дім' } }],
  ['quote без токена', 'POST', '/quote', {}, { from: K, to: K }],
);
// Замовлення (у порівняльного клієнта їх немає в обох базах).
cases.push(
  ['orders active порожньо', 'GET', '/orders/active', me],
  ['orders історія порожньо', 'GET', '/orders', me],
  ['orders історія page=abc', 'GET', '/orders?page=abc', me],
  ['orders створити порожньо', 'POST', '/orders', me, {}],
  ['orders невідомий розрахунок', 'POST', '/orders', me, { quote_id: S }],
  ['orders не uuid + довгий коментар en', 'POST', '/orders', { ...me, 'X-Locale': 'en' }, { quote_id: 'x', comment: 'a'.repeat(256) }],
  ['orders чуже/немає', 'GET', '/orders/999999', me],
  ['orders не число', 'GET', '/orders/abc', me],
  ['orders скасувати немає', 'POST', '/orders/999999/cancel', me, { reason: 'other' }],
  ['orders скасувати погана причина', 'POST', '/orders/999999/cancel', me, { reason: 'client_no_show' }],
  ['orders скасувати без причини ru', 'POST', '/orders/999999/cancel', { ...me, 'X-Locale': 'ru' }, {}],
  ['orders без токена', 'GET', '/orders/active', {}],
  ['rating порожньо', 'POST', '/orders/999999/rating', me, {}],
  ['rating погані причини', 'POST', '/orders/999999/rating', me, { stars: 2, reasons: ['late_to_car', 5], comment: 5 }],
  ['rating stars x, reasons рядок en', 'POST', '/orders/999999/rating', { ...me, 'X-Locale': 'en' }, { stars: 'x', reasons: 'rude' }],
  ['rating stars 6', 'POST', '/orders/999999/rating', me, { stars: 6 }],
  ['rating немає замовлення', 'POST', '/orders/999999/rating', me, { stars: 5 }],
  ['rating не число', 'POST', '/orders/abc/rating', me, { stars: 5 }],
);

// Відгуки (без входу теж). Запис — локально в обох базах, фіксований uuid — повтори не дублюють.
const FB = { uuid: '0b7d6c1e-2f3a-4b5c-8d9e-0f1a2b3c4d5e', kind: 'bug', text: ' Порівняння ', context: { language: 'uk' } };
cases.push(
  ['feedback порожньо', 'POST', '/feedback', {}, {}],
  ['feedback погані поля', 'POST', '/feedback', {}, { uuid: 'nope', kind: 'spam', text: 5, written_at: 'nope', order_id: 'x' }],
  ['feedback context en', 'POST', '/feedback', { 'X-Locale': 'en' }, { ...FB, context: { net: 5, b: 'x'.repeat(201), c: null } }],
  ['feedback context 41', 'POST', '/feedback', {}, { ...FB, context: Object.fromEntries(Array.from({ length: 41 }, (_, i) => [`k${i}`, 'v'])) }],
  ['feedback context рядок', 'POST', '/feedback', {}, { ...FB, context: 'x' }],
  ['feedback довгий текст ru', 'POST', '/feedback', { 'X-Locale': 'ru' }, { ...FB, text: 'a'.repeat(2001), screen: 'a'.repeat(65) }],
  ['feedback анонімно', 'POST', '/feedback', {}, FB],
  ['feedback застарілий токен', 'POST', '/feedback', { Authorization: 'Bearer stale' }, FB],
  ['feedback з входом', 'POST', '/feedback', me, FB],
);

// Водій: вхід — токен SaaS через межу з парками (у ядрі не підключена), тож звіряємо лише відмови й 404 маршрутів.
const D = '/api/taxi/v1/driver';
for (const loc of ['uk', 'en']) {
  const h = { 'X-Locale': loc };
  cases.push(
    [`driver state без токена [${loc}]`, 'GET', `${D}/state`, h],
    [`driver state чужий токен [${loc}]`, 'GET', `${D}/state`, { ...h, Authorization: 'Bearer 1|nope' }],
    [`driver presence без токена [${loc}]`, 'PUT', `${D}/presence`, h, { online: true }],
  );
}
cases.push(
  ['driver offers не число', 'POST', `${D}/offers/abc/accept`, {}],
  ['driver orders не число', 'GET', `${D}/orders/abc`, {}],
  ['driver orders summary без токена', 'GET', `${D}/orders/summary`, {}],
  ['driver orders options без токена', 'GET', `${D}/orders/options`, {}],
  ['driver rating без токена', 'POST', `${D}/orders/1/rating`, {}, { stars: 5 }],
);

async function call(base, [, method, path, headers, body]) {
  const res = await fetch(base + (path.startsWith('/api/') ? path : P + path), {
    method,
    headers: { Accept: 'application/json', ...(body ? { 'Content-Type': 'application/json' } : {}), ...headers },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  let json;
  try { json = JSON.parse(text); } catch { json = text.slice(0, 120); }
  // Без налагоджувальних полів локального Laravel (APP_DEBUG) і без `id`.
  if (json && typeof json === 'object') for (const k of ['exception', 'file', 'line', 'trace']) delete json[k];
  if (json?.client) delete json.client.id;
  return { status: res.status, retryAfter: res.headers.get('retry-after'), body: json };
}
let same = 0, diff = 0;
for (const c of cases) {
  const [a, b] = [await call(L, c), await call(C, c)];
  const eq = a.status === b.status && JSON.stringify(sortDeep(a.body)) === JSON.stringify(sortDeep(b.body));
  eq ? same++ : diff++;
  console.log(`${eq ? 'OK  ' : 'DIFF'} ${c[0]}`);
  if (!eq) console.log(`  laravel ${a.status} ${JSON.stringify(a.body)}\n  core    ${b.status} ${JSON.stringify(b.body)}`);
}
console.log(`\nзбіг ${same}, різниця ${diff}`);
function sortDeep(v) {
  if (Array.isArray(v)) return v.map(sortDeep);
  if (v && typeof v === 'object') return Object.fromEntries(Object.keys(v).sort().map((k) => [k, sortDeep(v[k])]));
  return v;
}
