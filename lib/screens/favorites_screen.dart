
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../widgets/meal_card.dart';

class FavoritesScreen extends StatelessWidget {
  final ValueChanged<MealSummary> onMealSelected;

  const FavoritesScreen({
    super.key,
    required this.onMealSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Омилени рецепти')),
      body: ListenableBuilder(
        listenable: FavoritesService.instance,
        builder: (context, child) {
          final meals = FavoritesService.instance.meals;

          if (meals.isEmpty) {
            return const Center(
              child: Text('Сè уште немаш додадено омилени рецепти.'),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 0.85,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];
              return MealCard(
                meal: meal,
                onTap: () => onMealSelected(meal),
                isFavorite: true,
                onFavoritePressed: () async {
                  try {
                    await FavoritesService.instance.toggle(meal);
                  } catch (error) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Не може да се ажурираат омилените.'),
                      ),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}