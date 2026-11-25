// Тестові GPS-трекери парку «Київ» для знімків, відео й демо (склад і маршрути — gps-server/src/g24/demo/trackers.json; постійний рух — імітатор на GPS-сервері, крок 14).
//   node demo-trackers.mjs setup          — через API кабінету (сесія вікна browser.mjs, парк «Київ»): підключити Traccar
//                                           (акаунт kyiv-test) і додати трекери з прив'язкою до авто; повторно — без дублів
//   node demo-trackers.mjs once           — по одній точці кожному (усі «на зв'язку» перед знімком)
//   node demo-trackers.mjs move [хвилин]   — «оживити»: точки кожні 15 с уздовж маршрутів (за замовчуванням 5 хв)
// Точки йдуть по OsmAnd (сервер, порт 5055) — як від Traccar Client у телефоні; токен у вивід не друкується.
// Лише парк «Київ» (id 15): DiDiDrive2 — живий парк, туди нічого не пишемо.
import fs from 'node:fs'
import os from 'node:os'
import { page as openPage, sleep } from './browser.mjs'

const cfg = JSON.parse(fs.readFileSync(new URL('../../../gps-server/src/g24/demo/trackers.json', import.meta.url), 'utf8'))
const KYIV = '15'
// Держномер для порівняння: без пробілів, великими, кирилиця-двійники → латиниця (КА1001АА = KA1001AA)
const LOOK = { А: 'A', В: 'B', Е: 'E', І: 'I', К: 'K', М: 'M', Н: 'H', О: 'O', Р: 'P', С: 'C', Т: 'T', Х: 'X' }
const norm = (s) => String(s).toUpperCase().replace(/\s/g, '').replace(/[АВЕІКМНОРСТХ]/g, (c) => LOOK[c])
const STEP_S = 15
// З Mac — на зовнішній порт сервера (у trackers.json — 127.0.0.1 для імітатора на самому сервері)
const OSMAND = process.env.OSMAND_URL ?? 'http://gps.g24.com.ua:5055'

// --- кабінет (модуль «Трекери»: /api/trackers/v1) ------------------------------------------------
async function trackersApi() {
  const { browser, page } = await openPage()
  if (!page.url().startsWith('https://app.g24.com.ua')) await page.goto('https://app.g24.com.ua/', { waitUntil: 'networkidle2' })
  const park = await page.evaluate(() => localStorage.getItem('active_park_id'))
  if (park !== KYIV) throw new Error(`У вікні кабінету активний парк ${park}, потрібен «Київ» (15) — оберіть його`)
  const api = (method, url, body) => page.evaluate(async (method, url, body, park) => {
    const xsrf = decodeURIComponent((document.cookie.match(/XSRF-TOKEN=([^;]+)/) ?? [])[1] ?? '')
    const headers = { Accept: 'application/json', 'X-Requested-With': 'XMLHttpRequest', 'X-XSRF-TOKEN': xsrf, 'X-Park-Id': park }
    if (body) headers['Content-Type'] = 'application/json'
    const res = await fetch(`/api/trackers/v1${url}`, { method, headers, body: body ? JSON.stringify(body) : undefined, credentials: 'include' })
    const text = await res.text()
    let json; try { json = JSON.parse(text) } catch { json = text.slice(0, 200) }
    return { status: res.status, json }
  }, method, url, body ?? null, KYIV)
  return { browser, api }
}

async function setup() {
  const { browser, api } = await trackersApi()
  try {
    let c = await api('GET', '/connection')
    if (c.status === 401) throw new Error('Сесія кабінету закінчилась — увійдіть у вікні browser.mjs')
    if (!c.json.data?.connected) {
      const token = fs.readFileSync(cfg.tokenFile.replace('~', os.homedir()), 'utf8').trim()
      c = await api('PUT', '/connection', { base_url: cfg.server, token })
      console.log(c.status === 200 ? `✓ «Київ» підключено до ${cfg.server} (${cfg.account})` : `✗ підключення: ${c.status} ${JSON.stringify(c.json)}`)
      if (c.status !== 200) return
    } else console.log(`· «Київ» уже підключено: ${c.json.data.base_url}`)

    const vehicles = (await api('GET', '/trackers/options')).json.vehicles ?? []
    const existing = (await api('GET', '/trackers')).json.data ?? []
    for (const t of cfg.trackers) {
      const v = vehicles.find((o) => norm(o.label.split(' ')[0]) === norm(t.plate))
      if (!v) { console.log(`✗ ${t.plate}: авто не знайдено в парку «Київ»`); continue }
      const have = existing.find((e) => e.imei === t.imei)
      if (have) {
        if (have.vehicle?.id !== v.value || have.phone !== t.phone) {
          const r = await api('PATCH', `/trackers/${have.id}`, { vehicle_id: v.value, phone: t.phone, name: t.plate })
          console.log(r.status === 200 ? `✓ ${t.plate}: оновлено` : `✗ ${t.plate}: ${r.status} ${JSON.stringify(r.json)}`)
        } else console.log(`· ${t.plate}: уже є`)
        continue
      }
      const r = await api('POST', '/trackers', { name: t.plate, imei: t.imei, phone: t.phone, vehicle_id: v.value })
      console.log(r.status === 201 ? `✓ ${t.plate}: додано (IMEI ${t.imei})` : `✗ ${t.plate}: ${r.status} ${JSON.stringify(r.json)}`)
    }
  } finally { browser.disconnect() }
}

// --- точки (OsmAnd) -------------------------------------------------------------------------------
const toRad = (d) => (d * Math.PI) / 180
const dist = ([a, b], [c, d]) => 6371000 * 2 * Math.asin(Math.sqrt(Math.sin(toRad(c - a) / 2) ** 2 + Math.cos(toRad(a)) * Math.cos(toRad(c)) * Math.sin(toRad(d - b) / 2) ** 2))
const bearing = ([a, b], [c, d]) => (Math.atan2(Math.sin(toRad(d - b)) * Math.cos(toRad(c)), Math.cos(toRad(a)) * Math.sin(toRad(c)) - Math.sin(toRad(a)) * Math.cos(toRad(c)) * Math.cos(toRad(d - b))) * 180 / Math.PI + 360) % 360

// Точка на маршруті (туди й назад) через s метрів від початку
function along(route, s) {
  const legs = route.slice(1).map((p, i) => [route[i], p, dist(route[i], p)])
  const total = legs.reduce((x, l) => x + l[2], 0) || 1
  let m = s % (2 * total)
  const back = m > total
  if (back) m = 2 * total - m
  for (const [a, b, len] of legs) {
    if (m <= len) {
      const k = len ? m / len : 0
      const p = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k]
      return { p, course: back ? bearing(b, a) : bearing(a, b) }
    }
    m -= len
  }
  return { p: route.at(-1), course: 0 }
}

async function send(t, tick) {
  let lat, lon, course = 0, speed = 0, ignition = false, valid = true
  if (t.state === 'drive') {
    const r = along(t.route, (t.speedKmh / 3.6) * STEP_S * tick)
    ;[lat, lon] = r.p; course = r.course; speed = t.speedKmh; ignition = true
  } else {
    ;[lat, lon] = t.route[0]
    valid = t.state !== 'garage'
  }
  const q = new URLSearchParams({
    id: t.imei, lat: lat.toFixed(6), lon: lon.toFixed(6), timestamp: Math.floor(Date.now() / 1000),
    speed: (speed / 1.852).toFixed(1), bearing: course.toFixed(0), altitude: 170, accuracy: valid ? 8 : 0,
    batt: 95, ignition: String(ignition), valid: String(valid), sat: valid ? 11 : 0,
  })
  const res = await fetch(`${OSMAND}/?${q}`, { method: 'POST' })
  return res.status
}

async function points(minutes) {
  const ticks = Math.max(1, Math.round((minutes * 60) / STEP_S))
  for (let i = 0; i < ticks; i++) {
    const res = await Promise.all(cfg.trackers.map((t) => send(t, i)))
    console.log(`${new Date().toLocaleTimeString('uk-UA')} точки: ${cfg.trackers.map((t, k) => `${t.plate} ${res[k]}`).join(', ')}`)
    if (i < ticks - 1) await sleep(STEP_S * 1000)
  }
}

const [cmd, arg] = process.argv.slice(2)
if (cmd === 'setup') await setup()
else if (cmd === 'once') await points(0)
else if (cmd === 'move') await points(Number(arg ?? 5))
else console.log('node demo-trackers.mjs setup | once | move [хвилин]')
