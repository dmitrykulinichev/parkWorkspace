# Збирає core.csv — єдину таблицю ядра з усіх джерел (підказки Google, список для Планувальника, Trends; GSC — коли буде)
import csv, re, os
D = os.path.dirname(os.path.abspath(__file__))
rows = {}
def add(q, lang=None, **kw):
    q = q.strip().lower()
    r = rows.setdefault(q, {'запит': q, 'мова': lang or detect(q), 'підказка_google': '', 'trends_5р': '', 'gsc_покази': '', 'gsc_позиція': '', 'топ_google_02.12': ''})
    r.update({k: v for k, v in kw.items() if v})
def detect(q):
    if re.search(r'[іїєґ]', q): return 'uk'
    if re.search(r'[ыэъё]', q) or re.search(r'\b(учет|программа|управление|аренда|как|открыть|под|бизнес|расчет|выплаты|водителей|расходов|ремонта|брендирование|мониторинг|бизнес|киев|одесса|днепр|николаев|кривой|кропивницкий|класс|такси|сдать|проката|автомобилей|цифровизация|контроля)\b', q): return 'ru'
    if re.search(r'[а-я]', q): return 'uk'
    return 'en'
NOISE = re.compile(r'москва|россии|рб|бишкек|казахстан|кыргызстан|узбекистан|яндекс|wb |сериал|таксопарк 13|далекобійник|fmb920|олх|бизнес класс|бизнес трейд|бизнес такси|блек раша')
for line in open(os.path.join(D, 'planner-input.txt'), encoding='utf-8'):
    if line.strip(): add(line)
for line in open(os.path.join(D, 'google-suggest.tsv'), encoding='utf-8'):
    lang, seed, sug = line.rstrip('\n').split('\t')
    if NOISE.search(sug): continue
    add(sug, None, **{'підказка_google': 'так'})
TRENDS = {'оренда авто під таксі': '2.3 (A) / 0.10 (B)', 'аренда авто под такси': '0.99 (B)', 'програма для автопарку': '≈0',
          'брендування уклон': '≈0', 'облік автопарку': '≈0', 'автопарк уклон': '≈0', 'учет автопарка': '≈0'}
for q, v in TRENDS.items(): add(q, **{'trends_5р': v})
SERP = {'програма для таксопарку': 'mytaxicrm, fleets-manager, taxiadmin, mobilauto, livebusiness (каталог); g24 немає',
        'crm для автопарку': 'AI-огляд: MyTaxiCRM, Orenda, MF AUTO, Ninja Taxi; органіка + klsystems, cortexintellect; g24 немає',
        'облік таксопарку': 'cortexintellect, taxopay, mytaxicrm, fleetsoft; g24 немає',
        'брендування уклон': 'uklon.com.ua ×5, uklondriver, itaxi, avtomagija; стаття g24 не в топ-9'}
BRAND = re.compile(r'g24|garage|гараж|^g[ -]?24|24$|^[a-z]{1,5}\s?24|24 garage|parking|login|garaz|garaj|ga24|giga|ciga|công')
for line in list(open(os.path.join(D, 'gsc-queries-16m.tsv'), encoding='utf-8'))[1:]:
    q, cl, im, ctr, pos = line.rstrip('\n').split('\t')
    if BRAND.search(q) and q not in rows: continue
    add(q, **{'gsc_покази': im + (f' ({cl} кл.)' if cl != '0' else ''), 'gsc_позиція': pos})
for q, v in SERP.items(): add(q, **{'топ_google_02.12': v})
def group(q):
    for g, pat in [
        ('брендування', r'бренд'), ('партнерство агрегаторів', r'партнер|сотрудничество|uklon api|bolt fleet|підключити автопарк'),
        ('CRM прокату й оренди авто', r'(crm|програм|программ|облік|учет).*(аренд|оренд|прокат)|автопрокат'),
        ('СТО, автосервіс, автосалон (не наш профіль)', r'\bсто\b|автосервіс|автосервис|автосалон|продажу авто|атс'),
        ('відкрити таксопарк', r'відкри|открыть|бізнес|бизнес|з нуля|заробляє'), ('оренда авто під таксі (водії)', r'оренд|аренд|в оренду'),
        ('парк у місті (водії)', r'^(автопарк|таксопарк)( |$)'), ('облік і розрахунки з водіями', r'водіям|водителям|водіїв|водителей|застава'),
        ('витрати, ремонт, пальне', r'витрат|расход|ремонт|пальн|пробіг'), ('gps і моніторинг', r'gps|моніторинг|мониторинг'),
        ('сайт і бот парку', r'сайт|бот|застосунок'),
        ('програма для таксопарку/автопарку', r'програм|программ|crm|облік|учет|управлі|управле|систем|цифров|fleet')]:
        if re.search(pat, q): return g
    return 'інше'
INTENT = {'оренда авто під таксі (водії)': 'водій шукає авто', 'парк у місті (водії)': 'водій шукає парк',
          'відкрити таксопарк': 'майбутній власник, інфо', 'брендування': 'не наш профіль (власник 02.12: брендуванням не займаємось)', 'СТО, автосервіс, автосалон (не наш профіль)': 'не наш клієнт'}
with open(os.path.join(D, '..', 'core.csv'), 'w', newline='', encoding='utf-8') as f:
    cols = ['група','запит','мова','підказка_google','trends_5р','gsc_покази','gsc_позиція','топ_google_02.12','намір','сторінка','статус']
    w = csv.DictWriter(f, cols); w.writeheader()
    for r in sorted(rows.values(), key=lambda r: (group(r['запит']), r['мова'], r['запит'])):
        g = group(r['запит']); w.writerow({**r, 'група': g, 'намір': INTENT.get(g, 'власник парку шукає рішення'), 'сторінка': '', 'статус': 'чернетка'})
print(len(rows))
