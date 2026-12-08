// Картинки в тексті статей блогу → WebP (швидкість сайту, PageSpeed «Improve image delivery»).
//   node blog/tools/webp-all.mjs [slug …] [--apply]
// Для кожної статті й кожної її версії мовою: картинки ![…](https://…) PNG/JPEG/WebP (за Content-Type) завантажує, стискає локально
// (cwebp -q 80, ширина не більше 1400 px), вантажить назад у суперпарк і міняє посилання в тексті.
// WebP ширше 1400 px теж зменшує. Обкладинки не чіпає (їх беруть соцмережі для прев'ю). Виграш менше 15% — лишає як є.
// Без --apply — лише звіт «скільки картинок і скільки КБ виграємо». З --apply: копія всіх змінених статей →
// blog/backup/webp-<дата>.json (повернути: node blog/tools/dashes.mjs --restore <файл> — лише українські версії),
// потім синхронізація лендінгу. Потрібен cwebp (brew install webp).
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { execFileSync } from 'node:child_process'

const BLOG = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..')
const env = Object.fromEntries(fs.readFileSync(path.join(BLOG, '.env'), 'utf8').split('\n')
  .filter((l) => l.includes('=') && !l.startsWith('#')).map((l) => [l.slice(0, l.indexOf('=')).trim(), l.slice(l.indexOf('=') + 1).trim()]))
const api = `${env.BLOG_PUBLISH_URL.replace(/\/$/, '')}/api/blog-publish`
const headers = { Authorization: `Bearer ${env.BLOG_PUBLISH_KEY}`, Accept: 'application/json' }

const sleep = (ms) => new Promise((r) => setTimeout(r, ms))
const call = async (method, url, body) => {
  for (;;) {
    await sleep(1100) // ендпоінти — 60 запитів за хвилину
    const res = await fetch(`${api}${url}`, {
      method,
      headers: body instanceof FormData ? headers : { ...headers, 'Content-Type': 'application/json' },
      body: body instanceof FormData ? body : body && JSON.stringify(body),
    })
    if (res.status === 429) { await sleep(30000); continue }
    const json = await res.json().catch(() => ({}))
    if (!res.ok) throw new Error(`${method} ${url} → ${res.status}: ${json.message ?? ''}`)
    return json.data ?? json
  }
}

const apply = process.argv.includes('--apply')
const only = process.argv.slice(2).filter((a) => !a.startsWith('--'))
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'blog-webp-'))
const IMG = /!\[([^\]]*)\]\((https?:\/\/[^)\s]+)\)/gi

/** Завантажити й стиснути; null — якщо webp не менший. */
async function toWebp(url) {
  const res = await fetch(url)
  if (!res.ok) throw new Error(`${url} → ${res.status}`)
  // Посилання суперпарку без розширення (/api/v1/files/<токен>) — формат за Content-Type; webp/svg/gif не чіпаємо
  const ext = { 'image/png': '.png', 'image/jpeg': '.jpg', 'image/webp': '.webp' }[(res.headers.get('content-type') ?? '').split(';')[0]]
  if (!ext) return null
  const src = path.join(tmp, `src-${Date.now()}${ext}`)
  fs.writeFileSync(src, Buffer.from(await res.arrayBuffer()))
  const out = src.replace(/\.[^.]+$/, '-out.webp')
  const width = Number(execFileSync('sips', ['-g', 'pixelWidth', src]).toString().match(/pixelWidth: (\d+)/)?.[1] ?? 0)
  execFileSync('cwebp', ['-quiet', '-q', '80', ...(width > 1400 ? ['-resize', '1400', '0'] : []), src, '-o', out])
  const before = fs.statSync(src).size, after = fs.statSync(out).size
  // Замінюємо, лише якщо виграш відчутний (≥15%): webp, що вже малий і вузький, не перезаливаємо
  if (ext === '.webp' && width <= 1400) return null
  return after < before * 0.85 ? { file: out, before, after } : null
}

const list = (await call('GET', '/posts')).filter((p) => !only.length || only.includes(p.slug))
const backup = []
let total = { images: 0, before: 0, after: 0 }

for (const item of list) {
  const post = await call('GET', `/posts/${item.slug}`)
  const versions = [{ locale: null, ...post }, ...(post.translations ?? [])]
  let changed = false

  for (const v of versions) {
    const found = [...(v.content ?? '').matchAll(IMG)]
    if (!found.length) continue
    let content = v.content
    for (const [whole, alt, url] of found) {
      const w = await toWebp(url)
      if (!w) continue
      total.images++; total.before += w.before; total.after += w.after
      console.log(`${post.slug}${v.locale ? ` [${v.locale}]` : ''}: ${Math.round(w.before / 1024)} → ${Math.round(w.after / 1024)} КБ  ${alt}`)
      if (!apply) continue
      const form = new FormData()
      form.append('file', new Blob([fs.readFileSync(w.file)]), path.basename(w.file))
      if (v.locale) form.append('locale', v.locale)
      const { image_url } = await call('POST', `/posts/${post.slug}/images`, form)
      content = content.replace(whole, `![${alt}](${image_url})`)
    }
    if (!apply || content === v.content) continue
    if (!changed) { backup.push(post); changed = true }
    if (v.locale) {
      await call('PUT', `/posts/${post.slug}/translations/${v.locale}`, { title: v.title, excerpt: v.excerpt, content, seo_keywords: v.seo_keywords ?? [] })
    } else {
      await call('PUT', `/posts/${post.slug}`, {
        title: post.title, excerpt: post.excerpt, content, status: post.status, published_at: post.published_at,
        cover_image: post.cover_image, tags: (post.tags ?? []).map((t) => t.name ?? t), seo_keywords: post.seo_keywords ?? null,
      })
    }
  }
}

console.log(`\nКартинок: ${total.images}, було ${Math.round(total.before / 1024)} КБ → стало ${Math.round(total.after / 1024)} КБ (−${Math.round((1 - total.after / Math.max(total.before, 1)) * 100)}%)`)
if (apply && backup.length) {
  const stamp = new Date().toISOString().slice(0, 10)
  fs.mkdirSync(path.join(BLOG, 'backup'), { recursive: true })
  fs.writeFileSync(path.join(BLOG, 'backup', `webp-${stamp}.json`), JSON.stringify(backup, null, 2))
  await call('POST', '/sync')
  console.log(`Змінено статей: ${backup.length}; копія — backup/webp-${stamp}.json; лендінг синхронізовано`)
}
fs.rmSync(tmp, { recursive: true, force: true })
