// SEO-правка статей блогу без адмінки: заголовок, короткий опис (excerpt) і точкові заміни в тексті (uk).
//   node blog/tools/seo-edit.mjs <spec.json> [--apply]
// spec.json — масив: [{ "slug": "...", "title": "...", "excerpt": "...", "replace": [["було", "стало"], ...],
//   "keywords": ["головна фраза", ...], "translations": { "ru": { "keywords": [...] }, "en": {...} } }]
// content_file — шлях (відносно spec) до .md з новим повним текстом статті uk; копія старої — у blog/backup, як завжди.
// keywords — ключові фрази SEO статті (довідково в суперпарку, на сайт не йдуть); у перекладі — лише якщо версія мовою є.
// Без --apply лише показує «було/стало» і перевіряє, що кожна заміна знайдена рівно один раз.
// З --apply: копія статті → blog/backup/seo-<дата>-<slug>.json, збереження (статус, дата, обкладинка, теги як були),
// потім синхронізація лендінгу. Повернути: node blog/tools/dashes.mjs --restore <файл копії> (той самий формат).
import fs from 'node:fs'
import path from 'node:path'

const BLOG = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..')
const env = Object.fromEntries(fs.readFileSync(path.join(BLOG, '.env'), 'utf8').split('\n')
  .filter((l) => l.includes('=') && !l.startsWith('#')).map((l) => [l.slice(0, l.indexOf('=')).trim(), l.slice(l.indexOf('=') + 1).trim()]))
const api = `${env.BLOG_PUBLISH_URL.replace(/\/$/, '')}/api/blog-publish`
const headers = { Authorization: `Bearer ${env.BLOG_PUBLISH_KEY}`, Accept: 'application/json' }

const sleep = (ms) => new Promise((r) => setTimeout(r, ms))
const call = async (url, init = {}) => {
  for (;;) {
    await sleep(1100)
    const r = await fetch(`${api}${url}`, { ...init, headers: { ...headers, ...(init.headers ?? {}) } })
    if (r.status === 429) { await sleep(30000); continue }
    if (!r.ok) throw new Error(`${url}: ${r.status} ${(await r.text()).slice(0, 300)}`)
    const j = await r.json(); return j.data ?? j
  }
}

const specFile = process.argv[2]
const apply = process.argv.includes('--apply')
const spec = JSON.parse(fs.readFileSync(specFile, 'utf8'))
const stamp = new Date().toISOString().slice(0, 10)
let ok = true

// Посилання на статтю блогу, якої ще немає на сайті (чернетка або запланована на майбутнє), — помилка: на сайті це 404
const all = await call('/posts')
const live = new Set(all.filter((p) => p.status === 'published' && (!p.published_at || new Date(p.published_at) <= new Date())).map((p) => p.slug))
const linksOk = (text, where) => {
  const bad = [...(text ?? '').matchAll(/\]\(\/blog\/([a-z0-9-]+)\)/g)].map((m) => m[1]).filter((slug) => !live.has(slug))
  for (const slug of bad) console.log(`${where}: посилання на /blog/${slug} — статті ще немає на сайті (чернетка чи майбутня дата)`)
  return bad.length === 0
}

const plan = []
for (const s of spec) {
  const p = await call(`/posts/${s.slug}`)
  // "content_file" — увесь текст статті з файлу (переписана стаття); інакше лише точкові заміни
  let content = s.content_file ? fs.readFileSync(path.resolve(path.dirname(specFile), s.content_file), 'utf8').trim() : p.content
  for (const [from, to] of s.replace ?? []) {
    const n = content.split(from).length - 1
    console.log(`${s.slug}: заміна «${from.slice(0, 50)}» → знайдено ${n}`)
    if (n !== 1) { ok = false; continue }
    content = content.replace(from, to)
  }
  const next = { title: s.title ?? p.title, excerpt: s.excerpt ?? p.excerpt, content }
  if (s.keywords) next.seo_keywords = s.keywords
  for (const loc of Object.keys(s.translations ?? {})) {
    if (!(p.translations ?? []).some((t) => t.locale === loc)) { console.log(`${s.slug}: версії ${loc} немає — фрази ${loc} пропущено`); delete s.translations[loc] }
  }
  if (s.keywords) console.log(`  фрази uk: ${s.keywords.join(' | ')}`)
  for (const [loc, t] of Object.entries(s.translations ?? {})) console.log(`  фрази ${loc}: ${(t.keywords ?? []).join(' | ')}`)
  console.log(`${s.slug}\n  заголовок: ${p.title}\n         → ${next.title}\n  опис: ${p.excerpt}\n    → ${next.excerpt}`)
  if (!linksOk(next.content, s.slug)) ok = false
  // Опис = meta description: Google показує ~155–160 символів, решту обрізає
  if (s.excerpt && s.excerpt.length > 160) { console.log(`${s.slug}: опис ${s.excerpt.length} символів — більше 160, скоротіть`); ok = false }
  plan.push({ s, p, next })
}

if (!ok) { console.log('Є заміни, знайдені не рівно один раз — нічого не збережено. Виправ spec.'); process.exit(1) }
for (const { s, p, next } of apply ? plan : []) {
  fs.mkdirSync(path.join(BLOG, 'backup'), { recursive: true })
  fs.writeFileSync(path.join(BLOG, 'backup', `seo-${stamp}-${s.slug}.json`), JSON.stringify([p], null, 2))
  await call(`/posts/${s.slug}`, {
    method: 'PUT', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      ...next, status: p.status, published_at: p.published_at, cover_image: p.cover_image,
      tags: (p.tags ?? []).map((t) => t.name ?? t),
    }),
  })
  for (const [loc, t] of Object.entries(s.translations ?? {})) {
    const tr = p.translations.find((x) => x.locale === loc)
    await call(`/posts/${s.slug}/translations/${loc}`, {
      method: 'PUT', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ title: tr.title, excerpt: tr.excerpt, content: tr.content, seo_keywords: t.keywords ?? tr.seo_keywords ?? [] }),
    })
  }
  console.log(`  збережено`)
}

if (apply) { await call('/sync', { method: 'POST' }); console.log('лендінг синхронізовано') }
