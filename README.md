# Mom's Recipe (Recipe Explorer)

Final project for **Mobile App Design (Flutter), 2026-2**.

A Flutter app to browse recipes by category, search meals, read the full recipe,
and save favorites on the device. Recipe data comes from [TheMealDB](https://www.themealdb.com).

| | |
|---|---|
| **Name** | Danuwar Bipin Singh |
| **Student ID** | 2024691146<!-- TODO: your student ID --> |
| **App name** | Mom's Recipe <!-- TODO: your app name --> | |
| **Flutter version** | Flutter 3.50.2 • channel stable <!-- TODO: paste the first line of `flutter --version` from your computer --> |

## How to run

1. Install the Flutter SDK (3.47 or newer) and Android Studio with an Android emulator.
2. Clone this repository and open the folder in Android Studio.
3. In a terminal in the project folder:
   ```bash
   flutter pub get
   flutter run
   ```
4. The emulator needs internet access, because the app loads recipes from TheMealDB.

To run the tests: `flutter test`.

## Screenshots

| Home | Meal list | Detail |
|---|---|---|
| ![Home](docs/screenshots/home.png) | ![Meal list](docs/screenshots/meal_list.png) | ![Detail](docs/screenshots/detail.png) |

| Search | Favorites |
|---|---|
| ![Search](docs/screenshots/search.png) | ![Favorites](docs/screenshots/favorites.png) |

## Features

Required features:

1. **Home (Categories)**: all categories in a 2-column grid with image and name.
2. **Meal list**: tap a category to see its meals with thumbnail and name.
3. **Meal detail**: image, name, category, area, ingredients with measures, instructions.
4. **Search**: type a meal name; a clear message is shown when nothing is found.
5. **Favorites**: heart icon on the detail screen; the Favorites tab lists saved meals,
   stored with `shared_preferences`, so they are still there after restarting the app.
6. **Bottom navigation bar** with Home, Search and Favorites.
7. **Loading and error states**: a loading indicator while fetching, and a readable
   error message with a **Retry** button when a request fails (for example, no internet).

Personalization: own app name, own orange color theme (`ThemeData` with
`ColorScheme.fromSeed`), and an **About** screen (info icon in the app bar) with my name,
student ID and photo.

### Optional extensions implemented

- [x] **Random meal** button on the Home screen (`/random.php`)
- [x] **Filter by area**: "By country" button on the Home screen (`/list.php?a=list` and `/filter.php?a=...`)
- [x] **Dark mode switch** in the app bar (saved with `shared_preferences`)
- [x] **YouTube button** on the detail screen (`url_launcher`)
- [x] **Pull-to-refresh** on the category grid, meal list and area list

## Project structure

```
lib/
  main.dart                    App root (theme, dark mode) and MainShell (app bar + bottom navigation)
  app_info.dart                App name, student name, student ID, photo path
  models/
    category.dart              Category model with fromJson
    meal.dart                  Meal model with fromJson (collects the 20 ingredient fields) and toJson
  services/
    meal_api.dart              MealApi: every TheMealDB request, error handling, null checks
    favorites_storage.dart     Saves favorite meals with shared_preferences
    settings_storage.dart      Saves the dark mode setting
  screens/
    home_screen.dart           Category grid, random meal, by-country button
    meal_list_screen.dart      Meals of a category or an area
    meal_detail_screen.dart    Full recipe, favorite heart, YouTube button
    search_screen.dart         Search by name
    favorites_screen.dart      Saved meals
    area_screen.dart           List of areas (countries)
    about_screen.dart          My name, student ID and photo
  widgets/
    meal_card.dart             One meal row (thumbnail + name), network image with fallback
    status_views.dart          LoadingView, ErrorView (with Retry), EmptyView
test/                          Unit tests (models, API, favorites) and widget tests (screens)
```

## How the data moves

1. A screen (for example `HomeScreen`) calls a method of `MealApi` in `initState`,
   with `await`, and sets `_isLoading = true` with `setState` (spinner is shown).
2. `MealApi` sends a GET request with the `http` package, checks the status code,
   decodes the JSON and turns every item into a `Category` or `Meal` with `fromJson`.
   If the API returns `{"meals": null}` it returns an empty list instead.
   If the request fails it throws an `ApiException` with a readable message.
3. The screen stores the result (or the error message) in its state with `setState`,
   and `build` shows the grid/list, the empty message, or `ErrorView` with Retry.
4. Tapping an item calls `Navigator.push` and passes the data (category name or meal id)
   to the next screen through its constructor.
5. The heart button calls `FavoritesStorage.toggleFavorite`, which saves the meals as
   a list of JSON strings in `shared_preferences`.

## API endpoints used

Base URL: `https://www.themealdb.com/api/json/v1/1`

| Purpose | Endpoint |
|---|---|
| All categories | `/categories.php` |
| Meals in a category | `/filter.php?c=Seafood` |
| Meal details | `/lookup.php?i=52772` |
| Search by name | `/search.php?s=chicken` |
| Random meal | `/random.php` |
| List of areas | `/list.php?a=list` |
| Meals in an area | `/filter.php?a=Italian` |
