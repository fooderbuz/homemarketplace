import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../data/catalog_repository.dart';
import '../models/marketplace_models.dart';

class AppImages {
  AppImages._();

  static const String sourdough = 'assets/images/products/sourdough-loaf.jpg';
  static const String mug = 'assets/images/products/stoneware-mug.jpg';
  static const String jam = 'assets/images/products/berry-fig-jam.jpg';
  static const String candle = 'assets/images/products/beeswax-candle.jpg';
  static const String tote = 'assets/images/products/linen-tote.jpg';
  static const String meal = 'assets/images/products/home-cooked-meal.jpg';
  static const String makerAvatar = 'assets/images/avatars/elena-morales.jpg';
}

/// Account type selected at sign-up. Values match the backend `user.role` column.
enum UserRole { buyer, vendor, admin }

/// Lifecycle of a vendor storefront after sign-up.
enum VendorStatus { none, pending, approved }

class AppState extends ChangeNotifier {
  AppState({CatalogRepository? catalogRepository})
      : _catalogRepository = catalogRepository ?? CatalogRepository(ApiClient());

  final CatalogRepository _catalogRepository;

  // Catalog loading state
  bool catalogLoading = false;
  String? catalogError;
  bool catalogLoaded = false;

  bool neighborhoodsLoading = false;
  String? neighborhoodsError;
  bool neighborhoodsLoaded = false;

  bool categoriesLoading = false;
  String? categoriesError;
  bool categoriesLoaded = false;

  bool itemsLoading = false;
  String? itemsError;
  bool itemsLoaded = false;

  bool servicesLoading = false;
  String? servicesError;
  bool servicesLoaded = false;

  bool vendorsLoading = false;
  String? vendorsError;
  bool vendorsLoaded = false;

  final Map<String, MarketplaceService> _serviceDetails = {};
  final Map<String, MarketplaceItem> _itemDetails = {};
  final Map<String, List<Review>> _itemReviews = {};
  final Map<String, Vendor> _vendorDetails = {};
  final Map<String, List<MarketplaceItem>> _vendorItems = {};
  final Map<String, List<Review>> _vendorReviews = {};

  final Set<String> _loadingItemDetails = {};
  final Set<String> _loadingItemReviews = {};
  final Set<String> _loadingVendorDetails = {};
  final Set<String> _loadingVendorItems = {};
  final Set<String> _loadingVendorReviews = {};
  final Map<String, String> _detailErrors = {};

  // User / Auth state
  bool isSignedIn = false;
  UserRole userRole = UserRole.buyer;
  VendorStatus vendorStatus = VendorStatus.none;
  String? currentVendorApplicationId;
  String userName = 'Meera Nair';
  String userEmail = 'meera.nair@bengaluru.in';
  String userPhone = '+91 98450 12345';
  String deliveryAddress = '248, 100 Feet Rd, Indiranagar';
  String deliveryCityPin = 'Bengaluru, Karnataka 560038';

  // Location & Feed filter state
  String selectedCity = 'Bengaluru';
  String selectedArea = 'Indiranagar';
  String selectedRadius = '3 km';
  String? activeCategoryFilter;
  bool showSavedOnly = false;

  // Vendor shop status
  bool vendorShopOpen = true;
  String vendorShopName = 'Hearth & Crumb';
  String vendorCity = 'Bengaluru';
  String vendorPincode = '560038';
  String vendorStreet = '100 Feet Road, Indiranagar';
  int vendorRangeKm = 5;
  String vendorUpiId = 'hearthcrumb@okaxis';
  String sellerPlan = 'Free Plan';
  int sellerPlanMonthlyInr = 0;
  bool sellerPlanYearly = false;

  // Saved & Followed IDs
  final Set<String> savedItemIds = {'item-sourdough'};
  final Set<String> followedVendorIds = {};

  List<Neighborhood> neighborhoods = const [
    Neighborhood(name: 'Indiranagar', pincode: '560038', activeMakers: 18, distanceKm: 0.8),
    Neighborhood(name: 'Koramangala', pincode: '560034', activeMakers: 24, distanceKm: 2.2),
    Neighborhood(name: 'Jayanagar', pincode: '560011', activeMakers: 31, distanceKm: 4.5),
    Neighborhood(name: 'HSR Layout', pincode: '560102', activeMakers: 15, distanceKm: 5.1),
    Neighborhood(name: 'Malleshwaram', pincode: '560003', activeMakers: 19, distanceKm: 7.8),
  ];

  List<CategoryInfo> categories = const [
    CategoryInfo(
      id: 'baked-goods',
      name: 'Baked Goods',
      department: ItemDepartment.food,
      itemCount: 14,
      imageUrl: AppImages.sourdough,
    ),
    CategoryInfo(
      id: 'ceramics',
      name: 'Ceramics',
      department: ItemDepartment.craft,
      itemCount: 11,
      imageUrl: AppImages.mug,
    ),
    CategoryInfo(
      id: 'jams-pantry',
      name: 'Jams & Pantry',
      department: ItemDepartment.food,
      itemCount: 9,
      imageUrl: AppImages.jam,
    ),
    CategoryInfo(
      id: 'candles-soaps',
      name: 'Candles & Soaps',
      department: ItemDepartment.craft,
      itemCount: 12,
      imageUrl: AppImages.candle,
    ),
    CategoryInfo(
      id: 'textiles-bags',
      name: 'Textiles & Bags',
      department: ItemDepartment.craft,
      itemCount: 7,
      imageUrl: AppImages.tote,
    ),
    CategoryInfo(
      id: 'home-meals',
      name: 'Home Meals',
      department: ItemDepartment.food,
      itemCount: 6,
      imageUrl: AppImages.meal,
    ),
  ];

  List<Vendor> vendors = const [
    Vendor(
      id: 'vendor-hearth',
      name: 'Hearth & Crumb',
      ownerName: 'Ananya Rao',
      tagline: 'Home Baker & Pantry',
      bio: 'Small-batch sourdough, seasonal fruit preserves, and weekend bakes made fresh in Indiranagar, Bengaluru.',
      area: 'Indiranagar',
      pincode: '560038',
      distanceKm: 0.8,
      deliveryRangeKm: 5,
      rating: 4.9,
      reviewCount: 142,
      verified: true,
      avatarUrl: AppImages.makerAvatar,
      kitchenInfo: 'FSSAI Reg #21224089001421 · Naturally fermented bakes · Pickup 3–6 PM daily.',
    ),
    Vendor(
      id: 'vendor-clay',
      name: 'Clay & Kiln',
      ownerName: 'Karthik Hegde',
      tagline: 'Stoneware & Ceramics Studio',
      bio: 'Wheel-thrown stoneware mugs, bowls, and weekend beginner pottery workshops in Indiranagar & Koramangala.',
      area: 'Indiranagar',
      pincode: '560038',
      distanceKm: 1.4,
      deliveryRangeKm: 10,
      rating: 5.0,
      reviewCount: 89,
      verified: true,
      avatarUrl: AppImages.makerAvatar,
      kitchenInfo: 'Food-safe lead-free glazes · Electric kiln fired at 1220°C.',
    ),
    Vendor(
      id: 'vendor-pantry',
      name: 'Indira Pantry',
      ownerName: 'Lakshmi Rao',
      tagline: 'Small-Batch Preserves',
      bio: 'Hand-cooked berry jams, pickles, and chutneys without artificial preservatives.',
      area: 'Indiranagar',
      pincode: '560038',
      distanceKm: 1.9,
      deliveryRangeKm: 5,
      rating: 4.8,
      reviewCount: 64,
      verified: true,
      avatarUrl: AppImages.makerAvatar,
      kitchenInfo: 'FSSAI Certified Home Kitchen · Glass-jar zero-plastic packaging.',
    ),
    Vendor(
      id: 'vendor-meadow',
      name: 'Meadow Apiary',
      ownerName: 'Rohan Kulkarni',
      tagline: 'Raw Honey & Beeswax Crafts',
      bio: 'Hand-poured pure beeswax pillar candles and raw multiflora honey from Karnataka farms.',
      area: 'Indiranagar',
      pincode: '560038',
      distanceKm: 1.2,
      deliveryRangeKm: 10,
      rating: 4.9,
      reviewCount: 51,
      verified: true,
      avatarUrl: AppImages.makerAvatar,
      kitchenInfo: '100% pure cotton wicks · Zero paraffin or synthetic fragrance.',
    ),
  ];

  List<MarketplaceItem> items = [
    const MarketplaceItem(
      id: 'item-sourdough',
      title: 'Country Sourdough Loaf',
      category: 'Baked Goods',
      department: ItemDepartment.food,
      vendorId: 'vendor-hearth',
      vendorName: 'Hearth & Crumb',
      distanceKm: 0.8,
      priceInr: 320,
      rating: 4.9,
      reviewCount: 34,
      stock: 6,
      weightOrSpec: '900g whole loaf',
      description:
          'Naturally leavened 24-hour fermented country loaf baked in a cast-iron Dutch oven. Crisp caramelized crust with an open, tangy crumb.',
      ingredientsOrCare:
          'Organic unbleached bread flour, stone-ground whole wheat, filtered water, sea salt.',
      imageUrl: AppImages.sourdough,
      pickupToday: true,
    ),
    const MarketplaceItem(
      id: 'item-mug',
      title: 'Speckled Stoneware Mug',
      category: 'Ceramics',
      department: ItemDepartment.craft,
      vendorId: 'vendor-clay',
      vendorName: 'Clay & Kiln',
      distanceKm: 1.4,
      priceInr: 650,
      rating: 5.0,
      reviewCount: 22,
      stock: 4,
      weightOrSpec: '12 oz · Natural clay glaze',
      description:
          'Hand-thrown speckled stoneware mug finished with a satin food-safe oatmeal glaze. Microwave and dishwasher safe.',
      ingredientsOrCare:
          'High-fired stoneware clay, lead-free mineral glaze. Hand wash recommended.',
      imageUrl: AppImages.mug,
      pickupToday: true,
    ),
    const MarketplaceItem(
      id: 'item-jam',
      title: 'Berry & Fig Jam',
      category: 'Jams & Pantry',
      department: ItemDepartment.food,
      vendorId: 'vendor-pantry',
      vendorName: 'Indira Pantry',
      distanceKm: 1.9,
      priceInr: 240,
      rating: 4.8,
      reviewCount: 19,
      stock: 9,
      weightOrSpec: '250g glass jar',
      description:
          'Slow-simmered Mahabaleshwar strawberries and fresh figs with organic cane sugar and lemon zest.',
      ingredientsOrCare:
          'Strawberries, fresh figs, raw cane sugar, lemon juice, chia seeds.',
      imageUrl: AppImages.jam,
      pickupToday: true,
    ),
    const MarketplaceItem(
      id: 'item-candle',
      title: 'Beeswax Candle',
      category: 'Candles & Soaps',
      department: ItemDepartment.craft,
      vendorId: 'vendor-meadow',
      vendorName: 'Meadow Apiary',
      distanceKm: 1.2,
      priceInr: 420,
      rating: 4.9,
      reviewCount: 27,
      stock: 8,
      weightOrSpec: 'Unscented · 30 hr burn',
      description:
          'Hand-poured 100% pure golden beeswax pillar candle with a braided cotton wick and subtle natural honey aroma.',
      ingredientsOrCare:
          'Pure filtered Karnataka beeswax, braided unbleached cotton wick.',
      imageUrl: AppImages.candle,
      pickupToday: false,
    ),
    const MarketplaceItem(
      id: 'item-tote',
      title: 'Linen Bread Tote',
      category: 'Textiles & Bags',
      department: ItemDepartment.craft,
      vendorId: 'vendor-hearth',
      vendorName: 'Hearth & Crumb',
      distanceKm: 0.8,
      priceInr: 550,
      rating: 5.0,
      reviewCount: 15,
      stock: 5,
      weightOrSpec: 'Washable · Heavyweight linen',
      description:
          'Hand-stitched breathable linen drawstring bag tailored to keep artisan loaves fresh on the counter.',
      ingredientsOrCare:
          '100% unbleached European flax linen. Cold wash and line dry.',
      imageUrl: AppImages.tote,
      pickupToday: true,
    ),
  ];

  List<MarketplaceService> services = const [
    MarketplaceService(
      id: 'service-pottery',
      title: 'Weekend Pottery Workshop',
      vendorId: 'vendor-clay',
      vendorName: 'Clay & Kiln Studio',
      area: 'Indiranagar',
      distanceKm: 1.4,
      rangeKm: 5,
      priceInr: 850,
      homeVisitExtraInr: 150,
      rating: 4.9,
      reviewCount: 28,
      durationLabel: '2-hour guided session',
      slotsLeftLabel: '3 SLOTS THIS WEEKEND',
      timeSlots: ['Sat 10 AM', 'Sat 3 PM', 'Sun 11 AM'],
      includedDetails:
          'Hands-on wheel-throwing session for beginners. Includes stoneware clay, apron, glazing, and kiln firing for 2 mugs or bowls.',
      imageUrl: AppImages.mug,
    ),
  ];

  final List<CartEntry> cart = [
    CartEntry(
      id: 'item-sourdough',
      title: 'Country Sourdough Loaf',
      subtitle: '900g whole loaf · Ready 3–6 PM',
      vendorId: 'vendor-hearth',
      vendorName: 'Hearth & Crumb',
      vendorDistanceKm: 0.8,
      isDelivery: false,
      deliveryFeeInr: 0,
      unitPriceInr: 320,
      imageUrl: AppImages.sourdough,
      quantity: 1,
    ),
    CartEntry(
      id: 'item-mug',
      title: 'Speckled Stoneware Mug',
      subtitle: '12 oz · Natural clay glaze',
      vendorId: 'vendor-clay',
      vendorName: 'Clay & Kiln',
      vendorDistanceKm: 1.4,
      isDelivery: true,
      deliveryFeeInr: 40,
      unitPriceInr: 650,
      imageUrl: AppImages.mug,
      quantity: 1,
    ),
  ];

  final List<OrderRecord> orders = [
    OrderRecord(
      id: 'HH-4821',
      summary: 'Country Sourdough Loaf + Speckled Stoneware Mug',
      customerName: 'Meera Nair',
      customerArea: '248, 100 Feet Rd, Indiranagar',
      paymentMethod: 'Visa · 4242',
      totalInr: 1010,
      timeLabel: 'Today, 4:15 PM',
      status: 'IN TRANSIT',
      completedSteps: 2,
    ),
    OrderRecord(
      id: 'HM-2041',
      summary: '2× Country Sourdough Loaf',
      customerName: 'Meera Nair',
      customerArea: 'Indiranagar (1.2 km)',
      paymentMethod: 'UPI Paid',
      totalInr: 640,
      timeLabel: '10:25 AM',
      status: 'PREPARING',
      completedSteps: 1,
    ),
    OrderRecord(
      id: 'HM-2039',
      summary: 'Wild Berry Jam + Beeswax Candle',
      customerName: 'Rohan Kulkarni',
      customerArea: 'Koramangala (3.4 km)',
      paymentMethod: 'UPI Paid',
      totalInr: 670,
      timeLabel: '9:40 AM',
      status: 'OUT FOR DELIVERY',
      completedSteps: 2,
    ),
  ];

  final List<VendorApplication> vendorApplications = [
    VendorApplication(
      id: 'app-1',
      shopName: 'Clay & Kiln Studio',
      ownerName: 'Karthik Hegde',
      category: 'Handmade Crafts',
      area: 'Koramangala',
      pincode: '560034',
      rangeKm: 10,
      badgeLabel: 'ID OK',
      verificationSummary: 'Category: Handmade Crafts · Maker: Karthik Hegde · UPI Verified',
      imageUrl: AppImages.mug,
    ),
    VendorApplication(
      id: 'app-2',
      shopName: "Amma's Pickle Pantry",
      ownerName: 'Lakshmi Rao',
      category: 'Homemade Food',
      area: 'Jayanagar',
      pincode: '560011',
      rangeKm: 5,
      badgeLabel: 'FSSAI',
      verificationSummary: 'Category: Homemade Food · Maker: Lakshmi Rao · Certificate uploaded',
      imageUrl: AppImages.jam,
    ),
  ];

  // Computed getters
  int get cartItemCount => cart.fold(0, (sum, e) => sum + e.quantity);
  int get cartVendorCount => cart.map((e) => e.vendorId).toSet().length;
  int get cartSubtotalInr => cart.fold(0, (sum, e) => sum + e.lineTotalInr);
  int get cartDeliveryFeeInr {
    final deliveryVendors = <String>{};
    int fee = 0;
    for (final entry in cart) {
      if (entry.isDelivery && deliveryVendors.add(entry.vendorId)) {
        fee += entry.deliveryFeeInr;
      }
    }
    return fee;
  }

  int get cartTotalInr => cartSubtotalInr + cartDeliveryFeeInr;

  bool get isBuyer => userRole == UserRole.buyer;
  bool get isVendor => userRole == UserRole.vendor;
  bool get isAdmin => userRole == UserRole.admin;

  String get roleLabel => switch (userRole) {
        UserRole.buyer => 'BUYER',
        UserRole.vendor => 'VENDOR',
        UserRole.admin => 'ADMIN',
      };

  VendorApplication? get currentVendorApplication {
    final id = currentVendorApplicationId;
    if (id == null) return null;
    for (final application in vendorApplications) {
      if (application.id == id) return application;
    }
    return null;
  }

  OrderRecord get latestBuyerOrder => orders.first;

  int get pendingKycCount =>
      vendorApplications.where((app) => !app.approved).length;

  int get totalApprovedMakers =>
      48 + vendorApplications.where((app) => app.approved).length;

  /// Loads every read-only catalog collection from the backend.
  Future<void> loadCatalog({bool force = false}) async {
    if (catalogLoading || (catalogLoaded && !force)) return;

    catalogLoading = true;
    catalogError = null;
    notifyListeners();

    await Future.wait([
      loadNeighborhoods(force: force),
      loadCategories(force: force),
      loadItems(force: force),
      loadServices(force: force),
      loadVendors(force: force),
    ]);

    final errors = <String?>[
      neighborhoodsError,
      categoriesError,
      itemsError,
      servicesError,
      vendorsError,
    ].whereType<String>().toList();

    catalogError = errors.isEmpty ? null : errors.join(' ');
    catalogLoaded = errors.isEmpty;
    catalogLoading = false;
    notifyListeners();
  }

  /// Loads neighborhoods and computes distances from the selected area.
  Future<void> loadNeighborhoods({bool force = false}) async {
    if (neighborhoodsLoading || (neighborhoodsLoaded && !force)) return;

    neighborhoodsLoading = true;
    neighborhoodsError = null;
    notifyListeners();

    try {
      final loaded = await _catalogRepository.fetchNeighborhoods(
        city: selectedCity,
      );
      if (loaded.isEmpty) {
        neighborhoodsError = 'No neighborhoods are available right now.';
      } else {
        Neighborhood origin = loaded.first;
        for (final neighborhood in loaded) {
          if (neighborhood.name == selectedArea) {
            origin = neighborhood;
            break;
          }
        }

        neighborhoods = loaded.map((neighborhood) {
          final lat = neighborhood.lat;
          final lng = neighborhood.lng;
          if (origin.lat == null ||
              origin.lng == null ||
              lat == null ||
              lng == null) {
            return neighborhood;
          }
          return neighborhood.withDistance(
            _haversineKm(origin.lat!, origin.lng!, lat, lng),
          );
        }).toList()
          ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
        neighborhoodsLoaded = true;
      }
    } on ApiException catch (error) {
      neighborhoodsError = error.message;
    } catch (_) {
      neighborhoodsError = 'Could not load neighborhoods.';
    } finally {
      neighborhoodsLoading = false;
      notifyListeners();
    }
  }

  /// Loads categories from the backend.
  Future<void> loadCategories({bool force = false}) async {
    if (categoriesLoading || (categoriesLoaded && !force)) return;

    categoriesLoading = true;
    categoriesError = null;
    notifyListeners();

    try {
      final loaded = await _catalogRepository.fetchCategories();
      if (loaded.isEmpty) {
        categoriesError = 'No categories are available right now.';
      } else {
        categories = loaded;
        categoriesLoaded = true;
      }
    } on ApiException catch (error) {
      categoriesError = error.message;
    } catch (_) {
      categoriesError = 'Could not load categories.';
    } finally {
      categoriesLoading = false;
      notifyListeners();
    }
  }

  /// Loads items for the selected area.
  Future<void> loadItems({String? area, bool force = false}) async {
    if (itemsLoading || (itemsLoaded && !force)) return;

    itemsLoading = true;
    itemsError = null;
    notifyListeners();

    try {
      final loaded = await _catalogRepository.fetchItems(
        area: area ?? selectedArea,
      );
      if (loaded.isEmpty) {
        itemsError = 'No items are available right now.';
      } else {
        items = loaded;
        itemsLoaded = true;
      }
    } on ApiException catch (error) {
      itemsError = error.message;
    } catch (_) {
      itemsError = 'Could not load items.';
    } finally {
      itemsLoading = false;
      notifyListeners();
    }
  }

  /// Loads services for the selected area.
  Future<void> loadServices({String? area, bool force = false}) async {
    if (servicesLoading || (servicesLoaded && !force)) return;

    servicesLoading = true;
    servicesError = null;
    notifyListeners();

    try {
      final loaded = await _catalogRepository.fetchServices(
        area: area ?? selectedArea,
      );
      if (loaded.isEmpty) {
        servicesError = 'No services are available right now.';
      } else {
        services = loaded;
        servicesLoaded = true;
      }
    } on ApiException catch (error) {
      servicesError = error.message;
    } catch (_) {
      servicesError = 'Could not load services.';
    } finally {
      servicesLoading = false;
      notifyListeners();
    }
  }

  /// Loads vendors from the backend. Seed data stays in place if the call fails.
  Future<void> loadVendors({String? area, bool force = false}) async {
    if (vendorsLoading || (vendorsLoaded && !force)) return;

    vendorsLoading = true;
    vendorsError = null;
    notifyListeners();

    try {
      final loaded = await _catalogRepository.fetchVendors(
        area: area ?? selectedArea,
      );
      if (loaded.isEmpty) {
        vendorsError = 'No vendors are available right now.';
      } else {
        vendors = loaded;
        vendorsLoaded = true;
      }
    } on ApiException catch (error) {
      vendorsError = error.message;
    } catch (_) {
      vendorsError = 'Could not load vendors.';
    } finally {
      vendorsLoading = false;
      notifyListeners();
    }
  }

  /// Returns a service from the detail cache or the loaded list.
  MarketplaceService? serviceById(String id) {
    final cached = _serviceDetails[id];
    if (cached != null) return cached;
    for (final service in services) {
      if (service.id == id) return service;
    }
    return null;
  }

  /// Loads a service with fresh availability from the slots endpoint.
  Future<void> loadService(String id, {bool force = false}) async {
    if (!force && _serviceDetails.containsKey(id)) return;

    try {
      final detail = await _catalogRepository.fetchService(
        id,
        area: selectedArea,
      );

      List<ServiceSlot>? slots;
      try {
        slots = await _catalogRepository.fetchServiceSlots(id);
      } catch (_) {
        // The detail payload also carries slots, so keep it as a fallback.
        slots = null;
      }

      if (slots == null) {
        _serviceDetails[id] = detail;
      } else {
        final labels = slots
            .map((slot) => slot.label)
            .where((label) => label.isNotEmpty)
            .toList();
        final left =
            slots.fold<int>(0, (sum, slot) => sum + slot.slotsLeft);
        _serviceDetails[id] = detail.withSlots(
          timeSlots: labels,
          slotsLeft: left,
        );
      }
      _detailErrors.remove('service:$id');
      servicesError = null;
    } on ApiException catch (error) {
      _detailErrors['service:$id'] = error.message;
      servicesError = error.message;
    } catch (_) {
      _detailErrors['service:$id'] = 'Could not load service details.';
      servicesError = 'Could not load service details.';
    } finally {
      notifyListeners();
    }
  }

  /// Returns an item from the detail cache or the loaded list.
  MarketplaceItem? itemById(String id) {
    final cached = _itemDetails[id];
    if (cached != null) return cached;
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Loads a single item from `/items/{id}`.
  Future<void> loadItem(String id, {bool force = false}) async {
    if (!force && _itemDetails.containsKey(id)) return;
    if (_loadingItemDetails.contains(id)) return;

    _loadingItemDetails.add(id);
    notifyListeners();

    try {
      _itemDetails[id] = await _catalogRepository.fetchItem(
        id,
        area: selectedArea,
      );
      _detailErrors.remove('item:$id');
    } on ApiException catch (error) {
      _detailErrors['item:$id'] = error.message;
    } catch (_) {
      _detailErrors['item:$id'] = 'Could not load item details.';
    } finally {
      _loadingItemDetails.remove(id);
      notifyListeners();
    }
  }

  /// Returns an item from the detail cache or the loaded list.
  List<Review> itemReviewsById(String id) =>
      _itemReviews[id] ?? const <Review>[];

  bool isItemLoading(String id) => _loadingItemDetails.contains(id);

  bool isItemReviewsLoading(String id) =>
      _loadingItemReviews.contains(id);

  String? itemError(String id) => _detailErrors['item:$id'];

  String? itemReviewsError(String id) => _detailErrors['itemReviews:$id'];

  /// Loads reviews for an item from `/items/{id}/reviews`.
  Future<void> loadItemReviews(String id, {bool force = false}) async {
    if (!force && _itemReviews.containsKey(id)) return;
    if (_loadingItemReviews.contains(id)) return;

    _loadingItemReviews.add(id);
    notifyListeners();

    try {
      _itemReviews[id] = await _catalogRepository.fetchItemReviews(id);
      _detailErrors.remove('itemReviews:$id');
    } on ApiException catch (error) {
      _detailErrors['itemReviews:$id'] = error.message;
    } catch (_) {
      _detailErrors['itemReviews:$id'] = 'Could not load reviews.';
    } finally {
      _loadingItemReviews.remove(id);
      notifyListeners();
    }
  }

  /// Returns a vendor from the detail cache or the loaded list.
  Vendor? vendorById(String id) {
    final cached = _vendorDetails[id];
    if (cached != null) return cached;
    for (final vendor in vendors) {
      if (vendor.id == id) return vendor;
    }
    return null;
  }

  /// Loads a vendor plus its items and reviews for the storefront screen.
  Future<void> loadVendorProfile(String id, {bool force = false}) async {
    await Future.wait([
      loadVendor(id, force: force),
      loadVendorItems(id, force: force),
      loadVendorReviews(id, force: force),
    ]);
  }

  /// Loads a single vendor from `/vendors/{id}`.
  Future<void> loadVendor(String id, {bool force = false}) async {
    if (!force && _vendorDetails.containsKey(id)) return;
    if (_loadingVendorDetails.contains(id)) return;

    _loadingVendorDetails.add(id);
    notifyListeners();

    try {
      _vendorDetails[id] = await _catalogRepository.fetchVendor(
        id,
        area: selectedArea,
      );
      _detailErrors.remove('vendor:$id');
    } on ApiException catch (error) {
      _detailErrors['vendor:$id'] = error.message;
    } catch (_) {
      _detailErrors['vendor:$id'] = 'Could not load vendor details.';
    } finally {
      _loadingVendorDetails.remove(id);
      notifyListeners();
    }
  }

  /// Returns items loaded from `/vendors/{id}/items`.
  List<MarketplaceItem> vendorItemsById(String id) =>
      _vendorItems[id] ?? const <MarketplaceItem>[];

  bool isVendorLoading(String id) =>
      _loadingVendorDetails.contains(id);

  bool isVendorItemsLoading(String id) =>
      _loadingVendorItems.contains(id);

  bool isVendorReviewsLoading(String id) =>
      _loadingVendorReviews.contains(id);

  String? vendorError(String id) => _detailErrors['vendor:$id'];

  String? vendorItemsError(String id) =>
      _detailErrors['vendorItems:$id'];

  String? vendorReviewsError(String id) =>
      _detailErrors['vendorReviews:$id'];

  /// Loads a vendor's items from `/vendors/{id}/items`.
  Future<void> loadVendorItems(String id, {bool force = false}) async {
    if (!force && _vendorItems.containsKey(id)) return;
    if (_loadingVendorItems.contains(id)) return;

    _loadingVendorItems.add(id);
    notifyListeners();

    try {
      _vendorItems[id] = await _catalogRepository.fetchVendorItems(
        id,
        area: selectedArea,
      );
      _detailErrors.remove('vendorItems:$id');
    } on ApiException catch (error) {
      _detailErrors['vendorItems:$id'] = error.message;
    } catch (_) {
      _detailErrors['vendorItems:$id'] = 'Could not load vendor items.';
    } finally {
      _loadingVendorItems.remove(id);
      notifyListeners();
    }
  }

  /// Returns vendor reviews loaded from `/vendors/{id}/reviews`.
  List<Review> vendorReviewsById(String id) =>
      _vendorReviews[id] ?? const <Review>[];

  /// Loads a vendor's reviews from `/vendors/{id}/reviews`.
  Future<void> loadVendorReviews(String id, {bool force = false}) async {
    if (!force && _vendorReviews.containsKey(id)) return;
    if (_loadingVendorReviews.contains(id)) return;

    _loadingVendorReviews.add(id);
    notifyListeners();

    try {
      _vendorReviews[id] = await _catalogRepository.fetchVendorReviews(id);
      _detailErrors.remove('vendorReviews:$id');
    } on ApiException catch (error) {
      _detailErrors['vendorReviews:$id'] = error.message;
    } catch (_) {
      _detailErrors['vendorReviews:$id'] = 'Could not load vendor reviews.';
    } finally {
      _loadingVendorReviews.remove(id);
      notifyListeners();
    }
  }

  // Actions
  void signIn({String? email, UserRole role = UserRole.buyer}) {
    isSignedIn = true;
    userRole = role;
    if (email != null && email.trim().isNotEmpty) {
      userEmail = email.trim();
    }
    notifyListeners();
  }

  void signUp({
    required String name,
    required String email,
    required String phone,
    required UserRole role,
  }) {
    isSignedIn = true;
    userRole = role;
    if (name.trim().isNotEmpty) userName = name.trim();
    if (email.trim().isNotEmpty) userEmail = email.trim();
    if (phone.trim().isNotEmpty) userPhone = phone.trim();
    vendorStatus = VendorStatus.none;
    currentVendorApplicationId = null;
    notifyListeners();
  }

  void signOut() {
    isSignedIn = false;
    userRole = UserRole.buyer;
    cart.clear();
    savedItemIds.clear();
    showSavedOnly = false;
    activeCategoryFilter = null;
    notifyListeners();
  }

  void setArea(String area, String radius) {
    selectedArea = area;
    selectedRadius = radius;
    notifyListeners();
    unawaited(
      Future.wait([
        loadVendors(force: true),
        loadItems(force: true),
        loadServices(force: true),
        loadNeighborhoods(force: true),
      ]),
    );
  }

  void setCategoryFilter(String? category) {
    activeCategoryFilter = category;
    notifyListeners();
  }

  void toggleSavedItem(String id) {
    if (savedItemIds.contains(id)) {
      savedItemIds.remove(id);
    } else {
      savedItemIds.add(id);
    }
    notifyListeners();
  }

  void toggleShowSavedOnly() {
    showSavedOnly = !showSavedOnly;
    notifyListeners();
  }

  void toggleFollowVendor(String vendorId) {
    if (followedVendorIds.contains(vendorId)) {
      followedVendorIds.remove(vendorId);
    } else {
      followedVendorIds.add(vendorId);
    }
    notifyListeners();
  }

  void addItemToCart(
    MarketplaceItem item, {
    required int quantity,
    required bool isDelivery,
  }) {
    final existingIndex = cart.indexWhere(
      (e) => e.id == item.id && e.isDelivery == isDelivery,
    );
    if (existingIndex >= 0) {
      cart[existingIndex].quantity += quantity;
    } else {
      cart.add(
        CartEntry(
          id: item.id,
          title: item.title,
          subtitle: isDelivery
              ? '${item.weightOrSpec} · Local delivery'
              : '${item.weightOrSpec} · Ready 3–6 PM',
          vendorId: item.vendorId,
          vendorName: item.vendorName,
          vendorDistanceKm: item.distanceKm,
          isDelivery: isDelivery,
          deliveryFeeInr: isDelivery ? item.deliveryFeeInr : 0,
          unitPriceInr: item.priceInr,
          imageUrl: item.imageUrl,
          quantity: quantity,
        ),
      );
    }
    notifyListeners();
  }

  void bookServiceToCart(
    MarketplaceService service, {
    required int guests,
    required bool homeVisit,
    required String slot,
  }) {
    final unitPrice =
        service.priceInr + (homeVisit ? service.homeVisitExtraInr : 0);
    final entryId = '${service.id}-$slot-${homeVisit ? 'home' : 'studio'}';
    final existingIndex = cart.indexWhere((e) => e.id == entryId);
    if (existingIndex >= 0) {
      cart[existingIndex].quantity += guests;
    } else {
      cart.add(
        CartEntry(
          id: entryId,
          title: service.title,
          subtitle: '$slot · ${homeVisit ? 'Home Visit' : 'At Studio'}',
          vendorId: service.vendorId,
          vendorName: service.vendorName,
          vendorDistanceKm: service.distanceKm,
          isDelivery: false,
          deliveryFeeInr: 0,
          unitPriceInr: unitPrice,
          imageUrl: service.imageUrl,
          quantity: guests,
        ),
      );
    }
    notifyListeners();
  }

  void updateCartQty(int index, int delta) {
    if (index < 0 || index >= cart.length) return;
    final next = cart[index].quantity + delta;
    if (next <= 0) {
      cart.removeAt(index);
    } else {
      cart[index].quantity = next;
    }
    notifyListeners();
  }

  void removeCartItem(int index) {
    if (index < 0 || index >= cart.length) return;
    cart.removeAt(index);
    notifyListeners();
  }

  OrderRecord placeOrder({required String paymentMethod}) {
    final total = cartTotalInr > 0 ? cartTotalInr : 1010;
    final summary = cart.isNotEmpty
        ? cart.map((e) => '${e.quantity}× ${e.title}').join(', ')
        : 'Country Sourdough Loaf + Speckled Stoneware Mug';
    final newOrder = OrderRecord(
      id: 'HH-${4822 + orders.length}',
      summary: summary,
      customerName: userName,
      customerArea: deliveryAddress,
      paymentMethod: paymentMethod,
      totalInr: total,
      timeLabel: 'Today, 4:15 PM',
      status: 'IN TRANSIT',
      completedSteps: 2,
    );
    orders.insert(0, newOrder);
    cart.clear();
    notifyListeners();
    return newOrder;
  }

  void advanceDeliveryStatus(String orderId) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) return;
    final order = orders[idx];
    if (order.completedSteps < 3) {
      order.completedSteps = 3;
      order.status = 'DELIVERED';
    } else {
      order.completedSteps = 2;
      order.status = 'IN TRANSIT';
    }
    notifyListeners();
  }

  void markVendorOrderReady(String orderId) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) return;
    orders[idx].status = 'OUT FOR DELIVERY';
    orders[idx].completedSteps = 2;
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String email,
    required String address,
    required String cityPin,
  }) {
    userName = name;
    userEmail = email;
    deliveryAddress = address;
    deliveryCityPin = cityPin;
    notifyListeners();
  }

  void updateVendorOnboarding({
    required String shopName,
    required String city,
    required String pincode,
    required String street,
    required int rangeKm,
    required String upiId,
    required String category,
  }) {
    vendorShopName = shopName;
    vendorCity = city;
    vendorPincode = pincode;
    vendorStreet = street;
    vendorRangeKm = rangeKm;
    vendorUpiId = upiId;

    VendorApplication buildApplication(String id, {bool approved = false}) {
      return VendorApplication(
        id: id,
        shopName: shopName,
        ownerName: userName,
        category: category,
        area: street.split(',').last.trim(),
        pincode: pincode,
        rangeKm: rangeKm,
        badgeLabel: category == 'Homemade Food' ? 'FSSAI' : 'ID OK',
        verificationSummary:
            'Category: $category · Maker: $userName · UPI: $upiId',
        imageUrl: AppImages.sourdough,
        approved: approved,
      );
    }

    final existing = currentVendorApplication;
    if (vendorStatus == VendorStatus.approved && existing != null) {
      final updated = buildApplication(existing.id, approved: true);
      final index = vendorApplications.indexWhere((a) => a.id == existing.id);
      if (index >= 0) {
        vendorApplications[index] = updated;
      } else {
        vendorApplications.insert(0, updated);
      }
      userRole = UserRole.vendor;
      currentVendorApplicationId = updated.id;
    } else {
      final application =
          buildApplication('app-${DateTime.now().millisecondsSinceEpoch}');
      vendorApplications.insert(0, application);
      userRole = UserRole.vendor;
      vendorStatus = VendorStatus.pending;
      currentVendorApplicationId = application.id;
    }
    notifyListeners();
  }

  void toggleVendorShopOpen() {
    vendorShopOpen = !vendorShopOpen;
    notifyListeners();
  }

  void selectSellerPlan(
    String plan,
    int monthlyInr, {
    bool yearly = false,
  }) {
    sellerPlan = plan;
    sellerPlanMonthlyInr = monthlyInr;
    sellerPlanYearly = yearly;
    notifyListeners();
  }

  void addVendorProduct({
    required String title,
    required String category,
    required ItemDepartment department,
    required int priceInr,
    required int stock,
    required String description,
    required int rangeKm,
    required bool deliveryAvailable,
    required String imageUrl,
  }) {
    final newItem = MarketplaceItem(
      id: 'item-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      category: category,
      department: department,
      vendorId: 'vendor-hearth',
      vendorName: vendorShopName,
      distanceKm: 0.8,
      priceInr: priceInr,
      rating: 5.0,
      reviewCount: 1,
      stock: stock,
      weightOrSpec: '$rangeKm km zone',
      description: description,
      ingredientsOrCare: description,
      imageUrl: imageUrl,
      pickupToday: true,
      deliveryAvailable: deliveryAvailable,
    );
    items.insert(0, newItem);
    notifyListeners();
  }

  void updateVendorProduct({
    required String itemId,
    required String title,
    required String category,
    required ItemDepartment department,
    required int priceInr,
    required int stock,
    required String description,
    required int rangeKm,
    required bool deliveryAvailable,
    required String imageUrl,
  }) {
    final index = items.indexWhere((item) => item.id == itemId);
    if (index < 0) return;
    final existing = items[index];
    items[index] = MarketplaceItem(
      id: existing.id,
      title: title,
      category: category,
      department: department,
      vendorId: existing.vendorId,
      vendorName: existing.vendorName,
      distanceKm: existing.distanceKm,
      priceInr: priceInr,
      rating: existing.rating,
      reviewCount: existing.reviewCount,
      stock: stock,
      weightOrSpec: '$rangeKm km zone',
      description: description,
      ingredientsOrCare: description,
      imageUrl: imageUrl,
      pickupToday: existing.pickupToday,
      deliveryAvailable: deliveryAvailable,
      deliveryFeeInr: existing.deliveryFeeInr,
      pickupWindow: existing.pickupWindow,
    );
    notifyListeners();
  }

  void approveVendorApplication(String id) {
    final idx = vendorApplications.indexWhere((a) => a.id == id);
    if (idx < 0) return;
    vendorApplications[idx].approved = true;
    if (currentVendorApplicationId == id) {
      vendorStatus = VendorStatus.approved;
    }
    notifyListeners();
  }

  MarketplaceItem? findItemById(String id) {
    final item = itemById(id);
    if (item != null) return item;
    return items.isNotEmpty ? items.first : null;
  }

  Vendor findVendorById(String id) {
    return vendorById(id) ?? vendors.first;
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.notifier!;
  }
}

double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusKm = 6371.0;
  final lat1Rad = lat1 * math.pi / 180;
  final lat2Rad = lat2 * math.pi / 180;
  final deltaLat = (lat2 - lat1) * math.pi / 180;
  final deltaLng = (lng2 - lng1) * math.pi / 180;

  final a = math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
      math.cos(lat1Rad) *
          math.cos(lat2Rad) *
          math.sin(deltaLng / 2) *
          math.sin(deltaLng / 2);
  return 2 * earthRadiusKm * math.asin(math.sqrt(a));
}
