import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal_summary.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class MealsByCategoryScreen extends StatefulWidget {
  final String category;
  const MealsByCategoryScreen({super.key, required this.category});

  @override
  State<MealsByCategoryScreen> createState() => _MealsByCategoryScreenState();
}

class _MealsByCategoryScreenState extends State<MealsByCategoryScreen> {
  final ApiService api = ApiService();
  List<MealSummary> _meals = [];
  List<MealSummary> _filtered = [];
  bool _loading = true;
  final TextEditingController _searchC = TextEditingController();

  @override
  void initState() {
    super.initState();
    api.fetchMealsByCategory(widget.category).then((list) {
      setState(() {
        _meals = list;
        _filtered = list;
        _loading = false;
      });
    }).catchError((e) {
      setState(() {
        _loading = false;
      });
    });
  }

  void _onSearch(String q) async {
    if (q.isEmpty) return setState(() => _filtered = _meals);
    final results = await api.searchMeals(q);
    setState(() => _filtered = results);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchC,
              onChanged: _onSearch,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Пребарај јадења во категорија', border: OutlineInputBorder()),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _filtered.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.85, crossAxisSpacing: 8, mainAxisSpacing: 8),
              itemBuilder: (context, index) {
                final meal = _filtered[index];
                return GestureDetector(
                  onTap: () async {
                    final detail = await api.lookupMealById(meal.idMeal);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(meal: detail)));
                  },
                  child: MealCard(meal: meal),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
