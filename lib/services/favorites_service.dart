import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/meal_summary.dart';

class FavoritesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get the current user ID or use a default guest ID
  String get _userId {
    return _auth.currentUser?.uid ?? 'guest_user';
  }

  String get _favoritesCollection => 'users/$_userId/favorites';

  /// Add a meal to favorites
  Future<void> addFavorite(MealSummary meal) async {
    try {
      await _firestore.collection(_favoritesCollection).doc(meal.idMeal).set({
        'idMeal': meal.idMeal,
        'strMeal': meal.strMeal,
        'strMealThumb': meal.strMealThumb,
        'addedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add favorite: $e');
    }
  }

  /// Remove a meal from favorites
  Future<void> removeFavorite(String mealId) async {
    try {
      await _firestore.collection(_favoritesCollection).doc(mealId).delete();
    } catch (e) {
      throw Exception('Failed to remove favorite: $e');
    }
  }

  /// Check if a meal is in favorites
  Future<bool> isFavorite(String mealId) async {
    try {
      final doc = await _firestore.collection(_favoritesCollection).doc(mealId).get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  /// Get all favorite meals
  Future<List<MealSummary>> getFavorites() async {
    try {
      final snapshot = await _firestore
          .collection(_favoritesCollection)
          .orderBy('addedAt', descending: true)
          .get();
      
      return snapshot.docs
          .map((doc) => MealSummary(
                idMeal: doc['idMeal'] as String,
                strMeal: doc['strMeal'] as String,
                strMealThumb: doc['strMealThumb'] as String,
              ))
          .toList();
    } catch (e) {
      throw Exception('Failed to load favorites: $e');
    }
  }

  /// Stream of favorite meals (for real-time updates)
  Stream<List<MealSummary>> getFavoritesStream() {
    return _firestore
        .collection(_favoritesCollection)
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MealSummary(
                idMeal: doc['idMeal'] as String,
                strMeal: doc['strMeal'] as String,
                strMealThumb: doc['strMealThumb'] as String,
              ))
          .toList();
    });
  }
}
