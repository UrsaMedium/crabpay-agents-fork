# AGENTS.md

Flutter storefront + admin app (`crabpay`) on Supabase (Auth, pg_graphql, Realtime) and an external payment server.
Targets: Android + Web only. `ios/`, `linux/`, `macos/`, `windows/`, `build/` are out of scope; don't build, fix, or edit them.
Fresh-clone config, secrets, and release notes: `docs/REPO_NOTES.md`.
Database schema, tables, RLS, triggers, views, Realtime, and catalog seeding: `docs/DATABASE.md` (read this before inspecting Supabase).

## Commands & Verification
- `flutter analyze` — primary check. Baseline 0 errors/warnings; ignore ~100 `deprecated_member_use` infos from `material.dart`; don't bulk-migrate to `material_ui`.
- `dart format <changed_files>` — `page_width: 128`, `trailing_commas: preserve` (`analysis_options.yaml`). Never reflow long lines by hand.
- `flutter test --reporter compact test/<file>_test.dart` — `test/` currently has no committed test files on HEAD.
- `flutter gen-l10n` after ARB edits (`lib/l10n/app_en.arb` + `app_ru.arb`, add every key to both); generated files are committed.
- Compile checks: `flutter build web`, `flutter build apk --debug`.
- No CI, Makefile, or codegen besides l10n.

## Architecture & Layer Boundaries
- Backend: `*_inner_circle` (`Inner<Domain>Handler`, models, `<domain>_bloc/`) vs `*_outer_circle` (Supabase/HTTP). Never import Supabase/HTTP into inner circles or views. Wire new handlers/blocs in **both** `lib/core/set_up/get_it.dart` and `lib/core/set_up/app_providers.dart`.
- UI: `<feature>/driver/<feature>_driver.dart` (`StatefulWidget` + `<Feature>Cubit`; owns bloc wiring via `context.read`/`context.watch`, side effects, navigation, disposal) and `<feature>/view/material/material_<feature>.dart` (pure UI: state + callbacks only). Sub-features under `_sub/`.
- Naming (new code): `<domain>_bloc/_event/_state.dart` (singular), `<feature>_cubit.dart`.
- Routing: `AppRoutes` (`lib/core/app_routes/app_routes.dart`), registered in `main_screen_routes.dart` / `admin_routes.dart` / `auth_routes.dart` / `other_routes.dart`. Admin UI: `views/main_screen/_sub/admin_views` (`AdminBloc`).
- Data/Auth: `SupabaseGraphQLClient` (`pg_graphql` names here are snake_case, matching the tables: `productCollection`, `cart_itemCollection`), Realtime `.from(...).stream(...)` (snake_case tables/columns). Anonymous auth is default (`AppLocalStorage`); `AuthBloc` may hold a temp user while "logged out". Schema details and GraphQL names: `docs/DATABASE.md`.

## UI/UX
- Reuse `views/custom_ui_elements/` (`widgets/`, `dialogs/`, shimmer placeholders, `app_layout.dart` `maxWidth`, `globalCornerRadius`/`inRadius`), `context.appColorScheme`, `context.l10n`. No hardcoded colors or raw strings.
- Handle loading, empty, error, and content states. Guard mutations (feedback, no duplicate submits, keep input on failure).
- Responsive Android + Web: `SafeArea`, keyboard insets, text scaling, 48x48 tap targets, web hover/focus.
- Keep `build()` small and composable; use `BlocSelector`.

## Gotchas & Edit Discipline
- Don't rename legacy paths (`pyament_services`, `supanase_server.dart`, `*_og.dart`) unless asked; don't copy their quirks.
- Keep `flutter_markdown` (required by `flutter_markdown_latex`).
- Never run `tool/*.dart` without explicit approval.
- Use `dart` MCP (`tools.dart.*`) to check symbols/analyzer errors before editing unfamiliar files; connect to DTD for hot reload/runtime tools.
- Read exact target lines right before `edit`. Keep diffs minimal. Never print or commit secrets.
