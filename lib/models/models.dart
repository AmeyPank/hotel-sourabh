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

enum RequestType { room, dining, table, event }

class SavedRequest {
  final String id;
  final RequestType type;
  final String title;
  final String summary;
  final String whatsappMessage;
  final DateTime createdAt;

  const SavedRequest({
    required this.id,
    required this.type,
    required this.title,
    required this.summary,
    required this.whatsappMessage,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'summary': summary,
        'whatsappMessage': whatsappMessage,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SavedRequest.fromJson(Map<String, dynamic> json) {
    return SavedRequest(
      id: json['id'] as String? ?? '',
      type: RequestType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => RequestType.room,
      ),
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      whatsappMessage: json['whatsappMessage'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
