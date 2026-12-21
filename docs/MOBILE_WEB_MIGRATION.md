# CrabPay Mobile Web UI Migration Guide & Global Plan

> **Audience:** AI coding agents and engineers adapting CrabPay's Material UI for **Mobile Web** (iOS Safari, Android Chrome, and responsive desktop browsers).
> **Scope:** `web/`, `lib/core/` (web bootstrap, routing, graphics, payments), `lib/views/custom_ui_elements/`, and all 49 `material_*.dart` files under `lib/views/`.
> **Out of scope:** `ios/`, `linux/`, `macos/`, `windows/`, `build/`, and desktop-only multi-column redesigns. Android native behavior must keep working without regressions.

---

## 1. How to Use This Document in Future Sessions

1. **Read this file first** before editing any UI file for web conversion.
2. **Work in Phase order (Phase 0 → Phase 9)** so shared foundations (layout, routing, blur defaults, dialogs, input factory) are fixed before individual screens.
3. **Pick 1 phase or 3–5 related files per session.** Before editing any file, read the exact `material_*.dart` file, its paired `*_driver.dart`, and its layout cubit (`*_layout*` / `*_cubit.dart`).
4. **Follow the Single-Source Rule (Section 2).** Do not clone all 49 Material files into separate `web_material_*.dart` copies unless a screen's interaction model fundamentally diverges from Android.
5. **Apply the Per-File Definition of Done (Section 6)** to every file you touch.
6. **Check off completed files** in the Phase Checklist (Section 5) and add brief notes if any architecture decision changes.
7. **Verify every batch:**
   - `flutter analyze` (0 errors, 0 new warnings)
   - `dart format <changed_files>` (`page_width: 128`, `trailing_commas: preserve`)
   - `flutter gen-l10n` (whenever `lib/l10n/app_en.arb` + `app_ru.arb` are updated)
   - `flutter build web` (and `flutter build apk --debug` after cross-platform changes)

---

## 2. Architecture & Conversion Strategy

### Current Codebase Structure (Verified)
- **Driver / View split:** Every feature separates side effects, blocs, navigation, and cubits (`<feature>/driver/<feature>_driver.dart`) from pure Material UI (`<feature>/view/material/material_<feature>.dart`).
- **Existing `kIsWeb` stubs:** ~16 drivers plus `lib/main.dart` already branch on `if (kIsWeb) { // TODO(platform-ui): Material Web UI }`, but currently all branches return the identical Material widget.
- **No `dart:io` in views:** Good baseline — no `Platform.` or `dart:io` `File` imports block web compilation.
- **No admin views on current branch:** `AGENTS.md` mentions `admin_views`/`AdminBloc`, but no `*admin*` files currently exist under `lib/`.
- **Markdown parser:** `pubspec.yaml` does not use `flutter_markdown` / `flutter_markdown_latex`; product descriptions use a custom parser in `lib/views/custom_ui_elements/widgets/drivers/description_wrapper_driver.dart`.

### Strategy: Web-First Shared Material + Targeted `kIsWeb` Overrides
- **Default rule:** Fix layout bugs, 320px overflows, >=16px input fonts, `AutofillGroup`, `InkWell`/hover/focus/semantics, `SelectableText`, `SnackBar` feedback, and safe-area handling **directly inside existing `material_*.dart` files**. Both Android and Mobile Web benefit without duplicating 49 files.
- **Branch on `kIsWeb` (or a small helper in `ui_utilities.dart`, e.g. `isWebPlatform` / `isMobileWebViewport`) ONLY when Mobile Web conflicts with native Android:**
  1. **Default blur graphics (`GlobalGraphicBloc`):** Off by default on web (`highGraphics: false`), using `FrostedContainer`'s existing blur-free mimic mode.
  2. **Pull-to-refresh (`RefreshIndicator`):** Disable or guard pull-to-refresh where it clashes with browser native pull-to-refresh, and expose a visible refresh/retry action (especially for non-touch / mouse users).
  3. **Edge-swipe & full-screen drag gestures:**
     - `MainScreen` horizontal `PageView` tab swipe (conflicts with iOS Safari edge-swipe Back and pollutes browser history).
     - `ProductView` full-screen vertical drag `GestureDetector` (breaks scroll chaining, mouse wheel, and trackpad).
  4. **Browser Back / URL / Deep links:** Route fallbacks, path URL strategy, and refresh-safe data loading.
  5. **External payment redirects:** Web popup-blocker handling and return-to-tab state sync.

---

## 3. Global Mobile-Web UX Audit (Root Causes & Target Standards)

### Category A — Web Shell, Viewport, Safe Areas & Dynamic Browser Toolbars
**Findings:**
- `web/index.html` has no explicit viewport meta (`viewport-fit=cover` omitted), no `<html lang>`, no `theme-color`, no CSS `overscroll-behavior`, and no HTML loading shell (blank screen while `flutter_bootstrap.js` loads). `apple-mobile-web-app-status-bar-style` is `black`.
- `web/manifest.json` uses Flutter template defaults (`#0175C2` blue `theme_color`/`background_color`, default template icons, `orientation: "portrait-primary"` which locks installed PWAs to portrait).
- `lib/core/set_up/app_bootstrap.dart` awaits `Supabase.initialize` and `AppLocalStorage.init` without `try/catch` (network/config errors produce a blank screen).
- `lib/views/app/view/material/material_crabpay_app.dart`:
  - Wraps the entire `MaterialApp` in `SafeArea(top: false, bottom: false)` (only consumes left/right, relies entirely on `AppLayoutCubit` for top/bottom).
  - Hardcodes `title: 'CrabPay Demo'` (mismatches HTML `<title>CrabPay</title>`), sets no `scrollBehavior`, and sets no `themeMode`.
  - Creates `final overlayKey = GlobalKey<OverlayState>()` **inside `build()`** and wraps `Navigator` in a manual nested `Overlay` (lines 16, 41–44) — recreated on every rebuild, risky for dialogs/tooltips/dropdowns/scrollbars.
- `lib/views/main_screen/view/material/material_main_screen_view.dart` sets `extendBody: true` + `extendBodyBehindAppBar: true`. On iOS Safari and Android Chrome, dynamic bottom/top browser bars change viewport height (`dvh`) while `view.viewPadding` stays `0`, causing floating bars and `Positioned(bottom: ...)` CTAs (such as Cart's buy panel) to collide with browser chrome or jump during scroll.
- `AppLayoutCubit` (`app_layout_cubit.dart:84–96`) reads only `view.viewPadding.top/bottom` and ignores left/right landscape notch insets and keyboard `viewInsets`.

**Target Standard:**
- Configure `web/index.html` with `viewport-fit=cover`, brand `theme-color`, `overscroll-behavior-y: contain` (prevent accidental browser pull-to-refresh bounce), and a lightweight CSS loading shell removed on first Flutter frame.
- Update `web/manifest.json` with CrabPay brand colors, icons, and `"orientation": "any"` (or omit lock).
- Wrap `AppBootstrap.init()` with error recovery UI so startup failures never blank-screen.
- Fix `MaterialCrabPayApp`: move `overlayKey` out of `build()` (or eliminate manual nested `Overlay`), add a custom `AppScrollBehavior` (touch + mouse + trackpad drag where appropriate), and use localized `onGenerateTitle`.
- Ensure floating bottom bars and sticky CTAs respect `MediaQuery.viewPaddingOf(context)` + `MediaQuery.viewInsetsOf(context)` and never rely on hardcoded bottom offsets that ignore keyboard or browser bars.

---

### Category B — Routing, Deep Linking, Browser Back & Refresh Safety
**Findings:**
- **Hash URLs by default:** `flutter_web_plugins` / `usePathUrlStrategy()` is not configured (`/#/home`).
- **Missing `/` route & `errorBuilder`:** `AppRoutes.root('/')` is declared (`app_routes.dart`) but never registered in `app_router.dart`; visiting `/` or any invalid URL shows GoRouter's raw error screen.
- **No `redirect` / auth guard:** Direct navigation to `/orders_view` or sheets runs without guarding auth/bootstrap state.
- **State lost on browser refresh / shared link:**
  - `/card_view/:productId/:tag` (`product_view_driver.dart:55–68`): looks up product in `DatabaseBloc.state.products` inside `initState`; if products haven't loaded yet (e.g., hard refresh or shared product link), it immediately redirects `context.go('/home')`.
  - `/store/category/:tag` (`store_category_driver.dart:30–33`): snapshots `DatabaseBloc` products once in `initState`; refresh before DB load renders a permanently empty screen.
  - `/support/thread` (`main_screen_routes.dart:93–95`, `support_threads_driver.dart:60`): no `:threadId` in the URL path; thread title is passed only via `state.extra` and the active thread depends on in-memory `ChatBloc` state. Refreshing loses both the title and selected thread.
  - Sheet routes (`/profileSheet`, `/settingsSheet`, `/itemsOnPaymentSheet` in `main_screen_routes.dart`) use `BottomSheetPage` (`ModalBottomSheetRoute`, `useSafeArea: false`) at top level. Refreshing on a sheet URL opens a standalone sheet with empty navigation history (`context.pop()` can fail or leave a dead screen).
- **Browser Back & history issues:**
  - `MainScreenDriver` (`main_screen_driver.dart:68–88`) calls `navigationShell.goBranch(index)` on every horizontal `PageView` swipe, flooding browser history with tab switches.
  - `LoginViewDriver` (`login_view_driver.dart:59–61, 90–100`) has a **double-navigation race**: `onValid` calls `context.pop()` immediately after dispatching login, and `AuthStateLoggedIn` listener also calls `context.push('/home')` — pushing a duplicate shell and allowing browser Back to return to login.
  - `StoreCategoryDriver._popToStore` (`store_category_driver.dart:55–62`) calls `context.pop()` without checking `canPop()` (dead-end on direct deep link).
  - `PasswordForgotViewDriver` (`password_forgot_view_driver.dart:70–74`) only pops if `canPop` — dead-end on direct deep link.
  - `PopScope(canPop: false)` in 4 drivers can behave inconsistently with browser Back unless paired with clean `canPop() ? pop() : go(fallback)` logic.

**Target Standard:**
- Enable `usePathUrlStrategy()` (verify hosting SPA fallback rewrites `/* -> /index.html`; otherwise document hash fallback clearly).
- Register `/` redirect → `/home` and add a clean localized `errorBuilder` with a "Go Home" CTA.
- Make **every route refresh-safe**:
  - `ProductViewDriver` and `StoreCategoryDriver` must reactively watch `DatabaseBloc` (show loading shimmer while products load; show localized "Not found" + Home button only after load completes).
  - Change support thread route to `/support/thread/:threadId` and resolve title/messages from `ChatBloc` / backend if `extra` is null.
  - For sheet routes opened directly (when `!context.canPop()`), redirect to their parent route or render with a clean fallback `context.go(AppRoutes.home.path)` on close.
  - Fix login success flow to use a single `context.go(AppRoutes.home.path)` after auth succeeds (remove premature `pop()` + duplicate `push()`).
  - Guard all back actions with `context.canPop() ? context.pop() : context.go(fallbackRoute)`.

---

### Category C — Touch, Scroll, Pull-to-Refresh & Gesture Conflicts
**Findings:**
- **`RefreshIndicator` conflicts with mobile browsers:** Used in `material_home_page_view.dart:18`, `material_cart_page_view.dart:37`, and `material_store_page.dart:37` (the store page's `CustomScrollView` also lacks `AlwaysScrollableScrollPhysics`). On Chrome Android / iOS Safari, overscrolling triggers browser reload or double pull-to-refresh. Desktop web users have no visible refresh button.
- **Horizontal `PageView` tab swipe:** `material_main_screen_view.dart:58` uses `CustomFasterPageScrollPhysics` (`custom_faster_page_scroll_physics.dart:15–17`), which multiplies drag offset by **3×**. On mobile web this causes accidental tab switches, fights horizontal product carousels, and conflicts with iOS Safari's left-edge swipe-back gesture.
- **Orders `PageView` (`material_orders_view.dart:74`):** Mouse drag does not swipe `PageView` on web by default, and tab headers (`material_custom_orders_view_page_bar.dart:111–155`) use raw `GestureDetector` with no hover/focus/semantics.
- **Product view full-screen vertical drag (`material_product_view_ground.dart:248–253`):** Wraps the entire page stack in `GestureDetector(onVerticalDragStart/Update/End)` with `HitTestBehavior.translucent` and relies on `OverscrollNotification` handoffs (`product_view_driver.dart:277–311`) while inner `SingleChildScrollView` toggles `NeverScrollableScrollPhysics` (`material_product_description_layer.dart:110–114`). On mobile web touch/trackpad/mouse-wheel this hijacks scrolling, prevents smooth scrolling between description/buy layers, and leaves the decorative drag handle non-interactive when users grab it directly.
- **Raw `GestureDetector` instead of `InkWell` / `Semantics` / `MouseRegion`:** Used across nav bar items (`material_app_nav_bar.dart:163`), order cards (`material_order_card.dart:28`), collapsed search bars (`material_store_search_bar_view.dart:94`, `material_search_orders_page_search_bar.dart:28`), product image cards (`material_product_card_image_only.dart:31`), store category headers (`material_store_page.dart:97`), product layer headers (`material_product_buy_layer.dart:79`, `material_product_description_layer.dart:64`), and orders page bar tabs (`material_custom_orders_view_page_bar.dart:111`). Missing hover cursors, keyboard focus/activation, ripples, and accessibility labels.

**Target Standard:**
- On `kIsWeb`, disable swipe-to-change-tabs on `MainScreen`'s `PageView` (`NeverScrollableScrollPhysics` on web; switch tabs cleanly via bottom nav bar + URL) so iOS Safari edge-swipe Back works naturally and browser history stays clean.
- On `kIsWeb`, pair `overscroll-behavior-y: contain` in HTML with either web-safe refresh buttons/app-bar action or guarded `RefreshIndicator` (always with `AlwaysScrollableScrollPhysics` when enabled).
- Rework `ProductView` interaction on mobile web (Phase 5) so scrolling works natively with touch, trackpad, and wheel, with explicit tappable layer tabs/headers or clean `DraggableScrollableSheet`/scrollable layout instead of a full-screen translucent vertical `GestureDetector`.
- Replace interactive `GestureDetector`s with `InkWell` / `Material` + `Semantics(button: true, label: ...)` (and `Focus` / `MouseRegion` cursor where needed), keeping >=48×48dp tap targets everywhere.

---

### Category D — Virtual Keyboard, Forms, Autofill & iOS Safari Auto-Zoom
**Findings:**
- **iOS Safari auto-zoom on `<16px` inputs (CRITICAL):**
  - `AppLayoutConfig` computes `mediumFontSize = width * 0.036` (~11.5px at 320px, ~14.0px at 390px).
  - `TextField`s in `material_login_view.dart`, `material_register_view.dart`, `material_password_forgot_view.dart`, `material_support_page_view.dart`, `material_widget_factory.dart:435`, and `generic_dialog_text_input.dart` either omit `style` (default ~14px) or use layout-scaled font sizes `<16px`. On iOS Safari, focusing any input with `<16px` font triggers jarring viewport auto-zoom that sticks after keyboard dismissal.
- **Zero `AutofillGroup` / `autofillHints` anywhere in the codebase:** Mobile-web password managers (iCloud Keychain, Chrome Password Manager, 1Password) cannot reliably autofill email, password, or new password on login/register/reset screens.
- **`DropdownMenu` pops up the mobile keyboard (`material_widget_factory.dart:290`):** Flutter's `DropdownMenu<String>` defaults to `requestFocusOnTap: true` on web/desktop, making tapping a select dropdown open the soft keyboard. It also lacks `textStyle` >= 16px and max-height bounds for short screens.
- **Missing `textInputAction` / `onSubmitted` / inline validation:**
  - Login, register, and password-forgot inputs don't wire `TextInputAction.next` → focus next field or `TextInputAction.done` → submit.
  - Support chat (`material_support_page_view.dart:156`) has no submit-on-Enter or send action, and lacks `Tooltip`/semantics on send and scroll-down buttons.
  - Auth forms show validation errors only by changing border color (no inline `errorText`), and contain bugs: `material_login_view.dart:101,107` uses `emailError` for the password field border; `register_view_driver.dart:105` passes `emailError` as `passwordError`; `material_register_view.dart:114` never disables the register button while `isSubmitting`.
- **Keyboard inset bugs on mobile web:**
  - `material_cart_page_view.dart:154` uses `Positioned(bottom: layout.buyPanelBottomOffset)` without `viewInsets` or `SafeArea`.
  - `material_support_page_view.dart:114–146`: when the keyboard lifts the input bar, `messagesListPadding` does not increase (hiding the newest messages behind the input bar), the scroll-down FAB (`downArrowBottomOffset`) does not lift with the keyboard, and `bodyLift` math double-subtracts `bottomPadding` when `keyboardInset` overlaps nav bar height.
  - `material_product_view_ground.dart:81` sets `resizeToAvoidBottomInset: false` and relies on manual `keyboardInset` propagation (`product_view_driver.dart:100–106`), which must be verified against mobile-web visual viewport resize.
  - `material_store_category_view.dart` hides the back button when keyboard is visible, but does not pad the scroll view for `viewInsets.bottom`.

**Target Standard:**
- **Every editable `TextField`/`TextFormField`/`DropdownMenu` must have an effective `fontSize >= 16.0`** (enforce globally in `material_app_theme.dart` `inputDecorationTheme` / `textTheme.bodyLarge` AND explicitly on every input widget).
- Wrap all auth forms in `AutofillGroup`, add `autofillHints` (`AutofillHints.email`, `AutofillHints.password`, `AutofillHints.newPassword`), set `keyboardType`, `autocorrect: false` on emails, `textInputAction` (`next` / `done`), `onSubmitted`, inline localized `errorText`, password visibility toggle, and `TextInput.finishAutofillContext()` on submit.
- Set `requestFocusOnTap: false` (unless search/filter is intentionally enabled) and `menuHeight` cap on `DropdownMenu` in `material_widget_factory.dart`.
- Always account for `MediaQuery.viewInsetsOf(context).bottom` in bottom-docked inputs, chat lists, FABs, and dialogs.

---

### Category E — Responsive Layout (320px–430px), Typography & Dialog/Sheet Sizing
**Findings:**
- **Proportional font scaling breaks at 320px & ignores system text scaling:** `AppLayoutConfig` (`app_layout_config.dart:44–60`) clamps width to `320..600` and scales all fonts linearly from width (`tiny 0.026` → 8.3px, `small 0.031` → 9.9px, `medium 0.036` → 11.5px at 320px). Explicit pixel font sizes also ignore user accessibility text scaling (`MediaQuery.textScalerOf`).
- **Narrow-viewport (320px) & long-Russian-string overflow hotspots:**
  - `material_main_screen_custom_app_bar.dart:105–118`: offline `Row` (spinner + text) inside `Expanded` with 3 action icons can overflow horizontally at 320px.
  - `material_store_search_bar_view.dart:145–151` + `material_store_category_view.dart:90–94`: expanded search bar width (`width - 2*edgePadding`) inside a parent with extra `left` padding can overflow horizontally by one edge padding at 320px; collapsed search bar overlaps the first product row in category view.
  - `material_product_buy_layer.dart:282–393, 402–449`: add-to-cart `Text` has no `maxLines`/`overflow` (risks overflow in Russian at 320px when cart pill is shown); price display uses `TextOverflow.clip` inside fixed `priceDisplayWidth`.
  - `material_profile_sheet.dart:33–78` & `material_settings_sheet.dart`: no scroll wrapper (overflows vertically on short landscape/mobile screens or large text scale); `user.email` has no `maxLines`/`overflow` and non-flexible Sign Out button can crush/overflow the Row at 320px.
  - `material_order_card.dart:117–165` & `material_order_details.dart:171–196`: 3-column stats `Row` lacks `maxLines`/ellipsis on labels.
  - `material_orders_on_payment_sheet.dart:20–24, 157–187, 211–285`:
    - `Dialog` default horizontal inset (40px each side → 240px max at 320px) conflicts with child `margin: dialogOuterMargin` + fixed `width: dialogWidth` (~288px) → **guaranteed overflow at 320px**.
    - Header `Row`/`Column` lacks `Expanded` around date text; stats `Row` lacks `Flexible`/wrap.
    - Delete button uses `minimumSize: Size(actionButtonFontSize, actionButtonFontSize)` (~13–16px) — far below 48px minimum tap target.
  - `material_order_details.dart:18–58`: `showDialog` with fixed `maxWidth`/`maxHeight`, no `insetPadding` override, fixed non-scrolling header card — cramped/overflows on short mobile-web viewports.
  - `custom_syncfusion_date_range_dialog.dart:34–41`: `SfDateRangePicker` inside fixed `datePickerHeight = width * 0.92` can cramp/overflow at 320px; uses `context.pop()` instead of `Navigator.of(context).pop()`.
  - `generic_dialog.dart:31`: fixed `SizedBox(width: 100.0)` action buttons clip long localized labels.
  - `material_support_threads_view.dart:172–191`: empty-state `ElevatedButton.icon` uses large `titleFontSize` without `maxLines`/ellipsis.

**Target Standard:**
- Set **minimum readable font floors** in `AppLayoutConfig` / `AppLayoutState` (e.g., caption ≥ 12px, body ≥ 14px, inputs ≥ 16px) so 320px phones never render 9–11px text.
- On mobile web (`width < 600`), prefer **full-width scrollable bottom sheets or `insetPadding: EdgeInsets.all(16)` scrollable dialogs** (`SingleChildScrollView` / `ConstrainedBox` relative to `MediaQuery.sizeOf(context)` minus `viewInsets`).
- Protect every horizontal `Row` containing localized text with `Expanded`/`Flexible` + `maxLines` + `TextOverflow.ellipsis` (or `Wrap` for dense rows).
- Enforce `>= 48×48dp` interactive targets on all buttons, icons, tabs, and nav items.

---

### Category F — Feedback, Text Selection, Clipboard & Localization
**Findings:**
- **`fluttertoast` breaks or degrades badly on web:** Used across `main_screen_driver.dart`, `product_view_driver.dart`, `cart_page_driver.dart`, `login_view_driver.dart`, `register_view_driver.dart`, `support_*_driver.dart`. It bypasses Material theming, overlaps browser/bottom bars, or fails silently depending on browser environment.
- **Hardcoded English strings:** Found in toasts (`'youMustRegisterToBuy'`, `'Invalid email or password'`, `'Registration failed: ...'`), `material_main_screen_custom_app_bar.dart` (`'🦀 Crab Pay'`), `on_password_forgot.dart` (`'OK'`), `material_store_page.dart:92` (hardcoded `'Mobile Game'`/`'Service'` category tags), `material_cart_page_view.dart:179` (raw `'$totalPrice'` without currency formatting), and `ui_utilities.dart` (`₽`).
- **No `SelectableText` or `Clipboard` copy actions anywhere:** Users on mobile web cannot long-press/select or tap-to-copy order IDs, payment IDs, purchase credentials/codes in `material_order_details.dart`, support messages, or account emails.

**Target Standard:**
- Replace all `Fluttertoast.showToast(...)` calls with a single themed helper (`showAppFeedback(context, message, {isError})`) built on `ScaffoldMessenger.of(context).showSnackBar(...)` with floating behavior positioned above the bottom nav bar/keyboard.
- Move every user-facing hardcoded string into **both** `lib/l10n/app_en.arb` and `lib/l10n/app_ru.arb` and run `flutter gen-l10n`.
- Use `SelectableText` (or `SelectionArea`) plus an explicit copy-to-clipboard `IconButton` (with `Clipboard.setData` + snackbar confirmation) for order IDs, payment IDs, account email, and delivered purchase data/codes.

---

### Category G — Performance, Media, Blur & Payments on Mobile Web
**Findings:**
- **Live Gaussian `BackdropFilter` blur ON by default on web:** `GlobalGraphicBloc` (`lib/core/global_graphic_driver.dart:22`) initializes with `highGraphics: true`, so every `FrostedContainer` runs `ui.ImageFilter.blur(sigma: 8.0)` on mobile web browsers (major FPS drop on iOS Safari and mid-range Android Chrome), even though `FrostedContainer` (`frosted_container.dart:73–108`) **already implements a crisp blur-free mimic mode** (`lowGraphicsAlpha: 0.95` + subtle sheen).
- **`CachedNetworkImage` & CORS:** Used in 10 places. On web it relies on browser HTTP caching and requires proper CORS headers on Supabase Storage buckets (especially under CanvasKit/SkWasm). Needs graceful fallback/retry and consistent aspect ratios to prevent layout shifts (CLS).
- **`Hero` animations:** Used across product cards, store page, category view, product view, and support banner. Check potential duplicate Hero tag collision in `material_store_page.dart:173, 178` (`Hero(tag: subTag)` vs product card tags). On web with slow image loads, Hero flights can flash empty if placeholders aren't matched.
- **External payment flow (`lib/core/backend/pyament_services/payment_bloc/payment_bloc.dart:24–52`):**
  - Calls `launchUrl(url, mode: LaunchMode.externalApplication)`. On mobile web (especially iOS Safari), calling `launchUrl` asynchronously **after an `await` network call** is frequently blocked by the browser's popup blocker!
  - Uses unhandled `rethrow` inside Bloc event handlers (`:36, :52`).
  - No explicit "Open Payment Page" fallback CTA / copy-link button when a popup is blocked, and no automatic status refresh when the user returns to the tab (`WidgetsBindingObserver.didChangeAppLifecycleState` / web visibility change).

**Target Standard:**
- Default `GlobalGraphicBloc` to `highGraphics: !kIsWeb` (users can still toggle it in Settings if desired).
- Verify Supabase Storage CORS headers for web builds; keep shimmer placeholders sized to exact aspect ratios to avoid CLS; audit/deduplicate Hero tags and keep `MediaQuery.disableAnimationsOf(context)` respected.
- Make checkout/payment web-resilient: catch errors instead of raw `rethrow`, show an explicit in-UI "Proceed to Payment" link/button + copy-link fallback if `launchUrl` returns `false` or popup is blocked, and re-check payment/order status when the tab regains focus.

---

### Category H — Pre-Existing Bugs to Fix During Conversion
Fix these verified bugs as their respective phases are executed:
1. `material_searched_orders_page.dart:69–71`: `SizedBox.shrink(child: ...)` makes both the loading spinner and `yourSearchedOrders` status completely invisible.
2. `material_searched_orders_page.dart:43–46`: when `crabOrders.isEmpty`, renders `MaterialSkeletonOrderPlaceHolder` forever (no empty-results state).
3. `material_orders_on_payment_sheet.dart:139, 239, 247`: `order.paymentId.substring(0, 7)` crashes if `paymentId.length < 7`.
4. `material_orders_on_payment_sheet.dart:321–323` & `material_cart_page_view.dart:122–124`: `products.firstWhere(...)` throws if a referenced product is missing/deleted.
5. `material_login_view.dart:101, 107`: password border checks `emailError` instead of `passwordError`.
6. `register_view_driver.dart:50–63, 105`: listener fires failure toast on initial `AuthStateLoggedOut`; passes `emailError` as `passwordError`; `material_register_view.dart:114` doesn't disable submit while `isSubmitting`.
7. `password_forgot_view_driver.dart:45–48`: empty listener gives no user confirmation after reset email is requested.
8. `generic_dialog_text_input.dart:16–60`: creates a `TextEditingController` inside a function and never disposes it; allows empty submission.
9. `material_product_view_appbar.dart:92–98`: hardcoded `Colors.red` (use `context.appColorScheme`) and 36px `CircularProgressIndicator` crammed inside 24px `IconButton`.
10. `material_custom_orders_view_page_bar.dart:33–74`: post-frame `setState` lacks `mounted` check and stale-positions on viewport resize/orientation change.
11. `material_cart_page_view.dart:179–180`: raw `'$totalPrice'` instead of `formatRubPrice(...)`.

---

## 4. Phased Global Conversion Plan

| Phase | Goal | Key Files / Scope |
|---|---|---|
| **Phase 0** | Web platform shell, viewport, blur default, theme, layout floors, scroll behavior & feedback helper | `web/index.html`, `web/manifest.json`, `lib/main.dart`, `app_bootstrap.dart`, `global_graphic_driver.dart`, `material_crabpay_app.dart`, `material_app_theme.dart`, `app_layout_config.dart`, `app_layout_cubit.dart`, `ui_utilities.dart` |
| **Phase 1** | Path URLs, refresh-safe deep links, `/` & error route, sheet route fallbacks, browser Back hygiene | `lib/core/app_routes/*`, `material_bottom_sheet_page_gorouter_interface.dart`, `app_expanding_circle_transition.dart`, `PopScope` drivers |
| **Phase 2** | Shared custom UI widgets, dialogs & dynamic form factory (`>=16px` inputs, dropdown keyboard fix, hover/semantics) | `lib/views/custom_ui_elements/dialogs/*`, `lib/views/custom_ui_elements/widgets/material_widgets/*`, `description_wrapper_driver.dart`, `product_card_driver.dart` |
| **Phase 3** | App shell, top bar, bottom nav bar & profile/settings sheets | `material_main_screen_view.dart`, `material_main_screen_custom_app_bar.dart`, `material_app_nav_bar.dart`, `main_screen_driver.dart`, `material_profile_sheet.dart`, `material_settings_sheet.dart` |
| **Phase 4** | Storefront: Home, Store catalog, Category view & Store search | `material_home_page_*`, `material_store_page.dart`, `material_store_category_view.dart`, `material_store_search_bar_view.dart` + drivers |
| **Phase 5** | Product details (rework full-screen vertical drag sheet for mobile web scroll/wheel/keyboard) | `material_product_view_ground.dart`, `material_product_buy_layer.dart`, `material_product_description_layer.dart`, `material_product_view_appbar.dart`, `product_view_driver.dart` |
| **Phase 6** | Cart, pending-orders payment dialog & web payment redirect/popup-blocker resilience | `material_cart_page_view.dart`, `material_orders_on_payment_sheet.dart`, `payment_bloc.dart` + drivers |
| **Phase 7** | Auth flows (AutofillGroup, >=16px inputs, inline errors, submit guards, navigation race fixes) | `material_login_view.dart`, `material_register_view.dart`, `material_password_forgot_view.dart` + drivers |
| **Phase 8** | Orders history, order details, date picker & Support threads/chat | `orders_view/view/material/*`, `custom_syncfusion_date_range_dialog.dart`, `material_support_threads_view.dart`, `material_support_page_view.dart`, `support_banner_hero.dart` + drivers |
| **Phase 9** | End-to-end Mobile Web QA (320px/375px/430px/768px, Safari/Chrome, keyboard, refresh, back, build checks) | Full app verification + remove dead `TODO(platform-ui)` comments where resolved |

---

## 5. Complete File-by-File Conversion Checklist (All 49 `material_*.dart` + Key Supporting Files)

### Phase 0 — Web Shell, App Root, Theme, Layout & Graphics
- [x] `web/index.html` — Add `viewport-fit=cover`, `<html lang>`, brand `theme-color`, `apple-mobile-web-app-status-bar-style=black-translucent`, CSS `overscroll-behavior-y: contain`, and initial HTML splash/loader.
- [x] `web/manifest.json` — Replace Flutter blue `#0175C2` with CrabPay brand colors, remove `"portrait-primary"` lock (name/icons already CrabPay).
- [x] `lib/core/set_up/app_bootstrap.dart` + `lib/core/local_storage/local_storage.dart` + `get_it.dart` — Retry-safe startup guards for `Supabase.initialize` / `AppLocalStorage.init` / `setupDependencies` (idempotent reset on partial failure); skip native-only `SystemChrome` calls on `kIsWeb`.
- [x] `lib/core/set_up/web_url_strategy*.dart` + `pubspec.yaml` — Conditional web path URL strategy via `dart.library.js_interop` (JS + Wasm) with `flutter_web_plugins`.
- [x] `lib/views/app/view/material/material_startup_error_app.dart` — Localized startup error + retry screen with `MaterialUiCompatibilityBridge`, constrained width, 48px target, and safe retry error handling.
- [x] `lib/core/global_graphic_driver.dart` — Default `highGraphics: !kIsWeb` so mobile web starts in smooth blur-free mimic mode.
- [x] `lib/views/app/view/material/material_crabpay_app.dart` — Remove `GlobalKey<OverlayState>` created in `build()` and manual `Overlay`; add `AppWebScrollBehavior`; use localized `onGenerateTitle`; wire `ScaffoldMessenger` key for web-safe snackbars; keep root `SafeArea` as single left/right safe-area owner.
- [x] `lib/views/app/view/material/material_app_theme.dart` — Set baseline `textTheme` / `inputDecorationTheme` ensuring inputs default to `>=16px`, add `textSelectionTheme` and `scrollbarTheme` (hover/drag thumb states).
- [x] `lib/views/custom_ui_elements/utilities/app_layout_engine/app_layout_config.dart`, `app_layout_state.dart`, `app_layout_cubit.dart` — Enforce minimum readable font floors (no 9–11px text at 320px) and carry left/right raw safe-area insets in state (root `SafeArea` owns horizontal insets; safe-padding getters do not double-add).
- [x] `lib/views/custom_ui_elements/utilities/ui_utilities.dart` — Add shared `showAppFeedback` (`SnackBar`, max-width on desktop, no double bottom inset) for Phase 2–8 `Fluttertoast` call-site migration, `AppWebScrollBehavior`, and `isMobileWebViewport` helper.
- [x] `lib/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart` (and `frosted_container.dart` / `frosted_effect_config.dart`) — Reviewed mimic mode (`lowGraphicsAlpha: 0.95` + subtle sheen) for light/dark readability; no code change needed. Runtime visual check remains in Phase 9.
- [x] `lib/l10n/app_en.arb` + `app_ru.arb` + generated l10n — Added Phase 0 shared keys and regenerated localizations (`flutter gen-l10n`).

### Phase 1 — Routing, Deep Links & Browser History
- [x] `lib/core/app_routes/app_router.dart`, `app_routes.dart`, `material_route_error_view.dart` — Registered `/` → `/home`, added localized `errorBuilder` with Home CTA, changed `supportThread` to `thread/:threadId`. **Hosting note:** path URL strategy (from Phase 0) requires SPA fallback rewrite `/* -> /index.html`.
- [x] `lib/core/app_routes/main_screen_routes.dart` — Added cold-load redirects for sheet routes (`profileSheet`/`settingsSheet` → `/home`, `itemsOnPaymentSheet` → `/cart`); `supportThread` now receives guarded `threadId` + `threadTitle` (`extra is String`).
- [x] `lib/core/app_routes/auth_routes.dart` & `lib/views/custom_ui_elements/utilities/app_expanding_circle_transition.dart` — Guarded `state.extra` with `state.extra is Offset` before casting.
- [x] `lib/core/app_routes/other_routes.dart` — Route params verified; product data load/reactive wait on refresh is handled in Phase 5.
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_bottom_sheet_page_gorouter_interface.dart` & `app_sheet_page.dart` — Kept `useSafeArea: false` (sheet cubits own bottom safe padding), honored `backgroundColor`, constrained max width to 600.
- [x] `lib/core/app_routes/navigation_helpers.dart` + back/PopScope drivers — Added `safePopOrGo(context, fallback)` and applied to profile/payment sheets, login/register/password-forgot, orders, store category, and support thread so direct URLs/refresh never dead-end. Orders `PopScope` now flushes orders via shared handler.
- [x] `lib/core/backend/chat_service/*` + support drivers — Added `getThreadById` (retried), `ChatEventOpenThread` with in-flight guard, `/support/thread/:threadId` navigation, and auth-ready thread opening so support thread URLs reload/resubscribe. `threadTitle` via `extra` still falls back to localized title after refresh.

### Phase 2 — Shared Custom UI Elements & Dialogs
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_widget_factory.dart` — `>=16px` text on input/dropdown; `DropdownMenu` `requestFocusOnTap: false`, `menuHeight: 280`, `textStyle` 16; radio option ellipsis + `formatRubPrice` + null `_groupValue`; removed dead `pricing` map.
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_cart_item_widget.dart` + `cart_item_widget_cubit.dart` — Reactive tint cache + `didUpdateWidget` details refresh; safe text overflow; theme-token delete button with tooltip; delete target clamped `48..56`; image/corner radius fixes; selectable details.
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_chat_bubble.dart` + `chat_bubble_cubit.dart` — Fixed foreground contrast tokens, zero-padded timestamp, `SelectableText` message body, bounded horizontal padding.
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_description_wrapper.dart` (and `description_wrapper_driver.dart`) — Theme-colored underlined links, inline code surface, `SelectionArea`, link semantics, awaited `launchUrl` with error feedback.
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_language_switch.dart` — Effective 96px width (48px per half), localized per-side semantics, click cursor.
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_global_loading_screen.dart` — Pointer/focus blocked with `AbsorbPointer` + `ExcludeFocus`, localized progress semantics, removed noisy logs.
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_product_card.dart` — Floored readable fonts, two-line description height derived from font, `InkWell` retained.
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_product_card_small.dart` — Font floor, localized description selection, tint request moved out of build, standardized Hero tag.
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_product_card_horizontal.dart` — Font floors, aligned price padding, layout image padding, standardized Hero tag, tint request moved out of build.
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_product_card_image_only.dart` — Replaced raw `GestureDetector` with `Material` + `InkWell` + `Semantics` + click cursor.
- [x] `lib/views/custom_ui_elements/widgets/material_widgets/material_static_place_holder.dart`, `material_shimering_place_holder.dart`, `material_pulsing_place_holder.dart` — Reduced-motion fallback, fixed pulsing curve opacity bug, shimmer axis/duration/theme highlight fixes, `ExcludeSemantics` + `RepaintBoundary`.
- [x] `lib/views/custom_ui_elements/dialogs/generic_dialog.dart` — Flexible `TextButton`s (min 64×48), scrollable, 16px inset, `barrierDismissible`, `Navigator.pop`.
- [x] `lib/views/custom_ui_elements/dialogs/generic_dialog_text_input.dart` — Stateful dialog with disposed controller, `>=16px` font, `autofocus`, done action, inline non-empty validation.
- [x] `lib/views/custom_ui_elements/dialogs/on_unauth_buy_to_register.dart` — Localized title, `AutofillGroup`/hints, 16px inputs, password visibility toggle, scrollable intrinsic dialog, inline validation, loading guard, `showAppFeedback`.
- [x] `lib/views/custom_ui_elements/dialogs/on_password_forgot.dart`, `on_login_dialog.dart`, `on_regester_dialog.dart`, `on_database_item_delete_dialog.dart` — Localized `ok`, delete dialog non-dismissible.
- [x] `lib/l10n/app_en.arb` + `app_ru.arb` — Added Phase 2 keys (`registerToBuy`, `fieldCannotBeEmpty`, `deleteItem`, `languageRussian`, `languageEnglish`, `loading`, `couldNotOpenLink`, `showPassword`, `hidePassword`) and regenerated l10n.

- [x] Phase 2 polish — Deduped product-card Hero tags, moved global loader `ExcludeFocus` to cover child content, stopped reduced-motion placeholder controllers, made card descriptions flexible at 320px, moved cart details `SelectableText` outside `InkWell` + `formatRubPrice`, preserved visible `LanguageSwitch` width while keeping 48px hit areas, relaxed auth dialog `listenWhen`.

### Phase 3 — Main Shell, Navigation & Utility Sheets
- [x] `lib/views/main_screen/view/material/material_main_screen_view.dart` (+ `main_screen_driver.dart`) — Web uses `NeverScrollableScrollPhysics` on the tab `PageView`; replaced `Fluttertoast` with `showAppFeedback`; added web-only app-bar refresh action dispatching products/cart fetch.
- [x] `lib/views/main_screen/view/material/material_main_screen_custom_app_bar.dart` — Localized brand title, fixed offline row with sized spinner + `Flexible` ellipsis, added tooltips/semantics to all action icons, removed dead commented block.
- [x] `lib/views/main_screen/view/material/material_app_nav_bar.dart` — Replaced `GestureDetector` with `Tooltip` + `Semantics` + `InkWell` hover cursor, added localized labels and selected/active icons.
- [x] `lib/views/main_screen/_sub/profile_sheet/view/material/material_profile_sheet.dart` — Added max-height constraint, drag handle, `SingleChildScrollView`; email ellipsized/copyable with feedback; sign-out label trimmed and guarded against narrow overflow.
- [x] `lib/views/main_screen/_sub/settings_sheet/view/material/material_settings_sheet.dart` — Added max-height constraint, drag handle, `SingleChildScrollView`; merged/expanded switch semantics for accessibility.
- [x] `lib/l10n/app_en.arb` + `app_ru.arb` — Added `navHome`, `navStore`, `navCart`, `navSupport`, `settings`, `profile`, `crabPayBrand` and regenerated l10n.

### Phase 4 — Storefront (Home, Store, Category, Search)
- [ ] `lib/views/main_screen/_sub/store_pages/home_page/view/material/material_home_page_view.dart` — Guard `RefreshIndicator` on web + add accessible reload affordance on empty/error states.
- [ ] `lib/views/main_screen/_sub/store_pages/home_page/view/material/material_home_page_favorite_container.dart` — Verify empty-state wrapping at 320px + large text scale; ensure keyboard/focus traversal.
- [ ] `lib/views/main_screen/_sub/store_pages/home_page/view/material/material_home_page_featured_container.dart` — Guard `_FeaturedTopRow` fixed height against 1–2px rounding/text-scale overflow.
- [ ] `lib/views/main_screen/_sub/store_pages/store_page/view/material/material_store_page.dart` — Add `AlwaysScrollableScrollPhysics` (or web-safe refresh), replace raw `GestureDetector` (`:97`) with `InkWell` + semantics, decouple hardcoded `'Mobile Game'`/`'Service'` tags from display logic, audit Hero tag uniqueness (`:173, :178`), resolve horizontal carousel tap/drag ambiguity.
- [ ] `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/view/material_store_category_view.dart` (+ `store_category_driver.dart`) — Pad top of `CustomScrollView` to clear the floating search bar; pad bottom for `viewInsets.bottom`; make driver wait for `DatabaseBloc` on deep link/refresh; add `canPop` fallback in `_popToStore`.
- [ ] `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_page_search/view/material_store_search_bar_view.dart` — Replace collapsed `GestureDetector` (`:94`) with `InkWell`/button semantics/hover cursor; fix double-counted horizontal padding overflow at 320px (`:145–151`); add keys to `AnimatedSwitcher` children; enforce `>=16px` search input font; ellipsize suggestion titles; unfocus keyboard on submit.

### Phase 5 — Product Details
- [ ] `lib/views/main_screen/_sub/product_view/view/material/material_product_view_ground.dart` (+ `product_view_driver.dart`) — Fix deep-link/refresh race (wait for `DatabaseBloc` load instead of redirecting to `/home`); rework full-screen vertical `GestureDetector` (`:248`) on mobile web so touch scrolling, trackpad/wheel, and keyboard insets work smoothly without scroll hijacking; replace `Fluttertoast` calls with `showAppFeedback`.
- [ ] `lib/views/main_screen/_sub/product_view/view/material/material_product_buy_layer.dart` — Fix 320px overflow on add-to-cart button (`maxLines`/`ellipsis`); fix `priceDisplayWidth` clipping; add `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag` + `viewInsets.bottom` padding; make header tap/toggle keyboard-accessible with `InkWell` + semantics; clarify disabled vs enabled submit state.
- [ ] `lib/views/main_screen/_sub/product_view/view/material/material_product_description_layer.dart` — Make description scrolling work reliably without `NeverScrollableScrollPhysics` deadlock; bound long product titles cleanly; ensure header toggle is accessible (`InkWell` + semantics).
- [ ] `lib/views/main_screen/_sub/product_view/view/material/material_product_view_appbar.dart` — Replace hardcoded `Colors.red` (`:92–98`) with `context.appColorScheme`; constrain loading spinner size inside `IconButton`; verify `preferredSize` vs top scrim height; add tooltips/semantics.

### Phase 6 — Cart & Checkout / Payment
- [ ] `lib/views/main_screen/_sub/store_pages/cart_page/material_cart_page_view.dart` (+ `cart_page_driver.dart`) — Fix `products.firstWhere` crash (`:122–124`); format total price via `formatRubPrice` (`:179–180`); make sticky checkout panel respect `SafeArea` + `viewInsets.bottom` and clear dynamic mobile browser bars; guard `RefreshIndicator` on web; replace `Fluttertoast` + hardcoded strings.
- [ ] `lib/views/main_screen/_sub/store_pages/cart_page/_sub/orders_on_payment_sheet/view/material/material_orders_on_payment_sheet.dart` — Fix Dialog 320px width overflow (`insetPadding` vs `dialogWidth`); wrap header date & stats rows in `Expanded`/`Flexible`; increase delete button tap target from ~14px to `>=48px`; guard `paymentId.substring(0, 7)` and `products.firstWhere`; make payment ID selectable/copyable; wrap sheet in `SafeArea`.
- [ ] `lib/core/backend/pyament_services/payment_bloc/payment_bloc.dart` — Handle popup-blocked `launchUrl` on mobile web with an explicit in-UI button + copy-link fallback; remove raw `rethrow` inside Bloc handlers; refresh payment status when returning to the web tab.

### Phase 7 — Auth Views
- [ ] `lib/views/main_screen/_sub/auth_views/login_view/material_login_view.dart` (+ `login_view_driver.dart`) — Wrap in `AutofillGroup` + `autofillHints` (`email`, `password`), `>=16px` text style, `autocorrect: false`, `textInputAction` (`next`/`done`), `onSubmitted`, password visibility toggle, inline localized errors; fix `emailError` used for password border (`:101, :107`); fix login double-navigation race (`pop()` + `push('/home')`); replace `Fluttertoast` + hardcoded English strings.
- [ ] `lib/views/main_screen/_sub/auth_views/register_view/material_register_view.dart` (+ `register_view_driver.dart`) — Same autofill/`>=16px`/action/inline-error upgrades (`AutofillHints.newPassword`); disable button + show progress while `isSubmitting` (`:114`); fix `passwordError: emailError` typo (`:105`); fix listener firing failure toast on initial `AuthStateLoggedOut`; replace `Fluttertoast` + hardcoded strings.
- [ ] `lib/views/main_screen/_sub/auth_views/password_forgot_view/material_password_forgot_view.dart` (+ `password_forgot_view_driver.dart`) — Add `AutofillGroup` + `AutofillHints.email`, `>=16px` font, `textInputAction.done` + `onSubmitted`, inline validation, visible confirmation state on success (`:45–48`), and `canPop` fallback to `/login_view` on direct deep link.

### Phase 8 — Orders & Support Chat
- [ ] `lib/views/main_screen/_sub/orders_view/view/material/main_orders_view/material_orders_view.dart` (+ `orders_driver.dart`) — Ensure web tab switching works reliably with click/keyboard; add keys to `AnimatedCrossFade`; verify back fallback (`canPop ? pop : go('/home')`).
- [ ] `lib/views/main_screen/_sub/orders_view/view/material/main_orders_view/material_custom_orders_view_appbar.dart` — Add tooltips/semantics to back & search buttons; verify 320px layout.
- [ ] `lib/views/main_screen/_sub/orders_view/view/material/main_orders_view/material_custom_orders_view_page_bar.dart` — Replace `GestureDetector` tabs with `InkWell` + `Semantics(selected: ...)` + hover/focus; add `mounted` guard to post-frame `setState` and recompute indicator positions on viewport resize.
- [ ] `lib/views/main_screen/_sub/orders_view/view/material/delivery_pages/material_delivered_orders_page.dart` — Verify empty/error states, bottom safe-area clearance, and web reload affordance.
- [ ] `lib/views/main_screen/_sub/orders_view/view/material/delivery_pages/material_not_delivered_orders_page.dart` — Same as above.
- [ ] `lib/views/main_screen/_sub/orders_view/view/material/order_card/material_order_card.dart` — Replace raw `GestureDetector` (`:28`) with `InkWell` + hover/focus/semantics; add `maxLines`/ellipsis to 3-column stats row at 320px; make order ID readable/accessible.
- [ ] `lib/views/main_screen/_sub/orders_view/view/material/order_card/material_order_details.dart` — Make dialog responsive (`insetPadding: EdgeInsets.all(16)`, scrollable on short viewports / mobile web); add `maxLines`/ellipsis on stats row; make order ID, payment ID, and delivered credentials/codes `SelectableText` with tap-to-copy + snackbar feedback.
- [ ] `lib/views/main_screen/_sub/orders_view/view/material/search/material_search_orders_page_search_bar.dart` — Replace raw `GestureDetector` (`:28`) with `InkWell`/semantics/hover; enforce `>=16px` input font; add `textInputAction.search` + clear/unfocus behavior.
- [ ] `lib/views/main_screen/_sub/orders_view/view/material/search/material_searched_orders_page.dart` — Fix `SizedBox.shrink(child: ...)` bug (`:69–71`) so spinner and footer actually render; add a proper empty-results state instead of infinite skeleton shimmer (`:43–46`).
- [ ] `lib/views/main_screen/_sub/orders_view/view/material/material_skeleton_order_placeholder.dart` — Respect `disableAnimationsOf`, verify 320px proportions.
- [ ] `lib/views/main_screen/_sub/orders_view/view/material/search/custom_syncfusion_date_range_dialog.dart` — Make date picker height/width responsive via `LayoutBuilder`/`MediaQuery` so 320px mobile web doesn't clip; initialize `_selectedRange` from current filter; replace `context.pop()` with `Navigator.of(context).pop()`.
- [ ] `lib/views/main_screen/_sub/store_pages/support_page/view/material/material_support_threads_view.dart` (+ `support_threads_driver.dart`) — Fix empty-state button text overflow at 320px (`:172–191`); add unread count `Semantics`; navigate with `:threadId` in route path; replace `Fluttertoast`.
- [ ] `lib/views/main_screen/_sub/store_pages/support_page/thread_view/material_support_page_view.dart` (+ `support_page_driver.dart`) — Enforce `>=16px` input font; fix `bodyLift` keyboard math so `messagesListPadding` and the scroll-down FAB lift cleanly above the keyboard/input bar; add `onSubmitted` / Enter-to-send (Shift+Enter newline on desktop, Send action on mobile); add tooltips/semantics on send & scroll-down buttons; fix empty `Badge(isLabelVisible: true)` (`:123–131`); resolve thread by `:threadId` on refresh.
- [ ] `lib/views/main_screen/_sub/store_pages/support_page/view/material/support_banner_hero.dart` — Verify Hero transition & contrast on mobile web without live blur.

---

## 6. Per-File Definition of Done (Checklist for Future Sessions)

Before marking any file `[x]` above, confirm all applicable items:

1. **Narrow Viewport (320px–430px):** No `RenderFlex` overflow at 320px width, 568px height, or 1.5× text scale, in both **EN** and **RU** locales.
2. **Input Font Floor (`>=16px`):** Every `TextField` / `TextFormField` / `DropdownMenu` has effective `fontSize >= 16` to prevent iOS Safari auto-zoom.
3. **Keyboard & Safe Area:** Bottom bars, sticky CTAs, dialogs, and chat inputs respect `MediaQuery.viewPaddingOf(context)` and `MediaQuery.viewInsetsOf(context)`.
4. **Touch & Web Interaction:** Interactive elements use `InkWell`/Material buttons (not bare `GestureDetector`), have `>=48×48dp` targets, show pointer cursor on hover, and support keyboard focus.
5. **No Browser Gesture Clashes:** No unprotected pull-to-refresh or horizontal swipe that breaks iOS Safari Back or native scroll chaining.
6. **Refresh & Back Safe:** Screen renders gracefully on direct URL open/F5 refresh (loads data or shows Not Found) and Back never hits a dead end.
7. **Forms & Autofill:** Auth/form screens use `AutofillGroup`, `autofillHints`, `keyboardType`, `textInputAction`, `onSubmitted`, inline errors, and duplicate-submit guards.
8. **Selectable Key Data:** Order IDs, payment IDs, account emails, and delivered codes/data can be selected or copied with feedback.
9. **Web-Safe Feedback:** Zero `Fluttertoast` calls in touched code — use `ScaffoldMessenger` snackbar helper.
10. **Theme & L10n Hygiene:** Zero hardcoded colors (`Colors.red`, etc.) and zero new raw UI strings (add every key to both `app_en.arb` and `app_ru.arb` and run `flutter gen-l10n`).
11. **Performance:** No heavy live blur required for readability (`highGraphics: false` mimic mode looks clean); respect `MediaQuery.disableAnimationsOf(context)`.
12. **Verification:** `flutter analyze` passes with 0 errors/new warnings, `dart format` applied, and `flutter build web` succeeds.

---

## 7. Phase 9 — Final Mobile-Web QA Matrix

Test the built web app (`flutter build web` or `flutter run -d chrome`) against:
- **Viewports:** `320×568` (iPhone SE 1st gen / smallest target), `390×844` (iPhone 14), `430×932` (large phone), `844×390` (mobile landscape), `1280×800` (desktop centered column).
- **Browsers:** Real iOS Safari (address bar collapse/expand, focus input zoom test, left-edge swipe back, standalone PWA), real Android Chrome (pull-to-refresh, software keyboard inset resize, back button).
- **Flows:** Cold load at `/`, hard refresh on `/card_view/:id/:tag`, `/store/category/:tag`, `/support/thread/:id`, `/orders_view`, `/login_view`; password manager autofill on login/register; add to cart → checkout → payment tab open & return; search products & search orders with date range; RU + EN toggle; Light + Dark mode; Low + High graphics toggle.
