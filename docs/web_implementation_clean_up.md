# Mobile Web Implementation Cleanup Plan

## Goal

Clean up the remaining Mobile Web functional, runtime, routing, and UX gaps discovered after completing the 22 `web_material_*` UI steps, while keeping Android behavior 100% intact.

Scope: **Android + Mobile Web** (`AppLayoutConfig.maxWidth = 600.0`). Desktop web redesigns, iOS Cupertino UI, Admin UI, `ios/`, `linux/`, `macos/`, `windows/`, and `build/` are out of scope.

---

## Critical Rules (Must Never Be Violated)

1. **No automated tests:** Do **not** write, generate, or add unit/widget/integration test files. Verification is strictly `dart format`, `flutter analyze`, `flutter build web`, and `flutter build apk --debug`.
2. **Do not move or rename existing files/folders:** Leave existing folder layout inconsistencies (such as `auth_views/*/view/web_material_*.dart`) untouched.
3. **No popups on web:** Never introduce modal dialogs or popups for web flows (payment, password recovery, errors, etc.). UI must either be inline on the current page or a dedicated route/page.
4. **Keep payment link launching platform-agnostic:** Do not add web-only popup workarounds for payment links. Keep link launching platform-agnostic so the user's browser/OS opens the payment URL in a new page/browser automatically across Web, Android, and iOS.
5. **Preserve Android 100%:** Do not regress existing Android visuals or navigation flows. Never import Supabase/HTTP into inner circles or views.
6. **Formatting & L10n:** Run `dart format <changed_files>` (`page_width: 128`, `trailing_commas: preserve`). For ARB edits, add/update every key in both `lib/l10n/app_en.arb` and `lib/l10n/app_ru.arb` and run `flutter gen-l10n`.

---

## Session Workflow Protocol

1. **Plan (`plan` agent):**
   - Find the **top step** marked `### STATUS: PENDING`.
   - Read only the files listed in that step.
   - Report upfront: exact files to edit/create, exact symbol/state changes, and any blockers against the Critical Rules.
2. **Implement (`build` agent):**
   - Implement **only** that single step.
   - Run verification:
     - `dart format <changed_files>`
     - `flutter analyze` (0 errors, 0 warnings; ignore existing `deprecated_member_use` infos)
     - `flutter build web`
     - `flutter build apk --debug` (required on steps touching shared backend/router/core code)
3. **Inspect & Advance (user):**
   - Review `git status` and `git diff`.
   - Manually change `### STATUS: PENDING` to `### STATUS: DONE` for the completed step and start a fresh session for the next step.

---

## Cleanup Steps (mark `PENDING` -> `DONE` manually after each session)

### STATUS: DONE
### Step 1 — `web/` Shell Polish & `AppLocalStorage` Web Resilience

**Files to inspect & edit:**
- `web/index.html`
- `web/manifest.json`
- `lib/core/local_storage/local_storage.dart`

**Requirements:**
- `web/index.html`:
  - Add `lang="en"` to `<html>`.
  - Remove `maximum-scale=1.0, user-scalable=no` from the `viewport` meta tag so pinch-zoom accessibility works on mobile browsers (keep `width=device-width, initial-scale=1.0, viewport-fit=cover`).
  - Add a lightweight CSS loading/splash state in `<body>` matching the CrabPay light/dark palette (`#FFF8F7` / `#1A1110` background, `#F44336` accent spinner) so mobile browsers do not show a blank screen while Flutter downloads, and ensure it disappears cleanly once Flutter renders.
  - Add a simple `<noscript>` fallback message.
- `web/manifest.json`:
  - Change `"orientation": "portrait-primary"` to `"any"` so landscape mobile web is not locked.
- `lib/core/local_storage/local_storage.dart`:
  - Wrap `SharedPreferences.getInstance()` and read/write calls in safe error handling with an in-memory fallback (including generating/holding `_tempUser`, `isEnLang`, `paymentLink`, and `cartItemIdsOnPayment` in memory if browser `localStorage` is blocked or throws in private/embedded mobile webviews) so `AppBootstrap.init()` never fails on boot.
  - Keep existing behavior 100% identical when `SharedPreferences` works normally.

**Verification:** `dart format`, `flutter analyze`, `flutter build web`, `flutter build apk --debug`.

---

### STATUS: DONE
### Step 2 — Reliable Web Toasts (`AppToast`) & Localized Backend Error Messages

**Files to inspect & edit:**
- `lib/core/app_services/app_toast.dart`
- `lib/core/backend/database/product_cart/cart_outer_circle/outer_cart_handler_with_supabase.dart`
- `lib/core/backend/database/general_db/db_outer_circle/outer_database_handler_with_supabase.dart`
- `lib/core/backend/chat_service/chat_outer_circle/outer_chat_handler.dart`
- `lib/l10n/app_en.arb` & `lib/l10n/app_ru.arb` (only if any referenced backend error key is missing)

**Requirements:**
- `lib/core/app_services/app_toast.dart`:
  - Keep mobile (`!kIsWeb`) using `Fluttertoast.showToast` unchanged.
  - On web (`kIsWeb`), show non-modal floating `SnackBar` notifications directly via `AppToast.scaffoldMessengerKey` instead of relying on `fluttertoast` web DOM script injection (which silently fails under strict CSP or offline).
  - Add a localization resolver in `AppToast` (e.g., `AppToast.showErrorKey(String key, ...)` or resolving known ARB keys via `AppLocalizations` using `scaffoldMessengerKey.currentContext` with safe fallback to `lookupAppLocalizations`) without requiring `BuildContext` in backend outer handlers.
- Outer handlers (17 call sites total):
  - Route the raw camelCase key messages (`failedToFetchCartItems`, `failedToLoadOrderHistory`, `failedToFilterOrderHistory`, `failedToDeleteTheCart`, `failedToAddTheCart`, `failedToFetchPendingOrders`, `failedToFetchProducts`, `failedToFetchFields`, `failedToFetchCurrencies`, `failedToFetchFeaturedProducts`, `failedToAddUserPreference`, `failedToFetchUserPreference`, `failedToDeleteUserPreference`, `failedToGetOrCreate`, `failedToSendMessagePlease`) through the localized `AppToast` helper so users on both web and Android see translated messages instead of raw keys.
  - Verify every one of those keys exists in both `app_en.arb` and `app_ru.arb` (run `flutter gen-l10n` only if ARBs are edited).

**Verification:** `dart format`, `flutter analyze`, `flutter build web`, `flutter build apk --debug`.

---

### STATUS: DONE
### Step 3 — Payment Flow Cleanup (Platform-Agnostic New-Page Launch, Loading & Error Handling)

**Files to inspect & edit:**
- `lib/core/backend/pyament_services/payment_service.dart`
- `lib/core/backend/pyament_services/payment_bloc/payment_state.dart`
- `lib/core/backend/pyament_services/payment_bloc/payment_bloc.dart`
- `lib/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_cubit.dart`
- `lib/views/main_screen/_sub/store_pages/cart_page/driver/cart_page_driver.dart`
- `lib/views/main_screen/_sub/store_pages/cart_page/view/web_material/web_material_cart_page_view.dart`

**Requirements:**
- **No popups, platform-agnostic launch:**
  - Keep `launchUrl(url, mode: LaunchMode.externalApplication)` in `PaymentBloc` platform-agnostic so the browser/OS opens the payment URL in a new page/browser automatically across Web, Android, and iOS.
- `payment_service.dart`:
  - Add a request timeout (e.g., `const Duration(seconds: 15)`) to `_post(...)` in `createPaymentLink` so checkouts cannot hang indefinitely on poor mobile connections.
- `payment_bloc.dart` & `payment_state.dart`:
  - `await AppLocalStorage.savePaymentLink(paymentUrl)`.
  - Guard `PaymentEventPay` against duplicate concurrent submissions while `state is PaymentStateLoading`.
  - In both `PaymentEventPay` and `PaymentEventReturnToProvider`, emit `PaymentStateFailure` (with optional `errorMessage`) instead of `rethrow`ing uncaught exceptions out of the bloc.
- `CartPageCubit`, `CartPageDriver`, & `WebMaterialCartPageView`:
  - Track `isCheckingOut` in `CartPageCubit` (updated via `BlocListener<PaymentBloc, PaymentState>` in `CartPageDriver`).
  - Disable the Checkout button and display an inline progress indicator in `WebMaterialCartPageView` while `isCheckingOut` is true (prevents duplicate submits; no popup).
  - Show `AppToast` feedback on `PaymentStateFailure` (`context.l10n.somethingWentWrong`) and on `PaymentStateUserAtProvider` (`context.l10n.paymentOpenedInNewTab` when `kIsWeb`).
  - Keep Android `material_cart_page_view.dart` untouched.

**Verification:** `dart format`, `flutter analyze`, `flutter build web`, `flutter build apk --debug`.

---

### STATUS: DONE (DO NOT IMPLEMENT- THIS STEP WAS CANCELED)
### Step 4 — Password Reset & Recovery Flow Completion (Dedicated Page, No Popups)

**Files to inspect & edit/create:**
- `lib/core/backend/authentication/auth_inner_circle/auth_inner_interface.dart`
- `lib/core/backend/authentication/auth_outer_circle/supabase_outer_auth_interface.dart`
- `lib/core/backend/authentication/auth_inner_circle/auth_bloc/auth_events.dart`
- `lib/core/backend/authentication/auth_inner_circle/auth_bloc/auth_states.dart`
- `lib/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart`
- `lib/views/main_screen/_sub/auth_views/password_forgot_view/driver/password_forgot_view_driver.dart`
- `lib/views/main_screen/_sub/auth_views/password_forgot_view/driver/password_forgot_view_cubit.dart`
- `lib/core/app_routes/app_routes.dart`
- `lib/core/app_routes/auth_routes.dart`
- New dedicated recovery page (driver + cubit + `web_material` & `material` views) under `lib/views/main_screen/_sub/auth_views/password_recovery_view/`
- `lib/l10n/app_en.arb` & `lib/l10n/app_ru.arb` (+ `flutter gen-l10n`)

**Requirements:**
- Fix existing `AuthBloc` bugs:
  - `AuthEventForgotPassword`: emit a concrete non-loading completion state on success (e.g., `AuthStatePasswordResetSent`) instead of remaining stuck in `AuthStateLoading`.
  - `AuthEventLogIn`: remove the `rethrow` after emitting `AuthStateLoggedOut(bloodyAuthException: ...)`.
  - Wire `PasswordForgotViewDriver`'s empty `BlocListener<AuthBloc, AuthState>` (`lines 48–50`) to clear `isSubmitting` and show localized inline/toast feedback on reset-email success or failure (no popup).
- Complete Supabase password recovery flow:
  - In `SupabaseOuterAuthInterface.sendPasswordReset`, pass `redirectTo` on web (`kIsWeb ? '${Uri.base.origin}${AppRoutes.passwordRecovery.path}' : null`) so recovery emails redirect back to the app's recovery page on web while keeping Android unchanged.
  - Add `updatePassword({required String newPassword})` to `AuthInnerInterface` / `SupabaseOuterAuthInterface` (calling `_supabase.auth.updateUser(UserAttributes(password: newPassword))`) and wire a matching `AuthEventUpdatePassword` in `AuthBloc`.
  - Detect `AuthChangeEvent.passwordRecovery` from `_supabase.auth.onAuthStateChange` (without breaking anonymous/logged-in stream behavior) so users opening a recovery link can navigate to/complete the dedicated password-recovery page.
- Create the dedicated **Set New Password** page (driver + cubit + `WebMaterial*` and `Material*` views; no popup) with password validation, confirm-password check, `AutofillHints.newPassword`, Enter-to-submit, loading guard, and redirect to `/home` on success.
- Add all new strings to both `app_en.arb` and `app_ru.arb` and run `flutter gen-l10n`.

**Verification:** `flutter gen-l10n`, `dart format`, `flutter analyze`, `flutter build web`, `flutter build apk --debug`.

---

### STATUS: DONE
### Step 5 — Web 404 Error Page & Cold Deep-Link Hydration

**Files to inspect & edit/create:**
- `lib/core/app_routes/app_router.dart`
- `lib/core/app_routes/other_routes.dart`
- `lib/core/app_routes/main_screen_routes.dart`
- `lib/views/main_screen/_sub/product_view/driver/product_view_driver.dart`
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/driver/store_category_driver.dart`
- New 404 page: `lib/views/app/view/web_material/web_material_not_found_view.dart` (pure UI, constrained to `AppLayoutConfig().maxWidth`)

**Requirements:**
- **404 / Error Page (`app_router.dart`):**
  - Replace the silent `state.error != null` redirect and `onException` redirect to `/home` on web with a proper `errorBuilder` rendering `WebMaterialNotFoundView` (full page, no popup).
  - Use the already-prepared ARB keys `pageNotFound`, `goToHome`, and `reloadPage` (navigate to `/home` via `context.go(AppRoutes.home.path)`, and retry current URI on reload).
  - Keep `/` redirecting cleanly to `/home`.
- **Cold Deep-Link Hydration (`other_routes.dart`, `main_screen_routes.dart`, drivers):**
  - For `/card_view/:productId/:tag` (`other_routes.dart:32–40`) and `/store/category/:tag` (`main_screen_routes.dart:91–98`): when `DatabaseBloc.state.products` is still `null` (initial load in progress on a direct URL / browser refresh), do **not** immediately redirect away.
  - Instead, allow the route to mount and wait for `DatabaseBloc` products to load (showing a clean loading/shimmer placeholder inside the driver while `products == null`), then either hydrate the product/category view normally or redirect cleanly to `/home` or `/store` if loading finishes and the ID/tag is invalid.
  - Keep existing safe redirects for sheet routes (`/profile_sheet`, `/settings_sheet`, `/items_on_payment_sheet`) and unauthenticated `/orders_view` or `/support/thread`.
  - Keep Android navigation and transitions 100% unchanged.

**Verification:** `dart format`, `flutter analyze`, `flutter build web`, `flutter build apk --debug`.

---

### STATUS: DONE
### Step 6 — Narrow Viewport Safety (< 320px), Unused ARB Cleanup & Final Verification

**Files to inspect & edit:**
- `lib/views/main_screen/_sub/store_pages/store_page/view/web_material/web_material_store_page.dart`
- `lib/views/main_screen/_sub/store_pages/cart_page/view/web_material/web_material_cart_page_view.dart`
- `lib/views/main_screen/_sub/product_view/view/web_material/web_material_product_view.dart`
- `lib/views/main_screen/_sub/store_pages/support_page/view/web_material/web_material_support_threads_view.dart`
- `lib/views/main_screen/_sub/store_pages/support_page/thread_view/view/web_material/web_material_support_page_view.dart`
- `lib/views/main_screen/_sub/store_pages/store_page/_sub/store_category_view/view/web_material/web_material_store_category_view.dart`
- `lib/l10n/app_en.arb` & `lib/l10n/app_ru.arb` (+ `flutter gen-l10n` if any unused Step 9 keys are removed)

**Requirements:**
- **Ultra-narrow viewport safety (< 320px):**
  - In the 6 `web_material_*` screen views above, replace fixed `SizedBox(width: layout.pageWidth, child: ...)` wrappers with `ConstrainedBox(constraints: BoxConstraints(maxWidth: layout.pageWidth), child: ...)` (keeping `Center` around it) so viewports `< 320px` never clip or overflow horizontally while `320px–600px+` look identical.
- **Unused Mobile Web ARB key audit:**
  - Check the 22 Mobile Web ARB keys added in Prep Step 9 (`pageNotFound`, `goToHome`, `reloadPage`, `somethingWentWrong`, `paymentOpenedInNewTab`, `openPaymentPage`, etc.). Remove any key that remains completely unused across `lib/` (such as `openPaymentPage` if unused after Step 3) from both `app_en.arb` and `app_ru.arb`, then run `flutter gen-l10n`.
- **Final end-to-end check:**
  - Verify zero `dart:io` imports, zero Android `material_*.dart` imports inside `web_material_*.dart`, and zero new web popups.
  - Run `dart format`, `flutter analyze`, `flutter build web`, and `flutter build apk --debug`.

---

## External Server / Hosting Checklist (Outside This Repo — Manual Ops Only)

- **Web host SPA rewrite:** Rewrite unknown/subpath requests to `/index.html` (required for `usePathUrlStrategy()` on direct loads/refreshes).
- **Payment VPS CORS:** Allow `OPTIONS` + `POST` with `Access-Control-Allow-Origin`, `Access-Control-Allow-Methods: POST, OPTIONS`, and `Access-Control-Allow-Headers: Content-Type` on `https://deviantakuma.com/api/payments/create`.
- **Image CDN CORS:** Allow browser CORS on `https://deviantakuma.com/crabpay/images/...` so `MaterialColorExtractor` can extract card tint colors on web.
- **Supabase Dashboard Auth URLs:** Configure Site URL and Redirect URLs (including the `/password_recovery` route from Step 4) for the deployed Mobile Web origin.
