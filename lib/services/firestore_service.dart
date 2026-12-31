import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';

/// Cloud Firestore persistence for Hotel Sourabh users, preferences, requests, and Admin Panel.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('requests');

  AppUser _userFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    DateTime toDate(Object? v) {
      if (v is Timestamp) return v.toDate();
      if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
      return DateTime.now();
    }

    final created = toDate(data['createdAt']);
    return AppUser(
      uid: data['uid'] as String? ?? doc.id,
      authProvider: AuthProviderType.values.firstWhere(
        (e) => e.name == data['authProvider'],
        orElse: () => AuthProviderType.anonymous,
      ),
      role: data['role'] == 'admin' ? UserRole.admin : UserRole.user,
      name: data['name'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      email: data['email'] as String? ?? '',
      isGuest: data['isGuest'] as bool? ?? false,
      preferences: UserPreferences.fromMap(
        data['preferences'] is Map<String, dynamic>
            ? data['preferences'] as Map<String, dynamic>
            : null,
      ),
      createdAt: created,
      updatedAt: toDate(data['updatedAt']),
      lastActiveAt: toDate(data['lastActiveAt']),
    );
  }

  SavedRequest _requestFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    DateTime toDate(Object? v) {
      if (v is Timestamp) return v.toDate();
      if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
      return DateTime.now();
    }

    final created = toDate(data['createdAt']);
    return SavedRequest(
      id: data['id'] as String? ?? doc.id,
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      userPhone: data['userPhone'] as String? ?? '',
      type: RequestType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => RequestType.room,
      ),
      title: data['title'] as String? ?? '',
      summary: data['summary'] as String? ?? '',
      whatsappMessage: data['whatsappMessage'] as String? ?? '',
      status: RequestStatus.fromKey(data['status'] as String?),
      createdAt: created,
      updatedAt: toDate(data['updatedAt']),
    );
  }

  Map<String, dynamic> _userPayload(AppUser user, {bool isCreate = false}) {
    final now = Timestamp.now();
    return {
      'uid': user.uid,
      'authProvider': user.authProvider.name,
      // Users can never self-assign admin; role stays immutable on update.
      'role': isCreate ? UserRole.user.name : user.role.name,
      'name': user.name.trim(),
      'phone': user.phone.trim(),
      'email': user.email.trim(),
      'isGuest': user.isGuest,
      'preferences': user.preferences.toMap(),
      'createdAt': isCreate ? now : Timestamp.fromDate(user.createdAt),
      'updatedAt': now,
      'lastActiveAt': now,
    };
  }

  /// Creates the user document on first sign-in (including anonymous Skip/Guest),
  /// or refreshes `lastActiveAt` and empty profile fields without touching `role`.
  Future<AppUser> ensureUserProfile({
    required User firebaseUser,
    required AuthProviderType provider,
    String? nameHint,
  }) async {
    final ref = _users.doc(firebaseUser.uid);
    final existing = await ref.get();
    final now = DateTime.now();

    if (!existing.exists) {
      final newUser = AppUser(
        uid: firebaseUser.uid,
        authProvider: provider,
        role: UserRole.user,
        name: (nameHint ?? firebaseUser.displayName ?? '').trim(),
        phone: (firebaseUser.phoneNumber ?? '').trim(),
        email: (firebaseUser.email ?? '').trim(),
        isGuest: firebaseUser.isAnonymous,
        preferences: const UserPreferences(),
        createdAt: now,
        updatedAt: now,
        lastActiveAt: now,
      );
      await ref.set(_userPayload(newUser, isCreate: true));
      return newUser;
    }

    final current = _userFromDoc(existing);
    final mergedName = current.name.isNotEmpty
        ? current.name
        : (nameHint ?? firebaseUser.displayName ?? '').trim();
    final mergedPhone = current.phone.isNotEmpty
        ? current.phone
        : (firebaseUser.phoneNumber ?? '').trim();
    final mergedEmail = current.email.isNotEmpty
        ? current.email
        : (firebaseUser.email ?? '').trim();

    final updated = current.copyWith(
      authProvider: provider,
      name: mergedName,
      phone: mergedPhone,
      email: mergedEmail,
      isGuest: firebaseUser.isAnonymous,
      updatedAt: now,
      lastActiveAt: now,
    );
    await ref.set(_userPayload(updated, isCreate: false));
    return updated;
  }

  /// Saves user's name, contact details, and hospitality preferences.
  Future<AppUser> saveUserProfile(AppUser user) async {
    final now = DateTime.now();
    final updated = user.copyWith(updatedAt: now, lastActiveAt: now);
    await _users.doc(user.uid).set(_userPayload(updated, isCreate: false));
    return updated;
  }

  /// Fetches requests for [userId], sorted client-side to avoid requiring composite indexes.
  Future<List<SavedRequest>> fetchUserRequests(String userId) async {
    final snap = await _requests.where('userId', isEqualTo: userId).get();
    final list = snap.docs.map(_requestFromDoc).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> addRequest(SavedRequest req) async {
    final now = Timestamp.now();
    await _requests.doc(req.id).set({
      'id': req.id,
      'userId': req.userId,
      'userName': req.userName.trim(),
      'userPhone': req.userPhone.trim(),
      'type': req.type.name,
      'title': req.title,
      'summary': req.summary,
      'whatsappMessage': req.whatsappMessage,
      'status': RequestStatus.newRequest.key,
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<void> deleteRequest(String requestId) async {
    await _requests.doc(requestId).delete();
  }

  // ---- Admin Panel queries (enforced server-side by firestore.rules) ----

  Future<List<AppUser>> fetchAllUsers() async {
    final snap = await _users.get();
    final list = snap.docs.map(_userFromDoc).toList()
      ..sort((a, b) => b.lastActiveAt.compareTo(a.lastActiveAt));
    return list;
  }

  Future<List<SavedRequest>> fetchAllRequests() async {
    final snap = await _requests.get();
    final list = snap.docs.map(_requestFromDoc).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> updateRequestStatus(String requestId, RequestStatus status) async {
    await _requests.doc(requestId).update({
      'status': status.key,
      'updatedAt': Timestamp.now(),
    });
  }
}
