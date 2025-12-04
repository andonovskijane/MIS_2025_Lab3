import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../models/meal_detail.dart';
import '../models/meal_summary.dart';
import '../services/favorites_service.dart';

class MealDetailScreen extends StatefulWidget {
  final MealDetail meal;
  const MealDetailScreen({super.key, required this.meal});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final FavoritesService _favoritesService = FavoritesService();
  late Future<bool> _isFavoriteFuture;

  @override
  void initState() {
    super.initState();
    _isFavoriteFuture = _favoritesService.isFavorite(widget.meal.idMeal);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meal.strMeal),
        actions: [
          FutureBuilder<bool>(
            future: _isFavoriteFuture,
            builder: (context, snapshot) {
              bool isFavorite = snapshot.data ?? false;
              return IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.white,
                ),
                onPressed: () async {
                  try {
                    if (isFavorite) {
                      await _favoritesService.removeFavorite(widget.meal.idMeal);
                      setState(() => _isFavoriteFuture =
                          _favoritesService.isFavorite(widget.meal.idMeal));
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Отстранено од омилени'),
                          ),
                        );
                      }
                    } else {
                      await _favoritesService.addFavorite(
                        MealSummary(
                          idMeal: widget.meal.idMeal,
                          strMeal: widget.meal.strMeal,
                          strMealThumb: widget.meal.strMealThumb,
                        ),
                      );
                      setState(() => _isFavoriteFuture =
                          _favoritesService.isFavorite(widget.meal.idMeal));
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Додадено на омилени'),
                          ),
                        );
                      }
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: ${e.toString()}'),
                        ),
                      );
                    }
                  }
                },
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CachedNetworkImage(
            imageUrl: widget.meal.strMealThumb,
            imageBuilder: (context, imageProvider) => Image(
              image: imageProvider,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            ),
          ),
          const SizedBox(height: 12),
          Text(widget.meal.strMeal, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Категорија: ${widget.meal.strCategory} • Кујна: ${widget.meal.strArea}'),
          const SizedBox(height: 12),
          const Text('Инструкции', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(widget.meal.strInstructions),
          const SizedBox(height: 12),
          const Text('Состојки', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...widget.meal.ingredients.entries.map((e) => Text('- ${e.key} : ${e.value}')),
          const SizedBox(height: 12),
          if (widget.meal.strYoutube.isNotEmpty)
            ElevatedButton.icon(
              icon: const Icon(Icons.play_circle_fill),
              label: const Text('YouTube'),
              onPressed: () => launchYoutube(widget.meal.strYoutube),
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
