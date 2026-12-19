# F0 quality gates

| Gate | Required source | Status |
|---|---|---|
| UX-001 tokens/themes | tests/design_tokens_test.dart | NOT RUN — Flutter SDK absent |
| UX-002 motion tokens | tests/design_tokens_test.dart | NOT RUN — Flutter SDK absent |
| UX-005 state primitives and widget catalogue | tests/state_components_test.dart; tests/widget_catalog_test.dart | NOT RUN — Flutter SDK absent |
| Golden harness | test/goldens/widget_catalog_golden_test.dart | NOT RUN — Flutter SDK absent; baselines not approved |
| Localization EN/UR | ARB + widget tests | NOT RUN — Flutter SDK absent |
| Supabase profile RLS | supabase/tests/database/profiles_rls.test.sql | NOT RUN — Supabase CLI and Docker absent |
| Static catalog inventory | docs/LL_WIDGET_CATALOG.md | Source inventory authored; runtime gallery not rendered |
