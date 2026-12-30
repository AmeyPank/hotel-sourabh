import 'package:flutter/foundation.dart';
import '../data/hotel_repository.dart';
import '../models/models.dart';
import '../services/storage_service.dart';

/// Lightweight scalable app state managing navigation, dining bag, and saved requests.
class AppState extends ChangeNotifier {
  final StorageService _storage;

  AppState({StorageService? storage}) : _storage = storage ?? StorageService();

  int _tabIndex = 0;
  int get tabIndex => _tabIndex;

  final Map<String, int> _cart = {};
  Map<String, int> get cart => Map.unmodifiable(_cart);

  List<SavedRequest> _requests = [];
  List<SavedRequest> get requests => List.unmodifiable(_requests);

  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> init() async {
    if (_loaded) return;
    _requests = await _storage.loadRequests();
    _loaded = true;
    notifyListeners();
  }

  void setTab(int index) {
    if (_tabIndex == index) return;
    _tabIndex = index;
    notifyListeners();
  }

  int quantityOf(String itemId) => _cart[itemId] ?? 0;

  int get cartItemCount =>
      _cart.values.fold<int>(0, (sum, qty) => sum + qty);

  int get cartTotal {
    var total = 0;
    for (final entry in _cart.entries) {
      final item = HotelRepository.menuItems.firstWhere(
        (m) => m.id == entry.key,
        orElse: () => const MenuItemModel(
          id: '',
          name: '',
          category: '',
          description: '',
          indicativePrice: 0,
          section: MenuSection.restaurant,
          isVeg: true,
        ),
      );
      total += item.indicativePrice * entry.value;
    }
    return total;
  }

  List<(MenuItemModel, int)> get cartEntries {
    final result = <(MenuItemModel, int)>[];
    for (final entry in _cart.entries) {
      final matches = HotelRepository.menuItems.where((m) => m.id == entry.key);
      if (matches.isNotEmpty && entry.value > 0) {
        result.add((matches.first, entry.value));
      }
    }
    return result;
  }

  void incrementItem(String itemId) {
    _cart[itemId] = (_cart[itemId] ?? 0) + 1;
    notifyListeners();
  }

  void decrementItem(String itemId) {
    final current = _cart[itemId] ?? 0;
    if (current <= 1) {
      _cart.remove(itemId);
    } else {
      _cart[itemId] = current - 1;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<void> addRequest(SavedRequest request) async {
    _requests = [request, ..._requests];
    notifyListeners();
    await _storage.saveRequests(_requests);
  }

  Future<void> removeRequest(String id) async {
    _requests = _requests.where((r) => r.id != id).toList();
    notifyListeners();
    await _storage.saveRequests(_requests);
  }

  Future<void> clearAllRequests() async {
    _requests = [];
    notifyListeners();
    await _storage.saveRequests(_requests);
  }
}
