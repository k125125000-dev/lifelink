# F0 architecture notes

- Flutter app foundation in `/mobile`: presentation/design system and shell; API boundary starts from `docs/openapi.yaml`; feature modules will add domain/data/presentation layers as screens arrive.
- Riverpod is the app dependency/state-injection baseline; go_router owns named paths and shell navigation.
- Localization source is ARB in EN and UR. `Directionality` is delegated to Flutter's locale configuration; 1×/2× text support remains an acceptance target for every feature.
- Supabase is a skeleton only: migrations own schema; `profiles` demonstrates row-level ownership. No live project, secrets, production data, or auth provider is configured.
- The F0 mock API returns clearly labelled sample data only and is not a backend implementation.
- S2 fixes are implemented only alongside their owning feature screens: G-08/F1, G-11/F2, R-02/F3, D-10/F4. The former prototype HTML patches stay under design references and are not app code.
