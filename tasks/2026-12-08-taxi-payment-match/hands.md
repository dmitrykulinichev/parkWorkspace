# Руки

- 08.12 vitest ядра після змін (до правки тестів) → 11 падінь, очікувані (arrived до згоди, нові поля) → hands/test-1.log
- 08.12 vitest ядра після правки + 4 нові тести → 225/225 зелені → hands/test-2.log
- 08.12 npm run check (core: типи, lint, формат, тести, збірки api+admin) → exit 0 → hands/check-1.log
- 08.12 taxiMobile: :shared:testDebugUnitTest + :androidApp:assembleDebug → exit 0 → hands/taxiMobile-build-1.log
- 08.12 kmp: :shared:testDebugUnitTest + :androidApp:assembleDebug → exit 0 (gradlew без +x — через sh) → hands/kmp-build-1.log
- 08.12 taxiMobile 0.5.8 (24) Android → internal track, ок → hands/taxiMobile-release-android.log
- 08.12 taxiMobile 0.5.8 (24) iOS → TestFlight, ок
- 08.12 taxiMobile 0.5.9 (25): test+assembleDebug → exit 0 → hands/taxiMobile-build-2.log
- 08.12 taxiMobile 0.5.9 (25) Android internal → PRODUCTION, ок → hands/taxiMobile-publish-android-25.log
- 08.12 kmp 2.0.41 (238) · B Android internal → PRODUCTION, ок → hands/kmp-publish-android-238.log
- 08.12 taxiMobile 0.5.9 (25) iOS → TestFlight, ок → hands/taxiMobile-release-ios-25.log
- 08.12 taxiMobile publish-ios --submit → 409: 0.5.7 WAITING_FOR_REVIEW (відправлена зранку) → hands/taxiMobile-publish-ios-25.log
- 08.12 (дозвіл користувача) знято з рев'ю 0.5.7; publish-ios --submit: 0.5.9 (25) → рев'ю Apple, випуск одразу після схвалення → hands/taxiMobile-publish-ios-25.log
- 08–09.12 kmp 2.0.41 (238) iOS → TestFlight → publish-ios --submit → рев'ю Apple, випуск одразу після схвалення → hands/kmp-publish-ios-238.log
