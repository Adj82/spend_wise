import 'package:flutter_test/flutter_test.dart';

import 'package:spend_wise/main.dart';

void main() {
  testWidgets('SpendWise shows bottom navigation tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SpendWiseApp());

    expect(find.text('Expenses'), findsWidgets);
    expect(find.text('Todo'), findsOneWidget);
  });
}
