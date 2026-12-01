class Neighborhood {
  final String name;
  final String pincode;
  final int activeMakers;
  final double distanceKm;

  const Neighborhood({
    required this.name,
    required this.pincode,
    required this.activeMakers,
    required this.distanceKm,
  });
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
