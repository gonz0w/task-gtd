import 'package:flutter_test/flutter_test.dart';
import 'package:task_gtd/main.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TaskGtdApp());
    expect(find.text('TaskGTD - Loading...'), findsOneWidget);
  });
}
