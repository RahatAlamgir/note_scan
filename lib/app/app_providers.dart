// App-wide Riverpod providers. Presentation code imports only this file (it
// never imports `data/`), so every dependency is wired in one place.
//
//  - providers/data_providers.dart     database, storage, services, repositories
//  - providers/usecase_providers.dart  one provider per use case
//  - app_router.dart                   appRouterProvider
//  - settings/settings_controller.dart       themeModeProvider (moves to persisted settings in Phase 5)
export 'app_router.dart' show appRouterProvider;
export 'providers/data_providers.dart';
export 'providers/usecase_providers.dart';
export '../presentation/feature/settings/controller/settings_controller.dart' show themeModeProvider;
