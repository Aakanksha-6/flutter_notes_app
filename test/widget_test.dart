import 'package:flutter_test/flutter_test.dart';
import 'package:daily_notes_app/main.dart';

void main() {
  testWidgets('App launches without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const DailyNotesApp());
    expect(find.text('Daily Notes'), findsOneWidget);
  });
}
