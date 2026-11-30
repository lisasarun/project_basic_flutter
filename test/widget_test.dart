import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_3/main.dart';

void main() {
  testWidgets('Home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Search places'), findsOneWidget);
    expect(find.text('Request Now'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });
}
