# CLAUDE.md

Flutter app ("Mom's Recipe", package `recipe_explorer`) that browses, searches and saves recipes from TheMealDB. It is a university final project (Mobile App Design, 2026-2). README.md has the feature list, file layout and API endpoint table. Keep README.md in sync when features or files change.

## Commands

```bash
flutter pub get          # install dependencies
flutter run              # run on emulator/device (needs internet)
flutter test             # all tests (offline; the API is faked)
flutter test test/meal_api_test.dart   # a single test file
flutter analyze          # lints (flutter_lints; android/ios/web/build are excluded)
dart format lib test
```

## Architecture

Layering is simple: `screens/` → `services/` → `models/`. Widgets never call `http` directly.

- **`MealApi`** ([lib/services/meal_api.dart](lib/services/meal_api.dart)) holds every TheMealDB request. All public methods go through `_getJson`, which adds a 15s timeout, checks the status code, decodes the body as UTF-8 (`response.bodyBytes`, not `response.body`) and throws `ApiException` with a message the user can read. Screens show `e.toString()` directly, so keep these messages user-friendly.
- **TheMealDB returns `{"meals": null}` when nothing is found**, not an empty list. Always null-check (see `_parseMeals`).
- **`Meal`** ([lib/models/meal.dart](lib/models/meal.dart)): `filter.php` returns only id/name/thumbnail, so the other fields are nullable. Ingredients come from the 20 `strIngredientN`/`strMeasureN` fields, with empty entries skipped. `toJson()` saves only the short form using the API's own keys, so `fromJson` can read favorites back. The detail screen always loads the full recipe again via `lookup.php`.
- **Persistence**: `shared_preferences` only. `FavoritesStorage` stores favorites as a `List<String>` of JSON (key `favorite_meals`). `SettingsStorage` stores dark mode (key `dark_mode`).
- **State management**: plain `StatefulWidget` + `setState`. There is no provider, bloc or router package. Each data screen follows the same pattern: `_isLoading` / `_errorMessage` fields, a `_load...()` method called from `initState` and from Retry/pull-to-refresh, and `if (!mounted) return;` after every `await`. The screen renders `LoadingView` / `ErrorView` / `EmptyView` from [lib/widgets/status_views.dart](lib/widgets/status_views.dart).
- **Navigation**: `MainShell` in [lib/main.dart](lib/main.dart) holds the app bar (dark mode toggle, About) and a 3-tab `BottomNavigationBar` (Home, Search, Favorites). Tabs are rebuilt when you switch to them, so Favorites is always fresh. Detail screens are opened with `Navigator.push`, and data (ids, names) is passed through constructors.
- **Dependency injection for tests**: `RecipeApp`, `MainShell` and the screens take an optional `MealApi api` (default `MealApi()`), and pass it down to the next screen. Keep passing `api: widget.api` when you add a navigation path, or tests will hit the real network.
- **Theme**: `ColorScheme.fromSeed` with deep orange `0xFFE65100`, plus a light and a dark theme in `RecipeApp`.

## Conventions

- **Import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`**. The whole codebase (lib and tests) uses it.
- Personal info (app name, student name/ID, photo path) lives in [lib/app_info.dart](lib/app_info.dart). The launcher label is set separately in `android/app/src/main/res/values/strings.xml` and `ios/Runner/Info.plist`.
- Code comments are in simple, beginner-friendly English and explain *why* (this is coursework). Match that style.
- URL query values are encoded with `Uri.encodeQueryComponent`.

## Tests

- [test/fake_api.dart](test/fake_api.dart): `createFakeApi({failing})` builds a `MealApi` backed by `http/testing.dart`'s `MockClient`, with canned TheMealDB-shaped JSON (search only matches `"teriyaki"`). `failing: true` simulates no internet. Extend it when you add endpoints.
- Widget tests call `SharedPreferences.setMockInitialValues({})` in `setUp`, then `pumpWidget(RecipeApp(api: createFakeApi()))` and `pumpAndSettle()`. The detail screen needs `scrollUntilVisible` to reach content further down.
- `.pathos/` is local tool state and is gitignored. `build/` is generated.
