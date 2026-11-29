# Repo Notes (reference, not daily rules)

## Required local config (gitignored)
A fresh clone does not compile until these exist:
- `lib/core/backend/supabase/supabase_conf.dart` → `const Map<String, String> supabaseAccessConf = {'url': ..., 'publishableKey': ...};`
- `lib/core/backend/pyament_services/payment_server_conf.dart` → `final String linkToThePaymentServer = '...';`

Never commit or print real keys.

## Secrets
- `.gitignore` covers `.env*`, `google-services.json`, `key.properties`, keystores, `sentry.properties`, and the two `*_conf.dart` files. Keep it that way.
- `android/app/google-services.json` was committed in old history (removed from HEAD). The repo is public; rotate/restrict its Firebase API key and consider history rewriting.

## Commercial release checklist
- Replace the debug signing config in `android/app/build.gradle.kts` with a real keystore.
- Change the `com.example.crabpay` application ID/namespace.
- Review `android:usesCleartextTraffic="true"` in `AndroidManifest.xml`.

## Localization quirks
- `main.dart` hardcodes `locale: Locale('ru')`; `GlobalLanguageCubit` only drives the settings toggle and is not connected to `MaterialApp`.
- `tool/*.dart` are destructive one-off codemods (`extract_strings.dart` overwrites `app_en.arb`; `replace_strings.dart` rewrites `Text(...)` across `lib/`). Don't run them without a clear reason.
