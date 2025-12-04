import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/category.dart';
import '../widgets/category_card.dart';
import 'meals_by_category_screen.dart';
import 'meal_detail_screen.dart';
import 'favorites_screen.dart';
import '../services/notification_service.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});
  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ApiService api = ApiService();
  List<Category> _all = [];
  List<Category> _filtered = [];
  bool _loading = true;
  final TextEditingController _searchC = TextEditingController();

  @override
  void initState() {
    super.initState();
    api.fetchCategories().then((list) {
      setState(() {
        _all = list;
        _filtered = list;
        _loading = false;
      });
    }).catchError((e) {
      setState(() => _loading = false);
    });
  }

  void _onSearch(String q) {
    setState(() {
      _filtered = q.isEmpty ? _all : _all.where((c) => c.strCategory.toLowerCase().contains(q.toLowerCase())).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории јадења'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
            tooltip: 'Мои омилени јадења',
          ),
          IconButton(
            icon: const Icon(Icons.casino),
            onPressed: () async {
              final meal = await api.fetchRandomMeal();
              Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(meal: meal)));
            },
            tooltip: 'Случајно јаденје',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchC,
              onChanged: _onSearch,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Пребарај категории', border: OutlineInputBorder()),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _filtered.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, childAspectRatio: 0.9, crossAxisSpacing: 8, mainAxisSpacing: 8
              ),
              itemBuilder: (context, index) {
                final cat = _filtered[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => MealsByCategoryScreen(category: cat.strCategory)));
                  },
                  child: CategoryCard(category: cat),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
