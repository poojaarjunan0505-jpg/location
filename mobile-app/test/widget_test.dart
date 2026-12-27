import 'package:flutter_test/flutter_test.dart';
import 'package:location/main.dart';

void main() {
  testWidgets('Login screen renders GPS Track branding', (WidgetTester tester) async {
    await tester.pumpWidget(const GpsTrackApp());

    expect(find.text('GPS Track'), findsOneWidget);
    expect(find.text('GT'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
  });
}
