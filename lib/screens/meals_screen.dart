
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../models/meal_category.dart';
import '../services/meal_api_service.dart';
import '../widgets/meal_card.dart';
import '../services/favorites_service.dart';
class MealsScreen extends StatefulWidget {
  final MealCategory category;
  final ValueChanged<MealSummary> onMealSelected;

  const MealsScreen({
    super.key,
    required this.category,
    required this.onMealSelected,
  });

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final MealApiService _api = MealApiService();
  late Future<List<MealSummary>> _mealsFuture;
  Timer? _searchTimer;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _mealsFuture = _api.getMealsByCategory(widget.category.name);
  }

  void _search(String value) {
    _searchTimer?.cancel();
    _query = value.trim();

    if (_query.isEmpty) {
      setState(() {
        _mealsFuture = _api.getMealsByCategory(widget.category.name);
      });
      return;
    }

    _searchTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _mealsFuture = _api.searchMealsInCategory(
          _query,
          widget.category.name,
        );
      });
    });
  }

  void _retry() {
    setState(() {
      _mealsFuture = _query.isEmpty
          ? _api.getMealsByCategory(widget.category.name)
          : _api.searchMealsInCategory(_query, widget.category.name);
    });
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.name)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Пребарај јадење во оваа категорија',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _search,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<MealSummary>>(
              future: _mealsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Не може да се вчитаат јадењата.'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _retry,
                          child: const Text('Обиди се повторно'),
                        ),
                      ],
                    ),
                  );
                }

                final meals = snapshot.data ?? <MealSummary>[];

                if (meals.isEmpty) {
                  return const Center(child: Text('Нема пронајдени јадења.'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate:
                  const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: meals.length,
                  itemBuilder: (context, index) {
                    final meal = meals[index];
                    return ListenableBuilder(
                      listenable: FavoritesService.instance,
                      builder: (context, child) => MealCard(
                        meal: meal,
                        onTap: () => widget.onMealSelected(meal),
                        isFavorite: FavoritesService.instance.isFavorite(meal.id),
                        onFavoritePressed: () async {
                          try {
                            await FavoritesService.instance.toggle(meal);
                          } catch (error) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Не може да се зачува омилениот рецепт.'),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}