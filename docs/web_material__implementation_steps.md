# Mobile Web Material UI Implementation Steps

## Goal

Create and wire up `web_material_*.dart` implementations for all **42 `if (kIsWeb)` swap points across 36 files** prepared in `docs/preparations_before_web_material_implementation.md`.

Scope: **Mobile Web** (`AppLayoutConfig.maxWidth = 600.0`) + preserving Android 100%. Full desktop layout redesigns, `ios/`, `linux/`, `macos/`, `windows/`, and `build/` are out of scope.

---

## Critical Rules (Must Never Be Violated)

1. **New files only + minimal wiring edits only:**
   - **Allowed creations:** New `web_material_*.dart` files and new `view/web_material/` directories.
   - **Allowed edits to existing files:** **ONLY** the minimal changes required to wire the new `web_material_*.dart` implementation into its driver / dispatcher (`import` + replacing the `if (kIsWeb)` branch, optionally moving `final materialAndroidView = ...` below `if (kIsWeb)` so web does not allocate unused Android widget trees).
   - **Forbidden during these steps:** Do **not** modify any Android `material_*.dart` view, cubit, backend bloc, router, l10n ARB file, or shared utility.
   - **If a blocker is found:** Stop and report the exact file, line, and needed change to the user so it can be fixed separately.
2. **Keep `web_material/` independent of `view/material/`:**
   - Do not import Android `material_*.dart` views from `web_material_*.dart`.
   - Always call platform-agnostic shared drivers (`ProductCardDriver`, `ShimeringPlaceHolderDriver`, `CartItemWidgetDriver`, `ChatBubbleDriver`, `LanguageSwitchDriver`, `DescriptionWrapperDriver`, `theAppWidgetBuilder`, `StoreSearchBarDriver`, etc.) instead of `Material*` widgets directly.
3. **Conventions:**
   - Screen/feature web views: `<feature>/view/web_material/web_material_<name>.dart` (`WebMaterial*` classes).
   - Shared custom widgets (`lib/views/custom_ui_elements/widgets/<widget>/`): flat alongside `material_<widget>.dart` as `web_material_<widget>.dart`.
   - Shared dialogs (`lib/views/custom_ui_elements/dialogs/`): flat alongside the dispatcher as `web_material_<dialog>.dart`.
   - Import `package:material_ui/material_ui.dart` (matching existing Material views), `context.appColorScheme`, and `context.l10n`. No hardcoded colors or raw user-facing strings.
   - Respect Mobile Web UX: `SafeArea`, keyboard insets, 48x48 tap targets, hover/focus affordances, explicit close/clear controls (no `KeyboardDetection` on web), and proper controller disposal in stateful widgets/dialogs.
   - Views may read their own feature cubit via `context.select<FeatureCubit, ...>()` (and `GlobalLanguageCubit` / `GlobalGraphicBloc` where already used), never backend blocs directly.
   - Reuse `lib/views/custom_ui_elements/utilities/material_frosted_effect_engine/` directly (already web-safe with the low-graphics tint fallback).

---

## Session Workflow Protocol

1. **Plan (`plan` agent):**
   - Read the **top remaining step** below.
   - Inspect only the reference `material_*.dart` file(s) and driver/cubit listed in that step.
   - Report upfront: (a) exact files to create, (b) exact wiring edits in existing driver/dispatcher file(s), and (c) any blocker that violates the Critical Rules.
2. **Implement (`build` agent):**
   - Implement only the top step.
   - Run verification:
     - `dart format <created_and_changed_files>` (`page_width: 128`, `trailing_commas: preserve`)
     - `flutter analyze` (0 errors, 0 warnings; ignore existing `deprecated_member_use` infos)
     - `flutter build web` (confirm clean Mobile Web compilation)
3. **Inspect (`plan` agent):**
   - Review `git status` and `git diff` to verify the Critical Rules were respected (zero non-wiring edits to existing files, Android behavior untouched) and check verification output.
   - If fixes are needed, report them and repeat step 2.
4. **Advance (user):**
   - Once approved, manually delete the completed top step from this file and start a new session for the next top step.

---

## Implementation Steps (steps will be marked as DONE manually)

### DONE
### Step 1 — App Root & Theme (`lib/views/app/`)
**Reference files to inspect:**
- `lib/views/app/view/material/material_crabpay_app.dart`
- `lib/views/app/view/material/material_app_theme.dart`
- `lib/main.dart`

**Files to create (`lib/views/app/view/web_material/`):**
- `lib/views/app/view/web_material/web_material_app_theme.dart` (`WebMaterialAppTheme`)
- `lib/views/app/view/web_material/web_material_crabpay_app.dart` (`WebMaterialCrabPayApp`)

**Existing file to wire (1 swap point):**
- `lib/main.dart` (`CrabPayApp.build`, `if (kIsWeb)` at line 18) → return `WebMaterialCrabPayApp(routerConfig: appRouter)`

**Key requirements:**
- Omit `DynamicColorBuilder` on web; use CrabPay Material 3 light/dark seed theme (`Colors.red` matching `AppTheme`).
- Preserve `onGenerateTitle` (`context.l10n.crabPayDemo`), `scaffoldMessengerKey: AppToast.scaffoldMessengerKey`, `routerConfig`, `locale` from `GlobalLanguageCubit`, `localizationsDelegates`, `supportedLocales`, `MaterialUiCompatibilityBridge`, `FrostedEffectProvider`, `GlobalLoaderStack`, and root `Overlay` (keep `GlobalKey<OverlayState>` stable in `StatefulWidget` state rather than recreating per build).
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
--- 

### DONE
### Step 2 — Main Screen Shell (`lib/views/main_screen/`)
**Reference files to inspect:**
- `lib/views/main_screen/view/material/material_main_screen_view.dart`
- `lib/views/main_screen/view/material/material_main_screen_custom_app_bar.dart`
- `lib/views/main_screen/view/material/material_app_nav_bar.dart`
- `lib/views/main_screen/driver/main_screen_driver.dart`
- `lib/views/main_screen/driver/main_screen_cubit.dart`

**Files to create (`lib/views/main_screen/view/web_material/`):**
- `lib/views/main_screen/view/web_material/web_material_main_screen_view.dart` (`WebMaterialMainScreenView`)
- `lib/views/main_screen/view/web_material/web_material_main_screen_custom_app_bar.dart` (`WebMaterialMainScreenCustomAppBar`)
- `lib/views/main_screen/view/web_material/web_material_app_nav_bar.dart` (`WebMaterialAppNavBar`, `WebMaterialAppNavBarItem`)

**Existing file to wire (1 swap point):**
- `lib/views/main_screen/driver/main_screen_driver.dart` (`if (kIsWeb)` at line 166) → return `WebMaterialMainScreenView(...)`

**Key requirements:**
- Keep exact props from `MainScreenDriver` (`navigationShell`, `onPageSelected`, `onPageSwiped`, `onProfileIconPressed`, `pageController`, `pages`, `onOrdersPressed`, `onSettingsPressed`).
- Read `MainScreenCubit` state (`layout`, `page`, `isLoggedIn`, `isOnline`, `profileIconButtonKey`, `userCartItemAmount`, `amountOfPendingOrders`).
- Keep `profileIconButtonKey` attached to the logged-out profile button, add localized tooltips/semantics (`navHome`, `navStore`, `navCart`, `navSupport`, `settings`, `profile`, `orders`) and pointer/hover cursor affordances for web.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 3 — Auth Views (`lib/views/main_screen/_sub/auth_views/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/auth_views/login_view/material_login_view.dart` + `driver/login_view_driver.dart` + `driver/login_view_cubit.dart`
- `lib/views/main_screen/_sub/auth_views/register_view/material_register_view.dart` + `driver/register_view_driver.dart` + `driver/register_view_cubit.dart`
- `lib/views/main_screen/_sub/auth_views/password_forgot_view/material_password_forgot_view.dart` + `driver/password_forgot_view_driver.dart` + `driver/password_forgot_view_cubit.dart`

**Files to create:**
- `lib/views/main_screen/_sub/auth_views/login_view/view/web_material/web_material_login_view.dart` (`WebMaterialLoginView`)
- `lib/views/main_screen/_sub/auth_views/register_view/view/web_material/web_material_register_view.dart` (`WebMaterialRegisterView`)
- `lib/views/main_screen/_sub/auth_views/password_forgot_view/view/web_material/web_material_password_forgot_view.dart` (`WebMaterialPasswordForgotView`)

**Existing files to wire (3 swap points):**
- `lib/views/main_screen/_sub/auth_views/login_view/driver/login_view_driver.dart` (`if (kIsWeb)` at line 144) → `WebMaterialLoginView`
- `lib/views/main_screen/_sub/auth_views/register_view/driver/register_view_driver.dart` (`if (kIsWeb)` at line 119) → `WebMaterialRegisterView`
- `lib/views/main_screen/_sub/auth_views/password_forgot_view/driver/password_forgot_view_driver.dart` (`if (kIsWeb)` at line 94) → `WebMaterialPasswordForgotView`

**Key requirements:**
- Match all constructor parameters and `isSubmitting` / `emailError` / `passwordError` handling from each driver (wire `passwordError` properly in `WebMaterialLoginView`).
- Support web browser autofill (`AutofillGroup`, `AutofillHints.email` / `AutofillHints.password` / `AutofillHints.newPassword`), Enter-to-submit (`textInputAction` / `onSubmitted`), and disabled submit state while `isSubmitting` is true.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 4 — Sheet Page Route Interface (`lib/views/custom_ui_elements/widgets/bottom_sheet_page/`)
**Reference files to inspect:**
- `lib/views/custom_ui_elements/widgets/bottom_sheet_page/material_bottom_sheet_page_gorouter_interface.dart`
- `lib/views/custom_ui_elements/utilities/app_sheet_page.dart`

**File to create:**
- `lib/views/custom_ui_elements/widgets/bottom_sheet_page/web_material_bottom_sheet_page_gorouter_interface.dart` (`WebMaterialBottomSheetPage<T>`)

**Existing file to wire (1 swap point):**
- `lib/views/custom_ui_elements/utilities/app_sheet_page.dart` (`buildAppSheetPage`, `if (kIsWeb)` at line 23) → return `WebMaterialBottomSheetPage<T>(...)`

**Key requirements:**
- Match `BottomSheetPage<T>` constructor parameters (`key`, `name`, `arguments`, `restorationId`, `canPop`, `onPopInvoked`, `child`, `showDragHandle`, `useSafeArea`, `isScrollControlled`, `backgroundColor`).
- Ensure clean dismiss-on-barrier-tap and safe scrolling/keyboard-inset handling on mobile browsers.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---
### DONE
### Step 5 — Profile Sheet (`lib/views/main_screen/_sub/profile_sheet/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/profile_sheet/view/material/material_profile_sheet.dart`
- `lib/views/main_screen/_sub/profile_sheet/driver/profile_sheet_driver.dart`
- `lib/views/main_screen/_sub/profile_sheet/driver/profile_sheet_cubit.dart`

**File to create (`lib/views/main_screen/_sub/profile_sheet/view/web_material/`):**
- `lib/views/main_screen/_sub/profile_sheet/view/web_material/web_material_profile_sheet.dart` (`WebMaterialProfileSheet`)

**Existing file to wire (1 swap point):**
- `lib/views/main_screen/_sub/profile_sheet/driver/profile_sheet_driver.dart` (`if (kIsWeb)` at line 64) → return `WebMaterialProfileSheet(...)`

**Key requirements:**
- Match props (`layout`, `user`, `onSignOutPressed`) and preserve safe bottom padding, overflow handling for long emails, and 48x48 tap targets.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---
### DONE
### Step 6 — Settings Sheet (`lib/views/main_screen/_sub/settings_sheet/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/settings_sheet/view/material/material_settings_sheet.dart`
- `lib/views/main_screen/_sub/settings_sheet/driver/settings_sheet_driver.dart`
- `lib/views/main_screen/_sub/settings_sheet/driver/settings_sheet_cubit.dart`

**File to create (`lib/views/main_screen/_sub/settings_sheet/view/web_material/`):**
- `lib/views/main_screen/_sub/settings_sheet/view/web_material/web_material_settings_sheet.dart` (`WebMaterialSettingsSheet`)

**Existing file to wire (1 swap point):**
- `lib/views/main_screen/_sub/settings_sheet/driver/settings_sheet_driver.dart` (`if (kIsWeb)` at line 61) → return `WebMaterialSettingsSheet(...)`

**Key requirements:**
- Match props (`layout`, `onGraphicsToggled`, `onLangChange`), read `GlobalGraphicBloc` and `GlobalLanguageCubit` via `context.select`, and render `LanguageSwitchDriver` (never `MaterialLanguageSwitch`).
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 7 — Home Page (`lib/views/main_screen/_sub/store_pages/home_page/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/store_pages/home_page/view/material/material_home_page_view.dart`
- `lib/views/main_screen/_sub/store_pages/home_page/view/material/material_home_page_featured_container.dart`
- `lib/views/main_screen/_sub/store_pages/home_page/view/material/material_home_page_favorite_container.dart`
- `lib/views/main_screen/_sub/store_pages/home_page/driver/home_page_driver.dart`
- `lib/views/main_screen/_sub/store_pages/home_page/driver/home_page_cubit.dart`

**Files to create (`lib/views/main_screen/_sub/store_pages/home_page/view/web_material/`):**
- `lib/views/main_screen/_sub/store_pages/home_page/view/web_material/web_material_home_page_view.dart` (`WebMaterialHomePageView`)
- `lib/views/main_screen/_sub/store_pages/home_page/view/web_material/web_material_home_page_featured_container.dart` (`WebMaterialHomePageFeaturedContainer`)
- `lib/views/main_screen/_sub/store_pages/home_page/view/web_material/web_material_home_page_favorite_container.dart` (`WebMaterialHomePageFavoriteContainer`)

**Existing file to wire (1 swap point):**
- `lib/views/main_screen/_sub/store_pages/home_page/driver/home_page_driver.dart` (`if (kIsWeb)` at line 73) → return `WebMaterialHomePageView(reFresher: () => _reFresher(context))`

**Key requirements:**
- Handle loading (shimmer via `ShimeringPlaceHolderDriver`), empty, and populated states for both featured and favorite sections using `HomePageCubit`.
- Render product cards through their shared drivers (`ProductCardDriver`, `ProductCardHorizontalDriver`, `ProductCardImageOnlyDriver`, etc.).
- Ensure smooth vertical + horizontal scrolling on touch and wheel/trackpad web browsers.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 8 — Store Page (`lib/views/main_screen/_sub/store_pages/store_page/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/store_pages/store_page/view/material/material_store_page.dart`
- `lib/views/main_screen/_sub/store_pages/store_page/driver/store_page_driver.dart`
- `lib/views/main_screen/_sub/store_pages/store_page/driver/store_page_cubit.dart`

**File to create (`lib/views/main_screen/_sub/store_pages/store_page/view/web_material/`):**
- `lib/views/main_screen/_sub/store_pages/store_page/view/web_material/web_material_store_page.dart` (`WebMaterialStorePage`)

**Existing file to wire (1 swap point):**
- `lib/views/main_screen/_sub/store_pages/store_page/driver/store_page_driver.dart` (`if (kIsWeb)` at line 115) → return `WebMaterialStorePage(...)`

**Key requirements:**
- Match props (`reFresher`, `onCategoryViewOpen`, `onSearchSubmitedCallBack`, `onCarouselMetricsChanged`).
- Read products and category visibility/layout state strictly from `StorePageCubit` (never `DatabaseBloc`).
- Embed `StoreSearchBarDriver` and `ProductCardSmallDriver` (which will automatically pick web versions once wired).
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 9 — Store Search Bar (`lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/view/material_store_search_bar_view.dart`
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_driver.dart`
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_cubit.dart`

**File to create (`lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/view/web_material/`):**
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/view/web_material/web_material_store_search_bar_view.dart` (`WebMaterialStoreSearchBarView`)

**Existing file to wire (1 swap point):**
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/driver/store_search_bar_driver.dart` (`if (kIsWeb)` at line 127) → return `WebMaterialStoreSearchBarView(...)`

**Key requirements:**
- Because `KeyboardDetection` is disabled on web (`!kIsWeb`), provide explicit close/clear/submit controls (pass `onCloseSearch: _onCloseSearch` from the existing `_onCloseSearch` method in `store_search_bar_driver.dart` inside the `if (kIsWeb)` branch).
- Use localized hint/tooltips (`search`, `searchProductsHint`, `clearSearch`, `close`).
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 10 — Store Category View (`lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/view/material_store_category_view.dart`
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_driver.dart`
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_cubit.dart`

**File to create (`lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/view/web_material/`):**
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/view/web_material/web_material_store_category_view.dart` (`WebMaterialStoreCategoryView`)

**Existing file to wire (1 swap point):**
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_driver.dart` (`if (kIsWeb)` at line 105) → return `WebMaterialStoreCategoryView(...)`

**Key requirements:**
- Match props (`tag`, `products`, `layout`, `isKeyboardVisible`, `onSearchSubmitedCallBack`, `setCanPopState`, `popToStore`).
- Note that `isKeyboardVisible` stays `false` on web; handle mobile browser keyboard insets gracefully via `MediaQuery.viewInsetsOf(context)` if needed, and keep an always-accessible back button (`popToStore`).
- Render cards via `ProductCardDriver` and search via `StoreSearchBarDriver`.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 11 — Cart Page (`lib/views/main_screen/_sub/store_pages/cart_page/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/store_pages/cart_page/material_cart_page_view.dart`
- `lib/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_driver.dart`
- `lib/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_cubit.dart`

**File to create (`lib/views/main_screen/_sub/store_pages/cart_page/view/web_material/`):**
- `lib/views/main_screen/_sub/store_pages/cart_page/view/web_material/web_material_cart_page_view.dart` (`WebMaterialCartPageView`)

**Existing file to wire (1 swap point):**
- `lib/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_driver.dart` (`if (kIsWeb)` at line 148) → return `WebMaterialCartPageView(...)`

**Key requirements:**
- Match props (`onACartItemDelete`, `onBuyPressed`, `onShowBottonSheet`, `reFresher`) and select cart/pending-order/total-price state from `CartPageCubit`.
- Render items via `CartItemWidgetDriver` and keep empty, loading, and buy-panel states clean on Mobile Web.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 12 — Orders on Payment Sheet & Pending Order Dialog (`lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/material/material_orders_on_payment_sheet.dart`
- `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_driver.dart`
- `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_dialogs.dart`
- `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_cubit.dart`

**Files to create (`lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/web_material/`):**
- `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/web_material/web_material_orders_on_payment_sheet.dart` (`WebMaterialOrdersOnPaymentSheet`)
- `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/web_material/web_material_orders_on_payment_sheet_dialogs.dart` (`showWebMaterialPendingOrderDetailsDialog`)

**Existing files to wire (2 swap points):**
- `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_driver.dart` (`if (kIsWeb)` at line 102) → return `WebMaterialOrdersOnPaymentSheet(...)`
- `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/driver/orders_on_payment_sheet_dialogs.dart` (`if (kIsWeb)` at line 14) → return `showWebMaterialPendingOrderDetailsDialog(...)`

**Key requirements:**
- Match all sheet props (`layout`, `orders`, `onPaymentLinkPressed`, `onOrderDetailsPressed`, `onOrderDeletePressed`) and dialog signature (`context`, `order`, `products`, `layout`).
- Use `ShimeringPlaceHolderDriver` for image placeholders and ensure scrollable dialog/sheet content handles narrow mobile viewports cleanly.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 13 — Support Threads View (`lib/views/main_screen/_sub/store_pages/support_page/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/store_pages/support_page/view/material/material_support_threads_view.dart`
- `lib/views/main_screen/_sub/store_pages/support_page/view/shared/support_banner_hero.dart`
- `lib/views/main_screen/_sub/store_pages/support_page/driver/support_threads_driver.dart`
- `lib/views/main_screen/_sub/store_pages/support_page/driver/support_threads_cubit.dart`

**File to create (`lib/views/main_screen/_sub/store_pages/support_page/view/web_material/`):**
- `lib/views/main_screen/_sub/store_pages/support_page/view/web_material/web_material_support_threads_view.dart` (`WebMaterialSupportThreadsView`, reusing shared `SupportBannerHero`)

**Existing file to wire (1 swap point):**
- `lib/views/main_screen/_sub/store_pages/support_page/driver/support_threads_driver.dart` (`if (kIsWeb)` at line 90) → return `WebMaterialSupportThreadsView(...)`

**Key requirements:**
- Match props (`onThreadPressed`, `onStartChatPressed`, `onRetry`) and read `SupportThreadsCubit` (`layout`, `threads`, `hasSession`, `isLoading`, `errorMessage`).
- Handle loading, error (retry button), empty/no-session, and thread-list states cleanly.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 14 — Support Thread Chat View (`lib/views/main_screen/_sub/store_pages/support_page/thread_view/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/store_pages/support_page/thread_view/material_support_page_view.dart`
- `lib/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_driver.dart`
- `lib/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_cubit.dart`

**File to create (`lib/views/main_screen/_sub/store_pages/support_page/thread_view/view/web_material/`):**
- `lib/views/main_screen/_sub/store_pages/support_page/thread_view/view/web_material/web_material_support_page_view.dart` (`WebMaterialSupportPageView`)

**Existing file to wire (1 swap point):**
- `lib/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_driver.dart` (`if (kIsWeb)` at line 137) → return `WebMaterialSupportPageView(...)`

**Key requirements:**
- Match props (`threadTitle`, `onBackPressed`, `onDonwArrowPressed`, `onSendPressed`, `onStartChatPressed`) and read `SupportPageCubit` state.
- Reuse shared `SupportBannerHero` (from `support_page/view/shared/support_banner_hero.dart`) and render messages via `ChatBubbleDriver`.
- Use localized `sendMessage` tooltip/semantics and keep composer input safe with mobile browser virtual keyboards.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 15 — Product View (`lib/views/main_screen/_sub/product_view/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/product_view/view/material/material_product_view_ground.dart`
- `lib/views/main_screen/_sub/product_view/view/material/material_product_view_appbar.dart`
- `lib/views/main_screen/_sub/product_view/view/material/material_product_description_layer.dart`
- `lib/views/main_screen/_sub/product_view/view/material/material_product_buy_layer.dart`
- `lib/views/custom_ui_elements/utilities/layer_size_reporter.dart`
- `lib/views/main_screen/_sub/product_view/driver/product_view_driver.dart`
- `lib/views/main_screen/_sub/product_view/driver/product_cubit.dart`
- `lib/views/main_screen/_sub/product_view/driver/product_layer_geometry.dart`

**Files to create (`lib/views/main_screen/_sub/product_view/view/web_material/`):**
- `lib/views/main_screen/_sub/product_view/view/web_material/web_material_product_view_appbar.dart` (`WebMaterialProductViewAppbar`)
- `lib/views/main_screen/_sub/product_view/view/web_material/web_material_product_description_layer.dart` (`WebMaterialProductDescriptionLayer`)
- `lib/views/main_screen/_sub/product_view/view/web_material/web_material_product_buy_layer.dart` (`WebMaterialProductBuyLayer`, `WebMaterialBuyLayerFields`, `WebMaterialBuyLayerButtonRow`, `WebMaterialBuyLayerCostDisplay`)
- `lib/views/main_screen/_sub/product_view/view/web_material/web_material_product_view.dart` (`WebMaterialProductView`)

**Existing file to wire (1 swap point):**
- `lib/views/main_screen/_sub/product_view/driver/product_view_driver.dart` (`if (kIsWeb)` at line 458) → return `WebMaterialProductView(...)`

**Key requirements:**
- Preserve all 26 constructor parameters & callbacks from `ProductViewDriver` (including `sheetProgress`, `isDraggingSheet`, `descriptionScrollController`, size reporters, viewport metrics callback, drag & tap handlers, and `onPageTransitionEnd`).
- Render description via `DescriptionWrapperDriver`, form fields via `theAppWidgetBuilder`, and placeholders via `ShimeringPlaceHolderDriver`.
- Ensure tapping layer headers works effortlessly on Mobile Web (not just touch drag gestures) and handle virtual keyboard viewport resizes cleanly.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 16 — Orders View Dialogs & Shared Order Components (`lib/views/main_screen/_sub/orders_view/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/orders_view/view/material/material_skeleton_order_placeholder.dart`
- `lib/views/main_screen/_sub/orders_view/view/material/order_card/material_order_card.dart`
- `lib/views/main_screen/_sub/orders_view/view/material/order_card/material_order_details.dart`
- `lib/views/main_screen/_sub/orders_view/view/material/search/custom_syncfusion_date_range_dialog.dart`
- `lib/views/main_screen/_sub/orders_view/driver/orders_dialogs.dart`
- `lib/views/main_screen/_sub/orders_view/driver/crab_order_model.dart`
- `lib/views/main_screen/_sub/orders_view/driver/cubit.dart`

**Files to create (`lib/views/main_screen/_sub/orders_view/view/web_material/`):**
- `lib/views/main_screen/_sub/orders_view/view/web_material/web_material_skeleton_order_placeholder.dart` (`WebMaterialSkeletonOrderPlaceHolder`)
- `lib/views/main_screen/_sub/orders_view/view/web_material/order_card/web_material_order_card.dart` (`WebMaterialOrderCard`)
- `lib/views/main_screen/_sub/orders_view/view/web_material/order_card/web_material_order_details.dart` (`WebMaterialOrderDetails` + `showWebMaterialOrdersOrderDetailsDialog`)
- `lib/views/main_screen/_sub/orders_view/view/web_material/search/web_material_date_range_dialog.dart` (`WebMaterialDateRangeDialog` + `showWebMaterialOrdersDateRangePickerDialog`)

**Existing file to wire (2 swap points):**
- `lib/views/main_screen/_sub/orders_view/driver/orders_dialogs.dart`:
  - `showOrdersDateRangePickerDialog` (`if (kIsWeb)` at line 13) → `showWebMaterialOrdersDateRangePickerDialog`
  - `showOrdersOrderDetailsDialog` (`if (kIsWeb)` at line 31) → `showWebMaterialOrdersOrderDetailsDialog`

**Key requirements:**
- Preserve exact return types (`Future<PickerDateRange?>` and `Future<void>`) and `onSupportSendMessagePressed` callback.
- Use `ShimeringPlaceHolderDriver` for order image placeholders and safe `Navigator.of(context).pop(...)` / `context.pop(...)` behavior inside dialogs.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 17 — Orders View Shell & Tab Pages (`lib/views/main_screen/_sub/orders_view/`)
**Reference files to inspect:**
- `lib/views/main_screen/_sub/orders_view/view/material/main_orders_view/material_orders_view.dart`
- `lib/views/main_screen/_sub/orders_view/view/material/main_orders_view/material_custom_orders_view_appbar.dart`
- `lib/views/main_screen/_sub/orders_view/view/material/main_orders_view/material_custom_orders_view_page_bar.dart`
- `lib/views/main_screen/_sub/orders_view/view/material/search/material_search_orders_page_search_bar.dart`
- `lib/views/main_screen/_sub/orders_view/view/material/search/material_searched_orders_page.dart`
- `lib/views/main_screen/_sub/orders_view/view/material/delivery_pages/material_not_delivered_orders_page.dart`
- `lib/views/main_screen/_sub/orders_view/view/material/delivery_pages/material_delivered_orders_page.dart`
- `lib/views/main_screen/_sub/orders_view/driver/orders_driver.dart`
- `lib/views/main_screen/_sub/orders_view/driver/cubit.dart`

**Files to create (`lib/views/main_screen/_sub/orders_view/view/web_material/`):**
- `lib/views/main_screen/_sub/orders_view/view/web_material/main_orders_view/web_material_custom_orders_view_appbar.dart` (`WebMaterialCustomOrdersViewAppbar`)
- `lib/views/main_screen/_sub/orders_view/view/web_material/main_orders_view/web_material_custom_orders_view_page_bar.dart` (`WebMaterialCustomOrdersViewPageBar`)
- `lib/views/main_screen/_sub/orders_view/view/web_material/main_orders_view/web_material_orders_view.dart` (`WebMaterialOrdersView`)
- `lib/views/main_screen/_sub/orders_view/view/web_material/search/web_material_search_orders_page_search_bar.dart` (`WebMaterialSearchOrdersPageSearchBar`)
- `lib/views/main_screen/_sub/orders_view/view/web_material/search/web_material_searched_orders_page.dart` (`WebMaterialSearchedOrdersPage`)
- `lib/views/main_screen/_sub/orders_view/view/web_material/delivery_pages/web_material_not_delivered_orders_page.dart` (`WebMaterialNotDeliveredOrdersPage`)
- `lib/views/main_screen/_sub/orders_view/view/web_material/delivery_pages/web_material_delivered_orders_page.dart` (`WebMaterialDeliveredOrdersPage`)

**Existing file to wire (4 swap points):**
- `lib/views/main_screen/_sub/orders_view/driver/orders_driver.dart`:
  - `_pageBuilder` tab 0 (`if (kIsWeb)` at line 78) → `WebMaterialNotDeliveredOrdersPage`
  - `_pageBuilder` tab 1 (`if (kIsWeb)` at line 95) → `WebMaterialDeliveredOrdersPage`
  - `_pageBuilder` tab 2 (`if (kIsWeb)` at line 117) → `WebMaterialSearchedOrdersPage`
  - `build` (`if (kIsWeb)` at line 280) → `WebMaterialOrdersView`

**Key requirements:**
- Reuse `WebMaterialOrderCard` and `WebMaterialSkeletonOrderPlaceHolder` from Step 16.
- Use localized `loadMore` / `thatsIt` strings and preserve all callbacks, loading/empty states, and tab/search transitions.
- Do **not** alter `_onLoadMoreSearchedOrders` (line 181) during this step.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 18 — Shared Dialogs (`lib/views/custom_ui_elements/dialogs/`)
**Reference files to inspect:**
- `lib/views/custom_ui_elements/dialogs/generic_dialog.dart`
- `lib/views/custom_ui_elements/dialogs/generic_dialog_text_input.dart`
- `lib/views/custom_ui_elements/dialogs/on_unauth_buy_to_register.dart`

**Files to create (`lib/views/custom_ui_elements/dialogs/`):**
- `lib/views/custom_ui_elements/dialogs/web_material_generic_dialog.dart` (`showWebMaterialAppGenericDialog<T>`)
- `lib/views/custom_ui_elements/dialogs/web_material_generic_dialog_text_input.dart` (`showWebMaterialAppGenericDialogInputText<T>`)
- `lib/views/custom_ui_elements/dialogs/web_material_on_unauth_buy_to_register.dart` (`showWebMaterialOnUnauthBuyToRegister`)

**Existing files to wire (3 swap points):**
- `lib/views/custom_ui_elements/dialogs/generic_dialog.dart` (`if (kIsWeb)` at line 14) → `showWebMaterialAppGenericDialog<T>`
- `lib/views/custom_ui_elements/dialogs/generic_dialog_text_input.dart` (`if (kIsWeb)` at line 22) → `showWebMaterialAppGenericDialogInputText<T>`
- `lib/views/custom_ui_elements/dialogs/on_unauth_buy_to_register.dart` (`if (kIsWeb)` at line 12) → `showWebMaterialOnUnauthBuyToRegister`

**Key requirements:**
- Preserve exact return types and pop values (including `AuthBloc` listener & `Navigator.pop(context, true/false)` in `web_material_on_unauth_buy_to_register.dart`).
- Use `StatefulWidget` dialog bodies in the text-input and register dialogs so `TextEditingController`s are cleanly disposed.
- Support Enter-to-submit and responsive width constraints (`AppLayoutConfig().maxWidth`).
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 19 — Shared Widgets: Product Cards (`lib/views/custom_ui_elements/widgets/`)
**Reference files to inspect:**
- `lib/views/custom_ui_elements/widgets/product_card/material_product_card.dart` + `product_card_driver.dart`
- `lib/views/custom_ui_elements/widgets/product_card_small/material_product_card_small.dart` + `product_card_small_driver.dart`
- `lib/views/custom_ui_elements/widgets/product_card_horizontal/material_product_card_horizontal.dart` + `product_card_horizontal_driver.dart`
- `lib/views/custom_ui_elements/widgets/product_card_image_only/material_product_card_image_only.dart` + `product_card_image_only_driver.dart`

**Files to create (flat inside each widget folder):**
- `lib/views/custom_ui_elements/widgets/product_card/web_material_product_card.dart` (`WebMaterialProductCard`)
- `lib/views/custom_ui_elements/widgets/product_card_small/web_material_product_card_small.dart` (`WebMaterialProductCardSmall`)
- `lib/views/custom_ui_elements/widgets/product_card_horizontal/web_material_product_card_horizontal.dart` (`WebMaterialProductCardHorizontal`)
- `lib/views/custom_ui_elements/widgets/product_card_image_only/web_material_product_card_image_only.dart` (`WebMaterialProductCardImageOnly`)

**Existing files to wire (4 swap points):**
- `product_card/product_card_driver.dart` (`if (kIsWeb)` at line 177)
- `product_card_small/product_card_small_driver.dart` (`if (kIsWeb)` at line 84)
- `product_card_horizontal/product_card_horizontal_driver.dart` (`if (kIsWeb)` at line 82)
- `product_card_image_only/product_card_image_only_driver.dart` (`if (kIsWeb)` at line 38)

**Key requirements:**
- Match every driver's constructor parameters, Hero tags, `ProductCardLayout`, tint fallback colors, and `ShimeringPlaceHolderDriver` usage.
- Add web hover/focus feedback (`InkWell` / `MouseRegion` cursor) while preserving exact card dimensions.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 20 — Shared Widgets: Placeholders & Global Loading Overlay (`lib/views/custom_ui_elements/widgets/`)
**Reference files to inspect:**
- `lib/views/custom_ui_elements/widgets/static_place_holder/material_static_place_holder.dart` + `static_place_holder_driver.dart`
- `lib/views/custom_ui_elements/widgets/shimering_place_holder/material_shimering_place_holder.dart` + `shimering_place_holder_driver.dart`
- `lib/views/custom_ui_elements/widgets/pulsing_place_holder/material_pulsing_place_holder.dart` + `pulsing_place_holder_driver.dart`
- `lib/views/custom_ui_elements/widgets/global_loading_screen/material_global_loading_screen.dart` + `global_loading_screen_driver.dart`

**Files to create (flat inside each widget folder):**
- `lib/views/custom_ui_elements/widgets/static_place_holder/web_material_static_place_holder.dart` (`WebMaterialStaticPlaceHolder`)
- `lib/views/custom_ui_elements/widgets/shimering_place_holder/web_material_shimering_place_holder.dart` (`WebMaterialShimeringPlaceHolder`)
- `lib/views/custom_ui_elements/widgets/pulsing_place_holder/web_material_pulsing_place_holder.dart` (`WebMaterialPulsingPlaceHolder`)
- `lib/views/custom_ui_elements/widgets/global_loading_screen/web_material_global_loading_screen.dart` (`WebMaterialGlobalLoadingOverlay`)

**Existing files to wire (4 swap points):**
- `static_place_holder/static_place_holder_driver.dart` (`if (kIsWeb)` at line 31)
- `shimering_place_holder/shimering_place_holder_driver.dart` (`if (kIsWeb)` at line 37)
- `pulsing_place_holder/pulsing_place_holder_driver.dart` (`if (kIsWeb)` at line 34)
- `global_loading_screen/global_loading_screen_driver.dart` (`if (kIsWeb)` at line 141)

**Key requirements:**
- Match all constructor props and dispose `AnimationController`s cleanly.
- Respect `MediaQuery.disableAnimationsOf(context)` for reduced-motion accessibility on web.
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 21 — Shared Widgets: Cart Item, Chat Bubble & Language Switch (`lib/views/custom_ui_elements/widgets/`)
**Reference files to inspect:**
- `lib/views/custom_ui_elements/widgets/cart_item_widget/material_cart_item_widget.dart` + `cart_item_widget_driver.dart`
- `lib/views/custom_ui_elements/widgets/chat_bubble/material_chat_bubble.dart` + `chat_bubble_driver.dart`
- `lib/views/custom_ui_elements/widgets/language_switch/material_language_switch.dart` + `language_switch_driver.dart`

**Files to create (flat inside each widget folder):**
- `lib/views/custom_ui_elements/widgets/cart_item_widget/web_material_cart_item_widget.dart` (`WebMaterialCartItemWidget`)
- `lib/views/custom_ui_elements/widgets/chat_bubble/web_material_chat_bubble.dart` (`WebMaterialChatBubble`)
- `lib/views/custom_ui_elements/widgets/language_switch/web_material_language_switch.dart` (`WebMaterialLanguageSwitch`)

**Existing files to wire (3 swap points):**
- `cart_item_widget/cart_item_widget_driver.dart` (`if (kIsWeb)` at line 232)
- `chat_bubble/chat_bubble_driver.dart` (`if (kIsWeb)` at line 167)
- `language_switch/language_switch_driver.dart` (`if (kIsWeb)` at line 34)

**Key requirements:**
- Match all props, layout models (`CartItemWidgetLayout`, `ChatBubbleLayout`), `ShimeringPlaceHolderDriver` usage, and semantics/tooltips (including keyboard focus + toggle on `WebMaterialLanguageSwitch` and selectable text on `WebMaterialChatBubble` if appropriate).
- Verification: `dart format`, `flutter analyze`, `flutter build web`.
### DONE
---

### DONE
### Step 22 — Shared Widgets: Description Wrapper & Widget Factory (`lib/views/custom_ui_elements/widgets/`) + Final Verification
**Reference files to inspect:**
- `lib/views/custom_ui_elements/widgets/description_wrapper/material_description_wrapper.dart` + `description_wrapper_driver.dart`
- `lib/views/custom_ui_elements/widgets/widget_factory/material_widget_factory.dart` + `widget_factory_driver.dart`

**Files to create (flat inside each widget folder):**
- `lib/views/custom_ui_elements/widgets/description_wrapper/web_material_description_wrapper.dart` (`WebMaterialDescriptionWrapper`)
- `lib/views/custom_ui_elements/widgets/widget_factory/web_material_widget_factory.dart` (`WebMaterialRadioField`, `WebMaterialDropdownField`, `WebMaterialInputField`)

**Existing files to wire (4 swap points):**
- `description_wrapper/description_wrapper_driver.dart` (`if (kIsWeb)` at line 287) → `WebMaterialDescriptionWrapper`
- `widget_factory/widget_factory_driver.dart`:
  - `RadioConstructor.build` (`if (kIsWeb)` at line 208) → `WebMaterialRadioField`
  - `DropdownMenuConstructor.build` (`if (kIsWeb)` at line 288) → `WebMaterialDropdownField`
  - `InputFieldConstructor.build` (`if (kIsWeb)` at line 367) → `WebMaterialInputField`

**Key requirements:**
- Reuse `DescriptionBlockKind`/`DescriptionBlock`/`DescriptionSpan` from `description_wrapper_driver.dart` and support link hover/click cleanly on web.
- Keep all `WidgetFactoryLayout` metrics, `priceImages`, `fieldDescription`, and input/selection callbacks identical.
- **Final end-to-end verification after Step 22:**
  - Verify zero remaining `// TODO(platform-ui): Material Web UI` comments across `lib/`.
  - Run `dart format <changed_files>`, `flutter analyze`, `flutter build web`, and `flutter build apk --debug` (Android regression check).
### DONE