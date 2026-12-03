import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/app.dart';
import 'package:weather_app/features/weather/presentation/providers/weather_providers.dart';

void main() {
  testWidgets('App renders SplashScreen on launch', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        ],
        child: const WeatherApp(),
      ),
    );

    expect(find.text('SkyWatch Weather'), findsOneWidget);

    // Settle splash timers
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
