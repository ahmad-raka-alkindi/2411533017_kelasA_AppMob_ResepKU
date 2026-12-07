import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:resepku/models/recipe.dart';
import 'package:resepku/pages/detail_page.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/services/recipe_service.dart';

import 'fakes.dart';

void main() {
  testWidgets('renders cooking instructions in the sliver scroll view', (
    tester,
  ) async {
    final service = RecipeService(
      client: MockClient((request) async => http.Response('', 500)),
    );
    addTearDown(service.close);

    const recipe = Recipe(
      id: 1,
      name: 'Resep uji',
      cuisine: 'Indonesia',
      difficulty: 'Mudah',
      prepTimeMinutes: 5,
      cookTimeMinutes: 10,
      servings: 2,
      caloriesPerServing: 100,
      rating: 4.5,
      image: 'https://example.com/recipe.jpg',
      ingredients: ['Bahan uji'],
      instructions: ['Langkah uji'],
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FavoriteProvider()),
          Provider<RecipeService>.value(value: service),
        ],
        child: const MaterialApp(home: DetailPage(recipe: recipe)),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Langkah'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Langkah uji'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Langkah uji'), findsOneWidget);
  });

  testWidgets('double-tapping the recipe image adds a favorite only once', (
    tester,
  ) async {
    final service = RecipeService(
      client: MockClient((request) async => http.Response('', 500)),
    );
    addTearDown(service.close);
    final favorites = FavoriteProvider(MemoryFavoriteStore());

    const recipe = Recipe(
      id: 2,
      name: 'Resep ketuk',
      cuisine: 'Indonesia',
      difficulty: 'Mudah',
      prepTimeMinutes: 5,
      cookTimeMinutes: 10,
      servings: 2,
      caloriesPerServing: 100,
      rating: 4.5,
      image: '',
      ingredients: ['Bahan uji'],
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: favorites),
          Provider<RecipeService>.value(value: service),
        ],
        child: const MaterialApp(home: DetailPage(recipe: recipe)),
      ),
    );
    await tester.pump();

    final photo = find.byKey(const Key('detail-recipe-photo'));
    final position = tester.getCenter(photo);
    await tester.tapAt(position);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(position);
    await tester.pump(const Duration(milliseconds: 100));
    expect(favorites.count, 1);
    expect(find.byKey(const Key('favorite-animation-heart')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 700));
    expect(favorites.count, 1);

    await tester.tapAt(position);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(position);
    await tester.pump(const Duration(milliseconds: 100));
    expect(favorites.count, 1);
  });
}
