import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipe_explorer/app_info.dart';
import 'package:recipe_explorer/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home shows the app name, categories and the bottom bar', (
    tester,
  ) async {
    await tester.pumpWidget(RecipeApp(api: createFakeApi()));
    await tester.pumpAndSettle();

    expect(find.text(AppInfo.appName), findsOneWidget);
    expect(find.text('Beef'), findsOneWidget);
    expect(find.text('Seafood'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
  });

  testWidgets('Error message and Retry button when there is no internet', (
    tester,
  ) async {
    await tester.pumpWidget(RecipeApp(api: createFakeApi(failing: true)));
    await tester.pumpAndSettle();

    expect(find.textContaining('internet connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('Category -> meal list -> detail with ingredients', (
    tester,
  ) async {
    await tester.pumpWidget(RecipeApp(api: createFakeApi()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Seafood'));
    await tester.pumpAndSettle();
    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);

    await tester.tap(find.text('Teriyaki Chicken Casserole'));
    await tester.pumpAndSettle();
    // The test screen is small and the picture is big, so scroll down.
    await tester.scrollUntilVisible(find.text('Category: Chicken'), 200);
    expect(find.text('Category: Chicken'), findsOneWidget);
    expect(find.text('Area: Japanese'), findsOneWidget);
    // The ingredients are further down the page, so scroll to them.
    await tester.scrollUntilVisible(find.text('3/4 cup soy sauce'), 200);
    expect(find.text('3/4 cup soy sauce'), findsOneWidget);
  });

  testWidgets('Search shows a clear message when nothing is found', (
    tester,
  ) async {
    await tester.pumpWidget(RecipeApp(api: createFakeApi()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.textContaining('No meals found for "xyz"'), findsOneWidget);
  });

  testWidgets('Heart button saves a meal and it shows in Favorites', (
    tester,
  ) async {
    await tester.pumpWidget(RecipeApp(api: createFakeApi()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Seafood'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teriyaki Chicken Casserole'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsWidgets);

    // Go back to the home screen twice, then open the Favorites tab.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
  });
}
