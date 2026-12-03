# Database Overview (Supabase / Postgres)

Authoritative schema reference for the `crabpay` Supabase project. Read this before inspecting the live database.

- Schema: `public` (all app tables). Auth data lives in `auth`.
- API: `pg_graphql` + Realtime. `inflect_names` is not enabled on `public`, so collections, mutations, filters and fields are the exact snake_case table/column names (e.g. `cart_itemCollection`, `payment_id`). The only alias is the `user_unique_payments` view -> `userUniquePaymentCollection`.
- All primary keys are `uuid` with `gen_random_uuid()` unless noted.
- Admin check used by RLS: `((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin'`.
- Applied migrations: `finish_snake_case_naming_cleanup`, `create_field_input_list_table`, `catalog_indexes_and_rls_cleanup`.

GraphQL collection names (snake_case, matching the tables): `productCollection`, `product_fieldCollection`, `field_input_listCollection`, `price_imageCollection`, `cart_itemCollection`, `user_preferenceCollection`, `featured_productCollection`, `currenciesCollection`, `support_threadsCollection`, `chat_messagesCollection`, `profilesCollection`, `of_user_cart_item_counterCollection`, `of_user_of_product_cart_item_counterCollection`, `user_pending_payments_tableCollection`. Only the `user_unique_payments` view is aliased, as `userUniquePaymentCollection`.

## Relationships

```
product 1─N product_field 1─N field_input_list
                          1─N price_image
product 1─N featured_product
product 1─N user_preference (favorite_product_id)
support_threads 1─N chat_messages
auth.users 1─1 profiles / support_threads
cart_item -> of_user_cart_item_counter (trigger-maintained per user)
cart_item -> user_pending_payments_table (trigger-maintained projection)
```

## Catalog tables

### `product`
| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `name` | text NOT NULL | short English name shown in lists (e.g. `Steam KZ and CIS`) |
| `description_ru` | text NOT NULL | full RU description |
| `description_eng` | text NOT NULL | full EN description |
| `short_description_ru` | text NOT NULL | remainder of RU site title (e.g. `Пополнение | Автодоставка`) |
| `short_description_eng` | text NOT NULL | remainder of EN site title |
| `image_url` | text NOT NULL | slug, e.g. `steam_kz_and_cis` |
| `category` | text NOT NULL | `Mobile Game` / `Service` |
| `ad_price` | text NOT NULL | lowest commission-free RUB price (numeric string) |

### `product_field`
| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `product_id` | uuid NOT NULL FK -> `product(id)` ON DELETE CASCADE | |
| `order_to_display` | int NOT NULL | 0, 10, 20, ... |
| `field_name` | text NOT NULL | English label (e.g. `UID`, `Nominal`) |
| `field_name_ru` | text NOT NULL | Russian label (always filled, even if identical) |
| `is_price_image` | bool NOT NULL DEFAULT false | true on the single price field of a product |
| `handler` | `public.handler` NOT NULL | `DropdownList` / `RadioList` / `InputField` |
| `field_description_ru` | text NULL | hint under the field (RU), NULL when none |
| `field_description_eng` | text NULL | hint under the field (EN), NULL when none |

Index: `product_field_product_id_order_idx (product_id, order_to_display)`.

### `field_input_list`
Selectable options for a field (and the field's own label for `InputField`).
| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `product_field_id` | uuid NOT NULL FK -> `product_field(id)` ON DELETE CASCADE | |
| `value` | text NOT NULL | English option / field name |
| `value_ru` | text NOT NULL | Russian option / field name |
| `order_to_display` | int NOT NULL | 0, 10, 20, ... |

Index: `field_input_list_product_field_id_idx`.

### `price_image`
Price per nominal for price fields.
| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `product_field_id` | uuid NOT NULL FK -> `product_field(id)` ON DELETE CASCADE | |
| `nominal` | text NOT NULL | matches `field_input_list.value` (English) |
| `value` | text NOT NULL | RUB price (e.g. `431`) or linear unit coefficient (e.g. `0.989`) |

Rules:
- `RadioList` + `is_price_image = true`: one row per visible option.
- Unit `InputField` + `is_price_image = true`: exactly one row; `value` is the per-unit coefficient; total = coefficient x chosen quantity.
- `DropdownList` and plain `InputField` have no rows.

Index: `price_image_product_field_id_idx`.

### `featured_product` (0 rows)
`id uuid PK`, `featured_product_id uuid NULL FK -> product(id) ON DELETE CASCADE`.

### `currencies` (0 rows)
`id uuid PK`, `name text NOT NULL`, `main_currency text NOT NULL`, `rub float8 NOT NULL`, `usd float8 NOT NULL`.

## Cart & payments

### `cart_item`
`id uuid PK`, `user_id text NOT NULL`, `user_name text NOT NULL`, `product_id uuid NOT NULL` (no FK, keeps history after re-seeding), `product_name text NOT NULL`, `purchase_data jsonb NOT NULL`, `currency text NOT NULL`, `checkout_price float8 NOT NULL`, `created_at timestamptz NOT NULL DEFAULT now()`, `status text NOT NULL`, `comment text NULL`, `status_changed_at timestamptz NOT NULL DEFAULT now()`, `payment_id text NULL`, `payment_link text NULL`.

### `of_user_cart_item_counter`
`user_id text PK`, `user_cart_item_count int NOT NULL DEFAULT 0`, `id text GENERATED ALWAYS AS (user_id)`. Maintained by trigger.

### `user_pending_payments_table`
PK `(payment_id text, user_id text)`, `payment_link text NULL`, `status text NOT NULL DEFAULT 'waiting for the payment'`, `latest_created_at timestamptz NULL`, `search_date timestamptz NULL`. Maintained by trigger.

### Views
- `of_user_of_product_cart_item_counter`: `id = user_id || '-' || product_id`, `user_id`, `product_id`, `product_cart_item_count`, for `cart_item` with `status IN ('created','failed')`.
- `user_unique_payments`: `id = payment_id`, `payment_id`, `user_id`, `status`, `latest_created_at`, `search_date`; non-empty `payment_id` and `status NOT IN ('created','failed','waiting for the payment')`.

## Users & support chat

### `profiles`
`id uuid PK FK -> auth.users(id)`, `email text NULL`, `created_at timestamptz NULL DEFAULT now()`. Auto-created by `auth.users` trigger `on_auth_user_created` -> `handle_new_user()`.

### `user_preference`
`id uuid PK`, `user_id text NOT NULL`, `favorite_product_id uuid NULL FK -> product(id) ON DELETE CASCADE`.

### `support_threads`
`id uuid PK`, `user_id uuid NOT NULL UNIQUE FK -> auth.users(id) ON DELETE CASCADE`, `status text NOT NULL DEFAULT 'open'` (`CHECK IN ('open','resolved','waiting_on_agent')`), `created_at timestamptz`, `updated_at timestamptz`.

### `chat_messages`
`id uuid PK`, `thread_id uuid NOT NULL FK -> support_threads(id) ON DELETE CASCADE`, `sender_id uuid NOT NULL FK -> auth.users(id)`, `content text NOT NULL`, `is_read bool NOT NULL DEFAULT false`, `created_at timestamptz`, `shadow_message text NULL`. Trigger `on_chat_message_insert` -> `handle_chat_auto_response()`.

## Enums
`public.handler`: `DropdownList`, `RadioList`, `InputField`.

## Functions & triggers
- `handle_new_user()` (SECURITY DEFINER, trigger on `auth.users` INSERT) -> inserts `profiles`.
- `handle_cart_item_counter_update()` (trigger on `cart_item`) -> maintains `of_user_cart_item_counter`.
- `trigger_sync_pending_payments()` (trigger on `cart_item`) -> `upsert_pending_payment_projection(payment_id, user_id)` -> maintains `user_pending_payments_table`.
- `handle_chat_auto_response()` (trigger on `chat_messages` INSERT) -> auto-reply.
- `is_admin()` -> used by support-table policies.
- `rls_auto_enable()` -> event trigger.

## Realtime (`supabase_realtime` publication)
`cart_item`, `chat_messages`, `of_user_cart_item_counter`, `user_pending_payments_table`.

## RLS summary
RLS is enabled on every `public` table.
- Catalog (`product`, `product_field`, `field_input_list`, `price_image`, `currencies`, `featured_product`): public `SELECT` for `anon, authenticated`; admin-only `INSERT`/`UPDATE`/`DELETE` for `authenticated` via the admin JWT claim.
- `cart_item` / `user_preference` / `of_user_cart_item_counter` / `user_pending_payments_table`: ownership by `user_id = auth.uid()::text`.
- `profiles`: public read, owner insert/update (`auth.uid() = id`).
- `support_threads` / `chat_messages`: owner access (`auth.uid() = user_id`), plus `is_admin()` for admin access.

## Seeding / refreshing catalog data
Data source: Digiseller API (seller `1159210`) via `tool/scrape_digiseller.dart`.

```bash
# from repo root (requires approval per AGENTS.md)
dart run tool/scrape_digiseller.dart
```

Outputs into `tool/output/`:
- `seed_digiseller_products.sql` — `BEGIN; ... COMMIT;` inserts for all four catalog tables. To replace existing data, run `TRUNCATE public.product CASCADE;` first (commented helper at the top of the file). It generates random UUIDs on every run, so do not apply it twice without truncating.
- `products.tsv`, `product_fields.tsv`, `field_input_list.tsv`, `price_images.tsv` — inspection copies.

Scraper rules:
- Fetches catalog + every product in `ru-RU` and `en-US`; options/variants are matched by Digiseller `id`/`value` so translations stay aligned.
- `ad_price` = lowest commission-free RUB price (min radio variant for `pins`; `prices_unit.unit_amount` for `unit`).
- Unit products get one `InputField` price field with the coefficient in `price_image.value`.
- Product `name` and short descriptions come from the curated `_meta` map with overrides for irregular titles.

## Gotchas
- `user_id` is `text` on cart/payment/preference tables but `uuid` on `profiles`/`support_threads`/`chat_messages`.
- `cart_item.product_id` has no FK to `product(id)` on purpose (order history survives re-seeding).
- `product_field` must have exactly one `is_price_image = true` field per product; `price_image` is only valid on that field.
- `price_image.nominal` must exactly match a `field_input_list.value` for the same field.
- Non-product Flutter queries under `lib/` now use the live snake_case table/column names. Product/field queries still use legacy camelCase names (`productFieldCollection`, `priceImages`, `expectedData`, `imageUrl`) and were intentionally left untouched; the database is the source of truth.
