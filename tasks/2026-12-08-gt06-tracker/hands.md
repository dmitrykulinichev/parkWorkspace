# Руки

- 08.12 ssh g24-gps: traccar.xml, ufw, ss, psql по пристрою 20, лог gt06 → стан у session.md (вивід не збережено, у ньому секрети)
- 08.12 console.sh --run 25-gt06.sh → без змін, 5023 слухає, traccar active
- 08.12 console.sh --run 15-filters.sh → ВІДМОВА автозахисту (не запущено)
- 08.12 crok 15 на сервері (після дозволу) → ок; deploy.sh → реліз 20261208-175407, health без проблем; журнал Traccar 07.12 → 6 команд GT06
