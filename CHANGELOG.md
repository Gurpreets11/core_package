# Changelog

## 0.12.1

### Added
- `example/`: widget gallery app (buttons, fields, cards, states, dialogs, refreshable list, sliver app bar) with a light/dark toggle.
- CI installs the example's dependencies so `flutter analyze` covers it.
- `.gitignore` rules for the example's generated and platform files.

No changes to the package API.

## 0.12.0

### Added
- `AppDialogs.showStatus`: result dialog with a tinted icon badge, title, message and one button, in success, warning, danger or neutral tone.
- `AppActionSheetItem.iconColor`.
- Widget tests for the 0.11.x additions (in each widget's own test file): `AppTextField` multi-line and limits, `AppSearchField` external controller and submit,
  `AppRefreshableList` states, `AppDialogs.showFormDialog`/`showStatus`/`showActionSheet`, and `AppCommonBar`/`AppSliverBar` gradient and shape.


## 0.11.1

### Added
- `AppThemeConfig.appBarGradient`: default gradient for `AppCommonBar` and `AppSliverBar`.
- `AppCommonBar.shape` and `AppSliverBar.shape` (fall back to `AppBarTheme.shape`); the gradient is clipped to the shape.
- `AppSliverBar.snap` and `AppSliverBar.stretch`.

### Fixed
- `AppShimmer` used `BlendMode.srcATop`, so placeholders rendered almost solid white (very visible in dark mode). It now uses `srcIn`.


## 0.11.0

### Added
- `AppTextField`: `hintText`, `maxLines`/`minLines`, `maxLength`, `textInputAction`, `textCapitalization`, `focusNode`,
  `autofocus`, `onSubmitted`, `onTap`, `inputFormatters`, `readOnly`, `initialValue`, `autofillHints`, `autovalidateMode`.
- `AppSearchField`: optional external `controller`/`focusNode`, `autofocus`, `onSubmitted`, `onCleared`, `showClearButton`, `enabled`.
- `AppDropdownField`: `hintText`, `prefixIcon`; respects `AppFieldStyle.filled`.
- `AppCommonBar`: `gradient`, `flexibleSpace`, `titleWidget`, `leading`, `centerTitle`, `backgroundColor`, `foregroundColor`, `elevation`.
- `AppSliverBar`: collapsing `SliverAppBar` with gradient/background and overflow menu.
- `AppSkeletonBox`, `AppSkeletonList` skeleton placeholders built on `AppShimmer`.
- `AppRefreshableList<T>`: pull-to-refresh list with built-in loading, empty and error states.
- `AppDialogs.showAppBottomSheet` and `AppDialogs.showFormDialog`.
- `AppButton.leading` (any widget, overrides `icon`); `AppEmptyState.illustration`.
- `AppSnackbar.*`: optional `action` and `duration`.
- `AppThemeConfig`: `success`/`onSuccess`/`warning`/`onWarning` tokens.

### Changed
- Status chips and snackbars use the new theme tokens; chip colors are lightened in dark mode for contrast.
- `AppBadge` text uses `onError`/`onPrimary` instead of hard-coded white.
- `dio` minimum raised to `^5.11.0` (`DioExceptionType.transformTimeout` is required by `ExceptionMapper`).


## 0.10.0

### Changed
- `ExceptionMapper` now uses the error message from the server's JSON body (`message`, `error`, `detail` or
  `error.message`) for HTTP error responses, so apps can show "Email already registered." instead of a generic
  status text. Failure types are unchanged, and responses without a message behave as before.

### Fixed
- `ExceptionMapper` threw `UnimplementedError` for `DioExceptionType.transformTimeout`; it now returns a `TimeoutFailure`.

## 0.9.2

### Added
- `TokenRefreshInterceptorTest`: refreshes the access token on `401` (one shared refresh for concurrent requests) and retries the request once; calls `onSessionExpired` if refreshing fails.

## 0.9.0

### Changed
- `AppButton` gradient variant: soft shadow and a press-down scale animation (replaces the ripple).
- `AppBottomNavBar` is now a floating rounded bar by default; pass `floating: false` for the standard Material 3 `NavigationBar`. Use it inside a `Scaffold` with `extendBody: true`.
- `AppExitGuard`: new `isAtRoot`, `onBackFromNonRoot`, `hintDuration` and `hintMargin` options (back on a non-home tab can go to home first; the hint no longer stays as long as the exit window).
- `AppConnectivityBanner` now sits below the status bar and stops the app content from adding the status-bar padding twice while it is visible.

### Added
- `TokenRefreshInterceptor`: refreshes the access token on `401` (one shared refresh for concurrent requests) and retries the request once; calls `onSessionExpired` if refreshing fails.

### Removed (were only in 0.8.x)
- `AppAnimatedGradientButton`: use `AppButton(variant: AppButtonVariant.gradient)`.
- `AppFloatingNavBar` / `AppNavItem`: use `AppBottomNavBar` / `AppBottomNavItem`.


## 0.8.0

### Added
- Animated widgets (`lib/src/widgets/animated/`): `AppGradientBackground`, `AppFadeSlideIn`,
  `AppStaggeredColumn`, `AppPressableScale`, `AppSoftCard`, `AppAnimatedGradientButton`,
  `AppFloatingNavBar` (+ `AppNavItem`). No new dependencies; all use the active `ColorScheme`
  and respect the system reduce-motion setting.

## 0.7.0

- **New**: `AppFeatureFlags` (`lib/src/config/`) — boolean gates (`enableIdleTimeout`, `enableBiometricLock`, `enableForceUpdateCheck`, `enableLocalization`) for optional functionality, opt-in per app.
- **New widget**: `AppIdleTimeoutGuard` — auto-triggers `onTimeout` (e.g. logout) after a period of no pointer activity; takes an `enabled` flag so it wires directly to `AppFeatureFlags.enableIdleTimeout` without restructuring the widget tree.
- **New**: `BiometricLockService` (+ `BiometricLockServiceImpl`, backed by `local_auth`) — biometric/PIN re-authentication, e.g. on app resume. `authenticate()` returns a plain `bool`; cancellation, failure, and "unavailable" are all just "not authenticated," not separate error conditions the caller needs to branch on.
- **New**: `UpdateCheckService` — an interface with **no bundled implementation**, since "check for updates" has no universal backend. `AppVersionComparator` is a small optional helper (numeric, not lexical, version-segment comparison) for apps implementing it. `flutter-starter` will ship a demo/stub implementation, same honest-scope pattern as its `AuthRepositoryImpl`.
- **Fix**: removed two orphaned, unused, never-exported files (`app_debouncer.dart`, `app_formatters.dart`) left over from an earlier draft — `app_formatters.dart` in particular defined a second `AppFormatters` class that would have collided with the one already shipped in `formatters.dart` if it were ever exported.
- **Testing**: added coverage for `AppFeatureFlags`, `AppVersionComparator`, and `AppIdleTimeoutGuard` (timeout firing, activity resetting the timer, the `enabled` flag disabling it entirely). `BiometricLockServiceImpl` isn't unit-tested here, same reasoning as other platform-plugin-backed implementations (`SecureStorageServiceImpl`, `ConnectivityServiceImpl`) — the abstraction it implements is the testable surface.

## 0.6.1

- **Fix**: dark mode made text invisible on cards and several other widgets (`AppCard`, `AppEmptyState`, `AppErrorState`, `AppChip`, `AppShimmer`, and anything else reading `AppThemeConfig.surface`/`onSurface`/`background`/`onBackground` via `AppThemeScope.of`). Root cause: `AppThemeScope.of` always returned the *light-mode* values for those four fields regardless of which mode was actually active, while `Theme.of(context).textTheme` (used for most text) correctly flipped to dark-mode colors — so widgets ended up rendering dark-mode text against light-mode backgrounds, or vice versa.
  - Fixed centrally: `AppThemeConfig.resolvedFor(Brightness)` normalizes `surface`/`background`/`onSurface`/`onBackground` to the dark variants when needed; `AppThemeScope.of` now calls this automatically using `Theme.of(context).brightness`. No widget-level changes were needed — every widget reading `AppThemeScope.of(context)` is fixed by this one change.
  - Explicit `cardStyle`/`fieldStyle` overrides are untouched by this fix, since those are absolute choices, not light/dark-relative ones.
- **Testing**: added `app_theme_scope_test.dart` (a true regression test — simulates a real `MaterialApp` with `theme`/`darkTheme`/`themeMode`, confirms `AppThemeScope.of` returns dark-mode colors when dark mode is active, and confirms the resulting background/foreground colors are actually distinct) and extended `app_theme_config_test.dart` with `resolvedFor` coverage.

## 0.6.0

- **New widget**: `AppExitGuard` — wraps a root screen with either a confirm-dialog or "tap back again to exit" back-press behavior, via `PopScope`.
- **`AppCommonBar`**: now supports an `overflowMenuItems` parameter — a 3-dot menu (`AppOverflowMenuItem`, with an optional destructive/error-colored style) rendered as the last action.
- **New**: `AppPreferencesService` (+ `AppPreferencesServiceImpl`, backed by `shared_preferences`) — non-sensitive settings storage (theme mode, font scale, notification toggles), kept separate from `SecureStorageService` since secrets and simple settings shouldn't share a storage mechanism.
- **Theming**: `AppThemeConfig` gains `cardStyle` (`AppCardStyle`) and `fieldStyle` (`AppFieldStyle`) — component-level overrides (elevation, border radius, background/fill color, padding) independent of the shared `borderRadius`/`surface`. `AppCard` and all form fields (`AppTextField`, `AppDropdownField`, `AppDateField`, `AppSearchField`) now consume these via new `resolvedCardBorderRadius`/`resolvedCardBackgroundColor`/`resolvedFieldBorderRadius` getters.
- **New**: `AppBreakpoints`, `AppResponsive` (`isMobile`/`isTablet`/`isDesktop`, a per-breakpoint `value<T>` picker), and `AppResponsiveBuilder` — screen-width-based responsive helpers.
- **Fix**: `pubspec.yaml` had an accidental duplicate `intl` dependency entry from an earlier round — removed. If you pulled a previous round's `pubspec.yaml`, check your local copy for this duplicate too.
- **Testing**: added coverage for both `AppExitGuard` behaviors, `AppCommonBar`, `AppPreferencesServiceImpl`, the new resolved card/field style getters, `AppCard`'s style overrides, and `AppResponsive`/`AppResponsiveBuilder` at multiple simulated widths. Note: `SystemNavigator.pop()` is a real platform call inside `AppExitGuard`'s exit path — verify that test file locally, since it wasn't possible to run against a real Flutter SDK in this environment.

## 0.5.0

- **Buttons**: `AppButton` gains a `gradient` variant (custom or default primary→secondary gradient, built via a hand-rolled `Material`+`InkWell` since `ElevatedButton` has no native gradient support) plus `backgroundColor`/`foregroundColor` overrides for one-off custom-color buttons that don't fit the theme's two brand colors.
- **New widget**: `AppLoadingSpinner` — a themed circular spinner with a visible background track ring (default/`.small`/`.large` size presets), now also used internally by `AppButton`'s loading state instead of a bare `CircularProgressIndicator`.
- **New widget**: `AppDropdownTrigger` — a compact "Sort by ▾" / "Status ▾" style trigger button with an arrow that animates open/closed automatically around the `Future` returned by its `onTap`, no external open/close state needed.
- **Testing**: added coverage for the gradient variant, custom color overrides, `AppLoadingSpinner`'s size presets, and `AppDropdownTrigger`'s tap handling and arrow animation.

## 0.4.0

- **Utils**: `AppFormatters` (date, friendly/relative date, currency, number, compact number — via `intl`), `Debouncer`, `AppStringX`/`AppContextX` extensions, and `PaginationController` (infinite-scroll state machine, testable without a real attached `Scrollable`).
- **Widgets**: `AppSnackbar` (success/error/warning/neutral toasts), `AppSearchField` (debounced, with a clear button), `AppBottomNavBar`, `AppPaginatedListView` (pull-to-refresh + infinite scroll + shimmer first-load state + empty state, built on `PaginationController`).
- **Testing**: added coverage for `Debouncer`, the string/context extensions, `PaginationController`'s full state machine, `AppFormatters`, and widget tests for `AppSnackbar`, `AppSearchField`, `AppBottomNavBar`, and `AppPaginatedListView`.

## 0.3.0

- **Storage**: `SecureStorageService` interface + `SecureStorageServiceImpl` (backed by `flutter_secure_storage`), so consuming apps depend on an abstraction instead of the plugin directly — makes anything built on it (e.g. an auth data source) unit-testable with a fake, no platform channel needed.
- **Connectivity**: `ConnectivityService` interface + `ConnectivityServiceImpl` (backed by `connectivity_plus`), plus `AppConnectivityBanner` — a themed slide-down "No internet connection" banner widget.
- **Permissions**: `PermissionService` + `PermissionServiceImpl` (backed by `permission_handler`, with its own `AppPermission`/`AppPermissionStatus` enums so `permission_handler`'s types never leak into consuming apps), plus `PermissionFlow.ensureGranted` — a ready-made check → rationale dialog → request → "open Settings" flow.
- **Logging**: `AppLogger` now supports `attachSink`/`detachSink` — an attached `LogSink` receives every log entry in every build mode (including release), for one-line Crashlytics/Sentry wiring later. Developer-console output remains debug-only, unchanged.
- **Testing**: added coverage for `AppLogger`'s sink, `PermissionFlow` (via a mocked `PermissionService`), and `AppConnectivityBanner` (via a fake `ConnectivityService`). `SecureStorageServiceImpl`/`ConnectivityServiceImpl`/`PermissionServiceImpl` themselves aren't unit-tested here, since they wrap real platform plugins — the abstractions they implement are the testable surface.

## 0.2.1

- **Fix**: `UseCase.call`'s return type still referenced `Type` (Dart's built-in `Type` class) instead of the renamed generic parameter `T`, breaking every subclass override. `v0.2.0` should not be used — depend on `v0.2.1` or later.

## 0.2.0

Phase 2 — common widgets, all consuming `AppThemeConfig`/`AppThemeScope` exclusively (no hardcoded colors):

- **Buttons**: `AppButton` (primary/secondary/outlined/text variants, built-in loading state).
- **Form fields**: `AppTextField`, `AppDropdownField<T>`, `AppDateField`, `AppCheckbox`, `AppRadioGroup<T>`.
- **Cards/chips/badges**: `AppCard`, `AppChip` (`AppStatusTone`: neutral/success/warning/danger), `AppBadge`.
- **Dialogs/sheets**: `AppDialogs.showConfirm/showAlert/showActionSheet`, `AppConfirmSheet`.
- **States**: `AppEmptyState`, `AppErrorState`, `AppShimmer` + `AppShimmerListTile` (custom-built, no extra dependency).
- **Navigation**: `AppCommonBar`, `AppNavigationDrawer` + `AppDrawerItem`.
- **Testing**: widget tests for `AppButton`, `AppEmptyState`/`AppErrorState`, `AppTextField`'s validator integration.

## 0.1.0

Phase 1 scaffold, hardened before first publish:

- **Networking**: `ApiClient` with typed generic methods (`get<T>`, `post<T>`, `put<T>`, `patch<T>`, `delete<T>`, `raw`) taking a required `fromJson` mapper, so every app parses responses the same way. `AuthInterceptor`, `LoggingInterceptor`, and a configurable `RetryInterceptor` (exponential backoff, transient-failure detection).
- **Result**: extracted into its own file with full chaining support — `map`, `flatMap`, `getOrElse`, `valueOrNull`, `failureOrNull` — in addition to `when`.
- **Exceptions/Failures**: `AppException` hierarchy, `Failure` hierarchy, `ExceptionMapper`.
- **Logging**: `AppLogger` (silent in release builds).
- **Validation**: `Validators` (required, email, phone, min/max length, password, matches, compose).
- **Theming**: `AppThemeConfig` supports light **and dark mode** from a single config (`toThemeData(brightness: ...)`), a wired-up `textTheme`, and an `AppSpacing` scale (`xs`/`sm`/`md`/`lg`/`xl`) derived from `spacingUnit`. `AppThemeScope` exposes it via `InheritedWidget`.
- **Base architecture**: `UseCase<T, Params>`, `Repository` marker interface.
- **Testing**: coverage for `Result` chaining, `ApiClient` (via mocked Dio adapter — success, 401 mapping, network-error mapping), `AuthInterceptor`, and `AppThemeConfig` (light/dark derivation, spacing scale).
- **CI**: GitHub Actions running `flutter analyze`, `flutter test`, format checks, and a `dart_apitool`-based check that flags undeclared breaking API changes on PRs.