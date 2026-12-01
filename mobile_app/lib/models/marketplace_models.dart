class Neighborhood {
  final String? id;
  final String? city;
  final String name;
  final String pincode;
  final int activeMakers;
  final double distanceKm;
  final double? lat;
  final double? lng;

  const Neighborhood({
    this.id,
    this.city,
    required this.name,
    required this.pincode,
    required this.activeMakers,
    required this.distanceKm,
    this.lat,
    this.lng,
  });

  factory Neighborhood.fromJson(Map<String, dynamic> json) {
    return Neighborhood(
      id: json['id'] as String?,
      city: json['city'] as String?,
      name: json['name'] as String,
      pincode: json['pincode'] as String? ?? '',
      activeMakers: (json['active_makers'] as num?)?.toInt() ?? 0,
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
    );
  }

  Neighborhood withDistance(double distanceKm) {
    return Neighborhood(
      id: id,
      city: city,
      name: name,
      pincode: pincode,
      activeMakers: activeMakers,
      distanceKm: distanceKm,
      lat: lat,
      lng: lng,
    );
  }
}

enum ItemDepartment { food, craft }

class MarketplaceItem {
  final String id;
  final String title;
  final String category;
  final ItemDepartment department;
  final String vendorId;
  final String vendorName;
  final double distanceKm;
  final int priceInr;
  final double rating;
  final int reviewCount;
  final int stock;
  final String weightOrSpec;
  final String description;
  final String ingredientsOrCare;
  final String imageUrl;
  final bool pickupToday;
  final bool deliveryAvailable;
  final int deliveryFeeInr;
  final String pickupWindow;

  const MarketplaceItem({
    required this.id,
    required this.title,
    required this.category,
    required this.department,
    required this.vendorId,
    required this.vendorName,
    required this.distanceKm,
    required this.priceInr,
    required this.rating,
    required this.reviewCount,
    required this.stock,
    required this.weightOrSpec,
    required this.description,
    required this.ingredientsOrCare,
    required this.imageUrl,
    this.pickupToday = true,
    this.deliveryAvailable = true,
    this.deliveryFeeInr = 40,
    this.pickupWindow = 'Ready today 3–6 PM at 100 Feet Rd, Indiranagar.',
  });

  /// Parses an item from the backend `ItemOut` schema.
  factory MarketplaceItem.fromJson(Map<String, dynamic> json) {
    return MarketplaceItem(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category_name'] as String? ?? '',
      department: _departmentFromJson(json['department']),
      vendorId: json['vendor_id'] as String,
      vendorName: json['vendor_name'] as String? ?? '',
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0,
      priceInr: (json['price_inr'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      weightOrSpec: json['weight_or_spec'] as String? ?? '',
      description: json['description'] as String? ?? '',
      ingredientsOrCare: json['ingredients_or_care'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      pickupToday: json['pickup_today'] as bool? ?? true,
      deliveryAvailable: json['delivery_available'] as bool? ?? true,
      deliveryFeeInr: (json['delivery_fee_inr'] as num?)?.toInt() ?? 0,
      pickupWindow: json['pickup_window'] as String? ?? '',
    );
  }
}

class MarketplaceService {
  final String id;
  final String title;
  final String vendorId;
  final String vendorName;
  final String area;
  final double distanceKm;
  final int rangeKm;
  final int priceInr;
  final int homeVisitExtraInr;
  final double rating;
  final int reviewCount;
  final String durationLabel;
  final String slotsLeftLabel;
  final List<String> timeSlots;
  final String includedDetails;
  final String imageUrl;

  const MarketplaceService({
    required this.id,
    required this.title,
    required this.vendorId,
    required this.vendorName,
    required this.area,
    required this.distanceKm,
    required this.rangeKm,
    required this.priceInr,
    required this.homeVisitExtraInr,
    required this.rating,
    required this.reviewCount,
    required this.durationLabel,
    required this.slotsLeftLabel,
    required this.timeSlots,
    required this.includedDetails,
    required this.imageUrl,
  });

  /// Parses a service from the list or detail endpoint.
  factory MarketplaceService.fromJson(Map<String, dynamic> json) {
    final slotsLeft = (json['slots_left'] as num?)?.toInt() ?? 0;
    final slots = (json['slots'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map((slot) => _formatSlotLabel(slot['starts_at'] as String?))
            .where((label) => label.isNotEmpty)
            .toList() ??
        const <String>[];

    return MarketplaceService(
      id: json['id'] as String,
      title: json['title'] as String,
      vendorId: json['vendor_id'] as String,
      vendorName: json['vendor_name'] as String? ?? '',
      area: json['area'] as String? ?? '',
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0,
      rangeKm: (json['range_km'] as num?)?.round() ?? 0,
      priceInr: (json['price_inr'] as num?)?.toInt() ?? 0,
      homeVisitExtraInr:
          (json['home_visit_extra_inr'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      durationLabel: json['duration_label'] as String? ?? '',
      slotsLeftLabel: slotsLeft <= 0 ? 'SOLD OUT' : '$slotsLeft SLOTS LEFT',
      timeSlots: slots,
      includedDetails: json['included_details'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
    );
  }

  /// Returns a copy with fresh availability from `/services/{id}/slots`.
  MarketplaceService withSlots({
    required List<String> timeSlots,
    required int slotsLeft,
  }) {
    return MarketplaceService(
      id: id,
      title: title,
      vendorId: vendorId,
      vendorName: vendorName,
      area: area,
      distanceKm: distanceKm,
      rangeKm: rangeKm,
      priceInr: priceInr,
      homeVisitExtraInr: homeVisitExtraInr,
      rating: rating,
      reviewCount: reviewCount,
      durationLabel: durationLabel,
      slotsLeftLabel: slotsLeft <= 0 ? 'SOLD OUT' : '$slotsLeft SLOTS LEFT',
      timeSlots: timeSlots,
      includedDetails: includedDetails,
      imageUrl: imageUrl,
    );
  }
}

class ServiceSlot {
  final String id;
  final DateTime? startsAt;
  final int capacity;
  final int bookedCount;
  final int slotsLeft;

  const ServiceSlot({
    required this.id,
    this.startsAt,
    required this.capacity,
    required this.bookedCount,
    required this.slotsLeft,
  });

  factory ServiceSlot.fromJson(Map<String, dynamic> json) {
    final rawStartsAt = json['starts_at'] as String?;
    return ServiceSlot(
      id: json['id'] as String? ?? '',
      startsAt: rawStartsAt == null ? null : DateTime.tryParse(rawStartsAt),
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      bookedCount: (json['booked_count'] as num?)?.toInt() ?? 0,
      slotsLeft: (json['slots_left'] as num?)?.toInt() ?? 0,
    );
  }

  String get label => _formatSlotLabel(startsAt?.toIso8601String());
}

class Review {
  final String id;
  final String authorName;
  final int rating;
  final String body;
  final DateTime? createdAt;

  const Review({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.body,
    this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at'] as String?;
    return Review(
      id: json['id'] as String? ?? '',
      authorName: json['author_name'] as String? ?? 'Anonymous',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      body: json['body'] as String? ?? '',
      createdAt: rawCreatedAt == null ? null : DateTime.tryParse(rawCreatedAt),
    );
  }

  String get dateLabel {
    final date = createdAt?.toLocal();
    if (date == null) return '';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}


class Vendor {
  final String id;
  final String name;
  final String ownerName;
  final String tagline;
  final String bio;
  final String area;
  final String pincode;
  final double distanceKm;
  final int deliveryRangeKm;
  final double rating;
  final int reviewCount;
  final bool verified;
  final String avatarUrl;
  final String kitchenInfo;

  const Vendor({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.tagline,
    required this.bio,
    required this.area,
    required this.pincode,
    required this.distanceKm,
    required this.deliveryRangeKm,
    required this.rating,
    required this.reviewCount,
    required this.verified,
    required this.avatarUrl,
    required this.kitchenInfo,
  });

  /// Parses a vendor from the backend `VendorOut` schema.
  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'] as String,
      name: json['name'] as String,
      ownerName: json['owner_name'] as String? ?? '',
      tagline: json['tagline'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      area: json['area'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0,
      deliveryRangeKm: (json['delivery_range_km'] as num?)?.round() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      verified: json['verified'] as bool? ?? false,
      avatarUrl: json['avatar_url'] as String? ?? '',
      kitchenInfo: json['kitchen_info'] as String? ?? '',
    );
  }
}

class CategoryInfo {
  final String id;
  final String name;
  final ItemDepartment department;
  final int itemCount;
  final String? imageUrl;

  const CategoryInfo({
    required this.id,
    required this.name,
    required this.department,
    required this.itemCount,
    this.imageUrl,
  });

  factory CategoryInfo.fromJson(Map<String, dynamic> json) {
    return CategoryInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      department: _departmentFromJson(json['department']),
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url'] as String?,
    );
  }
}

class CartEntry {
  final String id;
  final String title;
  final String subtitle;
  final String vendorId;
  final String vendorName;
  final double vendorDistanceKm;
  final bool isDelivery;
  final int deliveryFeeInr;
  final int unitPriceInr;
  final String imageUrl;
  int quantity;

  CartEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.vendorId,
    required this.vendorName,
    required this.vendorDistanceKm,
    required this.isDelivery,
    required this.deliveryFeeInr,
    required this.unitPriceInr,
    required this.imageUrl,
    this.quantity = 1,
  });

  int get lineTotalInr => unitPriceInr * quantity;
}

class OrderRecord {
  final String id;
  final String summary;
  final String customerName;
  final String customerArea;
  final String paymentMethod;
  final int totalInr;
  final String timeLabel;
  String status; // 'PREPARING', 'IN TRANSIT', 'OUT FOR DELIVERY', 'DELIVERED'
  int completedSteps;

  OrderRecord({
    required this.id,
    required this.summary,
    required this.customerName,
    required this.customerArea,
    required this.paymentMethod,
    required this.totalInr,
    required this.timeLabel,
    required this.status,
    required this.completedSteps,
  });
}

class VendorApplication {
  final String id;
  final String shopName;
  final String ownerName;
  final String category;
  final String area;
  final String pincode;
  final int rangeKm;
  final String badgeLabel;
  final String verificationSummary;
  final String imageUrl;
  bool approved;

  VendorApplication({
    required this.id,
    required this.shopName,
    required this.ownerName,
    required this.category,
    required this.area,
    required this.pincode,
    required this.rangeKm,
    required this.badgeLabel,
    required this.verificationSummary,
    required this.imageUrl,
    this.approved = false,
  });
}

ItemDepartment _departmentFromJson(dynamic value) {
  if (value is String) {
    for (final department in ItemDepartment.values) {
      if (department.name == value) return department;
    }
  }
  return ItemDepartment.food;
}

String _formatSlotLabel(String? startsAt) {
  if (startsAt == null || startsAt.isEmpty) return '';
  final parsed = DateTime.tryParse(startsAt);
  if (parsed == null) return '';

  final local = parsed.toLocal();
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'AM' : 'PM';
  final time = minute == '00' ? '$hour $period' : '$hour:$minute $period';
  return '${weekdays[local.weekday - 1]} $time';
}
