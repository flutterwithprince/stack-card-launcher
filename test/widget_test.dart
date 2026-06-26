import 'package:flutter_test/flutter_test.dart';
import 'package:stack_card_launcher/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const StackCardLauncherApp());
    expect(find.byType(StackCardLauncherApp), findsOneWidget);
  });
}
