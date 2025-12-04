import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/meal_summary.dart';
import '../services/favorites_service.dart';

class MealCard extends StatefulWidget {
  final MealSummary meal;
  final VoidCallback? onFavoriteChanged;

  const MealCard({
    super.key,
    required this.meal,
    this.onFavoriteChanged,
  });

  @override
  State<MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<MealCard> {
  final FavoritesService _favoritesService = FavoritesService();
  late Future<bool> _isFavoriteFuture;

  @override
  void initState() {
    super.initState();
    _isFavoriteFuture = _favoritesService.isFavorite(widget.meal.idMeal);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: CachedNetworkImage(
                  imageUrl: widget.meal.strMealThumb,
                  imageBuilder: (context, imageProvider) => Image(
                    image: imageProvider,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  widget.meal.strMeal,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          // Favorite button
          Positioned(
            top: 8,
            right: 8,
            child: FutureBuilder<bool>(
              future: _isFavoriteFuture,
              builder: (context, snapshot) {
                bool isFavorite = snapshot.data ?? false;
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  child: IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.grey,
                      size: 20,
                    ),
                    onPressed: () async {
                      try {
                        if (isFavorite) {
                          await _favoritesService
                              .removeFavorite(widget.meal.idMeal);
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
                          await _favoritesService.addFavorite(widget.meal);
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
                        widget.onFavoriteChanged?.call();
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
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}