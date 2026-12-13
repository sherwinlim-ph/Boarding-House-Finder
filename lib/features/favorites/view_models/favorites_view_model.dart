import 'package:flutter/foundation.dart';

import 'package:boarding_house_finder/features/favorites/data/favorites_repository.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';

/// MVVM ViewModel for saved favorite boarding houses.
class FavoritesViewModel extends ChangeNotifier {
  FavoritesViewModel({FavoritesRepository? repository})
    : _repository = repository ?? FavoritesRepository();

  final FavoritesRepository _repository;

  List<BoardingHouse> _favorites = const [];
  bool _isLoading = false;
  String? _activeUid;

  List<BoardingHouse> get favorites => _favorites;
  bool get isLoading => _isLoading;
  Set<String> get favoriteIds => _favorites.map((e) => e.id).toSet();

  bool isFavorite(String listingId) =>
      _favorites.any((item) => item.id == listingId);

  Future<void> load({String? uid}) async {
    _activeUid = uid;
    _isLoading = true;
    notifyListeners();
    try {
      _favorites = await _repository.loadFavorites(uid: uid);
    } catch (e) {
      debugPrint('FavoritesViewModel load error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleFavorite(BoardingHouse listing) async {
    final currentlySaved = isFavorite(listing.id);
    if (currentlySaved) {
      _favorites = _favorites.where((e) => e.id != listing.id).toList();
      notifyListeners();
      try {
        await _repository.removeFavorite(listing.id, uid: _activeUid);
      } catch (e) {
        debugPrint('FavoritesViewModel remove error: $e');
      }
      return false;
    } else {
      _favorites = [listing, ..._favorites];
      notifyListeners();
      try {
        await _repository.addFavorite(listing, uid: _activeUid);
      } catch (e) {
        debugPrint('FavoritesViewModel add error: $e');
      }
      return true;
    }
  }
}
