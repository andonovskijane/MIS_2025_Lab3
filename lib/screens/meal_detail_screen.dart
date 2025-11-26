import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../models/meal_detail.dart';

class MealDetailScreen extends StatelessWidget {
  final MealDetail meal;
  const MealDetailScreen({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(meal.strMeal)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CachedNetworkImage(
            imageUrl: meal.strMealThumb,
            imageBuilder: (context, imageProvider) => Image(
              image: imageProvider,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            ),
          ),
          const SizedBox(height: 12),
          Text(meal.strMeal, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Категорија: ${meal.strCategory} • Кујна: ${meal.strArea}'),
          const SizedBox(height: 12),
          const Text('Инструкции', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(meal.strInstructions),
          const SizedBox(height: 12),
          const Text('Состојки', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...meal.ingredients.entries.map((e) => Text('- ${e.key} : ${e.value}')),
          const SizedBox(height: 12),
          if (meal.strYoutube.isNotEmpty)
            ElevatedButton.icon(
              icon: const Icon(Icons.play_circle_fill),
              label: const Text('YouTube'),
              onPressed: () => launchYoutube(meal.strYoutube),
            ),
        ]),
      ),
    );
  }

  void launchYoutube(String url) {
    if (url.isEmpty) return;
    final normalized = url.startsWith('http') ? url : 'https://$url';
    launchUrlString(normalized);
  }
}
