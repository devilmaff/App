import 'package:flutter_test/flutter_test.dart';
import 'package:vibetune/app.dart';

void main() {
  testWidgets('VibeTuneApp smoke test', (WidgetTester tester) async {
    // Build VibeTune app
    await tester.pumpWidget(const VibeTuneApp());
    expect(find.byType(VibeTuneApp), findsOneWidget);
  });
}