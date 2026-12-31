import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../data/hotel_repository.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

/// Central app state managing navigation, dining bag, authentication,
/// user profile/preferences, saved requests, and admin dashboard data.
class AppState extends ChangeNotifier {
  final StorageService _storage;
  final AuthService? _auth;
  final FirestoreService? _firestore;
  final bool firebaseEnabled;

  AppState({
    StorageService? storage,
    AuthService? auth,
    FirestoreService? firestore,
    this.firebaseEnabled = false,
  })  : _storage = storage ?? StorageService(),
        // ignore: prefer_initializing_formals
        _auth = auth,
        // ignore: prefer_initializing_formals
        _firestore = firestore;

  int _tabIndex = 0;
  int get tabIndex => _tabIndex;

  final Map<String, int> _cart = {};
  Map<String, int> get cart => Map.unmodifiable(_cart);

  List<SavedRequest> _requests = [];
  List<SavedRequest> get requests => List.unmodifiable(_requests);

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isGuest => _currentUser?.isGuest ?? false;

  bool _loaded = false;
  bool get loaded => _loaded;

  bool _authBusy = false;
  bool get authBusy => _authBusy;

  String? _authError;
  String? get authError => _authError;

  PhoneOtpSession? _activeOtpSession;
  PhoneOtpSession? get activeOtpSession => _activeOtpSession;

  // Admin panel state
  List<AppUser> _adminUsers = [];
  List<AppUser> get adminUsers => List.unmodifiable(_adminUsers);
  List<SavedRequest> _adminRequests = [];
  List<SavedRequest> get adminRequests => List.unmodifiable(_adminRequests);
  bool _adminLoading = false;
  bool get adminLoading => _adminLoading;
  String? _adminError;
  String? get adminError => _adminError;

  Future<void> init() async {
    if (_loaded) return;
    _requests = await _storage.loadRequests();

    if (firebaseEnabled && _auth != null && _firestore != null) {
      final existingUser = _auth.currentUser;
      if (existingUser != null) {
        await _syncSignedInUser(existingUser);
      }
    }

    _loaded = true;
    notifyListeners();
  }

  void clearAuthError() {
    if (_authError != null) {
      _authError = null;
      notifyListeners();
    }
  }

  void resetOtpSession() {
    _activeOtpSession = null;
    _authError = null;
    notifyListeners();
  }

  Future<void> _syncSignedInUser(User fbUser, {String? nameHint}) async {
    if (_auth == null || _firestore == null) return;
    try {
      final provider = _auth.providerOf(fbUser);
      final profile = await _firestore.ensureUserProfile(
        firebaseUser: fbUser,
        provider: provider,
        nameHint: nameHint,
      );
      _currentUser = profile;
      final remoteRequests = await _firestore.fetchUserRequests(profile.uid);
      _requests = remoteRequests;
      await _storage.saveRequests(_requests);
    } catch (_) {
      // Keep authenticated session locally even if Firestore API isn't enabled yet.
      final now = DateTime.now();
      _currentUser = AppUser(
        uid: fbUser.uid,
        authProvider: _auth.providerOf(fbUser),
        name: (nameHint ?? fbUser.displayName ?? '').trim(),
        phone: (fbUser.phoneNumber ?? '').trim(),
        email: (fbUser.email ?? '').trim(),
        isGuest: fbUser.isAnonymous,
        createdAt: now,
        updatedAt: now,
        lastActiveAt: now,
      );
      _authError =
          'Signed in, but could not sync database yet. Enable Cloud Firestore in Firebase Console.';
    }
    notifyListeners();
  }

  Future<bool> signInWithGoogle() async {
    if (!firebaseEnabled || _auth == null) {
      _authError = 'Firebase is not initialized yet.';
      notifyListeners();
      return false;
    }
    _authBusy = true;
    _authError = null;
    notifyListeners();
    try {
      final cred = await _auth.signInWithGoogle();
      if (cred.user != null) {
        await _syncSignedInUser(cred.user!);
      }
      return cred.user != null;
    } catch (e) {
      _authError = _auth.friendlyMessage(e);
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<bool> sendPhoneOtp(String rawDigits, {int? resendToken}) async {
    if (!firebaseEnabled || _auth == null) {
      _authError = 'Firebase is not initialized yet.';
      notifyListeners();
      return false;
    }
    final cleaned = rawDigits.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length < 10) {
      _authError = 'Please enter a valid 10-digit mobile number.';
      notifyListeners();
      return false;
    }
    final e164 = cleaned.length == 10 ? '+91$cleaned' : '+$cleaned';

    _authBusy = true;
    _authError = null;
    notifyListeners();
    try {
      var codeSent = false;
      final session = await _auth.sendPhoneOtp(
        phoneNumber: e164,
        forceResendingToken: resendToken,
        onAutoVerified: (cred) async {
          if (cred.user != null) {
            await _syncSignedInUser(cred.user!);
          }
        },
        onError: (msg) {
          _authError = msg;
          _authBusy = false;
          notifyListeners();
        },
        onCodeSent: (s) {
          codeSent = true;
          _activeOtpSession = s;
          _authBusy = false;
          notifyListeners();
        },
      );
      if (session.webConfirmation != null || session.verificationId != null) {
        _activeOtpSession = session;
        codeSent = true;
      }
      return codeSent || _activeOtpSession != null;
    } catch (e) {
      _authError = _auth.friendlyMessage(e);
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<bool> verifyPhoneOtp(String smsCode, {String? nameHint}) async {
    if (!firebaseEnabled || _auth == null || _activeOtpSession == null) {
      _authError = 'Please request an OTP first.';
      notifyListeners();
      return false;
    }
    final code = smsCode.trim();
    if (code.length < 6) {
      _authError = 'Enter the 6-digit OTP code.';
      notifyListeners();
      return false;
    }
    _authBusy = true;
    _authError = null;
    notifyListeners();
    try {
      final cred = await _auth.verifyPhoneOtp(
        session: _activeOtpSession!,
        smsCode: code,
      );
      if (cred.user != null) {
        _activeOtpSession = null;
        await _syncSignedInUser(cred.user!, nameHint: nameHint);
        return true;
      }
      return false;
    } catch (e) {
      _authError = _auth.friendlyMessage(e);
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  /// Skip step: signs in anonymously so the guest still gets a real Firebase UID saved in Firestore.
  Future<bool> continueAsGuest() async {
    if (!firebaseEnabled || _auth == null) {
      _authError = 'Firebase is not initialized yet.';
      notifyListeners();
      return false;
    }
    _authBusy = true;
    _authError = null;
    notifyListeners();
    try {
      final cred = await _auth.signInAsGuest();
      if (cred.user != null) {
        await _syncSignedInUser(cred.user!);
        return true;
      }
      return false;
    } catch (e) {
      _authError = _auth.friendlyMessage(e);
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<bool> saveProfile({
    required String name,
    required String phone,
    required String email,
    required UserPreferences preferences,
  }) async {
    final user = _currentUser;
    if (user == null) return false;
    final now = DateTime.now();
    final updated = user.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
      preferences: preferences,
      updatedAt: now,
      lastActiveAt: now,
    );
    _currentUser = updated;
    notifyListeners();

    if (firebaseEnabled && _firestore != null) {
      try {
        _currentUser = await _firestore.saveUserProfile(updated);
        notifyListeners();
        return true;
      } catch (_) {
        _authError = 'Could not save to cloud database. Please retry.';
        notifyListeners();
        return false;
      }
    }
    return true;
  }

  Future<void> signOut() async {
    if (firebaseEnabled && _auth != null) {
      try {
        await _auth.signOut();
      } catch (_) {}
    }
    _currentUser = null;
    _activeOtpSession = null;
    _authError = null;
    _requests = [];
    _adminUsers = [];
    _adminRequests = [];
    await _storage.saveRequests(_requests);
    notifyListeners();
  }

  // ---- Admin Panel methods ----

  Future<void> loadAdminData() async {
    if (!isAdmin || !firebaseEnabled || _firestore == null) return;
    _adminLoading = true;
    _adminError = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _firestore.fetchAllUsers(),
        _firestore.fetchAllRequests(),
      ]);
      _adminUsers = results[0] as List<AppUser>;
      _adminRequests = results[1] as List<SavedRequest>;
    } catch (e) {
      _adminError = 'Could not load admin data: $e';
    } finally {
      _adminLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateRequestStatus(String requestId, RequestStatus status) async {
    if (!isAdmin || !firebaseEnabled || _firestore == null) return false;
    try {
      await _firestore.updateRequestStatus(requestId, status);
      final now = DateTime.now();
      _adminRequests = _adminRequests
          .map((r) => r.id == requestId
              ? r.copyWith(status: status, updatedAt: now)
              : r)
          .toList();
      _requests = _requests
          .map((r) => r.id == requestId
              ? r.copyWith(status: status, updatedAt: now)
              : r)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _adminError = 'Could not update request status: $e';
      notifyListeners();
      return false;
    }
  }

  // ---- Navigation & Cart ----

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
    final tagged = request.copyWith(
      userId: _currentUser?.uid ?? '',
      userName: _currentUser?.name ?? '',
      userPhone: _currentUser?.phone ?? '',
      status: RequestStatus.newRequest,
      updatedAt: DateTime.now(),
    );
    _requests = [tagged, ..._requests];
    notifyListeners();
    await _storage.saveRequests(_requests);

    if (firebaseEnabled && _firestore != null && _currentUser != null) {
      try {
        await _firestore.addRequest(tagged);
      } catch (_) {
        // Keep local copy even if offline; Firestore will sync when back online.
      }
    }
  }

  Future<void> removeRequest(String id) async {
    _requests = _requests.where((r) => r.id != id).toList();
    notifyListeners();
    await _storage.saveRequests(_requests);

    if (firebaseEnabled && _firestore != null && _currentUser != null) {
      try {
        await _firestore.deleteRequest(id);
      } catch (_) {}
    }
  }

  Future<void> clearAllRequests() async {
    final ids = _requests.map((r) => r.id).toList();
    _requests = [];
    notifyListeners();
    await _storage.saveRequests(_requests);

    if (firebaseEnabled && _firestore != null && _currentUser != null) {
      for (final id in ids) {
        try {
          await _firestore.deleteRequest(id);
        } catch (_) {}
      }
    }
  }
}
