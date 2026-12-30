# White-label: схема (погоджено й зроблено 24.12; чинний опис — pincar/docs/WHITELABEL.md)

Мета: один код — багато брендів. Pincar — перший бренд, не особливий випадок.
Новий бренд = нова папка `brands/<id>/` + ключі в `~/keys/<id>/`, без змін у коді.

## Що відрізняється між брендами (зараз прибито в коді)

| Що | Де зараз |
|---|---|
| назва, сервер, карта, сайт | `brand.properties` (вже винесено) |
| applicationId / bundle id | `androidApp/build.gradle.kts`, `project.pbxproj` (`app.pincar`) |
| команда Apple, профіль | `project.pbxproj`, `ExportOptions.plist` |
| назва під іконкою iOS | `Info.plist` |
| кольори | `ui/theme/Theme.kt` (палітра світла/темна) |
| іконки, колір заставки | `androidApp/src/main/res/mipmap*`, `Assets.xcassets/AppIcon`, `LaunchBackground` |
| стори: пакет, ASC app id, ключі API, keystore | `scripts/lib/release.mjs`, `~/keys/pincar/` |
| нотатки релізу | `release/CHANGELOG.md` |

Пакети Kotlin (`app.pincar.shared`) — внутрішнє ім'я коду, між брендами не міняються.

## Схема

```
brands/
  pincar/
    brand.properties     назва, сервер, карта, сайт, кольори, id застосунку, команда Apple, профіль, ASC app id, track
    android/res/         іконки (mipmap*, adaptive), колір заставки — накладається поверх androidApp/src/main/res
    ios/Assets.xcassets  AppIcon, LaunchBackground
    release/CHANGELOG.md нотатки релізу цього бренду
  <інший>/ ...
~/keys/<id>/             keystore, ключі API сторів цього бренду (не в git)
```

Вибір бренду — один параметр: `BRAND=pincar` (типово pincar).
- **Gradle:** читає `brands/$BRAND/brand.properties` → `AppConfig` (як зараз) + `BrandColors` (згенерована палітра);
  Android — `applicationId`, `app_name`, res-папка бренду як додатковий srcDir.
- **iOS:** Gradle-задача пише `iosApp/Brand.xcconfig` (bundle id, назва, команда, профіль) і копіює іконки бренду;
  проєкт Xcode бере значення з xcconfig, а не з pbxproj. `Info.plist` → `$(BRAND_DISPLAY_NAME)`.
- **Скрипти релізу:** `scripts/lib/brand.mjs` читає той самий `brand.properties`; пакет, ASC app id, ключі,
  keystore, CHANGELOG — звідти. `BRAND=x node scripts/release-android.mjs`.
- **Тема:** `Theme.kt` бере кольори з `BrandColors`; решта палітри (danger, success, сірі) — спільна.

## Порядок

1. Перенести поточний Pincar у `brands/pincar/` — збірки мають бути байт-у-байт тими самими (той самий id, назва).
2. Кольори → brand.properties; іконки → папка бренду.
3. iOS xcconfig.
4. Скрипти релізу від бренду.
5. Тестовий другий бренд (`brands/demo/`) — лише збірка на емуляторі/симуляторі, у стори не йде; потім видалити або лишити як зразок.
6. `docs/WHITELABEL.md` — як додати бренд (покроково, включно з записом у сторах).

## Відкрите

- Тексти з назвою застосунку в інтерфейсі — підставляти з `AppConfig.APP_NAME`.
- Бренди в одному репо (просто) чи конфіги брендів окремо від коду (для клієнтів, які не мають бачити інших) — поки в одному.
