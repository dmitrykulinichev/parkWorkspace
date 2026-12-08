# Анкета на доступ до production (Google Play) — чернетка

Статус: 2026-12-06 умови виконано (справжній водій DiDiDrive2 прийняв тестове замовлення — власник «все наче працює»; 0.5.6 без tester.mode); власник: «давай відправимо заявку». Довжини перевірено (161–281 ≤ 300). Android vitals 07.11–05.12: збоїв і ANR немає. Подавати — лише після умов із plan.md (D): збірка з `tester.mode=false`,
справжні водії DiDiDrive2 на лінії в Полтаві.

Умови Play на 2026-12-05: закрите тестування ✓, 12+ тестувальників ✓, 14 днів з 12+ ✓ — «Подати заявку» активна.

Факти (джерела: workspace/tasks/2026-11-21-taxi-play-production-access/session.md, git taxiMobile):
- набір: група спільноти застосунку Garage24 `g24app` (25–28 учасників: водії й персонал парків) + знайомі;
- відгуки: картка в застосунку «залиште відгук у Play», язичок «Відгуки» (0.4.4), Telegram, група;
- зміни за відгуками: 0.4.2 вибір точки на карті; 0.4.3 клавіатура закривала коментар; 0.4.4 зрозумілі помилки
  входу + відгуки в застосунку; 0.5.x оплата водієві видна до замовлення, демо-поїздка поза зоною, Telegram у Допомозі,
  новий сервер.

## 1. Про закрите тестування

**How did you recruit users for your closed test?** (≤300)
> We invited members of our Garage24 app community group (drivers and staff of taxi fleets in Ukraine) and their
> friends and family, people who actually take taxis. We sent them an opt-in link and short instructions in the group.

**How easy was it to recruit testers?** → Легко (Easy)

**Describe how testers engaged with your app** (≤300)
> Testers signed in with their phone numbers, set pickup and destination, saved Home and Work places, ordered rides,
> rated drivers and sent feedback. That is how we expect real riders to use the app. Riders outside our city can try
> a demo ride with a virtual driver.

**Summarize the feedback you received and how you collected it** (≤300)
> Collected via an in-app feedback tab, a Play review prompt, Telegram and our tester group. Main requests: choose a
> destination on the map, keyboard covering the driver note, unclear sign-in errors, show how the driver accepts
> payment before ordering. All of these are fixed.

## 2. Про ваш додаток (питання з'являться після частини 1 — уточнити при заповненні)

**Intended audience** (≤300)
> Adults (18+) in Poltava, Ukraine, and nearby who need a taxi: they see the fare before ordering, who is coming and
> where the car is, and pay the driver directly.

**How does your app provide value to users?** (≤300)
> It finds a free driver nearby, self-employed or from a fleet, shows a fixed fare before ordering and tracks the
> ride live. The app is free, takes no payments or commissions; riders pay the driver directly.

**Expected installs in the first year** → до 1 000 (власник, 2026-12-05)

## 3. Готовність до production

**What changes did you make to your app based on closed testing?** (≤300)
> Destination picking on the map; the keyboard no longer covers the driver note; clear sign-in errors; in-app
> feedback; payment methods shown before ordering; a first-run screen explaining we take no money; city choice and
> city requests; a demo ride outside the service area; Telegram support.

**How did you decide that your app is ready for production?** (≤300)
> Over 14+ days of closed testing with 12+ testers we shipped several updates, fixed every reported issue, saw no
> open crashes in Android vitals and completed full test rides end to end. Real drivers in Poltava are connected and
> accepting orders.

## Остаточно в анкеті (2026-12-06, розширено на прохання власника «якомога більше інформації»)
1. Recruit (290): We invited members of our Garage24 community Google Group (28 members: taxi drivers, fleet staff, their friends and family in Ukraine), all real taxi riders. They joined via the group opt-in; during the test we posted instructions and 4 update notes asking for feedback on each new version.
   Ease: Легко.
   Engagement (289): Testers signed in with their phone numbers, set pickup and destination by search and on the map, saved Home and Work, ordered rides, followed the driver on the map, rated drivers, sent feedback and bug reports. That matches real use. Testers outside our city used the demo ride with a bot.
   Feedback (288): Collected via an in-app feedback tab (bug or idea, with device info), Play tester feedback, Telegram support and the tester group. Main points: pick destination on the map, keyboard covered the driver note, unclear sign-in errors, wanted to know payment method before ordering. All fixed.
2. Audience (261): Adults (18+) in Poltava, Ukraine, and nearby who need a taxi now: commuters, families, visitors and people without a car. They want to see the fare before ordering, know who is coming and where the car is, and pay the driver directly, by cash, card or terminal.
   Value (289): It finds a free driver nearby, self-employed or from a fleet, shows a fixed fare before ordering, then the driver, car and live position, with notifications at each step. Saved Home and Work, trip history, ratings, Telegram support. Free: no payments or commissions; riders pay the driver.
   Installs: Від 0 до 10 000 (власник: до 1000).
3. Changes (298): Based on tester feedback: destination picking on the map; the keyboard no longer covers the driver note; clear sign-in errors; in-app feedback tab; payment methods shown before ordering; first-run screen (we take no money, pay the driver); city choice and city requests; demo ride outside the area.
   Ready (296): Over 2+ weeks of closed testing with 12+ testers we shipped 12 builds (0.4.0 to 0.5.6), each based on feedback; every reported issue is fixed; Android vitals show no crashes or ANRs; a real fleet driver in Poltava received and accepted a test order end to end. Store listing and policies updated.
