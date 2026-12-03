import '../state/app_state.dart';
import '../widgets/wireframe_widgets.dart';

/// Routes that do not require an account or a specific role.
const Set<String> _publicRoutes = {
  AppRoutes.splash,
  AppRoutes.login,
  AppRoutes.signUp,
};

/// Buyer browsing is available before sign-up so the splash screen can offer
/// "Browse Local Makers". Checkout and account routes still require sign-in.
const Set<String> _guestRoutes = {
  AppRoutes.location,
  AppRoutes.feed,
  AppRoutes.categories,
  AppRoutes.itemDetails,
  AppRoutes.serviceDetails,
  AppRoutes.cart,
  AppRoutes.vendorProfile,
};

const Set<String> _buyerRoutes = {
  AppRoutes.location,
  AppRoutes.feed,
  AppRoutes.categories,
  AppRoutes.itemDetails,
  AppRoutes.serviceDetails,
  AppRoutes.cart,
  AppRoutes.payment,
  AppRoutes.paymentMethods,
  AppRoutes.deliveryStatus,
  AppRoutes.profile,
  AppRoutes.vendorProfile,
  AppRoutes.vendorOnboarding,
};

const Set<String> _vendorApprovedRoutes = {
  AppRoutes.vendorDashboard,
  AppRoutes.addProduct,
  AppRoutes.sellerPlans,
  AppRoutes.deliveryStatus,
  AppRoutes.vendorOnboarding,
};

const Set<String> _vendorPendingRoutes = {
  AppRoutes.vendorPending,
  AppRoutes.vendorOnboarding,
  AppRoutes.sellerPlans,
};

const Set<String> _adminRoutes = {
  AppRoutes.adminPanel,
  AppRoutes.vendorProfile,
  AppRoutes.itemDetails,
  AppRoutes.serviceDetails,
};

/// The default screen shown after signing in or restarting the app.
String roleHomeRoute(AppState state) {
  if (!state.isSignedIn) return AppRoutes.login;

  switch (state.userRole) {
    case UserRole.buyer:
      return AppRoutes.feed;
    case UserRole.admin:
      return AppRoutes.adminPanel;
    case UserRole.vendor:
      switch (state.vendorStatus) {
        case VendorStatus.approved:
          return AppRoutes.vendorDashboard;
        case VendorStatus.pending:
          return AppRoutes.vendorPending;
        case VendorStatus.none:
          return AppRoutes.vendorOnboarding;
      }
  }
}

/// Whether the currently signed-in account may open [route].
bool canAccessRoute(AppState state, String? route) {
  if (route == null) return true;
  if (_publicRoutes.contains(route)) return true;

  if (!state.isSignedIn) {
    return _guestRoutes.contains(route);
  }

  switch (state.userRole) {
    case UserRole.buyer:
      return _buyerRoutes.contains(route);
    case UserRole.admin:
      return _adminRoutes.contains(route);
    case UserRole.vendor:
      return switch (state.vendorStatus) {
        VendorStatus.approved => _vendorApprovedRoutes.contains(route),
        VendorStatus.pending => _vendorPendingRoutes.contains(route),
        VendorStatus.none => route == AppRoutes.vendorOnboarding ||
            route == AppRoutes.sellerPlans,
      };
  }
}
