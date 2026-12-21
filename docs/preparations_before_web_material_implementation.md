# Preparations Before Mobile Web Material Implementation

## Goal

Prepare the codebase for the **Mobile Web** Material UI implementation (a separate full/desktop web version will be implemented later) so that the Mobile Web UI phase **only** requires:
1. Creating new `web_material_*.dart` view files.
2. Updating the single `if (kIsWeb)` branch in each driver / platform entrypoint to return the `WebMaterial*` view.

No Android `material_*.dart` views, cubits, or backend logic should need to be changed once the Mobile Web UI phase starts.

---

## Non-Negotiable Rules

1. **Preserve Android behavior 100%:** During these preparation steps, existing drivers, cubits, core utilities, and backend code may be generalized to be platform-agnostic (adding new variables, classes, helpers, guards, or `kIsWeb` branches), **only if existing Android logic and UI behavior remain unchanged**.
2. **Scope:** Android + **Mobile Web** only. Full/desktop web layout redesigns are explicitly out of scope here. Do not touch `ios/`, `linux/`, `macos/`, `windows/`, or `build/`.
3. **Layer boundaries:** Never import Supabase/HTTP into inner circles or views. Wire any new handlers/blocs in both `lib/core/set_up/get_it.dart` and `lib/core/set_up/app_providers.dart`.
4. **Formatting & L10n:** Run `dart format <changed_files>` (`page_width: 128`, `trailing_commas: preserve`). For ARB edits, add every key to both `lib/l10n/app_en.arb` and `lib/l10n/app_ru.arb` and run `flutter gen-l10n`.
5. **No silent regressions:** Baseline `flutter analyze` must have 0 errors and 0 warnings (ignore existing `deprecated_member_use` infos from `material.dart`).

---

## Multi-Session Workflow Protocol

Every step in this document follows the exact loop below:

1. **Plan (`plan` agent):**
   - Read this file and pick the next unchecked (`[ ]`) step (plus **Current Handoff Context** at the bottom).
   - Inspect only the files relevant to that step.
   - **Always report to the user upfront:** (a) what is going to be changed and why, and (b) the exact list of files that will be touched.
2. **Implement (`build` agent):**
   - Implement only the agreed step.
   - Run `dart format <changed_files>` and `flutter analyze` (plus any step-specific build/check commands).
3. **Inspect (`plan` agent):**
   - Review `git diff` and verification output against the step checklist and the Android-preservation rule.
   - If issues exist, report exact fixes needed and hand back to `build` agent.
4. **Re-inspect & Update this `.md` (`plan` agent → `build` agent):**
   - Once all checks pass, `plan` agent prepares the exact edit to this file:
     - Mark the completed step `[x]`.
     - Fill in its **Completion Log** (what changed, files touched, verification results).
     - Update **Current Handoff Context** at the bottom for the next session.
5. **Next Session:**
   - Open a fresh session and repeat from #1 for the next `[ ]` step.

---

## Upfront Conventions (Applies Across All Steps)

- **Future mobile-web screen views:** `<feature>/view/web_material/web_material_<name>.dart` (class prefix `WebMaterial*`).
- **Shared custom widgets (`lib/views/custom_ui_elements/widgets/`):** One dedicated flat folder per widget (no `drivers/` or `material_widgets/` subfolders, and no nested subfolders inside a widget folder):
  ```text
  lib/views/custom_ui_elements/widgets/<widget_name>/
  ├── <widget_name>_driver.dart        // StatefulWidget driver (logic + platform selection) + state manager (Cubit/State)
  ├── material_<widget_name>.dart      // Android Material UI
  └── web_material_<widget_name>.dart  // Added later in Mobile Web UI phase
  ```
- **Platform switch convention in drivers:**
  ```dart
  if (kIsWeb) {
    // TODO(platform-ui): Material Web UI
    return materialAndroidView;
  }
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    // TODO(platform-ui): iOS (Cupertino) UI
    return materialAndroidView;
  }
  return materialAndroidView;
  ```
- **Cubit reads in views:** Keep the existing Android convention where views may use `context.select<FeatureCubit>(...)` (and `GlobalLanguageCubit` / `GlobalGraphicBloc` where already used), so Android `material_*.dart` views do not need full prop rewrites. Views must not reach directly into backend blocs (e.g., `DatabaseBloc`).
- **Verification commands:**
  - Primary check: `flutter analyze`
  - Formatting: `dart format <changed_files>`
  - L10n (when ARBs change): `flutter gen-l10n`
  - Web compile check: `flutter build web`
  - Android compile check: `flutter build apk --debug`

---

## Preparation Steps

### [x] Step 1 — Mobile Web Entry, Bootstrap, Hosting Config & URL Strategy
**Objective:** Make app startup, browser URLs, and `web/` metadata mobile-web-safe without changing Android startup behavior.

**Expected files to touch:**
- `lib/core/set_up/app_bootstrap.dart`
- `lib/core/set_up/web_url_strategy.dart` (new conditional export)
- `lib/core/set_up/web_url_strategy_stub.dart` (new)
- `lib/core/set_up/web_url_strategy_web.dart` (new)
- `pubspec.yaml` (only if `flutter_web_plugins` / URL strategy dependency adjustment is needed)
- `web/manifest.json`
- `web/index.html`

**Checklist:**
- [x] Guard `SystemChrome.setEnabledSystemUIMode` and `SystemChrome.setSystemUIOverlayStyle` in `lib/core/set_up/app_bootstrap.dart` (`lines 19–27`) with `if (!kIsWeb)`.
- [x] Configure web URL strategy via conditional import (`web_url_strategy*.dart`) called from `AppBootstrap.init()` (confirm path vs hash strategy with user during Step 1 planning).
- [x] Update `web/manifest.json`: replace default Flutter `#0175C2` `theme_color`/`background_color` with CrabPay branding and review mobile-web `orientation` / `display` settings.
- [x] Review `web/index.html` mobile-web metadata (`viewport` / `theme-color`, `apple-mobile-web-app-*`, title, description) without breaking Flutter web build.
- [x] Confirm `lib/main.dart` (`CrabPayApp`, lines 18–28) already has a clean `if (kIsWeb)` seam ready for `WebMaterialCrabPayApp`.

**Verification:** `flutter analyze`, `flutter build web`.

**Completion Log:**
- Status: Completed (commit `9512f3f`, `web-prep-1`)
- What was done: Added `flutter_web_plugins` direct SDK dependency; added conditional `web_url_strategy*.dart` using `dart.library.js_interop` and `usePathUrlStrategy()` (no-op stub on Android); called `configureWebUrlStrategy()` and guarded `SystemChrome` calls with `if (!kIsWeb)` in `AppBootstrap.init()`; updated `web/manifest.json` brand colors (`theme_color: #F44336`, `background_color: #FFF8F7`) while keeping `display: standalone` and `orientation: portrait-primary`; updated `web/index.html` with `viewport-fit=cover`, light/dark `theme-color` meta tags, `apple-mobile-web-app-capable`, and `apple-mobile-web-app-status-bar-style="default"`; confirmed `lib/main.dart` already has a clean `if (kIsWeb)` seam.
- Files touched: `pubspec.yaml`, `pubspec.lock`, `lib/core/set_up/app_bootstrap.dart`, `lib/core/set_up/web_url_strategy.dart`, `lib/core/set_up/web_url_strategy_stub.dart`, `lib/core/set_up/web_url_strategy_web.dart`, `web/manifest.json`, `web/index.html`.
- Verification: `dart format` (0 changes), `flutter analyze` (No issues found), `flutter build web` (Built `build/web`, Wasm dry run succeeded).

---

### [x] Step 2 — Backend & Runtime Web Safety (Lifecycle, Color Extraction, Toast Abstraction, Auth/Payment Audit)
**Objective:** Fix runtime traps that break or throw on Mobile Web in shared backend/runtime layers while keeping Android behavior identical.

**Expected files to touch:**
- `lib/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart`
- `lib/views/custom_ui_elements/utilities/color_generator.dart` (if extra error guard needed)
- `lib/core/app_services/app_lifecycle.dart`
- `lib/core/app_services/app_toast.dart` (new platform-agnostic toast/feedback helper)
- Call sites of `Fluttertoast.showToast` across outer handlers, cubits, drivers, and dialogs
- `lib/core/backend/authentication/auth_outer_circle/supabase_outer_auth_interface.dart` (if web redirect param needed)
- `lib/core/backend/pyament_services/payment_inner_circle/payment_bloc/payment_bloc.dart` (web URL launch check)

**Checklist:**
- [x] In `database_bloc.dart` (`DatabaseEventGetProductCardTintColor`, lines 277–297): handle `MaterialColorExtractor` exceptions gracefully (log & return) instead of `rethrow`, so web CORS errors on `Image.toByteData()` fall back safely to default card colors without crashing the bloc.
- [x] In `app_lifecycle.dart` (`AppLifecycleService`, lines 13–23): on web (`kIsWeb`), also map `AppLifecycleState.hidden` / `inactive` → `AppState.paused` (with `resumed` → `AppState.active`), keeping Android `paused`/`resumed` mapping untouched (important for post-payment cart refresh when returning from a mobile browser payment tab).
- [x] Create a single platform-agnostic toast helper (`AppToast.show(...)`) that calls `Fluttertoast.showToast` on mobile (preserving exact current behavior) and handles web safely (verified web toast or safe fallback), and route existing direct `Fluttertoast.showToast` calls through it.
- [x] Check `supabase_outer_auth_interface.dart` (`sendPasswordReset`, `createUser`, `userStream`) for mobile-web redirect/session edge cases and document any required Supabase dashboard/VPS redirect URL config.
- [x] Check `payment_service.dart` and `payment_bloc.dart`: verify `launchUrl` behavior on mobile browsers (tab/redirect vs popup blockers) and document required CORS headers on the external payment VPS for browser `http.post` calls.

**Verification:** `flutter analyze`, `flutter build web`.

**Completion Log:**
- Status: Completed
- What was done: `DatabaseEventGetProductCardTintColor` now catches color-extraction failures, logs the error/stack trace via `developer.log`, and returns without emitting instead of rethrowing; `AppLifecycleService` maps web `inactive`/`hidden` to `AppState.paused` with consecutive web-state deduplication (preventing duplicate pause events from breaking cart subscriptions) while leaving Android mapping unchanged; added `AppToast` (`AppToastDuration.short/long`) and `AppToast.scaffoldMessengerKey`, wired the key into `MaterialCrabPayApp`, and routed all 30 existing `Fluttertoast.showToast` calls through `AppToast.show` (mobile uses exact `Fluttertoast.showToast` behavior; web uses the `fluttertoast` web plugin with 2s/4s durations and a `try/catch`-guarded `SnackBar` fallback if it fails); no code changes were needed in `supabase_outer_auth_interface.dart`, `payment_service.dart`, `payment_bloc.dart`, or `color_generator.dart`.
- Files touched: `lib/core/app_services/app_toast.dart` (new), `lib/core/app_services/app_lifecycle.dart`, `lib/views/app/view/material/material_crabpay_app.dart`, `lib/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart`, `lib/core/backend/chat_service/chat_outer_circle/outer_chat_handler.dart`, `lib/core/backend/database/general_db/db_outer_circle/outer_database_handler_with_supabase.dart`, `lib/core/backend/database/product_cart/cart_outer_circle/outer_cart_handler_with_supabase.dart`, `lib/views/custom_ui_elements/dialogs/on_unauth_buy_to_register.dart`, `lib/views/main_screen/driver/main_screen_driver.dart`, `lib/views/main_screen/_sub/auth_views/login_view/driver/login_view_driver.dart`, `lib/views/main_screen/_sub/auth_views/register_view/driver/register_view_driver.dart`, `lib/views/main_screen/_sub/orders_view/driver/cubit.dart`, `lib/views/main_screen/_sub/product_view/driver/product_cubit.dart`, `lib/views/main_screen/_sub/product_view/driver/product_view_driver.dart`, `lib/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_driver.dart`, `lib/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_cubit.dart`, `lib/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_driver.dart`.
- Verification: `dart format` (17 files then 2 follow-up files, 0 changed), `flutter analyze` (No issues found after follow-up fixes), `flutter build web` (Built `build/web`, Wasm dry run succeeded after follow-up fixes); no remaining direct `Fluttertoast` references outside `lib/core/app_services/app_toast.dart`.
- Web audit notes:
  - Supabase: `sendPasswordReset` and email-confirmation flows have no explicit `redirectTo`/`emailRedirectTo`, so they rely on Supabase Dashboard → Authentication → URL Configuration. Configure Site URL + Redirect URLs for the deployed Mobile Web origin (and local dev origin). There is no dedicated password-recovery callback route or `AuthChangeEvent.passwordRecovery` UI flow yet; `userStream` initial-session/anonymous fallback needs no code change for web.
  - Payment VPS: browser `POST https://deviantakuma.com/api/payments/create` with `Content-Type: application/json` triggers a CORS preflight. VPS must allow `OPTIONS` and return `Access-Control-Allow-Origin: <Mobile Web origin>` (or `*`), `Access-Control-Allow-Methods: POST, OPTIONS`, and `Access-Control-Allow-Headers: Content-Type`. No cookies/credentials are sent.
  - Payment launch: on web, `url_launcher` ignores `LaunchMode.externalApplication` and opens a new tab by default. Because `PaymentBloc` calls it after async `http.post`, mobile popup blockers may suppress the tab while `url_launcher_web` still reports success. No Step 2 code change; the new web lifecycle mapping covers returning to the app tab. Revisit gesture-tied launch or `_self` navigation in the Mobile Web UI phase.

---

### [x] Step 3 — Router Deep-Link Safety, Transitions & Sheet Page Abstraction
**Objective:** Make GoRouter safe for mobile browser URLs/refreshes/back button and give sheet routes a single `kIsWeb` switch so route files won't be touched during Mobile Web UI work.

**Expected files to touch:**
- `lib/views/custom_ui_elements/utilities/app_expanding_circle_transition.dart`
- `lib/views/custom_ui_elements/utilities/app_sheet_page.dart`
- `lib/core/app_routes/app_router.dart`
- `lib/core/app_routes/main_screen_routes.dart` (only if route guards/params need hardening)
- `lib/core/app_routes/other_routes.dart` (only if deep-link fallback needed)
- `lib/core/app_routes/auth_routes.dart` (only if deep-link path/fallback needed)

**Checklist:**
- [x] In `app_expanding_circle_transition.dart` (`line 55`): add `kIsWeb` to the platform guard (`if (kIsWeb || (defaultTargetPlatform != ...))`) so mobile browsers (where `defaultTargetPlatform` is Android/iOS) use the web-safe transition fallback cleanly.
- [x] In `app_sheet_page.dart` (`buildAppSheetPage`, lines 8–22): add an `if (kIsWeb)` branch (currently returning `BottomSheetPage` as placeholder with `// TODO(platform-ui): Material Web UI`) so Mobile Web can later plug in a web sheet page without editing `main_screen_routes.dart`.
- [x] In `app_router.dart` (and route definitions if needed): add safe handling for unknown URLs (`errorBuilder` or redirect to `/home`) and safe fallback when deep-linked/refreshed pages (`/product`, `/support/thread`, etc.) lack in-memory state — without altering Android route transitions or navigation flows.

**Verification:** `flutter analyze`, `flutter build web`.

**Completion Log:**
- Status: Completed
- What was done: Added `kIsWeb` to `AppExpandingCircleTransitionRoute.circularReveal` so mobile browsers use `NoTransitionPage` while Android keeps the circular reveal; added standard `if (kIsWeb)` + iOS `// TODO(platform-ui)` branches in `buildAppSheetPage`; added `/` → `/home` root redirect, top-level `state.error != null` → `/home` redirect, and `onException` fallback in `app_router.dart`; added route-level cold-refresh/missing-state redirects in `main_screen_routes.dart` (`/profile_sheet`, `/settings_sheet` → `/home`; `/items_on_payment_sheet` → `/cart`; `category/:tag` → `/store`; `support/thread` → `/support`) and `other_routes.dart` (`/orders_view`, `/card_view/:productId/:tag` → `/home`) without altering Android flows. `auth_routes.dart` required no edits.
- Files touched: `lib/views/custom_ui_elements/utilities/app_expanding_circle_transition.dart`, `lib/views/custom_ui_elements/utilities/app_sheet_page.dart`, `lib/core/app_routes/app_router.dart`, `lib/core/app_routes/main_screen_routes.dart`, `lib/core/app_routes/other_routes.dart`.
- Verification: `dart format` (5 files, 0 changed), `flutter analyze` (No issues found), `flutter build web` (Built `build/web`, Wasm dry run succeeded).

---

### [x] Step 4 — Mobile-Web Verification & Hardening of `AppLayoutEngine`
**Objective:** Keep the existing phone-width layout model (`maxWidth = 600`) intact for both Android and Mobile Web, while ensuring `AppLayoutEngine` safely handles mobile browser viewport changes (URL bar show/hide, narrow screens, safe-area/zero `viewPadding`, optional raw viewport dimensions if a mobile-web shell needs centering on slightly wider viewports).

**Expected files to touch:**
- `lib/views/custom_ui_elements/utilities/app_layout_engine/app_layout_config.dart`
- `lib/views/custom_ui_elements/utilities/app_layout_engine/app_layout_state.dart`
- `lib/views/custom_ui_elements/utilities/app_layout_engine/app_layout_cubit.dart`

**Checklist:**
- [x] Keep all existing `AppLayoutConfig` constants (`minWidth = 320`, `maxWidth = 600`, `fallbackWidth = 390`) and all existing `AppLayoutState` metrics/getters 100% unchanged for Android.
- [x] Verify `AppLayoutCubit.didChangeMetrics` safely handles mobile browser dynamic viewport resizing (zero/small dimensions during initial web load, URL bar collapse/expand, orientation flip) without throwing or emitting NaN/negative paddings.
- [x] Optionally expose raw `viewportWidth` and `viewportHeight` on `AppLayoutState` (additive fields only, no desktop breakpoint redesign) so a Mobile Web app shell can cleanly center/constrain the mobile-width canvas if opened on a wider screen. *(Decision: intentionally skipped to keep `AppLayoutState` lean.)*

**Verification:** `flutter analyze`, `flutter build web`.

**Completion Log:**
- Status: Completed
- What was done: Kept `AppLayoutConfig` and all existing `AppLayoutState` fields/getters/props unchanged; hardened `AppLayoutState.fromMetrics` (`topPadding`/`bottomPadding` finite+positive sanitization) and `innerCornerRadius` (`NaN` guard); hardened `AppLayoutCubit` with a post-frame `syncFromPlatform()` callback for initial zero-size web viewports, `if (nextState == state) return;` deduplication in `updateMetrics` (preventing Bloc's first-equal-state emission), `isClosed` + `_readSafely` guards in `syncFromPlatform`, non-finite/non-positive width fallback in `_resolveInitialState`, and finite/positive `devicePixelRatio`/width/height + sanitized `viewPadding` checks in `_readPlatformMetrics`; added unit and `WidgetsBinding` tests in `test/app_layout_engine_test.dart`.
- Files touched: `lib/views/custom_ui_elements/utilities/app_layout_engine/app_layout_state.dart`, `lib/views/custom_ui_elements/utilities/app_layout_engine/app_layout_cubit.dart`, `test/app_layout_engine_test.dart` (new).
- Verification: `dart format` (3 files, 0 changed), `flutter analyze` (No issues found), `flutter test --reporter compact test/app_layout_engine_test.dart` (All 14 tests passed), `flutter build web` (Built `build/web`, Wasm dry run succeeded).

---

### [x] Step 5 — Restructure `lib/views/custom_ui_elements/widgets/` into Dedicated Per-Widget Flat Folders
**Objective:** Replace the current `widgets/drivers/` and `widgets/material_widgets/` split with one flat folder per widget. Each folder contains a single `<widget>_driver.dart` (holding the `StatefulWidget` driver + its state manager/cubit class) next to its platform-targeted UI file (`material_<widget>.dart`, ready for `web_material_<widget>.dart` alongside it). No subfolders inside widget folders.

**Current 20 files to migrate (all under `lib/views/custom_ui_elements/widgets/`):**
- `drivers/product_card_driver.dart` + `material_widgets/material_product_card.dart`
- `material_widgets/material_product_card_small.dart` (contains embedded `ProductCardSmallDriver`)
- `material_widgets/material_product_card_horizontal.dart` (contains embedded `ProductCardHorizontalDriver`)
- `material_widgets/material_product_card_image_only.dart`
- `drivers/cart_item_widget_cubit.dart` + `material_widgets/material_cart_item_widget.dart` (contains embedded `CartItemWidgetDriver`)
- `drivers/chat_bubble_cubit.dart` + `material_widgets/material_chat_bubble.dart` (contains embedded `ChatBubbleDriver`)
- `drivers/description_wrapper_driver.dart` + `material_widgets/material_description_wrapper.dart`
- `drivers/global_loading_screen_cubit.dart` + `material_widgets/material_global_loading_screen.dart` (contains embedded `GlobalLoadingScreen` / `GlobalLoaderStack`)
- `drivers/widget_factory_cubit.dart` + `material_widgets/material_widget_factory.dart` (contains embedded constructors + `theAppWidgetBuilder`)
- `material_widgets/material_language_switch.dart`
- `material_widgets/material_static_place_holder.dart`
- `material_widgets/material_shimering_place_holder.dart`
- `material_widgets/material_pulsing_place_holder.dart`
- `material_widgets/material_bottom_sheet_page_gorouter_interface.dart`

**Target flat folder layout under `lib/views/custom_ui_elements/widgets/`:**
- `product_card/` → `product_card_driver.dart` (`ProductCardDriver` + `ProductCardCubit`/`ProductCardLayout`), `material_product_card.dart`
- `product_card_small/` → `product_card_small_driver.dart` (`ProductCardSmallDriver`), `material_product_card_small.dart`
- `product_card_horizontal/` → `product_card_horizontal_driver.dart` (`ProductCardHorizontalDriver`), `material_product_card_horizontal.dart`
- `product_card_image_only/` → `product_card_image_only_driver.dart`, `material_product_card_image_only.dart`
- `cart_item_widget/` → `cart_item_widget_driver.dart` (`CartItemWidgetDriver` + `CartItemWidgetCubit`), `material_cart_item_widget.dart`
- `chat_bubble/` → `chat_bubble_driver.dart` (`ChatBubbleDriver` + `ChatBubbleCubit`), `material_chat_bubble.dart`
- `description_wrapper/` → `description_wrapper_driver.dart`, `material_description_wrapper.dart`
- `global_loading_screen/` → `global_loading_screen_driver.dart` (`GlobalLoadingScreen`, `GlobalLoaderStack` + `GlobalLoadingScreenCubit`), `material_global_loading_screen.dart`
- `widget_factory/` → `widget_factory_driver.dart` (`theAppWidgetBuilder`, `RadioConstructor`, `DropdownMenuConstructor`, `InputFieldConstructor` + `WidgetFactoryCubit`), `material_widget_factory.dart`
- `language_switch/` → `language_switch_driver.dart`, `material_language_switch.dart`
- `static_place_holder/` → `static_place_holder_driver.dart`, `material_static_place_holder.dart`
- `shimering_place_holder/` → `shimering_place_holder_driver.dart`, `material_shimering_place_holder.dart`
- `pulsing_place_holder/` → `pulsing_place_holder_driver.dart`, `material_pulsing_place_holder.dart`
- `bottom_sheet_page/` → `material_bottom_sheet_page_gorouter_interface.dart` (driven by `app_sheet_page.dart` from Step 3)

**Checklist:**
- [x] Create one flat folder per widget under `lib/views/custom_ui_elements/widgets/` with no nested subfolders.
- [x] For every widget, put its `StatefulWidget` driver + its state manager/cubit class in the single `<widget>_driver.dart` file, and keep only pure Android Material UI in `material_<widget>.dart` next to it.
- [x] Update all imports across `lib/` to point to the new driver/widget paths.
- [x] Delete the obsolete `lib/views/custom_ui_elements/widgets/drivers/` and `lib/views/custom_ui_elements/widgets/material_widgets/` directories.
- [x] Preserve 100% of existing Android behavior and visuals (no UI changes).

**Verification:** `flutter analyze`, `flutter build web`, `flutter build apk --debug`.

**Completion Log:**
- Status: Completed
- What was done: Replaced the `drivers/` + `material_widgets/` split with 14 flat per-widget folders (27 files). Extracted each driver + state manager into its `<widget>_driver.dart` and kept pure Android Material UI in `material_<widget>.dart`; added new `StatefulWidget` drivers for `ProductCardImageOnlyDriver`, `LanguageSwitchDriver`, `StaticPlaceHolderDriver`, `ShimeringPlaceHolderDriver`, and `PulsingPlaceHolderDriver` (with matching `MaterialProductCardImageOnly` and `MaterialLanguageSwitch` names); merged the existing cubits into `cart_item_widget_driver.dart`, `chat_bubble_driver.dart`, `global_loading_screen_driver.dart`, and `widget_factory_driver.dart`; moved `DescriptionBlockKind`/`DescriptionBlock`/`DescriptionSpan` into `description_wrapper_driver.dart`; made previously private Material widgets public so separated drivers can build them (`MaterialProductCardSmall`, `MaterialProductCardHorizontal`, `MaterialGlobalLoadingOverlay`, `MaterialRadioField`, `MaterialDropdownField`, `MaterialInputField`); removed the unused `blurLevel` constant; updated all 15 external importer files (including switching `material_settings_sheet.dart` to `LanguageSwitchDriver`); deleted the obsolete `drivers/` and `material_widgets/` directories. Android visuals and behavior are unchanged.
- Files touched: 27 new files under the 14 new widget folders (`bottom_sheet_page/`, `cart_item_widget/`, `chat_bubble/`, `description_wrapper/`, `global_loading_screen/`, `language_switch/`, `product_card/`, `product_card_horizontal/`, `product_card_image_only/`, `product_card_small/`, `pulsing_place_holder/`, `shimering_place_holder/`, `static_place_holder/`, `widget_factory/`); updated `lib/views/app/view/material/material_crabpay_app.dart`, `lib/views/custom_ui_elements/utilities/app_sheet_page.dart`, `lib/views/main_screen/_sub/orders_view/view/material/order_card/material_order_card.dart`, `lib/views/main_screen/_sub/orders_view/view/material/order_card/material_order_details.dart`, `lib/views/main_screen/_sub/product_view/view/material/material_product_buy_layer.dart`, `lib/views/main_screen/_sub/product_view/view/material/material_product_description_layer.dart`, `lib/views/main_screen/_sub/product_view/view/material/material_product_view_ground.dart`, `lib/views/main_screen/_sub/settings_sheet/view/material/material_settings_sheet.dart`, `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/material/material_orders_on_payment_sheet.dart`, `lib/views/main_screen/_sub/store_pages/cart_page/material_cart_page_view.dart`, `lib/views/main_screen/_sub/store_pages/home_page/view/material/material_home_page_favorite_container.dart`, `lib/views/main_screen/_sub/store_pages/home_page/view/material/material_home_page_featured_container.dart`, `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/view/material_store_category_view.dart`, `lib/views/main_screen/_sub/store_pages/store_page/view/material/material_store_page.dart`, `lib/views/main_screen/_sub/store_pages/support_page/thread_view/material_support_page_view.dart`; deleted the 20 legacy files under `lib/views/custom_ui_elements/widgets/drivers/` and `lib/views/custom_ui_elements/widgets/material_widgets/`.
- Verification: `dart format` (42 files, 0 changed), `flutter analyze` (No issues found), `flutter test --reporter compact test/app_layout_engine_test.dart` (All 14 tests passed), `flutter build web` (Built `build/web`, Wasm dry run succeeded), `flutter build apk --debug` (Built `build/app/outputs/flutter-apk/app-debug.apk`).

---

### [x] Step 6 — Wire `if (kIsWeb)` Platform Selection in All Shared Widget Drivers & Fix Known Widget Bug
**Objective:** Ensure every shared widget driver created/migrated in Step 5 has a clean `if (kIsWeb)` platform-selection branch so parent Mobile Web views automatically get web child widgets when those branches are flipped.

**Expected files to touch:**
- `lib/views/custom_ui_elements/widgets/product_card_small/product_card_small_driver.dart`
- `lib/views/custom_ui_elements/widgets/product_card_horizontal/product_card_horizontal_driver.dart`
- `lib/views/custom_ui_elements/widgets/product_card_image_only/product_card_image_only_driver.dart`
- `lib/views/custom_ui_elements/widgets/cart_item_widget/cart_item_widget_driver.dart`
- `lib/views/custom_ui_elements/widgets/chat_bubble/chat_bubble_driver.dart`
- `lib/views/custom_ui_elements/widgets/global_loading_screen/global_loading_screen_driver.dart`
- `lib/views/custom_ui_elements/widgets/widget_factory/widget_factory_driver.dart`
- `lib/views/custom_ui_elements/widgets/language_switch/language_switch_driver.dart`
- `lib/views/custom_ui_elements/widgets/static_place_holder/static_place_holder_driver.dart`
- `lib/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart`
- `lib/views/custom_ui_elements/widgets/pulsing_place_holder/pulsing_place_holder_driver.dart`
- Verify `product_card/product_card_driver.dart` and `description_wrapper/description_wrapper_driver.dart`

**Checklist:**
- [x] Ensure every shared widget `<widget>_driver.dart` implements the standard `if (kIsWeb) { // TODO(platform-ui): Material Web UI }` + iOS TODO + Android Material return structure.
- [x] Fix the existing bug in `ProductCardSmallDriver` (previously `material_product_card_small.dart:77`) where `descriptionRu` was always passed regardless of selected language (`isEn`).
- [x] Verify all parent views call the `<Widget>Driver` (not `Material*` directly) wherever platform-specific rendering is expected.

**Verification:** `flutter analyze`, `flutter build web`.

**Completion Log:**
- Status: Completed
- What was done: Added the standard `if (kIsWeb)` + `if (defaultTargetPlatform == TargetPlatform.iOS)` + Android `materialAndroidView` return structure (importing `TargetPlatform`, `defaultTargetPlatform`, `kIsWeb` from `package:flutter/foundation.dart`) to all 11 remaining shared widget drivers (`product_card_small`, `product_card_horizontal`, `product_card_image_only`, `cart_item_widget`, `chat_bubble`, `global_loading_screen` `GlobalLoaderStack` overlay, `widget_factory` `RadioConstructor`/`DropdownMenuConstructor`/`InputFieldConstructor`, `language_switch`, `static_place_holder`, `shimering_place_holder`, `pulsing_place_holder`); verified `product_card_driver.dart`, `description_wrapper_driver.dart`, and `app_sheet_page.dart` already conform; fixed `ProductCardSmallDriver` to select `isEn` from `GlobalLanguageCubit` and pass `isEn ? widget.product.descriptionEng : widget.product.descriptionRu`; swapped all 12 remaining direct `MaterialShimeringPlaceHolder` call sites (7 screen views + 5 `material_*` widget files) to `ShimeringPlaceHolderDriver` so zero external files import shared `material_*.dart` widget views directly. Android visuals and behavior are preserved.
- Files touched: `lib/views/custom_ui_elements/widgets/cart_item_widget/cart_item_widget_driver.dart`, `lib/views/custom_ui_elements/widgets/cart_item_widget/material_cart_item_widget.dart`, `lib/views/custom_ui_elements/widgets/chat_bubble/chat_bubble_driver.dart`, `lib/views/custom_ui_elements/widgets/global_loading_screen/global_loading_screen_driver.dart`, `lib/views/custom_ui_elements/widgets/language_switch/language_switch_driver.dart`, `lib/views/custom_ui_elements/widgets/product_card/material_product_card.dart`, `lib/views/custom_ui_elements/widgets/product_card_horizontal/material_product_card_horizontal.dart`, `lib/views/custom_ui_elements/widgets/product_card_horizontal/product_card_horizontal_driver.dart`, `lib/views/custom_ui_elements/widgets/product_card_image_only/material_product_card_image_only.dart`, `lib/views/custom_ui_elements/widgets/product_card_image_only/product_card_image_only_driver.dart`, `lib/views/custom_ui_elements/widgets/product_card_small/material_product_card_small.dart`, `lib/views/custom_ui_elements/widgets/product_card_small/product_card_small_driver.dart`, `lib/views/custom_ui_elements/widgets/pulsing_place_holder/pulsing_place_holder_driver.dart`, `lib/views/custom_ui_elements/widgets/shimering_place_holder/shimering_place_holder_driver.dart`, `lib/views/custom_ui_elements/widgets/static_place_holder/static_place_holder_driver.dart`, `lib/views/custom_ui_elements/widgets/widget_factory/widget_factory_driver.dart`, `lib/views/main_screen/_sub/orders_view/view/material/order_card/material_order_card.dart`, `lib/views/main_screen/_sub/orders_view/view/material/order_card/material_order_details.dart`, `lib/views/main_screen/_sub/product_view/view/material/material_product_buy_layer.dart`, `lib/views/main_screen/_sub/product_view/view/material/material_product_view_ground.dart`, `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/material/material_orders_on_payment_sheet.dart`, `lib/views/main_screen/_sub/store_pages/home_page/view/material/material_home_page_favorite_container.dart`, `lib/views/main_screen/_sub/store_pages/home_page/view/material/material_home_page_featured_container.dart`.
- Verification: `dart format` (23 files, 0 changed), `flutter analyze` (No issues found), `flutter build web` (Built `build/web`, Wasm dry run succeeded); repo-wide grep confirmed only the 13 widget drivers + `app_sheet_page.dart` import `custom_ui_elements/widgets/*/material_*.dart`.

---

### [x] Step 7 — Platform-Agnostic Dialog Dispatchers
**Objective:** Decouple drivers from Android-only `showMaterial*Dialog` / `AlertDialog` calls by placing `if (kIsWeb)` seams inside dialog entrypoints.

**Expected files to touch:**
- `lib/views/custom_ui_elements/dialogs/generic_dialog.dart`
- `lib/views/custom_ui_elements/dialogs/generic_dialog_text_input.dart`
- `lib/views/custom_ui_elements/dialogs/on_unauth_buy_to_register.dart`
- `lib/views/custom_ui_elements/dialogs/on_password_forgot.dart`
- `lib/views/main_screen/_sub/orders_view/driver/orders_driver.dart` (+ platform dialog dispatcher helper in `orders_view/driver/`)
- `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_driver.dart` (+ dialog dispatcher helper)
- `lib/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_driver.dart`

**Checklist:**
- [x] Add `if (kIsWeb) { // TODO(platform-ui): Material Web UI }` branches inside `showAppGenericDialog`, `showAppGenericDialogInputText`, and `showOnUnauthBuyToRegister` (currently falling back to the Material dialog on web).
- [x] Replace direct Material dialog calls in `orders_driver.dart` (`openDateRangePicker` L189, `showMaterialOrderDetailsDialog` L231) with platform-neutral dispatcher functions containing `if (kIsWeb)` branches.
- [x] Replace direct `showMaterialPendingOrderDetailsDialog` call in `orders_on_payment_sheet_driver.dart` (`line 54`) with a platform-neutral dispatcher containing an `if (kIsWeb)` branch.
- [x] Keep every Android dialog's visuals, return types, and `pop` behavior identical.

**Verification:** `flutter analyze`, `flutter build web`.

**Completion Log:**
- Status: Completed
- What was done: Added the standard `if (kIsWeb)` / `if (defaultTargetPlatform == TargetPlatform.iOS)` / Android fallback dispatch inside `showAppGenericDialog`, `showAppGenericDialogInputText`, and `showOnUnauthBuyToRegister` (moving existing Material dialog bodies into private `_showMaterial*` helpers so `showDialog` is only invoked inside the matched branch); created `orders_dialogs.dart` (`showOrdersDateRangePickerDialog`, `showOrdersOrderDetailsDialog`) and updated `orders_driver.dart` to call them and drop its direct Material dialog view imports; created `orders_on_payment_sheet_dialogs.dart` (`showPendingOrderDetailsDialog`) and updated `orders_on_payment_sheet_driver.dart` to call it; verified `on_password_forgot.dart` (and the other 3 generic dialog wrappers) and `cart_page_driver.dart` already route through platform-neutral entrypoints and needed no edits. All Android dialog visuals, return types, and `pop` behaviors remain identical.
- Files touched: `lib/views/custom_ui_elements/dialogs/generic_dialog.dart`, `lib/views/custom_ui_elements/dialogs/generic_dialog_text_input.dart`, `lib/views/custom_ui_elements/dialogs/on_unauth_buy_to_register.dart`, `lib/views/main_screen/_sub/orders_view/driver/orders_dialogs.dart` (new), `lib/views/main_screen/_sub/orders_view/driver/orders_driver.dart`, `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_dialogs.dart` (new), `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_driver.dart`.
- Verification: `dart format` (7 files, 0 changed), `flutter analyze` (No issues found), `flutter build web` (Built `build/web`, Wasm dry run succeeded); repo-wide grep confirmed Material dialog functions are only called from the new dispatcher files.

---

### [x] Step 8 — Generalize Feature Drivers for Mobile Web & Fix Driver Bugs
**Objective:** Ensure every screen/feature driver works cleanly on Mobile Web without mobile-native-only plugins or bugs, and normalize all `if (kIsWeb)` branches.

**Expected files to touch:**
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_driver.dart`
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_driver.dart`
- `lib/views/main_screen/_sub/auth_views/register_view/driver/register_view_driver.dart`
- `lib/views/main_screen/_sub/product_view/driver/product_view_driver.dart`
- `lib/views/main_screen/_sub/store_pages/store_page/driver/store_page_driver.dart` and `store_page_cubit.dart` (if lifting `DatabaseBloc` read out of `material_store_page.dart:66`)
- `lib/views/main_screen/_sub/store_pages/support_page/driver/support_threads_driver.dart`

**Checklist:**
- [x] Guard `KeyboardDetection` / `KeyboardDetectionController` in `store_category_driver.dart` (`lines 24, 38, 79`) and `store_search_bar_driver.dart` (`lines 25, 36, 110`) with `!kIsWeb` so Mobile Web does not fail or stall waiting for a native soft-keyboard plugin callback.
- [x] Fix `register_view_driver.dart:105` passing `emailError` twice instead of `passwordError`.
- [x] Audit `product_view_driver.dart` for Mobile Web safety (e.g., `MediaQuery.heightOf` / `viewInsetsOf` at lines 101–104 when browser keyboard resizes viewport vs insets, and sheet-drag callbacks) while preserving Android's exact sheet behavior.
- [x] Lift/expose the direct `context.read<DatabaseBloc>` in `material_store_page.dart:66` via `StorePageDriver` / `StorePageCubit` so future `web_material_store_page.dart` does not depend on `DatabaseBloc`.
- [x] Normalize `if (kIsWeb)` branch formatting in `support_threads_driver.dart` and `store_search_bar_driver.dart` so all screen drivers follow the exact same one-line swap pattern.
- [x] Audit remaining drivers (`main_screen_driver`, `home_page_driver`, `cart_page_driver`, `orders_driver`, `support_page_driver`, `profile_sheet_driver`, `settings_sheet_driver`, `login_view_driver`, `password_forgot_view_driver`) to confirm no other native-only assumptions remain.

**Verification:** `flutter analyze`, `flutter build web`.

**Completion Log:**
- Status: Completed
- What was done: Guarded `KeyboardDetectionController` creation and `KeyboardDetection` wrapping with `!kIsWeb` in `store_category_driver.dart` and `store_search_bar_driver.dart`; fixed `register_view_driver.dart` to select and pass `passwordError` instead of `emailError`; hardened `product_view_driver.dart` with `mounted && !isClosed` guards on post-frame/viewport/size/transition callbacks and idle `_sheetController` sync when viewport resizes collapse `descriptionLayer` → `groundLayer`; removed the last direct `DatabaseBloc` read from storefront Material views (`material_store_page.dart` now selects `StorePageCubit.state.products`); normalized `if (kIsWeb)` / iOS / Android switches in `store_search_bar_driver.dart` and `support_threads_driver.dart` (moving `BlocProvider.value` and optional `KeyboardDetection` outside `Builder` and narrowing `foundation.dart` imports); synced `MainScreenCubit`'s initial `page` to `widget.navigationShell.currentIndex` (fixing tab highlight desync on direct web URLs), guarded `_onPageSelected` with `hasClients`/`mounted`/`!isClosed`, and added web fallback in `_onProfileIconPressed` when `renderBox == null`; guarded all remaining feature-driver `context.pop()` calls with parent-route fallbacks (`store_category_driver`, `login_view_driver`, `register_view_driver`, `password_forgot_view_driver`, `orders_on_payment_sheet_driver`, `orders_driver`, `profile_sheet_driver`); fixed `cart_page_driver.dart` so `youMustRegisterToBuy` toast does not fire after successful registration. Verified `home_page_driver`, `store_page_driver`, `store_page_cubit`, `support_page_driver`, and `settings_sheet_driver` needed no edits.
- Files touched: `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_driver.dart`, `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_driver.dart`, `lib/views/main_screen/_sub/auth_views/register_view/driver/register_view_driver.dart`, `lib/views/main_screen/_sub/product_view/driver/product_view_driver.dart`, `lib/views/main_screen/_sub/store_pages/store_page/view/material/material_store_page.dart`, `lib/views/main_screen/_sub/store_pages/support_page/driver/support_threads_driver.dart`, `lib/views/main_screen/driver/main_screen_cubit.dart`, `lib/views/main_screen/driver/main_screen_driver.dart`, `lib/views/main_screen/_sub/auth_views/login_view/driver/login_view_driver.dart`, `lib/views/main_screen/_sub/auth_views/password_forgot_view/driver/password_forgot_view_driver.dart`, `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_driver.dart`, `lib/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_driver.dart`, `lib/views/main_screen/_sub/orders_view/driver/orders_driver.dart`, `lib/views/main_screen/_sub/profile_sheet/driver/profile_sheet_driver.dart`.
- Verification: `dart format --output=none --set-exit-if-changed` (14 files, 0 changed), `flutter analyze` (No issues found), `flutter build web` (Built `build/web`, Wasm dry run succeeded); repo-wide grep confirmed zero backend-bloc or native-plugin references in storefront Material views, `KeyboardDetection` only created under `!kIsWeb`, and all feature-driver `context.pop()` calls guarded.

---

### [x] Step 9 — Localization Prep, Plugin Check & Final Pre-Mobile-Web Verification
**Objective:** Add any missing Mobile Web strings up front, verify web plugin compatibility in an actual build, and confirm both Mobile Web and Android compile cleanly before starting `web_material_*` implementation.

**Expected files to touch:**
- `lib/l10n/app_en.arb`
- `lib/l10n/app_ru.arb`
- Generated `lib/l10n/app_localizations*.dart` (via `flutter gen-l10n`)
- Any agreed hardcoded-string cleanups using existing keys (`'🦀 Crab Pay'`, `'CrabPay Demo'`, `'Register to Buy'`, `'OK'`)

**Checklist:**
- [x] Add any Mobile Web strings needed (e.g., web route-not-found / fallback messages, browser reload/retry prompts, accessibility/tooltip labels) to both `app_en.arb` and `app_ru.arb`, then run `flutter gen-l10n`.
- [x] Verify web platform support for `keyboard_detection`, `fluttertoast`, `dynamic_color`, `material_ui`, `syncfusion_flutter_datepicker`, and `cached_network_image` in actual web build.
- [x] Run full verification suite:
  - `flutter analyze` (0 errors, 0 warnings)
  - `flutter build web` (succeeds cleanly)
  - `flutter build apk --debug` (Android regression check succeeds cleanly)
- [x] Append the final **Inventory of `if (kIsWeb)` Swap Points** to this file so the Mobile Web UI phase has an exact file-by-file checklist of every `web_material_*.dart` file to create.

**Verification:** `flutter analyze`, `flutter build web`, `flutter build apk --debug`.

**Completion Log:**
- Status: Completed
- What was done: Added 22 Mobile Web & auth-validation keys to both `app_en.arb` and `app_ru.arb` (`pageNotFound`, `goToHome`, `reloadPage`, `somethingWentWrong`, `paymentOpenedInNewTab`, `openPaymentPage`, `navHome`, `navStore`, `navCart`, `navSupport`, `settings`, `profile`, `close`, `clearSearch`, `searchProductsHint`, `sendMessage`, `language`, `invalidEmailOrPassword`, `invalidEmail`, `invalidPassword`, `loadMore`, `thatsIt`) and regenerated `app_localizations*.dart`; replaced remaining hardcoded strings in `material_crabpay_app.dart` (`onGenerateTitle` with `crabPayDemo`), `material_main_screen_custom_app_bar.dart` (`crabPay`), `on_unauth_buy_to_register.dart` (`registerToBuy`), `on_password_forgot.dart` (`ok`), `cart_page_driver.dart` (`youMustRegisterToBuy` captured before `await`), and auth drivers/cubits (`login_view`, `register_view`, `password_forgot_view` — keeping cubits `BuildContext`-free and fixing `'Email is not alid'` typos); verified web platform support for all 6 target packages (`keyboard_detection` pure/skipped on web, `fluttertoast` official web plugin + `AppToast` SnackBar fallback, `dynamic_color` `OptionalMethodChannel` returning `null` safely on web, `material_ui`/`syncfusion_flutter_datepicker`/`cached_network_image` full web support); appended the complete Inventory of `if (kIsWeb)` Swap Points (42 swap points across 36 files).
- Files touched: `lib/l10n/app_en.arb`, `lib/l10n/app_ru.arb`, `lib/l10n/app_localizations.dart`, `lib/l10n/app_localizations_en.dart`, `lib/l10n/app_localizations_ru.dart`, `lib/views/app/view/material/material_crabpay_app.dart`, `lib/views/main_screen/view/material/material_main_screen_custom_app_bar.dart`, `lib/views/custom_ui_elements/dialogs/on_unauth_buy_to_register.dart`, `lib/views/custom_ui_elements/dialogs/on_password_forgot.dart`, `lib/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_driver.dart`, `lib/views/main_screen/_sub/auth_views/login_view/driver/login_view_driver.dart`, `lib/views/main_screen/_sub/auth_views/login_view/driver/login_view_cubit.dart`, `lib/views/main_screen/_sub/auth_views/register_view/driver/register_view_driver.dart`, `lib/views/main_screen/_sub/auth_views/register_view/driver/register_view_cubit.dart`, `lib/views/main_screen/_sub/auth_views/password_forgot_view/driver/password_forgot_view_driver.dart`, `lib/views/main_screen/_sub/auth_views/password_forgot_view/driver/password_forgot_view_cubit.dart`, `docs/preparations_before_web_material_implementation.md`.
- Verification: `flutter gen-l10n` (succeeded), `dart format` (11 files, 0 changed), `flutter analyze` (No issues found), `flutter test --reporter compact test/app_layout_engine_test.dart` (14/14 passed), `flutter build web` (Built `build/web`, Wasm dry run succeeded), `flutter build apk --debug` (Built `build/app/outputs/flutter-apk/app-debug.apk`).

---

## Current Handoff Context

- **Last completed step:** Step 9 — Localization Prep, Plugin Check & Final Pre-Mobile-Web Verification.
- **Next step to run:** None — all 9 preparation steps are complete. Ready to start the Mobile Web Material UI implementation phase using the Inventory of `if (kIsWeb)` Swap Points below.
- **Decisions locked in Step 1:**
  - Web URL strategy: clean path URLs (`/home`) via `usePathUrlStrategy()`.
  - Brand colors: `theme_color: #F44336`, `background_color: #FFF8F7` (dark chrome `#1A1110`).
- **Decisions locked in Step 2:**
  - All toast feedback goes through `AppToast.show` (`AppToastDuration.short`/`long`); mobile preserves `Fluttertoast.showToast`, web uses `fluttertoast` with 2s/4s durations and falls back to `SnackBar` via `AppToast.scaffoldMessengerKey`.
  - Web `AppLifecycleState.inactive`/`hidden` map to `AppState.paused` (consecutive web states deduplicated); `resumed` maps to `AppState.active`.
- **Decisions locked in Step 3:**
  - Unknown URLs and `/` redirect cleanly to `/home` (top-level `redirect` on `state.error != null`, `/` route, and `onException` fallback).
  - Web cold-loads/refreshes on routes requiring in-memory state or an underlying shell (`/profile_sheet`, `/settings_sheet`, `/items_on_payment_sheet`, `/store/category/:tag`, `/support/thread`, `/orders_view`, `/card_view/:productId/:tag`) redirect to their safe parent route using `GoRouter.maybeOf(context)?.routerDelegate.currentConfiguration.isNotEmpty` + `AuthBloc`/`DatabaseBloc` state; Android flows remain unchanged.
  - Audit notes carried forward to Step 8 (drivers): `MainScreenCubit.page` is not synced to `navigationShell.currentIndex` on direct non-home tab URLs; `login_view_driver.dart` (`onSignInPressed`) and `orders_on_payment_sheet_driver.dart` have unguarded `context.pop()` calls.
- **Decisions locked in Step 4:**
  - Keep `AppLayoutState` lean (no raw `viewportWidth`/`viewportHeight` fields) so mobile browser URL bar height changes and desktop resizes above `maxWidth = 600` trigger zero `AppLayoutCubit` emissions across subscribed feature cubits; a future Mobile Web app shell can constrain/center with `ConstrainedBox(maxWidth: AppLayoutConfig().maxWidth)` or read `MediaQuery.sizeOf(context)`.
  - `AppLayoutCubit` schedules a post-frame `syncFromPlatform()` on startup (to recover from initial zero-size web viewports) and deduplicates identical states in `updateMetrics` before `emit`.
  - Added `test/app_layout_engine_test.dart` (14 passing tests); note for future `testWidgets` tests: register `addTearDown(sub.cancel)` rather than `await sub.cancel()` inside `testWidgets` to avoid Dart's `Future._nullFuture` escaping `FakeAsync`.
- **Decisions locked in Step 5:**
  - All 14 shared widgets now live in flat per-widget folders; public Material UI class names standardized to `MaterialProductCardImageOnly` and `MaterialLanguageSwitch`.
  - New/renamed Material UI classes for Step 6 to wire: `MaterialProductCardSmall`, `MaterialProductCardHorizontal`, `MaterialProductCardImageOnly`, `MaterialGlobalLoadingOverlay`, `MaterialRadioField`, `MaterialDropdownField`, `MaterialInputField`, `MaterialLanguageSwitch`.
  - `DescriptionBlockKind`/`DescriptionBlock`/`DescriptionSpan` are defined in `description_wrapper_driver.dart`; `MaterialDescriptionWrapper` imports them from there.
  - New drivers already call their Material view for Android: `ProductCardImageOnlyDriver`, `LanguageSwitchDriver`, `StaticPlaceHolderDriver`, `ShimeringPlaceHolderDriver`, `PulsingPlaceHolderDriver`, `ProductCardSmallDriver`, `ProductCardHorizontalDriver`, `CartItemWidgetDriver`, `ChatBubbleDriver`, `GlobalLoaderStack`, `RadioConstructor`/`DropdownMenuConstructor`/`InputFieldConstructor`.
  - `ProductCardSmallDriver` still passes `widget.product.descriptionRu` — bug fix remains for Step 6 as specified.
  - `material_settings_sheet.dart` already uses `LanguageSwitchDriver`; 7 Android screen views and 5 `material_*` widget files still reference `MaterialShimeringPlaceHolder` directly (to be audited in Step 6).
- **Decisions locked in Step 6:**
  - All 13 shared widget drivers (plus `app_sheet_page.dart` for `bottom_sheet_page`) now implement the uniform `if (kIsWeb)` / `if (defaultTargetPlatform == TargetPlatform.iOS)` / `return materialAndroidView;` switch.
  - `widget_factory_driver.dart` switches inside `RadioConstructor`, `DropdownMenuConstructor`, and `InputFieldConstructor`; `theAppWidgetBuilder` and existing `isCupertino` constructor params remain unchanged for Android compatibility.
  - `ProductCardSmallDriver` selects `isEn` from `GlobalLanguageCubit` and passes `isEn ? widget.product.descriptionEng : widget.product.descriptionRu`.
  - All 12 remaining `MaterialShimeringPlaceHolder` call sites now go through `ShimeringPlaceHolderDriver`; zero external files import shared `material_*.dart` widget views directly.
- **Decisions locked in Step 7:**
  - All shared dialog entrypoints (`showAppGenericDialog`, `showAppGenericDialogInputText`, `showOnUnauthBuyToRegister`) now hold the standard `if (kIsWeb)` / iOS / Android switch and delegate to private `_showMaterial*` helpers (never calling `showDialog` before platform dispatch).
  - Feature dialog dispatchers live beside their drivers: `orders_view/driver/orders_dialogs.dart` (`showOrdersDateRangePickerDialog`, `showOrdersOrderDetailsDialog`) and `orders_on_payment_sheet/driver/orders_on_payment_sheet_dialogs.dart` (`showPendingOrderDetailsDialog`), keeping exact Android return types (`PickerDateRange?`, `void`).
  - `on_password_forgot.dart`, `on_database_item_delete_dialog.dart`, `on_regester_dialog.dart`, and `on_login_dialog.dart` inherit the `if (kIsWeb)` seam via `showAppGenericDialog`; `cart_page_driver.dart` already calls `showOnUnauthBuyToRegister` directly.
  - Note for Step 8/9 audit: `cart_page_driver.dart:86` unconditionally fires `AppToast.show(msg: 'youMustRegisterToBuy')` even when `didRegistered` is `true` (left untouched in Step 7 to preserve Android behavior).
- **Decisions locked in Step 8:**
  - `KeyboardDetection` is skipped completely on web (`if (!kIsWeb)`); future `WebMaterialStoreSearchBarView` should collapse search via explicit close/clear/submit actions rather than keyboard-hide callbacks.
  - All 16 screen/feature drivers now conform to the inline `if (kIsWeb)` / `if (defaultTargetPlatform == TargetPlatform.iOS)` / `return materialAndroidView;` swap pattern, have zero unguarded `context.pop()` calls, and no storefront `material_*.dart` view reads a backend bloc directly.
  - `MainScreenCubit` accepts `initialPage` (passed from `widget.navigationShell.currentIndex`), `_onPageSelected` guards `_pageController.hasClients`/`mounted`/`!isClosed`, and `_onProfileIconPressed` pushes `/login_view` directly on web if `renderBox == null`.
  - Notes for Step 9 localization cleanup: `cart_page_driver.dart:87` still passes raw string `'youMustRegisterToBuy'` (control-flow bug fixed in Step 8), and `login_view_driver.dart:69–70` / `register_view_driver.dart:56,60–61` still have hardcoded English error strings.
- **Decisions locked in Step 9:**
  - 22 Mobile Web & auth-validation ARB keys added to both `app_en.arb` and `app_ru.arb` and generated; `MaterialCrabPayApp` uses `onGenerateTitle` (`crabPayDemo`) so browser `<title>` tracks locale changes; auth cubits receive localized validation strings from their drivers to stay `BuildContext`-free.
  - All 6 audited packages (`keyboard_detection`, `fluttertoast`, `dynamic_color`, `material_ui`, `syncfusion_flutter_datepicker`, `cached_network_image`) are verified safe in `flutter build web` (note: future `WebMaterialCrabPayApp` can omit `DynamicColorBuilder`, and strict CSP blocking inline scripts will trigger `AppToast`'s `SnackBar` fallback).
  - Full inventory of all 42 `if (kIsWeb)` swap points across 36 files is recorded below.
- **Known external/VPS checks (outside repo code):**
  - Web host SPA fallback rewrite to `/index.html` (required for `usePathUrlStrategy()` on direct loads/refreshes).
  - Image CDN (`https://deviantakuma.com/crabpay/images/...`) CORS headers for web canvas/color extraction.
  - External payment VPS CORS headers for browser `http.post` from `PaymentOuterHandler`.
  - Supabase web redirect URLs for password reset / email confirmation.

---

## Inventory of `if (kIsWeb)` Swap Points

All 42 platform swap points across 36 files, ready for the Mobile Web UI phase. Each `if (kIsWeb)` branch currently returns the Android Material widget/function as a placeholder; replace that branch with the planned `WebMaterial*` file/symbol below (no other files should need changes).

### App Entrypoint (1 file / 1 swap point)

| Driver file | `kIsWeb` line | Driver / function | Current Android target | Planned web file | Planned web symbol |
|---|---:|---|---|---|---|
| `lib/main.dart` | 18 | `CrabPayApp.build` | `MaterialCrabPayApp` | `lib/views/app/view/web_material/web_material_crabpay_app.dart` | `WebMaterialCrabPayApp` |

### Sheet Page Abstraction (1 file / 1 swap point)

| Driver file | `kIsWeb` line | Driver / function | Current Android target | Planned web file | Planned web symbol |
|---|---:|---|---|---|---|
| `lib/views/custom_ui_elements/utilities/app_sheet_page.dart` | 23 | `buildAppSheetPage` | `BottomSheetPage<T>` | `lib/views/custom_ui_elements/widgets/bottom_sheet_page/web_material_bottom_sheet_page_gorouter_interface.dart` | `WebMaterialBottomSheetPage<T>` |

### Shared Custom Widgets (13 files / 15 swap points)

| Driver file | `kIsWeb` line | Driver / function | Current Android target | Planned web file (same folder) | Planned web symbol |
|---|---:|---|---|---|---|
| `product_card/product_card_driver.dart` | 177 | `ProductCardDriver.build` | `MaterialProductCard` | `web_material_product_card.dart` | `WebMaterialProductCard` |
| `product_card_small/product_card_small_driver.dart` | 84 | `ProductCardSmallDriver.build` | `MaterialProductCardSmall` | `web_material_product_card_small.dart` | `WebMaterialProductCardSmall` |
| `product_card_horizontal/product_card_horizontal_driver.dart` | 82 | `ProductCardHorizontalDriver.build` | `MaterialProductCardHorizontal` | `web_material_product_card_horizontal.dart` | `WebMaterialProductCardHorizontal` |
| `product_card_image_only/product_card_image_only_driver.dart` | 38 | `ProductCardImageOnlyDriver.build` | `MaterialProductCardImageOnly` | `web_material_product_card_image_only.dart` | `WebMaterialProductCardImageOnly` |
| `cart_item_widget/cart_item_widget_driver.dart` | 232 | `CartItemWidgetDriver.build` | `MaterialCartItemWidget` | `web_material_cart_item_widget.dart` | `WebMaterialCartItemWidget` |
| `chat_bubble/chat_bubble_driver.dart` | 167 | `ChatBubbleDriver.build` | `MaterialChatBubble` | `web_material_chat_bubble.dart` | `WebMaterialChatBubble` |
| `description_wrapper/description_wrapper_driver.dart` | 287 | `DescriptionWrapperDriver.build` | `MaterialDescriptionWrapper` | `web_material_description_wrapper.dart` | `WebMaterialDescriptionWrapper` |
| `global_loading_screen/global_loading_screen_driver.dart` | 141 | `_GlobalLoaderStackState.build` | `MaterialGlobalLoadingOverlay` | `web_material_global_loading_screen.dart` | `WebMaterialGlobalLoadingOverlay` |
| `widget_factory/widget_factory_driver.dart` | 208 | `RadioConstructor.build` | `MaterialRadioField` | `web_material_widget_factory.dart` | `WebMaterialRadioField` |
| `widget_factory/widget_factory_driver.dart` | 288 | `DropdownMenuConstructor.build` | `MaterialDropdownField` | `web_material_widget_factory.dart` | `WebMaterialDropdownField` |
| `widget_factory/widget_factory_driver.dart` | 367 | `InputFieldConstructor.build` | `MaterialInputField` | `web_material_widget_factory.dart` | `WebMaterialInputField` |
| `language_switch/language_switch_driver.dart` | 34 | `LanguageSwitchDriver.build` | `MaterialLanguageSwitch` | `web_material_language_switch.dart` | `WebMaterialLanguageSwitch` |
| `static_place_holder/static_place_holder_driver.dart` | 31 | `StaticPlaceHolderDriver.build` | `MaterialStaticPlaceHolder` | `web_material_static_place_holder.dart` | `WebMaterialStaticPlaceHolder` |
| `shimering_place_holder/shimering_place_holder_driver.dart` | 37 | `ShimeringPlaceHolderDriver.build` | `MaterialShimeringPlaceHolder` | `web_material_shimering_place_holder.dart` | `WebMaterialShimeringPlaceHolder` |
| `pulsing_place_holder/pulsing_place_holder_driver.dart` | 34 | `PulsingPlaceHolderDriver.build` | `MaterialPulsingPlaceHolder` | `web_material_pulsing_place_holder.dart` | `WebMaterialPulsingPlaceHolder` |

(All paths above are under `lib/views/custom_ui_elements/widgets/<widget_folder>/`.)

### Dialog Dispatchers (5 files / 6 swap points)

| Driver / dispatcher file | `kIsWeb` line | Function | Current Android target | Planned web file | Planned web symbol |
|---|---:|---|---|---|---|
| `lib/views/custom_ui_elements/dialogs/generic_dialog.dart` | 14 | `showAppGenericDialog<T>` | `_showMaterialAppGenericDialog<T>` | `lib/views/custom_ui_elements/dialogs/web_material_generic_dialog.dart` | `showWebMaterialAppGenericDialog<T>` |
| `lib/views/custom_ui_elements/dialogs/generic_dialog_text_input.dart` | 22 | `showAppGenericDialogInputText<T>` | `_showMaterialAppGenericDialogInputText<T>` | `lib/views/custom_ui_elements/dialogs/web_material_generic_dialog_text_input.dart` | `showWebMaterialAppGenericDialogInputText<T>` |
| `lib/views/custom_ui_elements/dialogs/on_unauth_buy_to_register.dart` | 12 | `showOnUnauthBuyToRegister` | `_showMaterialOnUnauthBuyToRegister` | `lib/views/custom_ui_elements/dialogs/web_material_on_unauth_buy_to_register.dart` | `showWebMaterialOnUnauthBuyToRegister` |
| `lib/views/main_screen/_sub/orders_view/driver/orders_dialogs.dart` | 13 | `showOrdersDateRangePickerDialog` | `openDateRangePicker` | `lib/views/main_screen/_sub/orders_view/view/web_material/web_material_orders_dialogs.dart` | `showWebMaterialOrdersDateRangePickerDialog` |
| `lib/views/main_screen/_sub/orders_view/driver/orders_dialogs.dart` | 31 | `showOrdersOrderDetailsDialog` | `showMaterialOrderDetailsDialog` | `lib/views/main_screen/_sub/orders_view/view/web_material/web_material_orders_dialogs.dart` | `showWebMaterialOrdersOrderDetailsDialog` |
| `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_dialogs.dart` | 14 | `showPendingOrderDetailsDialog` | `showMaterialPendingOrderDetailsDialog` | `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/web_material/web_material_orders_on_payment_sheet_dialogs.dart` | `showWebMaterialPendingOrderDetailsDialog` |

### Screen & Feature Drivers (16 files / 19 swap points)

| Driver file | `kIsWeb` line | Driver / function | Current Android target | Planned web file (under same feature folder) | Planned web symbol |
|---|---:|---|---|---|---|
| `lib/views/main_screen/driver/main_screen_driver.dart` | 164 | `MainScreenDriver.build` | `MaterialMainScreenView` | `lib/views/main_screen/view/web_material/web_material_main_screen_view.dart` | `WebMaterialMainScreenView` |
| `lib/views/main_screen/_sub/store_pages/home_page/driver/home_page_driver.dart` | 73 | `HomePageDriver.build` | `MaterialHomePageView` | `.../home_page/view/web_material/web_material_home_page_view.dart` | `WebMaterialHomePageView` |
| `lib/views/main_screen/_sub/store_pages/store_page/driver/store_page_driver.dart` | 115 | `StorePageDriver.build` | `MaterialStorePage` | `.../store_page/view/web_material/web_material_store_page.dart` | `WebMaterialStorePage` |
| `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_driver.dart` | 122 | `MaterialStoreSearchBarDriver.build` | `MaterialStoreSearchBarView` | `.../store_page_search/view/web_material/web_material_store_search_bar_view.dart` | `WebMaterialStoreSearchBarView` |
| `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_driver.dart` | 105 | `StoreCategoryViewDriver.build` | `MaterialStoreCategoryView` | `.../store_category_view/view/web_material/web_material_store_category_view.dart` | `WebMaterialStoreCategoryView` |
| `lib/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_driver.dart` | 148 | `CartPageDriver.build` | `MaterialCartPageView` | `.../cart_page/view/web_material/web_material_cart_page_view.dart` | `WebMaterialCartPageView` |
| `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_driver.dart` | 102 | `OrdersOnPaymentSheetDriver.build` | `MaterialOrdersOnPaymentSheet` | `.../orders_on_payment_sheet/view/web_material/web_material_orders_on_payment_sheet.dart` | `WebMaterialOrdersOnPaymentSheet` |
| `lib/views/main_screen/_sub/store_pages/support_page/driver/support_threads_driver.dart` | 90 | `SupportThreadsDriver.build` | `MaterialSupportThreadsView` | `.../support_page/view/web_material/web_material_support_threads_view.dart` | `WebMaterialSupportThreadsView` |
| `lib/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_driver.dart` | 137 | `SupportPageDriver.build` | `MaterialSupportPageView` | `.../support_page/thread_view/view/web_material/web_material_support_page_view.dart` | `WebMaterialSupportPageView` |
| `lib/views/main_screen/_sub/product_view/driver/product_view_driver.dart` | 458 | `ProductViewDriver.build` | `MaterialProductView` | `.../product_view/view/web_material/web_material_product_view.dart` | `WebMaterialProductView` |
| `lib/views/main_screen/_sub/orders_view/driver/orders_driver.dart` | 78 | `_OrdersViewDriverState._pageBuilder` (tab 0) | `MaterialNotDeliveredOrdersPage` | `.../orders_view/view/web_material/web_material_not_delivered_orders_page.dart` | `WebMaterialNotDeliveredOrdersPage` |
| `lib/views/main_screen/_sub/orders_view/driver/orders_driver.dart` | 95 | `_OrdersViewDriverState._pageBuilder` (tab 1) | `MaterialDeliveredOrdersPage` | `.../orders_view/view/web_material/web_material_delivered_orders_page.dart` | `WebMaterialDeliveredOrdersPage` |
| `lib/views/main_screen/_sub/orders_view/driver/orders_driver.dart` | 117 | `_OrdersViewDriverState._pageBuilder` (tab 2) | `MaterialSearchedOrdersPage` | `.../orders_view/view/web_material/web_material_searched_orders_page.dart` | `WebMaterialSearchedOrdersPage` |
| `lib/views/main_screen/_sub/orders_view/driver/orders_driver.dart` | 278 | `_OrdersViewDriverState.build` | `MaterialOrdersView` | `.../orders_view/view/web_material/web_material_orders_view.dart` | `WebMaterialOrdersView` |
| `lib/views/main_screen/_sub/profile_sheet/driver/profile_sheet_driver.dart` | 64 | `ProfileSheetDriver.build` | `MaterialProfileSheet` | `.../profile_sheet/view/web_material/web_material_profile_sheet.dart` | `WebMaterialProfileSheet` |
| `lib/views/main_screen/_sub/settings_sheet/driver/settings_sheet_driver.dart` | 61 | `SettingsSheetDriver.build` | `MaterialSettingsSheet` | `.../settings_sheet/view/web_material/web_material_settings_sheet.dart` | `WebMaterialSettingsSheet` |
| `lib/views/main_screen/_sub/auth_views/login_view/driver/login_view_driver.dart` | 145 | `LoginViewDriver.build` | `MaterialLoginView` | `.../login_view/view/web_material/web_material_login_view.dart` | `WebMaterialLoginView` |
| `lib/views/main_screen/_sub/auth_views/register_view/driver/register_view_driver.dart` | 119 | `RegisterViewDriver.build` | `MaterialRegisterView` | `.../register_view/view/web_material/web_material_register_view.dart` | `WebMaterialRegisterView` |
| `lib/views/main_screen/_sub/auth_views/password_forgot_view/driver/password_forgot_view_driver.dart` | 94 | `PasswordForgotViewDriver.build` | `MaterialPasswordForgotView` | `.../password_forgot_view/view/web_material/web_material_password_forgot_view.dart` | `WebMaterialPasswordForgotView` |

### Non-Swap `kIsWeb` Checks (keep as-is)

- `lib/views/custom_ui_elements/utilities/app_expanding_circle_transition.dart:55` (web transition fallback)
- `lib/core/set_up/app_bootstrap.dart:22` (skip `SystemChrome` on web)
- `lib/core/app_services/app_toast.dart:15` (web toast vs mobile `Fluttertoast`)
- `lib/core/app_services/app_lifecycle.dart:18` (web `inactive`/`hidden` → `AppState.paused`)
- `lib/core/app_routes/main_screen_routes.dart:29, 40, 51, 94, 129` (cold-refresh route redirects)
- `lib/core/app_routes/other_routes.dart:20` (cold-refresh route redirects)
- `lib/views/main_screen/driver/main_screen_driver.dart:101` (`_onProfileIconPressed` fallback push)
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_driver.dart:36` (`KeyboardDetection` skip)
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_driver.dart:39` (`KeyboardDetection` skip)
