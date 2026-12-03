import 'dart:async';

import 'package:flutter/material.dart';
import 'core/route_access.dart';
import 'screens/add_homemade_product_screen.dart';
import 'screens/categories_discovery_screen.dart';
import 'screens/delivery_status_screen.dart';
import 'screens/item_details_screen.dart';
import 'screens/local_items_feed_screen.dart';
import 'screens/location_selection_screen.dart';
import 'screens/login_screen.dart';
import 'screens/marketplace_admin_panel_screen.dart';
import 'screens/payment_methods_screen.dart';
import 'screens/payment_options_screen.dart';
import 'screens/seller_pricing_plans_screen.dart';
import 'screens/service_details_screen.dart';
import 'screens/shopping_cart_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/user_profile_screen.dart';
import 'screens/vendor_admin_dashboard_screen.dart';
import 'screens/vendor_onboarding_screen.dart';
import 'screens/vendor_pending_screen.dart';
import 'screens/vendor_profile_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/wireframe_widgets.dart';

void main() {
  final appState = AppState();
  runApp(HomemadeApp(appState: appState));
  unawaited(appState.loadCatalog());
}

class HomemadeApp extends StatelessWidget {
  final AppState appState;

  const HomemadeApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: appState,
      child: MaterialApp(
        title: 'Homemade',
        debugShowCheckedModeBanner: false,
        theme: buildHomemadeTheme(),
        initialRoute: AppRoutes.splash,
        onGenerateRoute: (settings) {
          if (!canAccessRoute(appState, settings.name)) {
            final home = roleHomeRoute(appState);
            return MaterialPageRoute<void>(
              settings: RouteSettings(name: home),
              builder: (_) => _buildPage(RouteSettings(name: home)),
            );
          }

          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => _buildPage(settings),
          );
        },
      ),
    );
  }

  Widget _buildPage(RouteSettings settings) {
    final args = settings.arguments;
    final Widget page;

    switch (settings.name) {
      case AppRoutes.splash:
        page = const SplashScreen();
      case AppRoutes.login:
        page = const LoginScreen();
      case AppRoutes.signUp:
        page = SignUpScreen(
          initialRole: args is UserRole ? args : UserRole.buyer,
        );
      case AppRoutes.location:
        page = LocationSelectionScreen(launchFlow: args == true);
      case AppRoutes.feed:
        page = const LocalItemsFeedScreen();
      case AppRoutes.categories:
        page = const CategoriesDiscoveryScreen();
      case AppRoutes.itemDetails:
        page = ItemDetailsScreen(itemId: args as String?);
      case AppRoutes.serviceDetails:
        page = ServiceDetailsScreen(serviceId: args as String?);
      case AppRoutes.cart:
        page = const ShoppingCartScreen();
      case AppRoutes.payment:
        page = const PaymentOptionsScreen();
      case AppRoutes.paymentMethods:
        page = const PaymentMethodsScreen();
      case AppRoutes.deliveryStatus:
        String? orderId;
        var fromVendor = false;
        if (args is String) {
          orderId = args;
        } else if (args is Map) {
          orderId = args['orderId'] as String?;
          fromVendor = args['fromVendor'] == true;
        }
        page = DeliveryStatusScreen(
          orderId: orderId,
          fromVendor: fromVendor,
        );
      case AppRoutes.profile:
        page = const UserProfileScreen();
      case AppRoutes.vendorProfile:
        page = VendorProfileScreen(vendorId: args as String?);
      case AppRoutes.vendorOnboarding:
        page = const VendorOnboardingScreen();
      case AppRoutes.vendorPending:
        page = const VendorPendingScreen();
      case AppRoutes.vendorDashboard:
        page = const VendorAdminDashboardScreen();
      case AppRoutes.sellerPlans:
        page = const SellerPricingPlansScreen();
      case AppRoutes.addProduct:
        page = AddHomemadeProductScreen(itemId: args as String?);
      case AppRoutes.adminPanel:
        page = const MarketplaceAdminPanelScreen();
      default:
        page = const SplashScreen();
    }

    return page;
  }
}
