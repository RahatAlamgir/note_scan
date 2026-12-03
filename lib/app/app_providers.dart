// App-wide Riverpod providers (database, services, repositories) are
// registered here in Phase 4 (step 4.10). Until then this file is the
// placeholder for that wiring.
//
// Already available elsewhere:
//  - appRouterProvider  -> app/app_router.dart
//  - themeModeProvider  -> presentation/feature/me/controller/settings_controller.dart
export 'app_router.dart' show appRouterProvider;
export '../presentation/feature/me/controller/settings_controller.dart' show themeModeProvider;
