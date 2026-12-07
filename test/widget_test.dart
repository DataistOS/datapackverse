// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:datapackverse/main.dart';

void main() {
  testWidgets('DatapackverseApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DatapackverseApp());
    expect(find.text('Datapackverse Dashboard'), findsOneWidget);
  });
}