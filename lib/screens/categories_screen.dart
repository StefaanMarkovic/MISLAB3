
import 'package:flutter/material.dart';

import '../models/meal_category.dart';
import '../services/meal_api_service.dart';
import '../widgets/category_card.dart';

class CategoriesScreen extends StatefulWidget {
  final ValueChanged<MealCategory> onCategorySelected;
  final VoidCallback onRandomRecipe;
  final VoidCallback onOpenFavorites;


  const CategoriesScreen({
    super.key,
    required this.onCategorySelected,
    required this.onRandomRecipe, required this.onOpenFavorites,
  });

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealApiService _api = MealApiService();
  late Future<List<MealCategory>> _categoriesFuture;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _api.getCategories();
  }

  void _retry() {
    setState(() {
      _categoriesFuture = _api.getCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории на јадења'),
        actions: [
          IconButton(
            tooltip: 'Омилени рецепти',
            icon: const Icon(Icons.favorite_outline),
            onPressed: widget.onOpenFavorites,
          ),
          IconButton(
            tooltip: 'Рандом рецепт',
            icon: const Icon(Icons.casino_outlined),
            onPressed: widget.onRandomRecipe,
          ),

        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Пребарај категорија',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => _search = value.trim().toLowerCase());
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<MealCategory>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Не може да се вчитаат категориите.'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _retry,
                          child: const Text('Обиди се повторно'),
                        ),
                      ],
                    ),
                  );
                }

                final categories = (snapshot.data ?? <MealCategory>[])
                    .where(
                      (category) =>
                      category.name.toLowerCase().contains(_search),
                )
                    .toList();

                if (categories.isEmpty) {
                  return const Center(child: Text('Нема пронајдени категории.'));
                }

                return ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return CategoryCard(
                      category: category,
                      onTap: () => widget.onCategorySelected(category),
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