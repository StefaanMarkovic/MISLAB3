import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/categories_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/meal_detail_screen.dart';
import 'screens/meals_screen.dart';
import 'services/daily_reminder_service.dart';
import 'services/favorites_service.dart';
import 'services/push_messaging_service.dart';

final recipeNavigatorKey = GlobalKey<NavigatorState>();

void openRandomRecipe() {
  recipeNavigatorKey.currentState?.push(
    MaterialPageRoute<void>(
      builder: (_) => const MealDetailScreen.random(),
    ),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FavoritesService.instance.load();

  DailyReminderService.instance.onOpenRandomRecipe = openRandomRecipe;
  try {
    await DailyReminderService.instance.initialize();
  } catch (error) {
    debugPrint('Notification setup failed: $error');
  }

  PushMessagingService.instance.onOpenRandomRecipe = openRandomRecipe;
  try {
    await PushMessagingService.instance.initialize();
  } catch (error) {
    debugPrint('Firebase Messaging setup failed: $error');
  }

  runApp(const RecipeApp());

  if (DailyReminderService.instance.openedFromNotification ||
      PushMessagingService.instance.openedFromPush) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      openRandomRecipe();
    });
  }
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Рецепти',
      debugShowCheckedModeBanner: false,
      navigatorKey: recipeNavigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const RecipeHome(),
    );
  }
}

class RecipeHome extends StatelessWidget {
  const RecipeHome({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoriesScreen(
      onCategorySelected: (category) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MealsScreen(
              category: category,
              onMealSelected: (meal) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MealDetailScreen(mealId: meal.id),
                  ),
                );
              },
            ),
          ),
        );
      },
      onOpenFavorites: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => FavoritesScreen(
              onMealSelected: (meal) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MealDetailScreen(mealId: meal.id),
                  ),
                );
              },
            ),
          ),
        );
      },
      onRandomRecipe: openRandomRecipe,
    );
  }
}