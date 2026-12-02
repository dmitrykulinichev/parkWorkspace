#!/bin/sh
# Локальний клієнт для порівняння (tools/compare.mjs): той самий номер і токен у Laravel і ядрі. Лише локально.
# Токен: 64 × "c". Номер: +380000000999 (вигаданий). Адреси клієнта стираються.
# Зона: парк 15 («Київ», тестовий) з містом Київ, 40 км — однаково в обох базах (адреси). У ядрі — парк системи
# «Гараж24» з external_id 15.
HASH=52b6419d27bd7f547cee3b92f8c17a908b8a49601ecbec161e5030de1dfe9e0a
cd /Users/dmytro/Rep/park && docker compose exec -T php php artisan tinker --execute="\$c = App\\Taxi\\Models\\TaxiClient::firstOrCreate(['phone' => '+380000000999']);App\\Taxi\\Models\\TaxiClientToken::firstOrCreate(['token_hash' => '$HASH'], ['client_id' => \$c->id]);App\\Taxi\\Models\\TaxiClientPlace::where('client_id', \$c->id)->delete();App\\Taxi\\Models\\TaxiPark::firstOrCreate(['park_id' => 15], ['enabled_at' => now()]);App\\Taxi\\Models\\TaxiParkCity::firstOrCreate(['park_id' => 15, 'name' => 'Київ'], ['lat' => 50.4501, 'lng' => 30.5234, 'radius_km' => 40]); echo 'laravel ok '.\$c->id.PHP_EOL;"
psql -q postgresql://taxi:taxi@localhost:5432/taxi <<SQL
INSERT INTO taxi_clients (phone) VALUES ('+380000000999') ON CONFLICT (phone) DO NOTHING;
INSERT INTO taxi_client_tokens (client_id, token_hash) SELECT id, '$HASH' FROM taxi_clients WHERE phone = '+380000000999' ON CONFLICT (token_hash) DO NOTHING;
INSERT INTO taxi_parks (provider_id, external_id, name, enabled_at) SELECT id, '15', 'Київ', now() FROM taxi_providers WHERE code = 'garage24' ON CONFLICT (provider_id, external_id) DO NOTHING;
INSERT INTO taxi_park_cities (park_id, name, lat, lng, radius_km) SELECT p.id, 'Київ', 50.4501, 30.5234, 40 FROM taxi_parks p WHERE p.external_id = '15' AND NOT EXISTS (SELECT 1 FROM taxi_park_cities c WHERE c.park_id = p.id);
DELETE FROM taxi_client_places WHERE client_id = (SELECT id FROM taxi_clients WHERE phone = '+380000000999');
SQL
echo core ok
