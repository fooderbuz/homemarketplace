import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:homemade_app/core/route_access.dart';
import 'package:homemade_app/main.dart';
import 'package:homemade_app/models/marketplace_models.dart';
import 'package:homemade_app/screens/sign_up_screen.dart';
import 'package:homemade_app/state/app_state.dart';
import 'package:homemade_app/theme/app_theme.dart';
import 'package:homemade_app/widgets/wireframe_widgets.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('role routing', () {
    test('guests can browse but cannot open buyer account screens', () {
      final state = AppState();

      expect(canAccessRoute(state, AppRoutes.feed), isTrue);
      expect(canAccessRoute(state, AppRoutes.location), isTrue);
      expect(canAccessRoute(state, AppRoutes.cart), isTrue);
      expect(canAccessRoute(state, AppRoutes.profile), isFalse);
      expect(canAccessRoute(state, AppRoutes.payment), isFalse);
      expect(canAccessRoute(state, AppRoutes.vendorDashboard), isFalse);
      expect(roleHomeRoute(state), AppRoutes.login);
    });

    test('buyer cannot see vendor or admin screens', () {
      final state = AppState()..signIn(role: UserRole.buyer);

      expect(canAccessRoute(state, AppRoutes.feed), isTrue);
      expect(canAccessRoute(state, AppRoutes.profile), isTrue);
      expect(canAccessRoute(state, AppRoutes.paymentMethods), isTrue);
      expect(canAccessRoute(state, AppRoutes.vendorDashboard), isFalse);
      expect(canAccessRoute(state, AppRoutes.addProduct), isFalse);
      expect(canAccessRoute(state, AppRoutes.sellerPlans), isFalse);
      expect(canAccessRoute(state, AppRoutes.adminPanel), isFalse);
      expect(roleHomeRoute(state), AppRoutes.feed);
    });

    test('vendor signup starts at onboarding and waits for approval', () {
      final state = AppState()
        ..signUp(
          name: 'Ananya Rao',
          email: 'ananya@example.com',
          phone: '+91 98450 00000',
          role: UserRole.vendor,
        );

      expect(state.vendorStatus, VendorStatus.none);
      expect(roleHomeRoute(state), AppRoutes.vendorOnboarding);
      expect(canAccessRoute(state, AppRoutes.vendorOnboarding), isTrue);
      expect(canAccessRoute(state, AppRoutes.vendorDashboard), isFalse);

      state.updateVendorOnboarding(
        shopName: 'Ananya Bakes',
        city: 'Bengaluru',
        pincode: '560038',
        street: '100 Feet Road, Indiranagar',
        rangeKm: 5,
        upiId: 'ananya@okaxis',
        category: 'Homemade Food',
      );

      expect(state.vendorStatus, VendorStatus.pending);
      expect(roleHomeRoute(state), AppRoutes.vendorPending);
      expect(canAccessRoute(state, AppRoutes.vendorPending), isTrue);
      expect(canAccessRoute(state, AppRoutes.sellerPlans), isTrue);
      expect(canAccessRoute(state, AppRoutes.vendorDashboard), isFalse);
      expect(canAccessRoute(state, AppRoutes.feed), isFalse);
      expect(canAccessRoute(state, AppRoutes.cart), isFalse);
    });

    test('admin approval unlocks the vendor dashboard', () {
      final state = AppState()
        ..signUp(
          name: 'Ananya Rao',
          email: 'ananya@example.com',
          phone: '+91 98450 00000',
          role: UserRole.vendor,
        );

      state.updateVendorOnboarding(
        shopName: 'Ananya Bakes',
        city: 'Bengaluru',
        pincode: '560038',
        street: '100 Feet Road, Indiranagar',
        rangeKm: 5,
        upiId: 'ananya@okaxis',
        category: 'Homemade Food',
      );

      state.approveVendorApplication(state.currentVendorApplicationId!);

      expect(state.vendorStatus, VendorStatus.approved);
      expect(roleHomeRoute(state), AppRoutes.vendorDashboard);
      expect(canAccessRoute(state, AppRoutes.vendorDashboard), isTrue);
      expect(canAccessRoute(state, AppRoutes.addProduct), isTrue);
      expect(canAccessRoute(state, AppRoutes.adminPanel), isFalse);
    });

    test('admin account only reaches admin screens', () {
      final state = AppState()..signIn(role: UserRole.admin);

      expect(roleHomeRoute(state), AppRoutes.adminPanel);
      expect(canAccessRoute(state, AppRoutes.adminPanel), isTrue);
      expect(canAccessRoute(state, AppRoutes.vendorProfile), isTrue);
      expect(canAccessRoute(state, AppRoutes.feed), isFalse);
      expect(canAccessRoute(state, AppRoutes.vendorDashboard), isFalse);
    });
  });

  test('vendor edits update an existing listing instead of duplicating', () {
    final state = AppState();

    state.addVendorProduct(
      title: 'Country Loaf',
      category: 'Baked Goods',
      department: ItemDepartment.food,
      priceInr: 320,
      stock: 6,
      description: 'Naturally leavened.',
      rangeKm: 5,
      deliveryAvailable: true,
      imageUrl: '',
    );

    final created = state.items.first;
    final countBefore = state.items.length;

    state.updateVendorProduct(
      itemId: created.id,
      title: 'Country Sourdough',
      category: 'Baked Goods',
      department: ItemDepartment.food,
      priceInr: 380,
      stock: 4,
      description: 'Naturally leavened, 48h ferment.',
      rangeKm: 5,
      deliveryAvailable: false,
      imageUrl: '',
    );

    expect(state.items.length, countBefore);
    expect(state.items.first.id, created.id);
    expect(state.items.first.title, 'Country Sourdough');
    expect(state.items.first.priceInr, 380);
    expect(state.items.first.stock, 4);
    expect(state.items.first.deliveryAvailable, isFalse);
  });

  testWidgets('sign-up offers buyer and vendor account types',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppStateScope(
        state: AppState(),
        child: MaterialApp(
          theme: buildHomemadeTheme(),
          home: const SignUpScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("I'm shopping"), findsOneWidget);
    expect(find.text("I'm selling"), findsOneWidget);
    expect(find.text('Create Buyer Account'), findsOneWidget);

    await tester.tap(find.text("I'm selling"));
    await tester.pumpAndSettle();

    expect(find.text('Continue to Seller Onboarding'), findsOneWidget);
  });

  testWidgets('signed-in vendor lands on onboarding, not the buyer feed',
      (WidgetTester tester) async {
    final state = AppState()
      ..signUp(
        name: 'Ananya Rao',
        email: 'ananya@example.com',
        phone: '+91 98450 00000',
        role: UserRole.vendor,
      );

    await tester.pumpWidget(HomemadeApp(appState: state));
    await tester.pumpAndSettle();

    expect(find.text('Become a Maker'), findsOneWidget);
    expect(find.text('Discover'), findsNothing);
  });

  testWidgets('signed-in vendor cannot open the marketplace admin panel',
      (WidgetTester tester) async {
    final state = AppState()
      ..signUp(
        name: 'Ananya Rao',
        email: 'ananya@example.com',
        phone: '+91 98450 00000',
        role: UserRole.vendor,
      )
      ..updateVendorOnboarding(
        shopName: 'Ananya Bakes',
        city: 'Bengaluru',
        pincode: '560038',
        street: '100 Feet Road, Indiranagar',
        rangeKm: 5,
        upiId: 'ananya@okaxis',
        category: 'Homemade Food',
      );

    await tester.pumpWidget(HomemadeApp(appState: state));
    await tester.pumpAndSettle();

    expect(find.text('Seller Application'), findsOneWidget);

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(AppRoutes.adminPanel);
    await tester.pumpAndSettle();

    expect(find.text('Homemade Admin'), findsNothing);
    expect(find.text('Seller Application'), findsOneWidget);
    expect(find.text('Discover'), findsNothing);
  });
}
