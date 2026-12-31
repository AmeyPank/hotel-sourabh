// Core typed domain models. Structured for easy future API serialization.

class RoomType {
  final String id;
  final String name;
  final String subtitle;
  final String description;
  final String imageAsset;
  final String bedType;
  final String viewLabel;
  final String sizeLabel;
  final int maxAdults;
  final int maxChildren;
  final int roomOnlyPrice;
  final int? mapPlanPrice;
  final int? availableHint;
  final List<String> amenities;
  final bool isEnquiryOnly;

  const RoomType({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.imageAsset,
    required this.bedType,
    required this.viewLabel,
    required this.sizeLabel,
    required this.maxAdults,
    required this.maxChildren,
    required this.roomOnlyPrice,
    this.mapPlanPrice,
    this.availableHint,
    required this.amenities,
    this.isEnquiryOnly = false,
  });
}

enum MenuSection { restaurant, bar }

class MenuItemModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final int indicativePrice;
  final MenuSection section;
  final bool isVeg;
  final bool isPopular;

  const MenuItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.indicativePrice,
    required this.section,
    required this.isVeg,
    this.isPopular = false,
  });
}

class VenueSpace {
  final String id;
  final String name;
  final String capacity;
  final String description;
  final String imageAsset;
  final List<String> idealFor;

  const VenueSpace({
    required this.id,
    required this.name,
    required this.capacity,
    required this.description,
    required this.imageAsset,
    required this.idealFor,
  });
}

class NearbyPlace {
  final String name;
  final String distance;
  final String category;

  const NearbyPlace({
    required this.name,
    required this.distance,
    required this.category,
  });
}

enum AppTab { home, rooms, dining, events, info }

enum AuthProviderType {
  phone('Phone OTP', 'Phone'),
  google('Google', 'Google'),
  anonymous('Guest ID', 'Guest');

  final String label;
  final String shortLabel;
  const AuthProviderType(this.label, this.shortLabel);
}

enum UserRole { user, admin }

enum DietaryPref {
  veg('Veg'),
  nonVeg('Non-Veg'),
  both('Both');

  final String label;
  const DietaryPref(this.label);
}

enum DiningPref {
  dineIn('Dine-In'),
  roomService('Room Service'),
  takeaway('Takeaway');

  final String label;
  const DiningPref(this.label);
}

class UserPreferences {
  final DietaryPref dietary;
  final String preferredRoom;
  final DiningPref diningPreference;
  final bool whatsappUpdates;
  final String specialNotes;

  const UserPreferences({
    this.dietary = DietaryPref.both,
    this.preferredRoom = '',
    this.diningPreference = DiningPref.dineIn,
    this.whatsappUpdates = true,
    this.specialNotes = '',
  });

  UserPreferences copyWith({
    DietaryPref? dietary,
    String? preferredRoom,
    DiningPref? diningPreference,
    bool? whatsappUpdates,
    String? specialNotes,
  }) {
    return UserPreferences(
      dietary: dietary ?? this.dietary,
      preferredRoom: preferredRoom ?? this.preferredRoom,
      diningPreference: diningPreference ?? this.diningPreference,
      whatsappUpdates: whatsappUpdates ?? this.whatsappUpdates,
      specialNotes: specialNotes ?? this.specialNotes,
    );
  }

  Map<String, dynamic> toMap() => {
        'dietary': dietary.name,
        'preferredRoom': preferredRoom,
        'diningPreference': diningPreference.name,
        'whatsappUpdates': whatsappUpdates,
        'specialNotes': specialNotes,
      };

  factory UserPreferences.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const UserPreferences();
    return UserPreferences(
      dietary: DietaryPref.values.firstWhere(
        (e) => e.name == map['dietary'],
        orElse: () => DietaryPref.both,
      ),
      preferredRoom: map['preferredRoom'] as String? ?? '',
      diningPreference: DiningPref.values.firstWhere(
        (e) => e.name == map['diningPreference'],
        orElse: () => DiningPref.dineIn,
      ),
      whatsappUpdates: map['whatsappUpdates'] as bool? ?? true,
      specialNotes: map['specialNotes'] as String? ?? '',
    );
  }
}

class AppUser {
  final String uid;
  final AuthProviderType authProvider;
  final UserRole role;
  final String name;
  final String phone;
  final String email;
  final bool isGuest;
  final UserPreferences preferences;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastActiveAt;

  const AppUser({
    required this.uid,
    required this.authProvider,
    this.role = UserRole.user,
    this.name = '',
    this.phone = '',
    this.email = '',
    this.isGuest = false,
    this.preferences = const UserPreferences(),
    required this.createdAt,
    required this.updatedAt,
    required this.lastActiveAt,
  });

  bool get isAdmin => role == UserRole.admin;

  String get displayLabel {
    if (name.trim().isNotEmpty) return name.trim();
    if (phone.trim().isNotEmpty) return phone.trim();
    if (email.trim().isNotEmpty) return email.trim();
    return isGuest ? 'Guest User' : 'Hotel Guest';
  }

  AppUser copyWith({
    AuthProviderType? authProvider,
    UserRole? role,
    String? name,
    String? phone,
    String? email,
    bool? isGuest,
    UserPreferences? preferences,
    DateTime? updatedAt,
    DateTime? lastActiveAt,
  }) {
    return AppUser(
      uid: uid,
      authProvider: authProvider ?? this.authProvider,
      role: role ?? this.role,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      isGuest: isGuest ?? this.isGuest,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}

enum RequestType { room, dining, table, event }

enum RequestStatus {
  newRequest('new', 'New'),
  confirmed('confirmed', 'Confirmed'),
  completed('completed', 'Completed'),
  cancelled('cancelled', 'Cancelled');

  final String key;
  final String label;
  const RequestStatus(this.key, this.label);

  static RequestStatus fromKey(String? value) {
    return RequestStatus.values.firstWhere(
      (s) => s.key == value,
      orElse: () => RequestStatus.newRequest,
    );
  }
}

class SavedRequest {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final RequestType type;
  final String title;
  final String summary;
  final String whatsappMessage;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  SavedRequest({
    required this.id,
    this.userId = '',
    this.userName = '',
    this.userPhone = '',
    required this.type,
    required this.title,
    required this.summary,
    required this.whatsappMessage,
    this.status = RequestStatus.newRequest,
    required this.createdAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  SavedRequest copyWith({
    String? userId,
    String? userName,
    String? userPhone,
    RequestStatus? status,
    DateTime? updatedAt,
  }) {
    return SavedRequest(
      id: id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      type: type,
      title: title,
      summary: summary,
      whatsappMessage: whatsappMessage,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'userPhone': userPhone,
        'type': type.name,
        'title': title,
        'summary': summary,
        'whatsappMessage': whatsappMessage,
        'status': status.key,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SavedRequest.fromJson(Map<String, dynamic> json) {
    final created = DateTime.tryParse(json['createdAt'] as String? ?? '') ??
        DateTime.now();
    return SavedRequest(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      userPhone: json['userPhone'] as String? ?? '',
      type: RequestType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => RequestType.room,
      ),
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      whatsappMessage: json['whatsappMessage'] as String? ?? '',
      status: RequestStatus.fromKey(json['status'] as String?),
      createdAt: created,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? created,
    );
  }
}
