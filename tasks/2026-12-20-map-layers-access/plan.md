# Карта: шари — за доступом до «Карти», без прив'язки до розділів інтеграцій

Причина: Володимир Профатило (Admin, DiDiDrive) — `deny:uklon.view`; у DiDiDrive трекерів нема, усі авто на карті — шар Uklon, який вимагав `uklon.view` → карта порожня.
Рішення власника (20.12): «якщо є карта — є і Uklon на карті, і GPS на карті; прибери прив'язку карти до розділів інтеграції».

- [x] `MapLayer`: прибрано `parksWithAccess`; `MapController` — усі шари для парків з `map.view`.
- [x] `UklonMapLayer`, `TraccarMapLayer` — без перевірок `uklon.view` / `trackers.view` (і без зайвих залежностей).
- [x] Тести tests/Map оновлено; повний набір 707 OK.
- [x] Docs: docs/map.md (правило доступу), docs/trackers-integration.md.
- [ ] Деплой (власник), перевірка під Володимиром: авто DiDiDrive на карті й міні-карті Головної.
- [x] Ізоляція парків (запит власника): парки карти — лише ті, де людина персонал з `map.view` (`Map\Park\LocalParkGateway::accessibleParks`). Новий тест `UklonLayerTest::test_layer_shows_only_parks_where_user_has_map_access` (чужий парк не віддається навіть з X-Park-Id чужого парку, до Uklon чужого парку запиту немає); трекери — `TrackersLayerTest` (чужий парк). На проді Володимир — роль лише в DiDiDrive.
