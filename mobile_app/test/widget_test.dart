import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:homemade_app/main.dart';
import 'package:homemade_app/state/app_state.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Splash navigates through Login and Location to Feed',
      (WidgetTester tester) async {
    await tester.pumpWidget(HomemadeApp(appState: AppState()));
    await tester.pumpAndSettle();

    expect(find.text('Homemade'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Select Location'), findsOneWidget);

    await tester.tap(find.textContaining('Confirm Area'));
    await tester.pumpAndSettle();
    expect(find.text('Country Sourdough Loaf'), findsOneWidget);
  });
}
