import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:homemade_app/screens/seller_pricing_plans_screen.dart';
import 'package:homemade_app/state/app_state.dart';
import 'package:homemade_app/theme/app_theme.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Seller plans render and switch billing cycle',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppStateScope(
        state: AppState(),
        child: MaterialApp(
          theme: buildHomemadeTheme(),
          home: const SellerPricingPlansScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Seller Plans'), findsOneWidget);
    expect(find.text('Free Plan'), findsOneWidget);
    expect(find.text('Regular Plan'), findsOneWidget);
    expect(find.text('Premium Plan'), findsOneWidget);
    expect(find.text('₹499'), findsOneWidget);

    await tester.tap(find.text('Yearly (Save 20%)'));
    await tester.pumpAndSettle();

    expect(find.text('₹399'), findsOneWidget);
    expect(find.text('₹1,039'), findsOneWidget);
  });
}
